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
     * Retrieves a single registration record for a specific user and event.
     */
    public Registration getRegistration(int userId, int eventId) {
        String sql = "SELECT id, user_id, event_id, registered_at, status FROM registrations WHERE user_id = ? AND event_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            ps.setInt(2, eventId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    Registration reg = new Registration();
                    reg.setId(rs.getInt("id"));
                    reg.setUserId(rs.getInt("user_id"));
                    reg.setEventId(rs.getInt("event_id"));
                    try { reg.setRegisteredAt(rs.getTimestamp("registered_at")); } catch (Exception ignored) {}
                    reg.setStatus(rs.getString("status"));
                    return reg;
                }
            }
        } catch (SQLException e) {
            System.err.println("[RegistrationDAO.getRegistration] " + e.getMessage());
        }
        return null;
    }

    /**
     * Retrieves paginated registrations made by a particular student.
     */
    public List<Registration> getRegistrationsByUser(int userId, int page, int pageSize) {
        List<Registration> list = new ArrayList<>();
        int limit = Math.min(Math.max(pageSize, 1), 50);
        int offset = Math.max(page - 1, 0) * limit;

        String sql = "SELECT r.id, r.user_id, r.event_id, r.registered_at, r.status, r.attended_at, "
                + "e.title AS event_title, e.event_date, e.start_time, e.venue, e.category, e.organizer_name, e.image, "
                + "e.status AS event_status, e.certificate_drive_url, "
                + "CASE WHEN f.id IS NOT NULL THEN TRUE ELSE FALSE END AS feedback_submitted "
                + "FROM registrations r "
                + "INNER JOIN events e ON r.event_id = e.id "
                + "LEFT JOIN event_feedback f ON f.event_id = r.event_id AND f.user_id = r.user_id "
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
                    try { reg.setAttendedAt(rs.getTimestamp("attended_at")); } catch (Exception ignored) {}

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
                    try { reg.setEventStatus(rs.getString("event_status")); } catch (Exception ignored) {}
                    try { reg.setCertificateDriveUrl(rs.getString("certificate_drive_url")); } catch (Exception ignored) {}
                    try { reg.setFeedbackSubmitted(rs.getBoolean("feedback_submitted")); } catch (Exception ignored) {}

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
        return getRegistrationsByEvent(eventId, 1, 200);
    }

    public List<Registration> getRegistrationsByEvent(int eventId, int page, int pageSize) {
        List<Registration> list = new ArrayList<>();
        int limit = Math.min(Math.max(pageSize, 1), 500);
        int offset = Math.max(page - 1, 0) * limit;
        String sql = "SELECT r.id, r.user_id, r.event_id, r.registered_at, r.status, r.attended_at, "
                + "u.name AS user_name, u.email AS user_email, u.department AS user_department, u.academic_year AS user_year, "
                + "u.division AS user_division, u.prn AS user_prn, u.phone AS user_phone, "
                + "e.title AS event_title "
                + "FROM registrations r "
                + "INNER JOIN users u ON r.user_id = u.id "
                + "INNER JOIN events e ON r.event_id = e.id "
                + "WHERE r.event_id = ? AND r.status != 'CANCELLED' "
                + "ORDER BY "
                + "CASE "
                + "  WHEN UPPER(TRIM(COALESCE(u.academic_year, ''))) LIKE '%FE%' OR UPPER(TRIM(COALESCE(u.academic_year, ''))) LIKE '%1%' THEN 1 "
                + "  WHEN UPPER(TRIM(COALESCE(u.academic_year, ''))) LIKE '%SE%' OR UPPER(TRIM(COALESCE(u.academic_year, ''))) LIKE '%2%' THEN 2 "
                + "  WHEN UPPER(TRIM(COALESCE(u.academic_year, ''))) LIKE '%TE%' OR UPPER(TRIM(COALESCE(u.academic_year, ''))) LIKE '%3%' THEN 3 "
                + "  WHEN UPPER(TRIM(COALESCE(u.academic_year, ''))) LIKE '%BE%' OR UPPER(TRIM(COALESCE(u.academic_year, ''))) LIKE '%4%' THEN 4 "
                + "  ELSE 5 "
                + "END ASC, "
                + "COALESCE(NULLIF(TRIM(u.division), ''), 'A') ASC, "
                + "COALESCE(NULLIF(TRIM(u.prn), ''), '') ASC, "
                + "u.name ASC, "
                + "r.id ASC LIMIT ? OFFSET ?";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, eventId);
            ps.setInt(2, limit);
            ps.setInt(3, offset);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Registration reg = new Registration();
                    reg.setId(rs.getInt("id"));
                    reg.setUserId(rs.getInt("user_id"));
                    reg.setEventId(rs.getInt("event_id"));
                    try { reg.setRegisteredAt(rs.getTimestamp("registered_at")); } catch (Exception ignored) {}
                    try { reg.setAttendedAt(rs.getTimestamp("attended_at")); } catch (Exception ignored) {}
                    reg.setStatus(rs.getString("status"));

                    reg.setUserName(rs.getString("user_name"));
                    reg.setUserEmail(rs.getString("user_email"));
                    reg.setUserDepartment(rs.getString("user_department"));
                    reg.setUserYear(rs.getString("user_year"));
                    try { reg.setUserDivision(rs.getString("user_division")); } catch (Exception ignored) {}
                    try { reg.setUserPrn(rs.getString("user_prn")); } catch (Exception ignored) {}
                    try { reg.setUserPhone(rs.getString("user_phone")); } catch (Exception ignored) {}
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
        String sql = "SELECT r.id, r.user_id, r.event_id, r.registered_at, r.status, r.attended_at, "
                + "u.name AS user_name, u.email AS user_email, u.department AS user_department, u.academic_year AS user_year, "
                + "u.division AS user_division, u.prn AS user_prn, u.phone AS user_phone, "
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
                    try { reg.setAttendedAt(rs.getTimestamp("attended_at")); } catch (Exception ignored) {}
                    reg.setStatus(rs.getString("status"));

                    reg.setUserName(rs.getString("user_name"));
                    reg.setUserEmail(rs.getString("user_email"));
                    reg.setUserDepartment(rs.getString("user_department"));
                    reg.setUserYear(rs.getString("user_year"));
                    try { reg.setUserDivision(rs.getString("user_division")); } catch (Exception ignored) {}
                    try { reg.setUserPrn(rs.getString("user_prn")); } catch (Exception ignored) {}
                    try { reg.setUserPhone(rs.getString("user_phone")); } catch (Exception ignored) {}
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
        String sql = "SELECT r.id, r.user_id, r.event_id, r.registered_at, r.status, r.attended_at, "
                + "u.name AS user_name, u.email AS user_email, u.department AS user_department, u.academic_year AS user_year, "
                + "u.division AS user_division, u.prn AS user_prn, u.phone AS user_phone, "
                + "e.title AS event_title, e.category AS event_category "
                + "FROM registrations r "
                + "INNER JOIN users u ON r.user_id = u.id "
                + "INNER JOIN events e ON r.event_id = e.id "
                + "WHERE r.status != 'CANCELLED' AND LOWER(TRIM(e.organizer_name)) = ? "
                + "ORDER BY r.registered_at DESC, r.id DESC "
                + "LIMIT ?";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, clubName.trim().toLowerCase(java.util.Locale.ROOT));
            ps.setInt(2, limit > 0 ? limit : 20);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Registration reg = new Registration();
                    reg.setId(rs.getInt("id"));
                    reg.setUserId(rs.getInt("user_id"));
                    reg.setEventId(rs.getInt("event_id"));
                    try { reg.setRegisteredAt(rs.getTimestamp("registered_at")); } catch (Exception ignored) {}
                    try { reg.setAttendedAt(rs.getTimestamp("attended_at")); } catch (Exception ignored) {}
                    reg.setStatus(rs.getString("status"));

                    reg.setUserName(rs.getString("user_name"));
                    reg.setUserEmail(rs.getString("user_email"));
                    reg.setUserDepartment(rs.getString("user_department"));
                    reg.setUserYear(rs.getString("user_year"));
                    try { reg.setUserDivision(rs.getString("user_division")); } catch (Exception ignored) {}
                    try { reg.setUserPrn(rs.getString("user_prn")); } catch (Exception ignored) {}
                    try { reg.setUserPhone(rs.getString("user_phone")); } catch (Exception ignored) {}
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
        return getRegistrationsByEventAndClub(eventId, clubName, 1, 200);
    }

    public List<Registration> getRegistrationsByEventAndClub(int eventId, String clubName, int page, int pageSize) {
        List<Registration> list = new ArrayList<>();
        if (clubName == null) return list;
        int limit = Math.min(Math.max(pageSize, 1), 500);
        int offset = Math.max(page - 1, 0) * limit;
        String sql = "SELECT r.id, r.user_id, r.event_id, r.registered_at, r.status, r.attended_at, "
                + "u.name AS user_name, u.email AS user_email, u.department AS user_department, u.academic_year AS user_year, "
                + "u.division AS user_division, u.prn AS user_prn, u.phone AS user_phone, "
                + "e.title AS event_title "
                + "FROM registrations r "
                + "INNER JOIN users u ON r.user_id = u.id "
                + "INNER JOIN events e ON r.event_id = e.id "
                + "WHERE r.event_id = ? AND LOWER(TRIM(e.organizer_name)) = ? AND r.status != 'CANCELLED' "
                + "ORDER BY "
                + "CASE "
                + "  WHEN UPPER(TRIM(COALESCE(u.academic_year, ''))) LIKE '%FE%' OR UPPER(TRIM(COALESCE(u.academic_year, ''))) LIKE '%1%' THEN 1 "
                + "  WHEN UPPER(TRIM(COALESCE(u.academic_year, ''))) LIKE '%SE%' OR UPPER(TRIM(COALESCE(u.academic_year, ''))) LIKE '%2%' THEN 2 "
                + "  WHEN UPPER(TRIM(COALESCE(u.academic_year, ''))) LIKE '%TE%' OR UPPER(TRIM(COALESCE(u.academic_year, ''))) LIKE '%3%' THEN 3 "
                + "  WHEN UPPER(TRIM(COALESCE(u.academic_year, ''))) LIKE '%BE%' OR UPPER(TRIM(COALESCE(u.academic_year, ''))) LIKE '%4%' THEN 4 "
                + "  ELSE 5 "
                + "END ASC, "
                + "COALESCE(NULLIF(TRIM(u.division), ''), 'A') ASC, "
                + "COALESCE(NULLIF(TRIM(u.prn), ''), '') ASC, "
                + "u.name ASC, "
                + "r.id ASC LIMIT ? OFFSET ?";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, eventId);
            ps.setString(2, clubName.trim().toLowerCase(java.util.Locale.ROOT));
            ps.setInt(3, limit);
            ps.setInt(4, offset);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Registration reg = new Registration();
                    reg.setId(rs.getInt("id"));
                    reg.setUserId(rs.getInt("user_id"));
                    reg.setEventId(rs.getInt("event_id"));
                    try { reg.setRegisteredAt(rs.getTimestamp("registered_at")); } catch (Exception ignored) {}
                    try { reg.setAttendedAt(rs.getTimestamp("attended_at")); } catch (Exception ignored) {}
                    reg.setStatus(rs.getString("status"));

                    reg.setUserName(rs.getString("user_name"));
                    reg.setUserEmail(rs.getString("user_email"));
                    reg.setUserDepartment(rs.getString("user_department"));
                    reg.setUserYear(rs.getString("user_year"));
                    try { reg.setUserDivision(rs.getString("user_division")); } catch (Exception ignored) {}
                    try { reg.setUserPrn(rs.getString("user_prn")); } catch (Exception ignored) {}
                    try { reg.setUserPhone(rs.getString("user_phone")); } catch (Exception ignored) {}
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
        boolean isAttended = "ATTENDED".equalsIgnoreCase(newStatus);
        String cleanStatus = isAttended ? "ATTENDED" : "CONFIRMED";

        String sql;
        if (isAdmin) {
            sql = "UPDATE registrations SET status = ?, attended_at = ? WHERE id = ?";
        } else {
            sql = "UPDATE registrations SET status = ?, attended_at = ? WHERE id = ? AND event_id IN ("
                    + "  SELECT id FROM events WHERE LOWER(TRIM(organizer_name)) = ?"
                    + ")";
        }

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, cleanStatus);
            if (isAttended) {
                ps.setTimestamp(2, new Timestamp(System.currentTimeMillis()));
            } else {
                ps.setNull(2, java.sql.Types.TIMESTAMP);
            }
            ps.setInt(3, registrationId);
            if (!isAdmin) {
                ps.setString(4, clubName != null ? clubName.trim().toLowerCase(java.util.Locale.ROOT) : "");
            }
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            System.err.println("[RegistrationDAO.updateAttendanceStatus] " + e.getMessage());
            return false;
        }
    }

    /**
     * Atomically saves attendance roster in bulk for an entire event.
     */
    public boolean saveBulkAttendance(int eventId, List<Integer> attendedRegIds, String clubName, boolean isAdmin) {
        if (eventId <= 0) return false;

        if (!isAdmin) {
            String checkSql = "SELECT 1 FROM events WHERE id = ? AND LOWER(TRIM(organizer_name)) = ?";
            try (Connection conn = DBConnection.getConnection();
                 PreparedStatement ps = conn.prepareStatement(checkSql)) {
                ps.setInt(1, eventId);
                ps.setString(2, clubName != null ? clubName.trim().toLowerCase(java.util.Locale.ROOT) : "");
                try (ResultSet rs = ps.executeQuery()) {
                    if (!rs.next()) return false;
                }
            } catch (SQLException e) {
                System.err.println("[RegistrationDAO.saveBulkAttendance] Auth check failed: " + e.getMessage());
                return false;
            }
        }

        Connection conn = null;
        try {
            conn = DBConnection.getConnection();
            conn.setAutoCommit(false);

            // 1. Reset all non-cancelled attendees for this event to CONFIRMED
            String resetSql = "UPDATE registrations SET status = 'CONFIRMED', attended_at = NULL WHERE event_id = ? AND status != 'CANCELLED'";
            try (PreparedStatement rps = conn.prepareStatement(resetSql)) {
                rps.setInt(1, eventId);
                rps.executeUpdate();
            }

            // 2. Mark specified attendees as ATTENDED with current timestamp
            if (attendedRegIds != null && !attendedRegIds.isEmpty()) {
                String markSql = "UPDATE registrations SET status = 'ATTENDED', attended_at = CURRENT_TIMESTAMP WHERE event_id = ? AND id = ? AND status != 'CANCELLED'";
                try (PreparedStatement mps = conn.prepareStatement(markSql)) {
                    for (Integer regId : attendedRegIds) {
                        if (regId != null && regId > 0) {
                            mps.setInt(1, eventId);
                            mps.setInt(2, regId);
                            mps.addBatch();
                        }
                    }
                    mps.executeBatch();
                }
            }

            conn.commit();
            return true;
        } catch (SQLException e) {
            if (conn != null) {
                try { conn.rollback(); } catch (SQLException ignored) {}
            }
            System.err.println("[RegistrationDAO.saveBulkAttendance] " + e.getMessage());
            return false;
        } finally {
            if (conn != null) {
                try {
                    conn.setAutoCommit(true);
                    conn.close();
                } catch (SQLException ignored) {}
            }
        }
    }

    /**
     * Returns array [totalRegistered, totalAttended] for an event.
     */
    public int[] getEventAttendanceCounts(int eventId) {
        int[] counts = new int[]{0, 0};
        String sql = "SELECT "
                + "COUNT(*) AS total_reg, "
                + "SUM(CASE WHEN status = 'ATTENDED' THEN 1 ELSE 0 END) AS total_att "
                + "FROM registrations WHERE event_id = ? AND status != 'CANCELLED'";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, eventId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    counts[0] = rs.getInt("total_reg");
                    counts[1] = rs.getInt("total_att");
                }
            }
        } catch (SQLException e) {
            System.err.println("[RegistrationDAO.getEventAttendanceCounts] " + e.getMessage());
        }
        return counts;
    }
}