package dao;

import model.Registration;
import util.DBConnection;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

/**
 * RegistrationDAO manages student event registrations and attendee queries.
 */
public class RegistrationDAO {

    /**
     * Checks if a user is already registered for an event.
     */
    public boolean isUserRegistered(int userId, int eventId) {
        String sql = "SELECT 1 FROM registrations WHERE user_id = ? AND event_id = ? AND status != 'CANCELLED'";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            ps.setInt(2, eventId);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }
        } catch (SQLException e) {
            System.err.println("[RegistrationDAO.isUserRegistered] " + e.getMessage());
        }
        return false;
    }

    /**
     * Registers a student for an event using a single ACID database transaction with
     * pessimistic row-level locking (SELECT ... FOR UPDATE).
     * 
     * Concurrency Guarantee:
     * - The event row is exclusively locked at the database level, serializing concurrent
     *   registration attempts for the same event across all JVM threads and cluster instances.
     * - Registrations for other events run concurrently without blocking.
     * - Guarantees zero seat overbooking, zero phantom reads, and strict capacity invariant.
     * 
     * Returns:
     *  1 = Success
     *  0 = Already registered
     * -1 = Event full, concluded, or registration closed
     * -2 = Database error
     */
    public int registerUser(int userId, int eventId) {
        int maxRetries = 2;
        for (int attempt = 1; attempt <= maxRetries; attempt++) {
            Connection conn = null;
            try {
                conn = DBConnection.getConnection();
                conn.setAutoCommit(false);

                // 1. PESSIMISTIC ROW LOCK: Exclusively lock the event row to serialize capacity evaluations
                String lockEventSql = "SELECT max_participants, status, registration_deadline FROM events WHERE id = ? FOR UPDATE";
                
                int maxParticipants = 100;
                String status = "";
                java.sql.Date deadline = null;

                try (PreparedStatement eps = conn.prepareStatement(lockEventSql)) {
                    eps.setInt(1, eventId);
                    try (ResultSet rs = eps.executeQuery()) {
                        if (!rs.next()) {
                            conn.rollback();
                            return -1; // Event not found
                        }
                        maxParticipants = rs.getInt("max_participants");
                        status = rs.getString("status");
                        try {
                            deadline = rs.getDate("registration_deadline");
                        } catch (Exception ex) {
                            String dStr = rs.getString("registration_deadline");
                            if (dStr != null && dStr.length() >= 10) {
                                try { deadline = java.sql.Date.valueOf(dStr.trim().substring(0, 10)); } catch (Exception ignored) {}
                            }
                        }
                    }
                }

                // Verify event status is open
                if (!"Published".equalsIgnoreCase(status) && !"Demo".equalsIgnoreCase(status)) {
                    conn.rollback();
                    return -1; // Event concluded or draft
                }

                // Verify registration deadline
                if (deadline != null) {
                    java.sql.Date today = new java.sql.Date(System.currentTimeMillis());
                    if (deadline.before(today)) {
                        conn.rollback();
                        return -1; // Deadline has expired
                    }
                }

                // 2. Query active registered seats count under locked event row (uses idx_reg_event_status index)
                int currentRegs = 0;
                String countSql = "SELECT COUNT(*) FROM registrations WHERE event_id = ? AND status != 'CANCELLED'";
                try (PreparedStatement cps = conn.prepareStatement(countSql)) {
                    cps.setInt(1, eventId);
                    try (ResultSet crs = cps.executeQuery()) {
                        if (crs.next()) {
                            currentRegs = crs.getInt(1);
                        }
                    }
                }

                // 3. Check user's current registration status
                String checkUserSql = "SELECT id, status FROM registrations WHERE user_id = ? AND event_id = ?";
                Integer existingRegId = null;
                String existingStatus = null;

                try (PreparedStatement ups = conn.prepareStatement(checkUserSql)) {
                    ups.setInt(1, userId);
                    ups.setInt(2, eventId);
                    try (ResultSet rs = ups.executeQuery()) {
                        if (rs.next()) {
                            existingRegId = rs.getInt("id");
                            existingStatus = rs.getString("status");
                        }
                    }
                }

                if (existingRegId != null && !"CANCELLED".equalsIgnoreCase(existingStatus)) {
                    conn.rollback();
                    return 0; // Already registered
                }

                // 4. ATOMIC CAPACITY CHECK: Ensure remaining seats exist
                if (maxParticipants > 0 && currentRegs >= maxParticipants) {
                    conn.rollback();
                    return -1; // Capacity reached
                }

                // 5. Insert fresh record or reactivate previously cancelled registration
                if (existingRegId != null) {
                    String reactivateSql = "UPDATE registrations SET status = 'CONFIRMED', registered_at = CURRENT_TIMESTAMP WHERE id = ?";
                    try (PreparedStatement rps = conn.prepareStatement(reactivateSql)) {
                        rps.setInt(1, existingRegId);
                        rps.executeUpdate();
                    }
                } else {
                    String insertSql = "INSERT INTO registrations (user_id, event_id, status) VALUES (?, ?, 'CONFIRMED')";
                    try (PreparedStatement ips = conn.prepareStatement(insertSql)) {
                        ips.setInt(1, userId);
                        ips.setInt(2, eventId);
                        ips.executeUpdate();
                    }
                }

                conn.commit();
                return 1; // Registration confirmed
            } catch (SQLException e) {
                if (conn != null) {
                    try { conn.rollback(); } catch (SQLException ignored) {}
                }
                // Check for transient lock conflict / deadlock; retry once
                String sqlState = e.getSQLState();
                if (attempt < maxRetries && ("40001".equals(sqlState) || "41000".equals(sqlState) || e.getErrorCode() == 1213)) {
                    try { Thread.sleep(30L * attempt); } catch (InterruptedException ignored) {}
                    continue;
                }
                System.err.println("[RegistrationDAO.registerUser] Transaction error: " + e.getMessage());
                return -2;
            } finally {
                if (conn != null) {
                    try {
                        conn.setAutoCommit(true);
                        conn.close();
                    } catch (SQLException ignored) {}
                }
            }
        }
        return -2;
    }

    /**
     * Cancels an active registration for a user.
     */
    public boolean cancelRegistration(int userId, int eventId) {
        String sql = "UPDATE registrations SET status = 'CANCELLED' WHERE user_id = ? AND event_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            ps.setInt(2, eventId);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            System.err.println("[RegistrationDAO.cancelRegistration] " + e.getMessage());
        }
        return false;
    }

    /**
     * Retrieves total active registration count for a student (Fast indexed count).
     */
    public int getUserRegistrationCount(int userId) {
        String sql = "SELECT COUNT(*) FROM registrations WHERE user_id = ? AND status != 'CANCELLED'";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return rs.getInt(1);
            }
        } catch (SQLException e) {
            System.err.println("[RegistrationDAO.getUserRegistrationCount] " + e.getMessage());
        }
        return 0;
    }

    /**
     * Retrieves paginated registrations made by a particular student.
     */
    public List<Registration> getRegistrationsByUser(int userId, int page, int pageSize) {
        List<Registration> list = new ArrayList<>();
        int limit = Math.min(Math.max(pageSize, 1), 50);
        int offset = Math.max(page - 1, 0) * limit;

        String sql = "SELECT r.id, r.user_id, r.event_id, r.registered_at, r.status, "
                + "e.title AS event_title, e.event_date, e.start_time, e.venue, e.category, e.organizer_name, e.image "
                + "FROM registrations r "
                + "INNER JOIN events e ON r.event_id = e.id "
                + "WHERE r.user_id = ? AND r.status != 'CANCELLED' "
                + "ORDER BY e.event_date ASC, r.registered_at DESC, r.id DESC "
                + "LIMIT ? OFFSET ?";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            ps.setInt(2, limit);
            ps.setInt(3, offset);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Registration reg = new Registration();
                    reg.setId(rs.getInt("id"));
                    reg.setUserId(rs.getInt("user_id"));
                    reg.setEventId(rs.getInt("event_id"));
                    try { reg.setRegisteredAt(rs.getTimestamp("registered_at")); } catch (Exception ignored) {}
                    reg.setStatus(rs.getString("status"));

                    reg.setEventTitle(rs.getString("event_title"));
                    try {
                        reg.setEventDate(rs.getDate("event_date"));
                    } catch (Exception ex) {
                        String d = rs.getString("event_date");
                        if (d != null) {
                            try { reg.setEventDate(Date.valueOf(d.trim().substring(0, 10))); } catch (Exception ignored) {}
                        }
                    }
                    reg.setEventStartTime(rs.getString("start_time"));
                    reg.setEventVenue(rs.getString("venue"));
                    reg.setEventCategory(rs.getString("category"));
                    reg.setEventOrganizer(rs.getString("organizer_name"));
                    reg.setEventImage(rs.getString("image"));

                    list.add(reg);
                }
            }
        } catch (SQLException e) {
            System.err.println("[RegistrationDAO.getRegistrationsByUser] " + e.getMessage());
        }
        return list;
    }

    /**
     * Backward-compatible overload retrieving registrations for a student.
     */
    public List<Registration> getRegistrationsByUser(int userId) {
        return getRegistrationsByUser(userId, 1, 50);
    }

    /**
     * Retrieves all registered students for a specific event (Admin view).
     */
    public List<Registration> getRegistrationsByEvent(int eventId) {
        List<Registration> list = new ArrayList<>();
        String sql = "SELECT r.id, r.user_id, r.event_id, r.registered_at, r.status, "
                + "u.name AS user_name, u.email AS user_email, u.department AS user_department, u.academic_year AS user_year, "
                + "e.title AS event_title "
                + "FROM registrations r "
                + "INNER JOIN users u ON r.user_id = u.id "
                + "INNER JOIN events e ON r.event_id = e.id "
                + "WHERE r.event_id = ? AND r.status != 'CANCELLED' "
                + "ORDER BY r.registered_at ASC";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, eventId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Registration reg = new Registration();
                    reg.setId(rs.getInt("id"));
                    reg.setUserId(rs.getInt("user_id"));
                    reg.setEventId(rs.getInt("event_id"));
                    try { reg.setRegisteredAt(rs.getTimestamp("registered_at")); } catch (Exception ignored) {}
                    reg.setStatus(rs.getString("status"));

                    reg.setUserName(rs.getString("user_name"));
                    reg.setUserEmail(rs.getString("user_email"));
                    reg.setUserDepartment(rs.getString("user_department"));
                    reg.setUserYear(rs.getString("user_year"));
                    reg.setEventTitle(rs.getString("event_title"));

                    list.add(reg);
                }
            }
        } catch (SQLException e) {
            System.err.println("[RegistrationDAO.getRegistrationsByEvent] " + e.getMessage());
        }
        return list;
    }

    /**
     * Retrieves all registrations across all events for the main Admin dashboard.
     */
    public List<Registration> getAllRecentRegistrations(int limit) {
        List<Registration> list = new ArrayList<>();
        String sql = "SELECT r.id, r.user_id, r.event_id, r.registered_at, r.status, "
                + "u.name AS user_name, u.email AS user_email, u.department AS user_department, u.academic_year AS user_year, "
                + "e.title AS event_title, e.category AS event_category "
                + "FROM registrations r "
                + "INNER JOIN users u ON r.user_id = u.id "
                + "INNER JOIN events e ON r.event_id = e.id "
                + "WHERE r.status != 'CANCELLED' "
                + "ORDER BY r.registered_at DESC, r.id DESC "
                + "LIMIT ?";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, limit > 0 ? limit : 20);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Registration reg = new Registration();
                    reg.setId(rs.getInt("id"));
                    reg.setUserId(rs.getInt("user_id"));
                    reg.setEventId(rs.getInt("event_id"));
                    try { reg.setRegisteredAt(rs.getTimestamp("registered_at")); } catch (Exception ignored) {}
                    reg.setStatus(rs.getString("status"));

                    reg.setUserName(rs.getString("user_name"));
                    reg.setUserEmail(rs.getString("user_email"));
                    reg.setUserDepartment(rs.getString("user_department"));
                    reg.setUserYear(rs.getString("user_year"));
                    reg.setEventTitle(rs.getString("event_title"));
                    reg.setEventCategory(rs.getString("event_category"));

                    list.add(reg);
                }
            }
        } catch (SQLException e) {
            System.err.println("[RegistrationDAO.getAllRecentRegistrations] " + e.getMessage());
        }
        return list;
    }

    /**
     * Retrieves recent registrations for events belonging to a specific student club.
     */
    public List<Registration> getRecentRegistrationsByClub(String clubName, int limit) {
        List<Registration> list = new ArrayList<>();
        if (clubName == null) return list;
        String sql = "SELECT r.id, r.user_id, r.event_id, r.registered_at, r.status, "
                + "u.name AS user_name, u.email AS user_email, u.department AS user_department, u.academic_year AS user_year, "
                + "e.title AS event_title, e.category AS event_category "
                + "FROM registrations r "
                + "INNER JOIN users u ON r.user_id = u.id "
                + "INNER JOIN events e ON r.event_id = e.id "
                + "WHERE r.status != 'CANCELLED' AND LOWER(e.organizer_name) LIKE ? "
                + "ORDER BY r.registered_at DESC, r.id DESC "
                + "LIMIT ?";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, "%" + clubName.trim().toLowerCase() + "%");
            ps.setInt(2, limit > 0 ? limit : 20);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Registration reg = new Registration();
                    reg.setId(rs.getInt("id"));
                    reg.setUserId(rs.getInt("user_id"));
                    reg.setEventId(rs.getInt("event_id"));
                    try { reg.setRegisteredAt(rs.getTimestamp("registered_at")); } catch (Exception ignored) {}
                    reg.setStatus(rs.getString("status"));

                    reg.setUserName(rs.getString("user_name"));
                    reg.setUserEmail(rs.getString("user_email"));
                    reg.setUserDepartment(rs.getString("user_department"));
                    reg.setUserYear(rs.getString("user_year"));
                    reg.setEventTitle(rs.getString("event_title"));
                    reg.setEventCategory(rs.getString("event_category"));

                    list.add(reg);
                }
            }
        } catch (SQLException e) {
            System.err.println("[RegistrationDAO.getRecentRegistrationsByClub] " + e.getMessage());
        }
        return list;
    }

    /**
     * Retrieves all registrations for an event, verifying that the event belongs to the organizer's club (IDOR protection).
     */
    public List<Registration> getRegistrationsByEventAndClub(int eventId, String clubName) {
        List<Registration> list = new ArrayList<>();
        if (clubName == null) return list;
        String sql = "SELECT r.id, r.user_id, r.event_id, r.registered_at, r.status, "
                + "u.name AS user_name, u.email AS user_email, u.department AS user_department, u.academic_year AS user_year, "
                + "e.title AS event_title "
                + "FROM registrations r "
                + "INNER JOIN users u ON r.user_id = u.id "
                + "INNER JOIN events e ON r.event_id = e.id "
                + "WHERE r.event_id = ? AND LOWER(e.organizer_name) LIKE ? AND r.status != 'CANCELLED' "
                + "ORDER BY r.registered_at ASC";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, eventId);
            ps.setString(2, "%" + clubName.trim().toLowerCase() + "%");
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Registration reg = new Registration();
                    reg.setId(rs.getInt("id"));
                    reg.setUserId(rs.getInt("user_id"));
                    reg.setEventId(rs.getInt("event_id"));
                    try { reg.setRegisteredAt(rs.getTimestamp("registered_at")); } catch (Exception ignored) {}
                    reg.setStatus(rs.getString("status"));

                    reg.setUserName(rs.getString("user_name"));
                    reg.setUserEmail(rs.getString("user_email"));
                    reg.setUserDepartment(rs.getString("user_department"));
                    reg.setUserYear(rs.getString("user_year"));
                    reg.setEventTitle(rs.getString("event_title"));

                    list.add(reg);
                }
            }
        } catch (SQLException e) {
            System.err.println("[RegistrationDAO.getRegistrationsByEventAndClub] " + e.getMessage());
        }
        return list;
    }

    /**
     * Updates attendance status for a registration record with IDOR protection.
     * Only allows Super Admin or the authorized president of the event's organizing club.
     */
    public boolean updateAttendanceStatus(int registrationId, String newStatus, String clubName, boolean isAdmin) {
        if (registrationId <= 0 || newStatus == null) return false;
        String cleanStatus = "ATTENDED".equalsIgnoreCase(newStatus) ? "ATTENDED" : "CONFIRMED";

        String sql;
        if (isAdmin) {
            sql = "UPDATE registrations SET status = ? WHERE id = ?";
        } else {
            sql = "UPDATE registrations SET status = ? WHERE id = ? AND event_id IN ("
                    + "  SELECT id FROM events WHERE LOWER(organizer_name) LIKE ?"
                    + ")";
        }

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, cleanStatus);
            ps.setInt(2, registrationId);
            if (!isAdmin) {
                ps.setString(3, "%" + (clubName != null ? clubName.trim().toLowerCase() : "") + "%");
            }
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            System.err.println("[RegistrationDAO.updateAttendanceStatus] " + e.getMessage());
            return false;
        }
    }
}