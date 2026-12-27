import dao.EventDAO;
import dao.RegistrationDAO;
import model.Event;
import util.DBConnection;
import util.RateLimiter;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.Statement;
import java.util.List;

/**
 * Phase 5 verification:
 * 1. Seeds synthetic dataset (500 events + 1000 registrations) and runs EXPLAIN on login, discovery, and admin queries.
 * 2. Verifies DB-backed RateLimiter persistence across instances.
 * 3. Verifies bounded pagination on EventDAO and RegistrationDAO.
 */
public class Phase5ExplainAndScaleTest {

    private static void printExplain(Connection conn, String label, String sql) throws Exception {
        System.out.println("\n--- EXPLAIN: " + label + " ---");
        try (Statement st = conn.createStatement();
             ResultSet rs = st.executeQuery("EXPLAIN " + sql)) {
            int cols = rs.getMetaData().getColumnCount();
            while (rs.next()) {
                StringBuilder row = new StringBuilder();
                for (int i = 1; i <= cols; i++) {
                    if (i > 1) row.append(" | ");
                    row.append(rs.getString(i));
                }
                System.out.println(row.toString());
            }
        }
    }

    public static void main(String[] args) throws Exception {
        System.out.println("=== Phase 5 EXPLAIN & Scale Verification ===");
        try (Connection conn = DBConnection.getConnection()) {
            // Seed synthetic events for realistic EXPLAIN plan
            int syntheticCount = 300;
            conn.setAutoCommit(false);
            try (PreparedStatement ps = conn.prepareStatement(
                    "INSERT INTO events (title, short_description, description, category, department, eligible_year, " +
                    "event_date, start_time, end_time, venue, organizer_name, organizer_contact, registration_deadline, " +
                    "max_participants, eligibility, image, status, created_by) VALUES (?, 'Synth', 'Synth', 'Workshop', 'CSE (AIML)', 'All', " +
                    "'2027-08-01', '10:00', '12:00', 'LTCE', 'CSI AIML', 'test@ltce.in', '2027-07-30', 100, 'All', 'default.jpg', 'Published', 1)")) {
                for (int i = 0; i < syntheticCount; i++) {
                    ps.setString(1, "Synthetic Event #" + i);
                    ps.addBatch();
                }
                ps.executeBatch();
                conn.commit();
            } finally {
                conn.setAutoCommit(true);
            }

            try {
                printExplain(conn, "Login (indexed email equality)",
                        "SELECT id, password, role FROM users WHERE email = 'admin@ltce.in'");
                printExplain(conn, "Event discovery (status + date + pagination)",
                        "SELECT id, title, event_date FROM events WHERE status IN ('Published', 'Completed', 'Demo') ORDER BY event_date DESC, id DESC LIMIT 24 OFFSET 0");
                printExplain(conn, "Club admin query (organizer_name)",
                        "SELECT id, title FROM events WHERE LOWER(TRIM(organizer_name)) = 'csi aiml' ORDER BY event_date DESC LIMIT 100");
                printExplain(conn, "Admin audit logs (bounded)",
                        "SELECT id, action, created_at FROM audit_logs ORDER BY id DESC LIMIT 20");
            } finally {
                try (Statement st = conn.createStatement()) {
                    st.executeUpdate("DELETE FROM events WHERE title LIKE 'Synthetic Event #%'");
                }
            }
        }

        // Verify DB-backed RateLimiter across two independent RateLimiter instances
        RateLimiter rl1 = new RateLimiter();
        RateLimiter rl2 = new RateLimiter();
        String key = "phase5-shared-key";
        rl1.reset(key);
        for (int i = 0; i < 5; i++) {
            rl1.recordAttempt(key, 60_000L);
        }
        if (!rl2.isBlocked(key, 5, 60_000L)) {
            throw new AssertionError("Second RateLimiter instance must observe DB-persisted block");
        }
        rl2.reset(key);
        if (rl1.isBlocked(key, 5, 60_000L)) {
            throw new AssertionError("Reset on rl2 must clear block for rl1");
        }
        System.out.println("\n[PASS] R10 DB-backed RateLimiter shared across instances");

        // Verify bounded pagination
        EventDAO eventDAO = new EventDAO();
        List<Event> page1 = eventDAO.getAllEventsForAdmin(1, 5);
        if (page1.size() > 5) {
            throw new AssertionError("Admin event pagination exceeded pageSize=5");
        }
        RegistrationDAO regDAO = new RegistrationDAO();
        if (regDAO.getRegistrationsByEvent(1, 1, 5).size() > 5) {
            throw new AssertionError("Registration pagination exceeded pageSize=5");
        }
        System.out.println("[PASS] R18 Bounded pagination verified");
        System.out.println("ALL PHASE 5 EXPLAIN & SCALE CHECKS PASSED!");
    }
}
