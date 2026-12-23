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
    private String division = "A";
    private String profilePicture;
    private boolean emailVerified = true;
    private int sessionVersion = 1;
    private boolean mustResetPassword = false;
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

    public String getDivision() {
        if (isAdmin()) return null;
        return (division != null && !division.trim().isEmpty()) ? division : "A";
    }
    public void setDivision(String division) { this.division = division; }

    public String getProfilePicture() { return profilePicture; }
    public void setProfilePicture(String profilePicture) { this.profilePicture = profilePicture; }

    public boolean hasCustomAvatar() {
        return profilePicture != null && !profilePicture.trim().isEmpty();
    }

    public String getAvatarUrl(String contextPath) {
        String cp = (contextPath != null) ? contextPath : "";
        if (hasCustomAvatar()) {
            if (profilePicture.startsWith("http://") || profilePicture.startsWith("https://")) {
                return profilePicture;
            }
            return cp + "/images/avatars/" + profilePicture;
        }
        if (isClubPresident()) {
            return cp + "/images/clubs/" + getClubLogo();
        }
        if (isAdmin()) {
            return cp + "/images/ltce_official_logo.png";
        }
        return null;
    }

    public Timestamp getCreatedAt() { return createdAt; }
    public void setCreatedAt(Timestamp createdAt) { this.createdAt = createdAt; }

    public boolean isEmailVerified() { return emailVerified; }
    public void setEmailVerified(boolean emailVerified) { this.emailVerified = emailVerified; }

    public int getSessionVersion() { return sessionVersion; }
    public void setSessionVersion(int sessionVersion) { this.sessionVersion = sessionVersion; }

    public boolean isMustResetPassword() { return mustResetPassword; }
    public void setMustResetPassword(boolean mustResetPassword) { this.mustResetPassword = mustResetPassword; }

    public boolean isAdmin() {
        return "ADMIN".equalsIgnoreCase(this.role)
                || "FACULTY".equalsIgnoreCase(this.role)
                || "FACULTY_COORDINATOR".equalsIgnoreCase(this.role);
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

    public String getClubLogo() {
        if (clubName == null) return "ltce_official_logo.png";
        String org = clubName.toUpperCase();
        if (org.contains("GDG")) return "gdg.png";
        if (org.contains("AIMSA")) return "aimsa.png";
        if (org.contains("CESA")) return "cesa.png";
        if (org.contains("DSSA") || org.contains("DATA SCIENCE")) return "dssa.png";
        if (org.contains("CSI")) return "csi.png";
        if (org.contains("GFG") || org.contains("GEEKS")) return "gfg.png";
        if (org.contains("TECHNICAL VIDYA") || org.contains("TECH VIDYA") || org.contains("VIDYA")) return "technical_vidya.png";
        if (org.contains("AWS")) return "aws_sbg.png";
        if (org.contains("E-CELL") || org.contains("ECELL")) return "ecell.png";
        if (org.contains("ENGLISH")) return "english_club.png";
        if (org.contains("IIC") || org.contains("INNOVATION")) return "iic.png";
        if (org.contains("PLACEMENT") || org.contains("T&P") || org.contains("TPO")) return "tnp.png";
        if (org.contains("CULTURAL")) return "cultural_club.png";
        return "ltce_official_logo.png";
    }

    public String getClubThemeColor() {
        if (clubName == null) return "#2563eb";
        String org = clubName.toUpperCase();
        if (org.contains("GDG")) return "#4285F4";
        if (org.contains("CESA")) return "#16a34a";
        if (org.contains("AIMSA")) return "#0284c7";
        if (org.contains("DSSA") || org.contains("DATA SCIENCE")) return "#d97706";
        if (org.contains("CSI")) return "#1e40af";
        if (org.contains("GFG") || org.contains("GEEKS")) return "#2f8d46";
        if (org.contains("TECHNICAL VIDYA") || org.contains("TECH VIDYA") || org.contains("VIDYA")) return "#475569";
        if (org.contains("AWS")) return "#ea580c";
        if (org.contains("E-CELL") || org.contains("ECELL")) return "#0d9488";
        if (org.contains("ENGLISH")) return "#9333ea";
        if (org.contains("IIC")) return "#ea580c";
        if (org.contains("PLACEMENT") || org.contains("T&P")) return "#1e3a8a";
        return "#2563eb";
    }

    public String getClubThemeLightBg() {
        if (clubName == null) return "linear-gradient(135deg, #f8fafc 0%, #ffffff 100%)";
        String org = clubName.toUpperCase();
        if (org.contains("GDG")) return "linear-gradient(135deg, #f0f7ff 0%, #ffffff 100%)";
        if (org.contains("CESA")) return "linear-gradient(135deg, #f0fdf4 0%, #ffffff 100%)";
        if (org.contains("AIMSA")) return "linear-gradient(135deg, #f0f9ff 0%, #ffffff 100%)";
        if (org.contains("DSSA") || org.contains("DATA SCIENCE")) return "linear-gradient(135deg, #fffbeb 0%, #ffffff 100%)";
        if (org.contains("CSI")) return "linear-gradient(135deg, #eff6ff 0%, #ffffff 100%)";
        if (org.contains("GFG") || org.contains("GEEKS")) return "linear-gradient(135deg, #f0fdf4 0%, #ffffff 100%)";
        if (org.contains("TECHNICAL VIDYA") || org.contains("TECH VIDYA") || org.contains("VIDYA")) return "linear-gradient(135deg, #f8fafc 0%, #ffffff 100%)";
        if (org.contains("AWS")) return "linear-gradient(135deg, #fff7ed 0%, #ffffff 100%)";
        if (org.contains("E-CELL") || org.contains("ECELL")) return "linear-gradient(135deg, #f0fdfa 0%, #ffffff 100%)";
        if (org.contains("ENGLISH")) return "linear-gradient(135deg, #faf5ff 0%, #ffffff 100%)";
        if (org.contains("IIC")) return "linear-gradient(135deg, #fff7ed 0%, #ffffff 100%)";
        if (org.contains("PLACEMENT") || org.contains("T&P")) return "linear-gradient(135deg, #eff6ff 0%, #ffffff 100%)";
        return "linear-gradient(135deg, #f8fafc 0%, #ffffff 100%)";
    }

    public String getClubThemeGradientBar() {
        if (clubName == null) return "linear-gradient(90deg, #1e3a8a, #2563eb)";
        String org = clubName.toUpperCase();
        if (org.contains("GDG")) {
            // Google's 4 iconic brand colors: Blue, Red, Yellow, Green
            return "linear-gradient(90deg, #4285F4 0% 25%, #EA4335 25% 50%, #FBBC05 50% 75%, #34A853 75% 100%)";
        }
        if (org.contains("CESA")) {
            return "linear-gradient(90deg, #16a34a, #059669, #10b981)";
        }
        if (org.contains("AIMSA")) {
            return "linear-gradient(90deg, #0284c7, #0ea5e9, #38bdf8)";
        }
        if (org.contains("DSSA") || org.contains("DATA SCIENCE")) {
            return "linear-gradient(90deg, #d97706, #f59e0b, #fbbf24)";
        }
        if (org.contains("CSI")) {
            return "linear-gradient(90deg, #1e40af, #2563eb, #3b82f6)";
        }
        if (org.contains("GFG") || org.contains("GEEKS")) {
            return "linear-gradient(90deg, #2f8d46, #22c55e, #16a34a)";
        }
        if (org.contains("AWS")) {
            return "linear-gradient(90deg, #ff9900, #ea580c, #f97316)";
        }
        if (org.contains("TECHNICAL VIDYA") || org.contains("TECH VIDYA") || org.contains("VIDYA")) {
            return "linear-gradient(90deg, #1e293b, #334155, #64748b)";
        }
        if (org.contains("E-CELL") || org.contains("ECELL")) {
            return "linear-gradient(90deg, #0d9488, #14b8a6, #2dd4bf)";
        }
        if (org.contains("ENGLISH")) {
            return "linear-gradient(90deg, #7c3aed, #9333ea, #a855f7)";
        }
        if (org.contains("IIC")) {
            return "linear-gradient(90deg, #ea580c, #f97316, #fb923c)";
        }
        return "linear-gradient(90deg, #1e3a8a, #2563eb)";
    }
}
