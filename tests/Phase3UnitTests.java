import dao.EventDAO;
import dao.RegistrationDAO;
import model.Event;
import model.User;
import util.ImageUtil;
import util.RateLimiter;

import javax.imageio.ImageIO;
import java.awt.Color;
import java.awt.Graphics2D;
import java.awt.image.BufferedImage;
import java.io.ByteArrayInputStream;
import java.io.ByteArrayOutputStream;
import java.nio.charset.StandardCharsets;
import java.sql.Date;
import java.util.List;

public class Phase3UnitTests {

    private static void assertTrue(boolean cond, String msg) {
        if (!cond) throw new AssertionError("ASSERTION FAILED: " + msg);
    }

    public static void main(String[] args) throws Exception {
        System.out.println("=== Phase 3 Java Unit & DAO Tests ===");

        // 1. R19: Overlapping club names authorization
        User csiPres = new User();
        csiPres.setRole("PRESIDENT");
        csiPres.setClubName("CSI");

        User csiAimlPres = new User();
        csiAimlPres.setRole("PRESIDENT");
        csiAimlPres.setClubName("CSI AIML");

        assertTrue(csiPres.canManageClub("CSI"), "CSI president manages CSI");
        assertTrue(csiPres.canManageClub("  csi "), "CSI president manages trimmed case-insensitive csi");
        assertTrue(!csiPres.canManageClub("CSI AIML"), "CSI president MUST NOT manage CSI AIML");
        assertTrue(!csiAimlPres.canManageClub("CSI"), "CSI AIML president MUST NOT manage CSI");
        System.out.println("[PASS] R19 User.canManageClub overlapping names");

        // R19 DAO check with H2 (requires CAMPUSCONNECT_ENV=development)
        EventDAO eventDAO = new EventDAO();
        Event aimlEvent = new Event();
        aimlEvent.setTitle("R19 Overlapping Club Test Event");
        aimlEvent.setShortDescription("Test");
        aimlEvent.setDescription("Test");
        aimlEvent.setCategory("Workshop");
        aimlEvent.setDepartment("AIML");
        aimlEvent.setEligibleYear("All");
        aimlEvent.setEventDate(Date.valueOf("2027-05-01"));
        aimlEvent.setStartTime("10:00");
        aimlEvent.setEndTime("12:00");
        aimlEvent.setVenue("LTCE");
        aimlEvent.setOrganizerName("CSI AIML");
        aimlEvent.setOrganizerContact("test@ltce.in");
        aimlEvent.setRegistrationDeadline(Date.valueOf("2027-04-30"));
        aimlEvent.setMaxParticipants(50);
        aimlEvent.setEligibility("All");
        aimlEvent.setImage("default.jpg");
        aimlEvent.setStatus("Published");
        aimlEvent.setCreatedBy(1);

        boolean created = eventDAO.createEvent(aimlEvent);
        assertTrue(created && aimlEvent.getId() > 0, "Created CSI AIML test event");
        try {
            List<Event> csiEvents = eventDAO.getEventsByClub("CSI");
            for (Event ev : csiEvents) {
                assertTrue(ev.getId() != aimlEvent.getId(), "getEventsByClub('CSI') must NOT return CSI AIML event");
            }
            RegistrationDAO regDAO = new RegistrationDAO();
            boolean updated = regDAO.saveBulkAttendance(aimlEvent.getId(), java.util.Collections.emptyList(), "CSI", false);
            assertTrue(!updated, "saveBulkAttendance for 'CSI' must reject CSI AIML event");
            System.out.println("[PASS] R19 EventDAO & RegistrationDAO reject overlapping club access");
        } finally {
            eventDAO.deleteEvent(aimlEvent.getId());
        }

        // 2. R14: ImageUtil magic byte validation & re-encoding
        byte[] fakeJpg = "<html><script>alert(1)</script></html>".getBytes(StandardCharsets.UTF_8);
        boolean rejected = false;
        try {
            ImageUtil.validateAndReencodeImage(new ByteArrayInputStream(fakeJpg), 2 * 1024 * 1024, 512, 512);
        } catch (IllegalArgumentException expected) {
            rejected = true;
        }
        assertTrue(rejected, "Fake JPG/HTML payload must be rejected by ImageUtil");

        BufferedImage sample = new BufferedImage(16, 16, BufferedImage.TYPE_INT_RGB);
        Graphics2D g = sample.createGraphics();
        g.setColor(Color.BLUE);
        g.fillRect(0, 0, 16, 16);
        g.dispose();
        ByteArrayOutputStream pngOut = new ByteArrayOutputStream();
        ImageIO.write(sample, "png", pngOut);
        ImageUtil.ValidatedImage valid = ImageUtil.validateAndReencodeImage(
                new ByteArrayInputStream(pngOut.toByteArray()), 2 * 1024 * 1024, 512, 512);
        assertTrue(valid.bytes.length > 0, "Valid PNG re-encoded cleanly");
        assertTrue(ImageIO.read(new ByteArrayInputStream(valid.bytes)) != null, "Re-encoded bytes decode as valid image");
        System.out.println("[PASS] R14 ImageUtil magic bytes & re-encoding");

        // 3. R5: RateLimiter
        RateLimiter rl = new RateLimiter();
        for (int i = 0; i < 5; i++) {
            assertTrue(!rl.isBlocked("k1", 5, 60_000), "Not blocked before 5th failure");
            rl.recordAttempt("k1", 60_000);
        }
        assertTrue(rl.isBlocked("k1", 5, 60_000), "Blocked at 5 failures");
        rl.reset("k1");
        assertTrue(!rl.isBlocked("k1", 5, 60_000), "Reset clears block");
        System.out.println("[PASS] R5 RateLimiter");

        System.out.println("ALL PHASE 3 UNIT TESTS PASSED!");
    }
}
