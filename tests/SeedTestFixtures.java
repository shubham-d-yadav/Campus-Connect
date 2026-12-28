import dao.EventDAO;
import dao.RegistrationDAO;
import dao.UserDAO;
import model.Event;
import util.DBConnection;

import java.sql.Connection;
import java.sql.Date;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.Statement;

/**
 * Seeds isolated test fixtures for local/CI feature test suites.
 * Reads all credentials exclusively from environment variables:
 *   TEST_ADMIN_EMAIL, TEST_ADMIN_PASSWORD, TEST_ADMIN_NAME
 *   TEST_STUDENT_EMAIL, TEST_STUDENT_PASSWORD
 *   TEST_FACULTY_EMAIL, TEST_FACULTY_PASSWORD, TEST_FACULTY_NAME
 *   TEST_PRESIDENT_EMAIL, TEST_PRESIDENT_PASSWORD
 */
public class SeedTestFixtures {

    private static String reqEnv(String key) {
        String v = System.getenv(key);
        if (v == null || v.trim().isEmpty()) {
            throw new IllegalStateException("Missing required environment variable: " + key);
        }
        return v.trim();
    }

    private static int upsertUser(Connection conn, String name, String email, String rawPass,
                                  String role, String dept, String year, String div, String prn,
                                  String phone, String clubName, String slotType, boolean claimed) throws Exception {
        String normEmail = email.trim().toLowerCase();
        String hash = UserDAO.hashPassword(rawPass);
        try (PreparedStatement ps = conn.prepareStatement(
                "INSERT INTO users (name, email, password, role, department, academic_year, division, prn, phone, club_name, slot_type, is_profile_claimed, email_verified, must_reset_password, session_version) " +
                "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, TRUE, FALSE, 1) " +
                "ON DUPLICATE KEY UPDATE name = VALUES(name), password = VALUES(password), role = VALUES(role), department = VALUES(department), " +
                "academic_year = VALUES(academic_year), division = VALUES(division), prn = VALUES(prn), phone = VALUES(phone), " +
                "club_name = VALUES(club_name), slot_type = VALUES(slot_type), is_profile_claimed = VALUES(is_profile_claimed), " +
                "email_verified = TRUE, must_reset_password = FALSE")) {
            ps.setString(1, name);
            ps.setString(2, normEmail);
            ps.setString(3, hash);
            ps.setString(4, role);
            ps.setString(5, dept);
            ps.setString(6, year);
            ps.setString(7, div);
            ps.setString(8, prn);
            ps.setString(9, phone);
            ps.setString(10, clubName);
            ps.setString(11, slotType);
            ps.setBoolean(12, claimed);
            ps.executeUpdate();
        }
        try (PreparedStatement q = conn.prepareStatement("SELECT id FROM users WHERE email = ?")) {
            q.setString(1, normEmail);
            try (ResultSet rs = q.executeQuery()) {
                if (rs.next()) return rs.getInt(1);
            }
        }
        return -1;
    }

