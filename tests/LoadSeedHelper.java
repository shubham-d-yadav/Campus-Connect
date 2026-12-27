import dao.EventDAO;
import dao.UserDAO;
import model.Event;
import model.User;
import util.DBConnection;
import util.SecurityUtil;

import java.sql.Connection;
import java.sql.Date;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.Timestamp;
import java.util.UUID;

/**
 * Seeds or cleans synthetic load-test users (200) and a 50-seat race event for real HTTP load tests.
 * Usage:
 *   java ... LoadSeedHelper seed
 *   java ... LoadSeedHelper check <eventId>
 *   java ... LoadSeedHelper cleanup <eventId>
 */
public class LoadSeedHelper {

    public static void main(String[] args) throws Exception {
        if (args.length < 1) {
            System.err.println("Usage: LoadSeedHelper <seed|check|cleanup> [eventId]");
            System.exit(1);
        }
        String cmd = args[0];
        UserDAO userDAO = new UserDAO();
        EventDAO eventDAO = new EventDAO();

        if ("seed".equalsIgnoreCase(cmd)) {
            String passHash = UserDAO.hashPassword("LoadTest@123");
            int count = 200;
            try (Connection conn = DBConnection.getConnection()) {
                conn.setAutoCommit(false);
                try (PreparedStatement ps = conn.prepareStatement(
                        "INSERT INTO users (name, email, password, role, department, academic_year, email_verified, session_version) " +
                        "VALUES (?, ?, ?, 'STUDENT', 'CSE (AIML)', 'TE', TRUE, 1) " +
                        "ON DUPLICATE KEY UPDATE password = VALUES(password), email_verified = TRUE")) {
                    for (int i = 0; i < count; i++) {
                        ps.setString(1, "Load Student " + i);
                        ps.setString(2, "load_stu_" + i + "@ltce.in");
                        ps.setString(3, passHash);
                        ps.addBatch();
                    }
                    ps.executeBatch();
                    conn.commit();
                } finally {
                    conn.setAutoCommit(true);
                }
            }

            Event ev = new Event();
            ev.setTitle("Load Race 50-Seat Event " + UUID.randomUUID().toString().substring(0, 6));
            ev.setShortDescription("Load test 50-seat race");
            ev.setDescription("Load test 50-seat race");
            ev.setCategory("Workshop");
            ev.setDepartment("CSE (AIML)");
            ev.setEligibleYear("All");
            ev.setEventDate(Date.valueOf("2027-09-01"));
            ev.setStartTime("10:00");
            ev.setEndTime("12:00");
            ev.setVenue("LTCE Auditorium");
            ev.setOrganizerName("CSI AIML");
            ev.setOrganizerContact("events@ltce.in");
            ev.setRegistrationDeadline(Date.valueOf("2027-08-30"));
            ev.setMaxParticipants(50);
            ev.setEligibility("All");
            ev.setImage("default.jpg");
            ev.setStatus("Published");
            ev.setCreatedBy(1);
            if (!eventDAO.createEvent(ev) || ev.getId() <= 0) {
                throw new IllegalStateException("Failed to create load-test event");
            }
            System.out.println("EVENT_ID=" + ev.getId());
        } else if ("check".equalsIgnoreCase(cmd)) {
            int eventId = Integer.parseInt(args[1]);
            try (Connection conn = DBConnection.getConnection()) {
                int confirmed = 0;
                int distinctUsers = 0;
                try (PreparedStatement ps = conn.prepareStatement(
                        "SELECT COUNT(*) AS total, COUNT(DISTINCT user_id) AS uniq FROM registrations WHERE event_id = ? AND status != 'CANCELLED'")) {
                    ps.setInt(1, eventId);
                    try (ResultSet rs = ps.executeQuery()) {
                        if (rs.next()) {
                            confirmed = rs.getInt("total");
                            distinctUsers = rs.getInt("uniq");
                        }
                    }
                }
                System.out.println("CONFIRMED=" + confirmed + " DISTINCT_USERS=" + distinctUsers);
                if (confirmed != 50 || distinctUsers != 50) {
                    throw new AssertionError("Expected 50 confirmed and 50 distinct users, got confirmed=" + confirmed + " distinct=" + distinctUsers);
                }
            }
        } else if ("cleanup".equalsIgnoreCase(cmd)) {
            int eventId = Integer.parseInt(args[1]);
            eventDAO.deleteEvent(eventId);
            try (Connection conn = DBConnection.getConnection();
                 PreparedStatement ps = conn.prepareStatement("DELETE FROM users WHERE email LIKE 'load_stu_%@ltce.in'")) {
                ps.executeUpdate();
            }
            System.out.println("CLEANED_UP");
        }
    }
}
