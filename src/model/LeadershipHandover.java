package model;

import java.sql.Timestamp;
import java.text.SimpleDateFormat;

/**
 * LeadershipHandover represents an institutional club presidency transition request.
 * Requires Super Admin (Faculty) authorization before ownership credentials activate.
 */
public class LeadershipHandover {
    private int id;
    private String clubName;
    private String slotType; // 'LEAD' or 'CO_LEAD'
    private Integer outgoingUserId;
    private String outgoingUserName;
    private String successorName;
    private String successorEmail;
    private String successorPhone;
    private String successorPrn;
    private String department;
    private String academicYear;
    private String status; // 'PENDING_APPROVAL', 'APPROVED', 'REJECTED'
    private String notes;
    private Integer reviewedBy;
    private String reviewedByName;
    private Timestamp requestedAt;
    private Timestamp reviewedAt;

    public LeadershipHandover() {}

    public int getId() { return id; }
    public void setId(int id) { this.id = id; }

    public String getClubName() { return clubName; }
    public void setClubName(String clubName) { this.clubName = clubName; }

    public String getSlotType() { return slotType != null ? slotType : "LEAD"; }
    public void setSlotType(String slotType) { this.slotType = slotType; }

    public Integer getOutgoingUserId() { return outgoingUserId; }
    public void setOutgoingUserId(Integer outgoingUserId) { this.outgoingUserId = outgoingUserId; }

    public String getOutgoingUserName() { return outgoingUserName; }
    public void setOutgoingUserName(String outgoingUserName) { this.outgoingUserName = outgoingUserName; }

    public String getSuccessorName() { return successorName; }
    public void setSuccessorName(String successorName) { this.successorName = successorName; }

    public String getSuccessorEmail() { return successorEmail; }
    public void setSuccessorEmail(String successorEmail) { this.successorEmail = successorEmail; }

    public String getSuccessorPhone() { return successorPhone; }
    public void setSuccessorPhone(String successorPhone) { this.successorPhone = successorPhone; }

    public String getSuccessorPrn() { return successorPrn; }
    public void setSuccessorPrn(String successorPrn) { this.successorPrn = successorPrn; }

    public String getDepartment() { return department; }
    public void setDepartment(String department) { this.department = department; }

    public String getAcademicYear() { return academicYear; }
    public void setAcademicYear(String academicYear) { this.academicYear = academicYear; }

    public String getStatus() { return status != null ? status : "PENDING_APPROVAL"; }
    public void setStatus(String status) { this.status = status; }

    public String getNotes() { return notes; }
    public void setNotes(String notes) { this.notes = notes; }

    public Integer getReviewedBy() { return reviewedBy; }
    public void setReviewedBy(Integer reviewedBy) { this.reviewedBy = reviewedBy; }

    public String getReviewedByName() { return reviewedByName; }
    public void setReviewedByName(String reviewedByName) { this.reviewedByName = reviewedByName; }

    public Timestamp getRequestedAt() { return requestedAt; }
    public void setRequestedAt(Timestamp requestedAt) { this.requestedAt = requestedAt; }

    public Timestamp getReviewedAt() { return reviewedAt; }
    public void setReviewedAt(Timestamp reviewedAt) { this.reviewedAt = reviewedAt; }

    public boolean isPending() {
        return "PENDING_APPROVAL".equalsIgnoreCase(this.status);
    }

    public boolean isApproved() {
        return "APPROVED".equalsIgnoreCase(this.status);
    }

    public boolean isRejected() {
        return "REJECTED".equalsIgnoreCase(this.status);
    }

    public String getFormattedRequestedAt() {
        if (requestedAt == null) return "N/A";
        return new SimpleDateFormat("dd MMM yyyy, hh:mm a").format(requestedAt);
    }
}
