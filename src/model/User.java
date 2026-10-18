package model;

import java.sql.Timestamp;

/**
 * User Model representing both Students and Admin/Faculty Organizers.
 */
public class User {
    private int id;
    private String name;
    private String email;
    private String password;
    private String role; // 'STUDENT' or 'ADMIN'
    private String department;
    private String year;
    private String clubName; // Assigned club if role is 'PRESIDENT' (e.g. 'GDG on Campus LTCE')
    private String phone;
    private String prn;
    private boolean isProfileClaimed = false;
    private String slotType = "LEAD"; // 'LEAD' or 'CO_LEAD'
    private Timestamp createdAt;

    public User() {}

    public User(int id, String name, String email, String password, String role, String department, String year, Timestamp createdAt) {
        this.id = id;
        this.name = name;
        this.email = email;
        this.password = password;
        this.role = role;
        this.department = department;
        this.year = year;
        this.createdAt = createdAt;
    }

    public int getId() { return id; }
    public void setId(int id) { this.id = id; }

    public String getName() { return name; }
    public void setName(String name) { this.name = name; }

    public String getEmail() { return email; }
    public void setEmail(String email) { this.email = email; }

    public String getPassword() { return password; }
    public void setPassword(String password) { this.password = password; }

    public String getRole() { return role; }
    public void setRole(String role) { this.role = role; }

    public String getDepartment() { return department; }
    public void setDepartment(String department) { this.department = department; }

    public String getYear() { return year; }
    public void setYear(String year) { this.year = year; }

    public String getAcademicYear() { return year; }
    public void setAcademicYear(String year) { this.year = year; }

    public String getClubName() { return clubName; }
    public void setClubName(String clubName) { this.clubName = clubName; }

    public String getPhone() { return phone; }
    public void setPhone(String phone) { this.phone = phone; }

    public String getPrn() { return prn; }
    public void setPrn(String prn) { this.prn = prn; }

    public boolean isProfileClaimed() { return isProfileClaimed; }
    public void setProfileClaimed(boolean profileClaimed) { isProfileClaimed = profileClaimed; }

    public String getSlotType() { return slotType != null ? slotType : "LEAD"; }
    public void setSlotType(String slotType) { this.slotType = slotType; }

    public Timestamp getCreatedAt() { return createdAt; }
    public void setCreatedAt(Timestamp createdAt) { this.createdAt = createdAt; }

    public boolean isAdmin() {
        return "ADMIN".equalsIgnoreCase(this.role);
    }

    public boolean isClubPresident() {
        return "PRESIDENT".equalsIgnoreCase(this.role) || "ORGANIZER".equalsIgnoreCase(this.role);
    }

    public boolean isCoLead() {
        return "COLEAD".equalsIgnoreCase(this.slotType) || "CO-LEAD".equalsIgnoreCase(this.slotType);
    }

    public boolean isOrganizer() {
        return "ORGANIZER".equalsIgnoreCase(this.slotType) || "ORGANIZER".equalsIgnoreCase(this.role);
    }

    public boolean canManageEvents() {
        return isAdmin() || isClubPresident();
    }

    public boolean canManageClub(String club) {
        if (isAdmin()) return true;
        if (isClubPresident() && this.clubName != null && club != null) {
            String c1 = this.clubName.trim().toLowerCase();
            String c2 = club.trim().toLowerCase();
            if (c1.equals(c2) || c2.contains(c1) || c1.contains(c2)) return true;
            String n1 = c1.replaceAll("[^a-z0-9]", "");
            String n2 = c2.replaceAll("[^a-z0-9]", "");
            return n1.equals(n2) || n2.contains(n1) || n1.contains(n2);
        }
        return false;
    }

    public boolean isStudent() {
        return "STUDENT".equalsIgnoreCase(this.role);
    }

    public String getRoleTitle() {
        if (isAdmin()) return "Super Admin";
        if (isClubPresident()) {
            if (clubName != null && !clubName.trim().isEmpty()) {
                String clean = clubName.replace(" on Campus LTCE", "").replace(" Chapter", "").replace(" Cell", "").trim();
                return clean + " Pres.";
            }
            return "Club Pres.";
        }
        return "Student";
    }

    public String getRespectfulGreeting() {
        if (isAdmin()) {
            return "Honorable Administrator " + (name != null ? name : "");
        } else if (isClubPresident()) {
            return "President " + (name != null ? name : "");
        } else {
            return (name != null ? name : "Student");
        }
    }
}