    public static void main(String[] args) throws Exception {
        String adminEmail = reqEnv("TEST_ADMIN_EMAIL");
        String adminPass = reqEnv("TEST_ADMIN_PASSWORD");
        String adminName = System.getenv("TEST_ADMIN_NAME");
        if (adminName == null || adminName.trim().isEmpty()) adminName = "Dr. Sheeba P.S.";

        String stuEmail = reqEnv("TEST_STUDENT_EMAIL");
        String stuPass = reqEnv("TEST_STUDENT_PASSWORD");

        String facEmail = reqEnv("TEST_FACULTY_EMAIL");
        String facPass = reqEnv("TEST_FACULTY_PASSWORD");
        String facName = System.getenv("TEST_FACULTY_NAME");
        if (facName == null || facName.trim().isEmpty()) facName = "Dr. Chaitrali Chaudhari";

        String presEmail = reqEnv("TEST_PRESIDENT_EMAIL");
        String presPass = reqEnv("TEST_PRESIDENT_PASSWORD");

        try (Connection conn = DBConnection.getConnection()) {
            int adminId = upsertUser(conn, adminName, adminEmail, adminPass,
                    "ADMIN", "Computer Engineering", "Faculty Coordinator", null, "FAC-01", "9820000001", null, "FACULTY_COORDINATOR", true);
            int stuId = upsertUser(conn, "Aarav Sharma", stuEmail, stuPass,
                    "STUDENT", "Computer Engineering", "TE", "A", "CSEA045", "9820145812", null, null, true);
            upsertUser(conn, facName, facEmail, facPass,
                    "ADMIN", "CSE (AI & ML)", "Faculty Coordinator", null, "FAC-02", "9876543210", null, "FACULTY_COORDINATOR", true);
            upsertUser(conn, "GDG President", presEmail, presPass,
                    "PRESIDENT", "Computer Engineering", "BE", "A", "LTCE2026GDG", "9820000002", "GDG on Campus LTCE", "PRESIDENT", true);

            // Additional roster students for print/PDF/sorting tests
            int r2 = upsertUser(conn, "Riya Verma", "riya.roster@ltce.in", stuPass,
                    "STUDENT", "Computer Engineering", "SE", "A", "CSEA173", "9820145813", null, null, true);
            int r3 = upsertUser(conn, "Kabir Nair", "kabir.roster@ltce.in", stuPass,
                    "STUDENT", "CSE (AI & ML)", "FE", "B", "AIMLA160", "9820145814", null, null, true);
            int r4 = upsertUser(conn, "Arjun Kulkarni", "arjun.roster@ltce.in", stuPass,
                    "STUDENT", "Computer Engineering", "TE", "A", "CSEA045", "9820145815", null, null, true);

            // 20 concurrency test students
            for (int i = 1; i <= 20; i++) {
                upsertUser(conn, "Conc Student " + i, "conc_stu_" + i + "@ltce.in", stuPass,
                        "STUDENT", "CSE (AI & ML)", "TE", "A", "CONC" + i, "98000000" + i, null, null, true);
            }

            // Ensure events 1, 2, 3 exist at exact IDs 1, 2, 3 for deterministic roster & feature tests
            EventDAO eventDAO = new EventDAO();
            if (eventDAO.getEventById(1, null) == null) {
                try (PreparedStatement ps = conn.prepareStatement(
                        "INSERT INTO events (id, title, short_description, description, category, department, eligible_year, " +
                        "event_date, start_time, end_time, venue, organizer_name, normalized_organizer, organizer_contact, registration_deadline, " +
                        "max_participants, eligibility, image, status, created_by) VALUES " +
                        "(1, 'GDG x Hacktoberfest Orientation', 'Open Source orientation', 'Open Source orientation', 'Technical', 'Computer Engineering', 'All Years', " +
                        "'2027-10-06', '14:00', '16:30', 'Auditorium', 'GDG on Campus LTCE', 'gdg on campus ltce', 'gdg@ltce.in', '2027-10-05', 200, 'All', 'gdg_hacktoberfest.jpg', 'Published', ?)")) {
                    ps.setInt(1, adminId);
                    ps.executeUpdate();
                }
            }

            if (eventDAO.getEventById(2, null) == null) {
                try (PreparedStatement ps = conn.prepareStatement(
                        "INSERT INTO events (id, title, short_description, description, category, department, eligible_year, " +
                        "event_date, start_time, end_time, venue, organizer_name, normalized_organizer, organizer_contact, registration_deadline, " +
                        "max_participants, eligibility, image, status, created_by) VALUES " +
                        "(2, 'AIMSA Tech Workshop', 'Hands-on AI workshop', 'Hands-on AI workshop', 'Workshop', 'All', 'All Years', " +
                        "'2025-10-15', '10:00', '13:00', 'Seminar Hall', 'AIMSA', 'aimsa', 'aimsa@ltce.in', '2025-10-14', 150, 'All', 'iic_aimsa_poster.jpg', 'Completed', ?)")) {
                    ps.setInt(1, adminId);
                    ps.executeUpdate();
                }
            }

            if (eventDAO.getEventById(3, null) == null) {
                try (PreparedStatement ps = conn.prepareStatement(
                        "INSERT INTO events (id, title, short_description, description, category, department, eligible_year, " +
                        "event_date, start_time, end_time, venue, organizer_name, normalized_organizer, organizer_contact, registration_deadline, " +
                        "max_participants, eligibility, image, status, created_by) VALUES " +
                        "(3, 'CESA Coding Sprint', 'Competitive coding', 'Competitive coding', 'Competition', 'Computer Engineering', 'All Years', " +
                        "'2027-11-20', '11:00', '15:00', 'Lab 301', 'CESA', 'cesa', 'cesa@ltce.in', '2027-11-19', 100, 'All', 'cesa_codesprint.png', 'Published', ?)")) {
                    ps.setInt(1, adminId);
                    ps.executeUpdate();
                }
            }

            // Ensure registrations on event 2 (and mark main test student ATTENDED for certificate/feedback test)
            int rosterEventId = 2;
            RegistrationDAO regDAO = new RegistrationDAO();
            for (int uid : new int[]{stuId, r2, r3, r4}) {
                try (PreparedStatement ps = conn.prepareStatement(
                        "INSERT INTO registrations (user_id, event_id, status) VALUES (?, ?, 'CONFIRMED') " +
                        "ON DUPLICATE KEY UPDATE status = VALUES(status)")) {
                    ps.setInt(1, uid);
                    ps.setInt(2, rosterEventId);
                    ps.executeUpdate();
                }
            }
            try (PreparedStatement ps = conn.prepareStatement(
                    "UPDATE registrations SET status = 'ATTENDED', attended_at = CURRENT_TIMESTAMP WHERE user_id = ? AND event_id = ?")) {
                ps.setInt(1, stuId);
                ps.setInt(2, rosterEventId);
                ps.executeUpdate();
            }
            // Also clear any prior feedback for stuId on rosterEventId so feedback gate test is repeatable
            try (PreparedStatement ps = conn.prepareStatement(
                    "DELETE FROM event_feedback WHERE user_id = ? AND event_id = ?")) {
                ps.setInt(1, stuId);
                ps.setInt(2, rosterEventId);
                ps.executeUpdate();
            }
        }
        System.out.println("TEST_FIXTURES_SEEDED");
    }
}
