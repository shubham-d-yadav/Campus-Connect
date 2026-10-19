package model;

import java.sql.Timestamp;
import java.text.SimpleDateFormat;

/**
 * AuditLog records sensitive administrative and authentication events
 * for immutable institutional transparency and accountability.
 */
public class AuditLog {
    private int id;
    private Integer userId;
    private String userName;
    private String userRole;
    private String action;
    private String details;
    private String ipAddress;
    private Timestamp createdAt;

    public AuditLog() {}

    public int getId() { return id; }
    public void setId(int id) { this.id = id; }

    public Integer getUserId() { return userId; }
    public void setUserId(Integer userId) { this.userId = userId; }

    public String getUserName() { return userName != null ? userName : "System / Anonymous"; }
    public void setUserName(String userName) { this.userName = userName; }

    public String getUserRole() { return userRole != null ? userRole : "SYSTEM"; }
    public void setUserRole(String userRole) { this.userRole = userRole; }

    public String getAction() { return action; }
    public void setAction(String action) { this.action = action; }

    public String getDetails() { return details; }
    public void setDetails(String details) { this.details = details; }

    public String getIpAddress() { return ipAddress != null ? ipAddress : "127.0.0.1"; }
    public void setIpAddress(String ipAddress) { this.ipAddress = ipAddress; }

    public Timestamp getCreatedAt() { return createdAt; }
    public void setCreatedAt(Timestamp createdAt) { this.createdAt = createdAt; }

    public String getFormattedTimestamp() {
        if (createdAt == null) return "N/A";
        return new SimpleDateFormat("dd MMM, hh:mm:ss a").format(createdAt);
    }
}
