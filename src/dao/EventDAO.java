package dao;

import model.Event;
import util.DBConnection;

import java.sql.*;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

/**
 * EventDAO handles event querying, creation, updating, deletion,
 * bookmarking, and aggregation metrics for dashboards.
 */
public class EventDAO {

    private static String cleanMultilineText(String s) {
        if (s == null) return "";
        return s.replace("\\r\\n", "\n")
                .replace("\\n", "\n")
                .replace("\\r", "")
                .replace("—", "-");
    }

    private static String cleanSingleLineText(String s) {
        if (s == null) return "";
        return cleanMultilineText(s).replaceAll("[\\r\\n]+", " ").trim();
    }

    /**
     * Map ResultSet row to Event object with defensive text sanitation.
     */
    private Event mapResultSetToEvent(ResultSet rs) throws SQLException {
        Event e = new Event();
        e.setId(rs.getInt("id"));
        e.setTitle(cleanSingleLineText(rs.getString("title")));
        e.setShortDescription(cleanSingleLineText(rs.getString("short_description")));
        e.setDescription(cleanMultilineText(rs.getString("description")));
        e.setCategory(rs.getString("category"));
        e.setDepartment(rs.getString("department"));
        e.setEligibleYear(rs.getString("eligible_year"));

        // Date parsing compatible with both MySQL and SQLite
        try {
            e.setEventDate(rs.getDate("event_date"));
        } catch (Exception ex) {
            String dStr = rs.getString("event_date");
            if (dStr != null) {
                try { e.setEventDate(Date.valueOf(dStr.trim().substring(0, 10))); } catch (Exception ignored) {}
            }
        }

        e.setStartTime(rs.getString("start_time"));
        e.setEndTime(rs.getString("end_time"));
        e.setVenue(rs.getString("venue"));
        e.setOrganizerName(rs.getString("organizer_name"));
        e.setOrganizerContact(rs.getString("organizer_contact"));

        try {
            e.setRegistrationDeadline(rs.getDate("registration_deadline"));
        } catch (Exception ex) {
            String dStr = rs.getString("registration_deadline");
            if (dStr != null) {
                try { e.setRegistrationDeadline(Date.valueOf(dStr.trim().substring(0, 10))); } catch (Exception ignored) {}
            }
        }

        e.setMaxParticipants(rs.getInt("max_participants"));
        e.setEligibility(rs.getString("eligibility"));
        e.setImage(rs.getString("image"));
        e.setStatus(rs.getString("status"));
        e.setCreatedBy(rs.getInt("created_by"));
        try {
            e.setBenefits(rs.getString("benefits"));
        } catch (Exception ignored) {}
        try {
            e.setAttendance(rs.getString("attendance"));
        } catch (Exception ignored) {}
        try {
            e.setRegistrationMode(rs.getString("registration_mode"));
        } catch (Exception ignored) {}
        try {
            String fUrl = rs.getString("external_form_url");
            if (fUrl != null) {
                fUrl = fUrl.trim();
                if (fUrl.contains("\\n") || fUrl.contains("\n") || fUrl.contains(" ")) {
                    String[] parts = fUrl.split("[\\s\\\\n]+");
                    if (parts.length > 0 && parts[0].startsWith("http")) {
                        fUrl = parts[0];
                    }
                }
            }
            e.setExternalFormUrl(fUrl);
        } catch (Exception ignored) {}
        try {
            e.setCertificateDriveUrl(rs.getString("certificate_drive_url"));
        } catch (Exception ignored) {}

        try {
            e.setCreatedAt(rs.getTimestamp("created_at"));
        } catch (Exception ignored) {}
        try {
            e.setUpdatedAt(rs.getTimestamp("updated_at"));
        } catch (Exception ignored) {}

        return e;
    }

