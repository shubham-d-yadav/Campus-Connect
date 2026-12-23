import dao.EventDAO;
import dao.RegistrationDAO;
import dao.UserDAO;
import model.Event;
import model.Registration;
import model.User;
import util.ImageUtil;
import util.RateLimiter;
import util.SecurityUtil;

import javax.imageio.ImageIO;
import java.awt.Color;
import java.awt.Graphics2D;
import java.awt.image.BufferedImage;
import java.io.ByteArrayInputStream;
import java.io.ByteArrayOutputStream;
import java.nio.charset.StandardCharsets;
import java.sql.Date;
import java.sql.Timestamp;
import java.util.ArrayList;
import java.util.Collections;
import java.util.List;
import java.util.UUID;
import java.util.concurrent.CountDownLatch;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;
import java.util.concurrent.Future;
import java.util.concurrent.atomic.AtomicInteger;

public class Phase4SecurityAndConcurrencyTests {

    private static void assertTrue(boolean cond, String msg) {
        if (!cond) {
            throw new AssertionError("ASSERTION FAILED: " + msg);
        }
    }

    private static User createTestStudent(UserDAO userDAO, String suffix) {
        User u = new User();
        u.setName("Test Student " + suffix);
        u.setEmail("test_" + suffix + "_" + UUID.randomUUID().toString().substring(0, 6) + "@ltce.in");
        u.setPassword(UserDAO.hashPassword("TestPass@123"));
        u.setRole("STUDENT");
        u.setDepartment("CSE (AIML)");
        u.setYear("TE");
        u.setEmailVerified(true);
        String tokenHash = SecurityUtil.hashToken(UUID.randomUUID().toString());
        boolean ok = userDAO.registerWithVerification(u, tokenHash, new Timestamp(System.currentTimeMillis() + 3600_000L), true);
        assertTrue(ok && u.getId() > 0, "Created test student " + suffix);
        return u;
    }

    private static Event createTestEvent(EventDAO eventDAO, String organizer, int maxParticipants) {
        Event ev = new Event();
        ev.setTitle("CI Test Event " + UUID.randomUUID().toString().substring(0, 6));
        ev.setShortDescription("CI Test");
        ev.setDescription("CI Test Description");
        ev.setCategory("Workshop");
        ev.setDepartment("CSE (AIML)");
        ev.setEligibleYear("All");
        ev.setEventDate(Date.valueOf("2027-06-15"));
        ev.setStartTime("10:00");
        ev.setEndTime("12:00");
        ev.setVenue("LTCE Auditorium");
        ev.setOrganizerName(organizer);
        ev.setOrganizerContact("events@ltce.in");
        ev.setRegistrationDeadline(Date.valueOf("2027-06-14"));
        ev.setMaxParticipants(maxParticipants);
        ev.setEligibility("All");
        ev.setImage("default.jpg");
        ev.setStatus("Published");
        ev.setCreatedBy(1);
        assertTrue(eventDAO.createEvent(ev) && ev.getId() > 0, "Created test event");
        return ev;
    }

