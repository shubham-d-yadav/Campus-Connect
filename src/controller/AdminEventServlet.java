package controller;

import dao.EventDAO;
import dao.RegistrationDAO;
import model.Event;
import model.Registration;
import model.User;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.sql.Date;
import java.util.List;
import java.util.Map;

/**
 * AdminEventServlet provides full event lifecycle administration,
 * attendee tracking, and analytics for college organizers.
 */
@WebServlet(urlPatterns = {
        "/admin/dashboard",
        "/admin/create-event",
        "/admin/edit-event",
        "/admin/delete-event",
        "/admin/registrations"
})
@javax.servlet.annotation.MultipartConfig(
        fileSizeThreshold = 1024 * 1024 * 2, // 2MB
        maxFileSize = 1024 * 1024 * 10,      // 10MB
        maxRequestSize = 1024 * 1024 * 20    // 20MB
)
public class AdminEventServlet extends HttpServlet {

    private final EventDAO eventDAO = new EventDAO();
    private final RegistrationDAO registrationDAO = new RegistrationDAO();

    private boolean checkAdminAuth(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        HttpSession session = req.getSession(false);
        if (session == null || session.getAttribute("currentUser") == null) {
            resp.sendRedirect(req.getContextPath() + "/login?redirect=" + req.getRequestURI());
            return false;
        }
        User user = (User) session.getAttribute("currentUser");
        if (!user.isAdmin()) {
            resp.sendRedirect(req.getContextPath() + "/dashboard?error=unauthorized");
            return false;
        }
        return true;
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        if (!checkAdminAuth(req, resp)) return;

        String path = req.getServletPath();

        if ("/admin/dashboard".equals(path)) {
            Map<String, Integer> stats = eventDAO.getDashboardStats();
            List<Event> allEvents = eventDAO.getAllEventsForAdmin();
            List<Registration> recentRegistrations = registrationDAO.getAllRecentRegistrations(8);

            req.setAttribute("stats", stats);
            req.setAttribute("events", allEvents);
            req.setAttribute("recentRegistrations", recentRegistrations);
            req.getRequestDispatcher("/admin/dashboard.jsp").forward(req, resp);

        } else if ("/admin/create-event".equals(path)) {
            req.getRequestDispatcher("/admin/create-event.jsp").forward(req, resp);

        } else if ("/admin/edit-event".equals(path)) {
            String idStr = req.getParameter("id");
            if (idStr == null || idStr.trim().isEmpty()) {
                resp.sendRedirect(req.getContextPath() + "/admin/dashboard");
                return;
            }
            try {
                int eventId = Integer.parseInt(idStr.trim());
                Event event = eventDAO.getEventById(eventId, null);
                if (event == null) {
                    resp.sendRedirect(req.getContextPath() + "/admin/dashboard?error=event_not_found");
                    return;
                }
                req.setAttribute("event", event);
                req.getRequestDispatcher("/admin/edit-event.jsp").forward(req, resp);
            } catch (NumberFormatException e) {
                resp.sendRedirect(req.getContextPath() + "/admin/dashboard");
            }

        } else if ("/admin/registrations".equals(path)) {
            String eventIdStr = req.getParameter("eventId");
            if (eventIdStr != null && !eventIdStr.trim().isEmpty()) {
                try {
                    int eventId = Integer.parseInt(eventIdStr.trim());
                    Event event = eventDAO.getEventById(eventId, null);
                    List<Registration> attendees = registrationDAO.getRegistrationsByEvent(eventId);
                    req.setAttribute("event", event);
                    req.setAttribute("attendees", attendees);
                } catch (NumberFormatException ignored) {}
            } else {
                List<Registration> attendees = registrationDAO.getAllRecentRegistrations(50);
                req.setAttribute("attendees", attendees);
            }
            req.getRequestDispatcher("/admin/registrations.jsp").forward(req, resp);
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        if (!checkAdminAuth(req, resp)) return;

        // Enforce Synchronizer CSRF Token verification on administrative operations
        if (!util.SecurityUtil.isValidCsrfToken(req)) {
            resp.sendError(HttpServletResponse.SC_FORBIDDEN, "Invalid or missing CSRF token");
            return;
        }

        String path = req.getServletPath();
        HttpSession session = req.getSession(false);
        User currentUser = (User) session.getAttribute("currentUser");

        if ("/admin/delete-event".equals(path)) {
            String idStr = req.getParameter("id");
            if (idStr != null) {
                try {
                    int eventId = Integer.parseInt(idStr.trim());
                    eventDAO.deleteEvent(eventId);
                } catch (NumberFormatException ignored) {}
            }
            resp.sendRedirect(req.getContextPath() + "/admin/dashboard?msg=deleted");
            return;
        }

        // Form submission for Create or Edit
        String title = req.getParameter("title");
        String shortDesc = req.getParameter("shortDescription");
        String description = req.getParameter("description");
        String category = req.getParameter("category");
        String department = req.getParameter("department");
        String eligibleYear = req.getParameter("eligibleYear");
        String eventDateStr = req.getParameter("eventDate");
        String startTime = req.getParameter("startTime");
        String endTime = req.getParameter("endTime");
        String venue = req.getParameter("venue");
        String organizerName = req.getParameter("organizerName");
        String organizerContact = req.getParameter("organizerContact");
        String deadlineStr = req.getParameter("registrationDeadline");
        String maxParticipantsStr = req.getParameter("maxParticipants");
        String eligibility = req.getParameter("eligibility");
        String image = req.getParameter("image");
        String status = req.getParameter("status");
        String benefits = req.getParameter("benefits");
        String attendance = req.getParameter("attendance");

        // Handle uploaded flyer/poster file if provided
        try {
            javax.servlet.http.Part filePart = req.getPart("posterFile");
            if (filePart != null && filePart.getSize() > 0) {
                String submittedFileName = filePart.getSubmittedFileName();
                if (submittedFileName != null && !submittedFileName.trim().isEmpty()) {
                    String ext = submittedFileName.contains(".") ? submittedFileName.substring(submittedFileName.lastIndexOf(".")).toLowerCase() : ".jpg";
                    if (ext.equals(".jpg") || ext.equals(".jpeg") || ext.equals(".png") || ext.equals(".webp")) {
                        String newFileName = "poster_" + System.currentTimeMillis() + ext;
                        String uploadDir = req.getServletContext().getRealPath("/images");
                        if (uploadDir != null) {
                            java.io.File dir = new java.io.File(uploadDir);
                            if (!dir.exists()) dir.mkdirs();
                            filePart.write(new java.io.File(dir, newFileName).getAbsolutePath());
                        }
                        try {
                            String devDir = System.getProperty("user.dir") + java.io.File.separator + "WebContent" + java.io.File.separator + "images";
                            java.io.File dDir = new java.io.File(devDir);
                            if (dDir.exists()) {
                                filePart.write(new java.io.File(dDir, newFileName).getAbsolutePath());
                            }
                        } catch (Exception ignored) {}
                        image = newFileName;
                    }
                }
            }
        } catch (Exception ignored) {}

        // Validate essentials
        if (title == null || title.trim().isEmpty() ||
            eventDateStr == null || eventDateStr.trim().isEmpty() ||
            venue == null || venue.trim().isEmpty()) {
            req.setAttribute("errorMessage", "Event Title, Date, and Venue are mandatory fields.");
            if ("/admin/create-event".equals(path)) {
                req.getRequestDispatcher("/admin/create-event.jsp").forward(req, resp);
            } else {
                req.getRequestDispatcher("/admin/edit-event.jsp").forward(req, resp);
            }
            return;
        }

        // Smart auto-generation of short summary from WhatsApp circular description if left blank
        if (shortDesc == null || shortDesc.trim().isEmpty()) {
            if (description != null && !description.trim().isEmpty()) {
                String clean = description.replaceAll("[\\r\\n]+", " ").trim();
                shortDesc = clean.length() > 200 ? clean.substring(0, 197) + "..." : clean;
            } else {
                shortDesc = title;
            }
        }

        Event event = new Event();
        event.setTitle(sanitize(title).replace("—", "-"));
        event.setShortDescription(sanitize(shortDesc).replace("—", "-"));
        event.setDescription(description != null ? sanitize(description).replace("—", "-") : "");
        event.setCategory(category != null && !category.trim().isEmpty() ? sanitize(category) : "Technical");
        event.setDepartment(department != null && !department.trim().isEmpty() ? sanitize(department) : "All Departments");
        event.setEligibleYear(eligibleYear != null && !eligibleYear.trim().isEmpty() ? sanitize(eligibleYear) : "All Years");

        try {
            event.setEventDate(Date.valueOf(eventDateStr.trim()));
        } catch (Exception e) {
            event.setEventDate(new Date(System.currentTimeMillis()));
        }

        event.setStartTime(startTime != null && !startTime.trim().isEmpty() ? sanitize(startTime) : "2:00 PM");
        event.setEndTime(endTime != null && !endTime.trim().isEmpty() ? sanitize(endTime) : "4:30 PM");
        event.setVenue(sanitize(venue));
        event.setOrganizerName(organizerName != null && !organizerName.trim().isEmpty() ? sanitize(organizerName) : "College Committee");
        event.setOrganizerContact(organizerContact != null ? sanitize(organizerContact) : "");

        try {
            if (deadlineStr != null && !deadlineStr.trim().isEmpty()) {
                event.setRegistrationDeadline(Date.valueOf(deadlineStr.trim()));
            } else {
                event.setRegistrationDeadline(event.getEventDate());
            }
        } catch (Exception e) {
            event.setRegistrationDeadline(event.getEventDate());
        }

        try {
            event.setMaxParticipants(maxParticipantsStr != null && !maxParticipantsStr.trim().isEmpty() ? Integer.parseInt(maxParticipantsStr.trim()) : 150);
        } catch (NumberFormatException e) {
            event.setMaxParticipants(150);
        }

        event.setEligibility(eligibility != null && !eligibility.trim().isEmpty() ? eligibility.trim() : "Open to all students");
        event.setImage(image != null && !image.trim().isEmpty() ? image.trim() : "default_event.jpg");
        event.setStatus(status != null && !status.trim().isEmpty() ? status.trim() : "Published");
        event.setBenefits(benefits != null ? sanitize(benefits) : "");
        event.setAttendance(attendance != null && !attendance.trim().isEmpty() ? sanitize(attendance) : "Official Duty Leave (Attendance) Provided");

        if ("/admin/create-event".equals(path)) {
            event.setCreatedBy(currentUser.getId());
            boolean ok = eventDAO.createEvent(event);
            if (ok) {
                resp.sendRedirect(req.getContextPath() + "/admin/dashboard?msg=created");
            } else {
                req.setAttribute("errorMessage", "Failed to save event to database.");
                req.getRequestDispatcher("/admin/create-event.jsp").forward(req, resp);
            }
        } else if ("/admin/edit-event".equals(path)) {
            String idStr = req.getParameter("id");
            try {
                event.setId(Integer.parseInt(idStr.trim()));
                boolean ok = eventDAO.updateEvent(event);
                if (ok) {
                    resp.sendRedirect(req.getContextPath() + "/admin/dashboard?msg=updated");
                } else {
                    req.setAttribute("errorMessage", "Failed to update event.");
                    req.setAttribute("event", event);
                    req.getRequestDispatcher("/admin/edit-event.jsp").forward(req, resp);
                }
            } catch (NumberFormatException e) {
                resp.sendRedirect(req.getContextPath() + "/admin/dashboard");
            }
        }
    }

    private String sanitize(String input) {
        return util.SecurityUtil.sanitize(input);
    }
}
