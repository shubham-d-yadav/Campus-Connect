package dao;

import model.AuditLog;
import util.DBConnection;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;
import java.util.List;

/**
 * AuditDAO handles persisting and querying security audit trail events.
 */
public class AuditDAO {

    public static void log(Integer userId, String action, String details, String ipAddress) {
        String sql = "INSERT INTO audit_logs (user_id, action, details, ip_address) VALUES (?, ?, ?, ?)";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            if (userId != null) {
                ps.setInt(1, userId);
            } else {
                ps.setNull(1, java.sql.Types.INTEGER);
            }
            ps.setString(2, action != null ? action : "SECURITY_EVENT");
            ps.setString(3, details != null ? details : "");
            ps.setString(4, ipAddress != null ? ipAddress : "127.0.0.1");
            ps.executeUpdate();
        } catch (Exception e) {
            System.err.println("[AuditDAO.log] " + e.getMessage());
        }
    }

    public List<AuditLog> getRecentLogs(int limit) {
        List<AuditLog> list = new ArrayList<>();
        String sql = "SELECT a.id, a.user_id, u.name as user_name, u.role as user_role, a.action, a.details, a.ip_address, a.created_at "
                + "FROM audit_logs a LEFT JOIN users u ON a.user_id = u.id ORDER BY a.id DESC LIMIT ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, limit > 0 ? limit : 20);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    AuditLog log = new AuditLog();
                    log.setId(rs.getInt("id"));
                    int uid = rs.getInt("user_id");
                    if (!rs.wasNull()) log.setUserId(uid);
                    log.setUserName(rs.getString("user_name"));
                    log.setUserRole(rs.getString("user_role"));
                    log.setAction(rs.getString("action"));
                    log.setDetails(rs.getString("details"));
                    log.setIpAddress(rs.getString("ip_address"));
                    log.setCreatedAt(rs.getTimestamp("created_at"));
                    list.add(log);
                }
            }
        } catch (Exception e) {
            System.err.println("[AuditDAO.getRecentLogs] " + e.getMessage());
        }
        return list;
    }
}
