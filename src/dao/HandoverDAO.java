package dao;

import model.LeadershipHandover;
import util.DBConnection;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

/**
 * HandoverDAO manages club leadership succession requests and faculty approvals.
 */
public class HandoverDAO {

    public boolean createHandover(LeadershipHandover h) {
        String sql = "INSERT INTO leadership_handovers (club_name, slot_type, outgoing_user_id, successor_name, "
                + "successor_email, successor_phone, successor_prn, department, academic_year, status, notes) "
                + "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, 'PENDING_APPROVAL', ?)";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            ps.setString(1, h.getClubName());
            ps.setString(2, h.getSlotType());
            if (h.getOutgoingUserId() != null) {
                ps.setInt(3, h.getOutgoingUserId());
            } else {
                ps.setNull(3, Types.INTEGER);
            }
            ps.setString(4, h.getSuccessorName());
            ps.setString(5, h.getSuccessorEmail().trim().toLowerCase());
            ps.setString(6, h.getSuccessorPhone());
            ps.setString(7, h.getSuccessorPrn());
            ps.setString(8, h.getDepartment());
            ps.setString(9, h.getAcademicYear());
            ps.setString(10, h.getNotes());

            int affected = ps.executeUpdate();
            if (affected > 0) {
                try (ResultSet rs = ps.getGeneratedKeys()) {
                    if (rs.next()) {
                        h.setId(rs.getInt(1));
                    }
                }
                return true;
            }
        } catch (SQLException e) {
            System.err.println("[HandoverDAO.createHandover] " + e.getMessage());
        }
        return false;
    }

    public List<LeadershipHandover> getPendingHandovers() {
        List<LeadershipHandover> list = new ArrayList<>();
        String sql = "SELECT h.*, u.name as outgoing_user_name FROM leadership_handovers h "
                + "LEFT JOIN users u ON h.outgoing_user_id = u.id "
                + "WHERE h.status = 'PENDING_APPROVAL' ORDER BY h.id DESC";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                list.add(mapResultSet(rs));
            }
        } catch (SQLException e) {
            System.err.println("[HandoverDAO.getPendingHandovers] " + e.getMessage());
        }
        return list;
    }

    public List<LeadershipHandover> getAllHandovers(int limit) {
        List<LeadershipHandover> list = new ArrayList<>();
        String sql = "SELECT h.*, u.name as outgoing_user_name, rev.name as reviewed_by_name FROM leadership_handovers h "
                + "LEFT JOIN users u ON h.outgoing_user_id = u.id "
                + "LEFT JOIN users rev ON h.reviewed_by = rev.id "
                + "ORDER BY h.id DESC LIMIT ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, limit > 0 ? limit : 50);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    LeadershipHandover h = mapResultSet(rs);
                    try {
                        h.setReviewedByName(rs.getString("reviewed_by_name"));
                    } catch (Exception ignored) {}
                    list.add(h);
                }
            }
        } catch (SQLException e) {
            System.err.println("[HandoverDAO.getAllHandovers] " + e.getMessage());
        }
        return list;
    }

    public List<LeadershipHandover> getHandoversByClub(String clubName) {
        List<LeadershipHandover> list = new ArrayList<>();
        String sql = "SELECT h.*, u.name as outgoing_user_name FROM leadership_handovers h "
                + "LEFT JOIN users u ON h.outgoing_user_id = u.id "
                + "WHERE LOWER(h.club_name) LIKE ? ORDER BY h.id DESC";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, "%" + clubName.trim().toLowerCase() + "%");
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(mapResultSet(rs));
                }
            }
        } catch (SQLException e) {
            System.err.println("[HandoverDAO.getHandoversByClub] " + e.getMessage());
        }
        return list;
    }

    public LeadershipHandover getHandoverById(int id) {
        String sql = "SELECT h.*, u.name as outgoing_user_name FROM leadership_handovers h "
                + "LEFT JOIN users u ON h.outgoing_user_id = u.id WHERE h.id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, id);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return mapResultSet(rs);
                }
            }
        } catch (SQLException e) {
            System.err.println("[HandoverDAO.getHandoverById] " + e.getMessage());
        }
        return null;
    }

    public boolean updateStatus(int id, String status, int reviewedBy) {
        String sql = "UPDATE leadership_handovers SET status = ?, reviewed_by = ?, reviewed_at = CURRENT_TIMESTAMP WHERE id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, status);
            ps.setInt(2, reviewedBy);
            ps.setInt(3, id);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            System.err.println("[HandoverDAO.updateStatus] " + e.getMessage());
            return false;
        }
    }

    public boolean hasPendingHandover(String clubName, String slotType) {
        String sql = "SELECT 1 FROM leadership_handovers WHERE LOWER(club_name) LIKE ? AND slot_type = ? AND status = 'PENDING_APPROVAL'";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, "%" + clubName.trim().toLowerCase() + "%");
            ps.setString(2, slotType);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }
        } catch (SQLException e) {
            System.err.println("[HandoverDAO.hasPendingHandover] " + e.getMessage());
        }
        return false;
    }

    private LeadershipHandover mapResultSet(ResultSet rs) throws SQLException {
        LeadershipHandover h = new LeadershipHandover();
        h.setId(rs.getInt("id"));
        h.setClubName(rs.getString("club_name"));
        h.setSlotType(rs.getString("slot_type"));
        int outId = rs.getInt("outgoing_user_id");
        if (!rs.wasNull()) h.setOutgoingUserId(outId);
        try {
            h.setOutgoingUserName(rs.getString("outgoing_user_name"));
        } catch (Exception ignored) {}
        h.setSuccessorName(rs.getString("successor_name"));
        h.setSuccessorEmail(rs.getString("successor_email"));
        h.setSuccessorPhone(rs.getString("successor_phone"));
        h.setSuccessorPrn(rs.getString("successor_prn"));
        h.setDepartment(rs.getString("department"));
        h.setAcademicYear(rs.getString("academic_year"));
        h.setStatus(rs.getString("status"));
        h.setNotes(rs.getString("notes"));
        int revId = rs.getInt("reviewed_by");
        if (!rs.wasNull()) h.setReviewedBy(revId);
        h.setRequestedAt(rs.getTimestamp("requested_at"));
        h.setReviewedAt(rs.getTimestamp("reviewed_at"));
        return h;
    }
}
