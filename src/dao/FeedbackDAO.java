package dao;

import util.DBConnection;

import java.sql.*;

/**
 * FeedbackDAO manages mandatory post-event feedback submissions
 * required before attended students can access certificate downloads.
 */
public class FeedbackDAO {

    /**
     * Checks whether a student has already submitted feedback for the given event.
     */
    public boolean hasSubmittedFeedback(int userId, int eventId) {
        String sql = "SELECT 1 FROM event_feedback WHERE user_id = ? AND event_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            ps.setInt(2, eventId);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }
        } catch (SQLException e) {
            System.err.println("[FeedbackDAO.hasSubmittedFeedback] " + e.getMessage());
        }
        return false;
    }

    /**
     * Persists student feedback for an event.
     * Enforces uniqueness per (user_id, event_id) via database constraint.
     *
     * @return 1 if inserted, 0 if already submitted, -1 on error
     */
    public int submitFeedback(int userId, int eventId, int rating, String comments) {
        if (hasSubmittedFeedback(userId, eventId)) {
            return 0;
        }
        String sql = "INSERT INTO event_feedback (event_id, user_id, rating, comments) VALUES (?, ?, ?, ?)";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, eventId);
            ps.setInt(2, userId);
            ps.setInt(3, rating);
            ps.setString(4, comments != null ? comments : "");
            return ps.executeUpdate() > 0 ? 1 : -1;
        } catch (SQLIntegrityConstraintViolationException dup) {
            return 0;
        } catch (SQLException e) {
            // H2 / MySQL duplicate key fallback check
            String state = e.getSQLState();
            if ("23505".equals(state) || "23000".equals(state)) {
                return 0;
            }
            System.err.println("[FeedbackDAO.submitFeedback] " + e.getMessage());
        }
        return -1;
    }
}