    /**
     * Get published events with search, filters, and sorting.
     */
    /**
     * Total count of discovered events matching search and filter criteria.
     * Essential for scalable server-side pagination with O(1) memory overhead.
     */
    public int getDiscoveredEventsCount(String search, String category, String department, String year) {
        StringBuilder sql = new StringBuilder("SELECT COUNT(*) FROM events e WHERE e.status IN ('Published', 'Completed', 'Demo') ");
        List<Object> params = new ArrayList<>();

        if (search != null && !search.trim().isEmpty()) {
            String sanitizedTerm = search.trim();
            if (sanitizedTerm.length() > 100) sanitizedTerm = sanitizedTerm.substring(0, 100);
            sql.append("AND (LOWER(e.title) LIKE ? OR LOWER(e.organizer_name) LIKE ? OR LOWER(e.category) LIKE ? OR LOWER(e.short_description) LIKE ?) ");
            String term = "%" + sanitizedTerm.toLowerCase() + "%";
            params.add(term);
            params.add(term);
            params.add(term);
            params.add(term);
        }

        if (category != null && !category.trim().isEmpty() && !"All".equalsIgnoreCase(category)) {
            sql.append("AND LOWER(e.category) = LOWER(?) ");
            params.add(category.trim());
        }

        if (department != null && !department.trim().isEmpty() && !"All".equalsIgnoreCase(department)) {
            sql.append("AND (LOWER(e.department) = LOWER(?) OR LOWER(e.department) LIKE '%all%') ");
            params.add(department.trim());
        }

        if (year != null && !year.trim().isEmpty() && !"All".equalsIgnoreCase(year)) {
            sql.append("AND (LOWER(e.eligible_year) LIKE ? OR LOWER(e.eligible_year) LIKE '%all%') ");
            params.add("%" + year.trim().toLowerCase() + "%");
        }

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql.toString())) {
            for (int i = 0; i < params.size(); i++) {
                ps.setObject(i + 1, params.get(i));
            }
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return rs.getInt(1);
                }
            }
        } catch (SQLException e) {
            System.err.println("[EventDAO.getDiscoveredEventsCount] " + e.getMessage());
        }
        return 0;
    }

    /**
     * Get published events with search, filters, deterministic sorting, and bounded server-side pagination.
     */
    public List<Event> getDiscoveredEvents(String search, String category, String department, String year, String sort, Integer currentUserId, int page, int pageSize) {
        List<Event> list = new ArrayList<>();
        int limit = Math.min(Math.max(pageSize, 1), 48);
        int offset = Math.max(page - 1, 0) * limit;

        StringBuilder sql = new StringBuilder("SELECT e.*, ");
        sql.append("(SELECT COUNT(*) FROM registrations r WHERE r.event_id = e.id AND r.status != 'CANCELLED') AS reg_count ");
        if (currentUserId != null) {
            sql.append(", (SELECT COUNT(*) FROM registrations r WHERE r.event_id = e.id AND r.user_id = ? AND r.status != 'CANCELLED') AS is_registered ");
            sql.append(", (SELECT COUNT(*) FROM saved_events s WHERE s.event_id = e.id AND s.user_id = ?) AS is_saved ");
        }
        sql.append("FROM events e WHERE e.status IN ('Published', 'Completed', 'Demo') ");

        List<Object> params = new ArrayList<>();
        if (currentUserId != null) {
            params.add(currentUserId);
            params.add(currentUserId);
        }

        if (search != null && !search.trim().isEmpty()) {
            String sanitizedTerm = search.trim();
            if (sanitizedTerm.length() > 100) sanitizedTerm = sanitizedTerm.substring(0, 100);
            sql.append("AND (LOWER(e.title) LIKE ? OR LOWER(e.organizer_name) LIKE ? OR LOWER(e.category) LIKE ? OR LOWER(e.short_description) LIKE ?) ");
            String term = "%" + sanitizedTerm.toLowerCase() + "%";
            params.add(term);
            params.add(term);
            params.add(term);
            params.add(term);
        }

        if (category != null && !category.trim().isEmpty() && !"All".equalsIgnoreCase(category)) {
            sql.append("AND LOWER(e.category) = LOWER(?) ");
            params.add(category.trim());
        }

        if (department != null && !department.trim().isEmpty() && !"All".equalsIgnoreCase(department)) {
            sql.append("AND (LOWER(e.department) = LOWER(?) OR LOWER(e.department) LIKE '%all%') ");
            params.add(department.trim());
        }

        if (year != null && !year.trim().isEmpty() && !"All".equalsIgnoreCase(year)) {
            sql.append("AND (LOWER(e.eligible_year) LIKE ? OR LOWER(e.eligible_year) LIKE '%all%') ");
            params.add("%" + year.trim().toLowerCase() + "%");
        }

        // Deterministic Sorting with Unique Primary Key Tie-Breaker
        if ("latest".equalsIgnoreCase(sort)) {
            sql.append("ORDER BY e.created_at DESC, e.id DESC ");
        } else if ("deadline".equalsIgnoreCase(sort)) {
            sql.append("ORDER BY e.registration_deadline ASC, e.event_date ASC, e.id ASC ");
        } else {
            // Default: Upcoming first (soonest first), then past events (most recent first)
            sql.append("ORDER BY CASE WHEN e.event_date >= CURRENT_DATE THEN 0 ELSE 1 END ASC, CASE WHEN e.event_date >= CURRENT_DATE THEN e.event_date END ASC, e.event_date DESC, e.id DESC ");
        }

        // Bounded Server-Side Pagination
        sql.append("LIMIT ? OFFSET ?");
        params.add(limit);
        params.add(offset);

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql.toString())) {

            for (int i = 0; i < params.size(); i++) {
                ps.setObject(i + 1, params.get(i));
            }

            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Event event = mapResultSetToEvent(rs);
                    event.setRegisteredCount(rs.getInt("reg_count"));
                    if (currentUserId != null) {
                        event.setUserRegistered(rs.getInt("is_registered") > 0);
                        event.setUserSaved(rs.getInt("is_saved") > 0);
                    }
                    list.add(event);
                }
            }
        } catch (SQLException e) {
            System.err.println("[EventDAO.getDiscoveredEvents] " + e.getMessage());
            e.printStackTrace();
        }
        return list;
    }

    /**
     * Backward-compatible overload retrieving discovered events (bounded default).
     */
    public List<Event> getDiscoveredEvents(String search, String category, String department, String year, String sort, Integer currentUserId) {
        return getDiscoveredEvents(search, category, department, year, sort, currentUserId, 1, 48);
    }

    /**
     * Get single event by ID with registration count and user status.
     */
    public Event getEventById(int eventId, Integer currentUserId) {
        StringBuilder sql = new StringBuilder("SELECT e.*, ");
        sql.append("(SELECT COUNT(*) FROM registrations r WHERE r.event_id = e.id AND r.status != 'CANCELLED') AS reg_count ");
        if (currentUserId != null) {
            sql.append(", (SELECT COUNT(*) FROM registrations r WHERE r.event_id = e.id AND r.user_id = ? AND r.status != 'CANCELLED') AS is_registered ");
            sql.append(", (SELECT COUNT(*) FROM saved_events s WHERE s.event_id = e.id AND s.user_id = ?) AS is_saved ");
        }
        sql.append("FROM events e WHERE e.id = ?");

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql.toString())) {

            int pIdx = 1;
            if (currentUserId != null) {
                ps.setInt(pIdx++, currentUserId);
                ps.setInt(pIdx++, currentUserId);
            }
            ps.setInt(pIdx, eventId);

            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    Event event = mapResultSetToEvent(rs);
                    event.setRegisteredCount(rs.getInt("reg_count"));
                    if (currentUserId != null) {
                        event.setUserRegistered(rs.getInt("is_registered") > 0);
                        event.setUserSaved(rs.getInt("is_saved") > 0);
                    }
                    return event;
                }
            }
        } catch (SQLException e) {
            System.err.println("[EventDAO.getEventById] " + e.getMessage());
        }
        return null;
    }

    /**
     * Get all events for Admin management view.
     */
    public void syncPastEventsStatus() {
        String sql = "UPDATE events SET status = 'Completed' WHERE status = 'Published' AND event_date < CURRENT_DATE()";
        try (Connection conn = DBConnection.getConnection();
             Statement stmt = conn.createStatement()) {
            stmt.executeUpdate(sql);
        } catch (SQLException ignored) {}
    }

    public List<Event> getAllEventsForAdmin() {
        return getAllEventsForAdmin(1, 100);
    }

    public List<Event> getAllEventsForAdmin(int page, int pageSize) {
        syncPastEventsStatus();
        List<Event> list = new ArrayList<>();
        int limit = Math.min(Math.max(pageSize, 1), 200);
        int offset = Math.max(page - 1, 0) * limit;
        String sql = "SELECT e.*, "
                + "(SELECT COUNT(*) FROM registrations r WHERE r.event_id = e.id AND r.status != 'CANCELLED') AS reg_count, "
                + "(SELECT COUNT(*) FROM registrations r WHERE r.event_id = e.id AND r.status = 'ATTENDED') AS attended_count "
                + "FROM events e ORDER BY e.event_date DESC, e.id DESC LIMIT ? OFFSET ?";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, limit);
            ps.setInt(2, offset);
            try (ResultSet rs = ps.executeQuery()) {

            while (rs.next()) {
                Event event = mapResultSetToEvent(rs);
                event.setRegisteredCount(rs.getInt("reg_count"));
                event.setAttendedCount(rs.getInt("attended_count"));
                list.add(event);
            }
            }
        } catch (SQLException e) {
            System.err.println("[EventDAO.getAllEventsForAdmin] " + e.getMessage());
        }
        return list;
    }

    /**
     * Create a new event.
     */
    public boolean createEvent(Event event) {
        String sql = "INSERT INTO events (title, short_description, description, category, department, eligible_year, "
                + "event_date, start_time, end_time, venue, organizer_name, normalized_organizer, organizer_contact, registration_deadline, "
                + "max_participants, eligibility, image, status, created_by, benefits, attendance, registration_mode, external_form_url, certificate_drive_url) "
                + "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {

            String orgName = event.getOrganizerName();
            String normOrg = orgName != null ? orgName.trim().toLowerCase(java.util.Locale.ROOT) : "";

            ps.setString(1, event.getTitle());
            ps.setString(2, event.getShortDescription());
            ps.setString(3, event.getDescription());
            ps.setString(4, event.getCategory());
            ps.setString(5, event.getDepartment());
            ps.setString(6, event.getEligibleYear());
            ps.setString(7, event.getEventDate() != null ? event.getEventDate().toString() : "");
            ps.setString(8, event.getStartTime());
            ps.setString(9, event.getEndTime());
            ps.setString(10, event.getVenue());
            ps.setString(11, orgName);
            ps.setString(12, normOrg);
            ps.setString(13, event.getOrganizerContact());
            ps.setString(14, event.getRegistrationDeadline() != null ? event.getRegistrationDeadline().toString() : "");
            ps.setInt(15, event.getMaxParticipants());
            ps.setString(16, event.getEligibility());
            ps.setString(17, event.getImage());
            ps.setString(18, event.getStatus() != null ? event.getStatus() : "Published");
            ps.setInt(19, event.getCreatedBy());
            ps.setString(20, event.getBenefits() != null ? event.getBenefits() : "");
            ps.setString(21, event.getAttendance() != null ? event.getAttendance() : "Attendance Provided");
            ps.setString(22, event.getRegistrationMode() != null ? event.getRegistrationMode() : "INTERNAL");
            ps.setString(23, event.getExternalFormUrl() != null ? event.getExternalFormUrl() : "");
            ps.setString(24, event.getCertificateDriveUrl());

            int rows = ps.executeUpdate();
            if (rows > 0) {
                try (ResultSet gk = ps.getGeneratedKeys()) {
                    if (gk.next()) {
                        event.setId(gk.getInt(1));
                    }
                }
                return true;
            }
        } catch (SQLException e) {
            System.err.println("[EventDAO.createEvent] " + e.getMessage());
            e.printStackTrace();
        }
        return false;
    }

    /**
     * Update an existing event.
     */
    public boolean updateEvent(Event event) {
        String sql = "UPDATE events SET title = ?, short_description = ?, description = ?, category = ?, department = ?, "
                + "eligible_year = ?, event_date = ?, start_time = ?, end_time = ?, venue = ?, organizer_name = ?, normalized_organizer = ?, "
                + "organizer_contact = ?, registration_deadline = ?, max_participants = ?, eligibility = ?, "
                + "image = ?, status = ?, benefits = ?, attendance = ?, registration_mode = ?, external_form_url = ?, certificate_drive_url = ? WHERE id = ?";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            String orgName = event.getOrganizerName();
            String normOrg = orgName != null ? orgName.trim().toLowerCase(java.util.Locale.ROOT) : "";

            ps.setString(1, event.getTitle());
            ps.setString(2, event.getShortDescription());
            ps.setString(3, event.getDescription());
            ps.setString(4, event.getCategory());
            ps.setString(5, event.getDepartment());
            ps.setString(6, event.getEligibleYear());
            ps.setString(7, event.getEventDate() != null ? event.getEventDate().toString() : "");
            ps.setString(8, event.getStartTime());
            ps.setString(9, event.getEndTime());
            ps.setString(10, event.getVenue());
            ps.setString(11, orgName);
            ps.setString(12, normOrg);
            ps.setString(13, event.getOrganizerContact());
            ps.setString(14, event.getRegistrationDeadline() != null ? event.getRegistrationDeadline().toString() : "");
            ps.setInt(15, event.getMaxParticipants());
            ps.setString(16, event.getEligibility());
            ps.setString(17, event.getImage());
            ps.setString(18, event.getStatus());
            ps.setString(19, event.getBenefits() != null ? event.getBenefits() : "");
            ps.setString(20, event.getAttendance() != null ? event.getAttendance() : "Attendance Provided");
            ps.setString(21, event.getRegistrationMode() != null ? event.getRegistrationMode() : "INTERNAL");
            ps.setString(22, event.getExternalFormUrl() != null ? event.getExternalFormUrl() : "");
            ps.setString(23, event.getCertificateDriveUrl());
            ps.setInt(24, event.getId());

            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            System.err.println("[EventDAO.updateEvent] " + e.getMessage());
            e.printStackTrace();
        }
        return false;
    }

    /**
     * Retrieves all events belonging to a specific student club.
     */
    public List<Event> getEventsByClub(String clubName) {
        return getEventsByClub(clubName, 1, 100);
    }

    public List<Event> getEventsByClub(String clubName, int page, int pageSize) {
        syncPastEventsStatus();
        List<Event> list = new ArrayList<>();
        if (clubName == null) return list;
        int limit = Math.min(Math.max(pageSize, 1), 200);
        int offset = Math.max(page - 1, 0) * limit;
        String sql = "SELECT e.*, "
                + "(SELECT COUNT(*) FROM registrations r WHERE r.event_id = e.id AND r.status != 'CANCELLED') AS reg_count, "
                + "(SELECT COUNT(*) FROM registrations r WHERE r.event_id = e.id AND r.status = 'ATTENDED') AS attended_count "
                + "FROM events e WHERE e.normalized_organizer = ? ORDER BY e.event_date DESC, e.id DESC LIMIT ? OFFSET ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, clubName.trim().toLowerCase(java.util.Locale.ROOT));
            ps.setInt(2, limit);
            ps.setInt(3, offset);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Event event = mapResultSetToEvent(rs);
                    event.setRegisteredCount(rs.getInt("reg_count"));
                    event.setAttendedCount(rs.getInt("attended_count"));
                    list.add(event);
                }
            }
        } catch (SQLException e) {
            System.err.println("[EventDAO.getEventsByClub] " + e.getMessage());
        }
        return list;
    }

    /**
     * Retrieves dashboard analytics scoped strictly to an organizer's club.
     */
    public java.util.Map<String, Integer> getDashboardStatsForClub(String clubName) {
        java.util.Map<String, Integer> stats = new java.util.HashMap<>();
        stats.put("totalEvents", 0);
        stats.put("activeEvents", 0);
        stats.put("totalRegistrations", 0);
        stats.put("totalAttended", 0);
        if (clubName == null) return stats;

        String term = clubName.trim().toLowerCase(java.util.Locale.ROOT);
        String eventSql = "SELECT COUNT(*) AS total, "
                + "SUM(CASE WHEN status IN ('Published', 'Demo') AND event_date >= CURRENT_DATE THEN 1 ELSE 0 END) AS active "
                + "FROM events WHERE normalized_organizer = ?";
        String regSql = "SELECT COUNT(*) AS total_reg, "
                + "SUM(CASE WHEN r.status = 'ATTENDED' THEN 1 ELSE 0 END) AS total_att "
                + "FROM registrations r "
                + "INNER JOIN events e ON r.event_id = e.id "
                + "WHERE r.status != 'CANCELLED' AND e.normalized_organizer = ?";

        try (Connection conn = DBConnection.getConnection()) {
            try (PreparedStatement ps = conn.prepareStatement(eventSql)) {
                ps.setString(1, term);
                try (ResultSet rs = ps.executeQuery()) {
                    if (rs.next()) {
                        stats.put("totalEvents", rs.getInt("total"));
                        stats.put("activeEvents", rs.getInt("active"));
                    }
                }
            }
            try (PreparedStatement ps = conn.prepareStatement(regSql)) {
                ps.setString(1, term);
                try (ResultSet rs = ps.executeQuery()) {
                    if (rs.next()) {
                        stats.put("totalRegistrations", rs.getInt("total_reg"));
                        stats.put("totalAttended", rs.getInt("total_att"));
                    }
                }
            }
        } catch (SQLException e) {
            System.err.println("[EventDAO.getDashboardStatsForClub] " + e.getMessage());
        }
        return stats;
    }

    /**
     * Delete an event by ID along with dependent registration, bookmark, and feedback records.
     */
    public boolean deleteEvent(int eventId) {
        try (Connection conn = DBConnection.getConnection()) {
            boolean previousAutoCommit = conn.getAutoCommit();
            conn.setAutoCommit(false);
            try {
                try (PreparedStatement psFb = conn.prepareStatement("DELETE FROM event_feedback WHERE event_id = ?")) {
                    psFb.setInt(1, eventId);
                    psFb.executeUpdate();
                }
                try (PreparedStatement psSaved = conn.prepareStatement("DELETE FROM saved_events WHERE event_id = ?")) {
                    psSaved.setInt(1, eventId);
                    psSaved.executeUpdate();
                }
                try (PreparedStatement psReg = conn.prepareStatement("DELETE FROM registrations WHERE event_id = ?")) {
                    psReg.setInt(1, eventId);
                    psReg.executeUpdate();
                }
                int deletedRows;
                try (PreparedStatement psEvent = conn.prepareStatement("DELETE FROM events WHERE id = ?")) {
                    psEvent.setInt(1, eventId);
                    deletedRows = psEvent.executeUpdate();
                }
                conn.commit();
                return deletedRows > 0;
            } catch (SQLException ex) {
                try { conn.rollback(); } catch (SQLException ignored) {}
                System.err.println("[EventDAO.deleteEvent] Transaction rolled back for eventId=" + eventId + ": " + ex.getMessage());
            } finally {
                try { conn.setAutoCommit(previousAutoCommit); } catch (SQLException ignored) {}
            }
        } catch (SQLException e) {
            System.err.println("[EventDAO.deleteEvent] " + e.getMessage());
        }
        return false;
    }

    /**
     * Retrieve bookmarked events for a user.
     */
    public List<Event> getSavedEventsByUser(int userId) {
        List<Event> list = new ArrayList<>();
        String sql = "SELECT e.*, "
                + "(SELECT COUNT(*) FROM registrations r WHERE r.event_id = e.id AND r.status != 'CANCELLED') AS reg_count, "
                + "(SELECT COUNT(*) FROM registrations r WHERE r.event_id = e.id AND r.user_id = ? AND r.status != 'CANCELLED') AS is_registered "
                + "FROM events e "
                + "INNER JOIN saved_events s ON e.id = s.event_id "
                + "WHERE s.user_id = ? ORDER BY s.saved_at DESC";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setInt(1, userId);
            ps.setInt(2, userId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Event event = mapResultSetToEvent(rs);
                    event.setRegisteredCount(rs.getInt("reg_count"));
                    event.setUserRegistered(rs.getInt("is_registered") > 0);
                    event.setUserSaved(true);
                    list.add(event);
                }
            }
        } catch (SQLException e) {
            System.err.println("[EventDAO.getSavedEventsByUser] " + e.getMessage());
        }
        return list;
    }

    /**
     * Retrieves total bookmarked events count for a user (Fast indexed count).
     */
    public int getUserSavedCount(int userId) {
        String sql = "SELECT COUNT(*) FROM saved_events WHERE user_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return rs.getInt(1);
            }
        } catch (SQLException e) {
            System.err.println("[EventDAO.getUserSavedCount] " + e.getMessage());
        }
        return 0;
    }

    /**
     * Toggle bookmark/saved status.
     */
    public boolean toggleSaveEvent(int userId, int eventId) {
        String checkSql = "SELECT 1 FROM saved_events WHERE user_id = ? AND event_id = ?";
        String insertSql = "INSERT INTO saved_events (user_id, event_id) VALUES (?, ?)";
        String deleteSql = "DELETE FROM saved_events WHERE user_id = ? AND event_id = ?";

        try (Connection conn = DBConnection.getConnection()) {
            boolean isSaved = false;
            try (PreparedStatement ps = conn.prepareStatement(checkSql)) {
                ps.setInt(1, userId);
                ps.setInt(2, eventId);
                try (ResultSet rs = ps.executeQuery()) {
                    isSaved = rs.next();
                }
            }

            if (isSaved) {
                try (PreparedStatement ps = conn.prepareStatement(deleteSql)) {
                    ps.setInt(1, userId);
                    ps.setInt(2, eventId);
                    ps.executeUpdate();
                    return false; // Now unsaved
                }
            } else {
                try (PreparedStatement ps = conn.prepareStatement(insertSql)) {
                    ps.setInt(1, userId);
                    ps.setInt(2, eventId);
                    ps.executeUpdate();
                    return true; // Now saved
                }
            }
        } catch (SQLException e) {
            System.err.println("[EventDAO.toggleSaveEvent] " + e.getMessage());
        }
        return false;
    }

    /**
     * Get aggregate statistics for Admin Dashboard.
     */
    public Map<String, Integer> getDashboardStats() {
        Map<String, Integer> stats = new HashMap<>();
        stats.put("totalEvents", 0);
        stats.put("upcomingEvents", 0);
        stats.put("totalRegistrations", 0);
        stats.put("totalAttended", 0);
        stats.put("activeEvents", 0);

        try (Connection conn = DBConnection.getConnection()) {
            // Total Events
            try (Statement s = conn.createStatement();
                 ResultSet rs = s.executeQuery("SELECT COUNT(*) FROM events")) {
                if (rs.next()) stats.put("totalEvents", rs.getInt(1));
            }

            // Total Registrations
            try (Statement s = conn.createStatement();
                 ResultSet rs = s.executeQuery("SELECT COUNT(*) FROM registrations WHERE status != 'CANCELLED'")) {
                if (rs.next()) stats.put("totalRegistrations", rs.getInt(1));
            }

            // Total Attended (Verified Attendance)
            try (Statement s = conn.createStatement();
                 ResultSet rs = s.executeQuery("SELECT COUNT(*) FROM registrations WHERE status = 'ATTENDED'")) {
                if (rs.next()) stats.put("totalAttended", rs.getInt(1));
            }

            // Active / Published Events
            try (Statement s = conn.createStatement();
                 ResultSet rs = s.executeQuery("SELECT COUNT(*) FROM events WHERE status = 'Published'")) {
                if (rs.next()) stats.put("activeEvents", rs.getInt(1));
            }

            // Upcoming Events (based on current date or published)
            String upcomingSql = DBConnection.isFallbackActive()
                    ? "SELECT COUNT(*) FROM events WHERE status = 'Published' AND date(event_date) >= date('now')"
                    : "SELECT COUNT(*) FROM events WHERE status = 'Published' AND event_date >= CURRENT_DATE()";
            try (Statement s = conn.createStatement();
                 ResultSet rs = s.executeQuery(upcomingSql)) {
                if (rs.next()) stats.put("upcomingEvents", rs.getInt(1));
            } catch (Exception e) {
                // If date comparison differs, fallback to active events
                stats.put("upcomingEvents", stats.get("activeEvents"));
            }
        } catch (SQLException e) {
            System.err.println("[EventDAO.getDashboardStats] " + e.getMessage());
        }
        return stats;
    }
}
