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

    public Timestamp getCreatedAt() { return createdAt; }
    public void setCreatedAt(Timestamp createdAt) { this.createdAt = createdAt; }

    public boolean isAdmin() {
        return "ADMIN".equalsIgnoreCase(this.role);
    }

    public boolean isClubPresident() {
        return "PRESIDENT".equalsIgnoreCase(this.role) || "ORGANIZER".equalsIgnoreCase(this.role);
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