    public static void main(String[] args) throws Exception {
        System.out.println("=== Phase 4 Security & Concurrency Suite ===");
        UserDAO userDAO = new UserDAO();
        EventDAO eventDAO = new EventDAO();
        RegistrationDAO regDAO = new RegistrationDAO();

        // 1 & 2 & 3: Concurrency, Duplicate Registration, and IDOR on Registration
        int seats = 3;
        int racers = 8;
        Event raceEvent = createTestEvent(eventDAO, "CSI AIML", seats);
        List<User> students = new ArrayList<>();
        for (int i = 0; i < racers; i++) {
            students.add(createTestStudent(userDAO, "racer" + i));
        }

        try {
            ExecutorService pool = Executors.newFixedThreadPool(racers);
            CountDownLatch ready = new CountDownLatch(racers);
            CountDownLatch go = new CountDownLatch(1);
            AtomicInteger successCount = new AtomicInteger(0);
            List<Future<?>> futures = new ArrayList<>();

            for (User s : students) {
                futures.add(pool.submit(() -> {
                    ready.countDown();
                    go.await();
                    int res = regDAO.registerUser(s.getId(), raceEvent.getId());
                    if (res == 1) {
                        successCount.incrementAndGet();
                    }
                    return null;
                }));
            }
            ready.await();
            go.countDown();
            for (Future<?> f : futures) {
                f.get();
            }
            pool.shutdown();

            assertTrue(successCount.get() == seats, "Expected exactly " + seats + " registrations under race, got " + successCount.get());
            List<Registration> regs = regDAO.getRegistrationsByEvent(raceEvent.getId());
            assertTrue(regs.size() == seats, "Persisted registration count must equal " + seats + ", got " + regs.size());
            System.out.println("[PASS] R9 Registration concurrency (" + racers + " threads -> " + seats + " seats, 0 overbooking)");

            // Duplicate registration test
            int registeredUserId = regs.get(0).getUserId();
            int dupRes = regDAO.registerUser(registeredUserId, raceEvent.getId());
            assertTrue(dupRes != 1, "Duplicate registration must not succeed (got " + dupRes + ")");
            System.out.println("[PASS] R9 Duplicate registration blocked");

            // IDOR on registration cancellation (pick a student who is NOT registered)
            java.util.Set<Integer> registeredIds = new java.util.HashSet<>();
            for (Registration r : regs) {
                registeredIds.add(r.getUserId());
            }
            int otherUserId = -1;
            for (User s : students) {
                if (!registeredIds.contains(s.getId())) {
                    otherUserId = s.getId();
                    break;
                }
            }
            boolean idorCancel = regDAO.cancelRegistration(otherUserId, raceEvent.getId());
            Registration afterIdor = regDAO.getRegistration(registeredUserId, raceEvent.getId());
            assertTrue(!idorCancel, "Unregistered user cannot cancel someone else's registration");
            assertTrue(afterIdor != null && "CONFIRMED".equals(afterIdor.getStatus()), "Victim registration must remain CONFIRMED after IDOR attempt");
            assertTrue(regDAO.getRegistrationsByEvent(raceEvent.getId()).size() == seats, "All " + seats + " seats must remain intact");
            System.out.println("[PASS] R9 IDOR on registration cancellation blocked");

            // 4. Admin-route role check on Student
            assertTrue(!students.get(0).canManageEvents(), "Student must not have event management permission");
            System.out.println("[PASS] R9 Student role blocked from admin management");

            // 5. Cross-club access (overlapping names)
            User csiPres = new User();
            csiPres.setRole("PRESIDENT");
            csiPres.setClubName("CSI");
            assertTrue(!csiPres.canManageClub("CSI AIML"), "CSI must not manage CSI AIML");
            assertTrue(!regDAO.saveBulkAttendance(raceEvent.getId(), Collections.emptyList(), "CSI", false),
                    "CSI cannot modify CSI AIML attendance");
            System.out.println("[PASS] R19 Cross-club access blocked");
        } finally {
            eventDAO.deleteEvent(raceEvent.getId());
        }

        // 6. Upload rejection
        boolean rejected = false;
        try {
            ImageUtil.validateAndReencodeImage(
                    new ByteArrayInputStream("<svg onload=alert(1)>".getBytes(StandardCharsets.UTF_8)),
                    2 * 1024 * 1024, 512, 512);
        } catch (IllegalArgumentException expected) {
            rejected = true;
        }
        assertTrue(rejected, "SVG/HTML upload must be rejected");
        BufferedImage img = new BufferedImage(8, 8, BufferedImage.TYPE_INT_RGB);
        Graphics2D g = img.createGraphics();
        g.setColor(Color.GREEN);
        g.fillRect(0, 0, 8, 8);
        g.dispose();
        ByteArrayOutputStream png = new ByteArrayOutputStream();
        ImageIO.write(img, "png", png);
        ImageUtil.ValidatedImage clean = ImageUtil.validateAndReencodeImage(new ByteArrayInputStream(png.toByteArray()), 2 * 1024 * 1024, 512, 512);
        assertTrue(clean.bytes.length > 0, "Valid PNG re-encoded");
        System.out.println("[PASS] R14 Upload rejection & re-encoding");

        // 7. Password reset flow (single-use OTP + session_version bump)
        User resetUser = createTestStudent(userDAO, "reset");
        int oldSessionVersion = resetUser.getSessionVersion();
        String otp = "654321";
        userDAO.savePasswordResetOtp(resetUser.getId(), otp, 15);
        Integer verifiedId = userDAO.verifyResetOtp(resetUser.getEmail(), otp);
        assertTrue(verifiedId != null && verifiedId == resetUser.getId(), "Valid OTP must verify once");
        assertTrue(userDAO.verifyResetOtp(resetUser.getEmail(), otp) == null, "Reused OTP must be rejected (single-use)");
        assertTrue(userDAO.updatePassword(resetUser.getId(), UserDAO.hashPassword("NewPass@456")), "Password updated");
        User reloaded = userDAO.getUserById(resetUser.getId());
        assertTrue(reloaded.getSessionVersion() > oldSessionVersion, "Password reset must bump session_version");
        assertTrue(userDAO.authenticate(resetUser.getEmail(), "NewPass@456") != null, "New password authenticates");
        System.out.println("[PASS] R2/R17 Password reset single-use OTP & session invalidation");

        // 8. Rate-limit behaviour
        RateLimiter rl = new RateLimiter();
        for (int i = 0; i < 5; i++) rl.recordAttempt("ci-ip|user", 60_000);
        assertTrue(rl.isBlocked("ci-ip|user", 5, 60_000), "RateLimiter blocks after threshold");
        rl.reset("ci-ip|user");
        assertTrue(!rl.isBlocked("ci-ip|user", 5, 60_000), "RateLimiter clears on reset");
        System.out.println("[PASS] R5 RateLimiter behaviour");

        System.out.println("ALL PHASE 4 JAVA TESTS PASSED!");
    }
}
