package controller;

import dao.AuditDAO;
import dao.EventDAO;
import dao.HandoverDAO;
import dao.RegistrationDAO;
import model.AuditLog;
import model.Event;
import model.LeadershipHandover;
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
import java.util.ArrayList;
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
        "/admin/registrations",
        "/admin/export-registrations",
        "/admin/add-faculty",
        "/admin/delete-faculty",
        "/admin/toggle-attendance",
        "/admin/save-attendance",
        "/admin/update-event-status",
        "/admin/update-certificate-link"
})
@javax.servlet.annotation.MultipartConfig(
        fileSizeThreshold = 1024 * 1024 * 2, // 2MB
        maxFileSize = 1024 * 1024 * 10,      // 10MB
        maxRequestSize = 1024 * 1024 * 20    // 20MB
)
public class AdminEventServlet extends HttpServlet {

    private final EventDAO eventDAO = new EventDAO();
    private final RegistrationDAO registrationDAO = new RegistrationDAO();
    private final HandoverDAO handoverDAO = new HandoverDAO();
    private final AuditDAO auditDAO = new AuditDAO();
    private final dao.UserDAO userDAO = new dao.UserDAO();

    private boolean checkAdminAuth(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        HttpSession session = req.getSession(false);
        if (session == null || session.getAttribute("currentUser") == null) {
            resp.sendRedirect(req.getContextPath() + "/login?redirect=" + req.getRequestURI());
            return false;
        }
        User user = (User) session.getAttribute("currentUser");
        if (!user.canManageEvents()) {
            resp.sendRedirect(req.getContextPath() + "/dashboard?error=unauthorized");
            return false;
        }
        return true;
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        if (!checkAdminAuth(req, resp)) return;

        String path = req.getServletPath();
        HttpSession session = req.getSession(false);
        User currentUser = (User) session.getAttribute("currentUser");

        if ("/admin/dashboard".equals(path)) {
            Map<String, Integer> stats;
            List<Event> allEvents;
            List<Registration> recentRegistrations;

            dao.ClubDAO clubDAO = new dao.ClubDAO();
            if (currentUser.isAdmin()) {
                stats = eventDAO.getDashboardStats();
                allEvents = eventDAO.getAllEventsForAdmin();
                recentRegistrations = registrationDAO.getAllRecentRegistrations(12);
                req.setAttribute("pendingHandovers", handoverDAO.getPendingHandovers());
                req.setAttribute("allHandovers", handoverDAO.getAllHandovers(20));
                req.setAttribute("recentAuditLogs", auditDAO.getRecentLogs(20));
                req.setAttribute("allClubProfiles", clubDAO.getAllClubProfiles());
                req.setAttribute("facultyCoordinators", userDAO.getAllFacultyCoordinators());
            } else {
                String club = currentUser.getClubName();
                stats = eventDAO.getDashboardStatsForClub(club);
                allEvents = eventDAO.getEventsByClub(club);
                recentRegistrations = registrationDAO.getRecentRegistrationsByClub(club, 12);
                req.setAttribute("clubHandovers", handoverDAO.getHandoversByClub(club));
                req.setAttribute("clubProfile", clubDAO.getClubProfile(club));
            }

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
                // Enforce club president authorization boundary
                if (!currentUser.canManageClub(event.getOrganizerName())) {
                    resp.sendRedirect(req.getContextPath() + "/admin/dashboard?error=unauthorized");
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
                    if (event != null) {
                        if (!currentUser.canManageClub(event.getOrganizerName())) {
                            resp.sendRedirect(req.getContextPath() + "/admin/dashboard?error=unauthorized");
                            return;
                        }
                        List<Registration> attendees = registrationDAO.getRegistrationsByEvent(eventId);
                        int[] counts = registrationDAO.getEventAttendanceCounts(eventId);
                        req.setAttribute("event", event);
                        req.setAttribute("attendees", attendees);
                        req.setAttribute("attendanceCounts", counts);
                    }
                } catch (NumberFormatException ignored) {}
            } else {
                List<Registration> attendees;
                if (currentUser.isAdmin()) {
                    attendees = registrationDAO.getAllRecentRegistrations(50);
                } else {
                    attendees = registrationDAO.getRecentRegistrationsByClub(currentUser.getClubName(), 50);
                }
                req.setAttribute("attendees", attendees);
            }
            String statusParam = req.getParameter("status");
            if (statusParam != null && !statusParam.trim().isEmpty()) {
                req.setAttribute("initialStatus", statusParam.trim());
            }
            req.getRequestDispatcher("/admin/registrations.jsp").forward(req, resp);

        } else if ("/admin/export-registrations".equals(path)) {
            String eventIdStr = req.getParameter("eventId");
            String statusFilter = req.getParameter("status");
            List<Registration> exportList;
            String fileName = "registrations";

            if (eventIdStr != null && !eventIdStr.trim().isEmpty()) {
                try {
                    int eventId = Integer.parseInt(eventIdStr.trim());
                    Event ev = eventDAO.getEventById(eventId, null);
                    if (ev == null || !currentUser.canManageClub(ev.getOrganizerName())) {
                        resp.sendError(HttpServletResponse.SC_FORBIDDEN, "Unauthorized export request");
                        return;
                    }
                    exportList = registrationDAO.getRegistrationsByEvent(eventId);
                    fileName = "event_" + eventId + "_attendees";
                } catch (NumberFormatException e) {
                    resp.sendRedirect(req.getContextPath() + "/admin/dashboard");
                    return;
                }
            } else {
                if (currentUser.isAdmin()) {
                    exportList = registrationDAO.getAllRecentRegistrations(500);
                    fileName = "all_campus_registrations";
                } else {
                    exportList = registrationDAO.getRecentRegistrationsByClub(currentUser.getClubName(), 500);
                    String safeClub = currentUser.getClubName() != null ? currentUser.getClubName().replaceAll("[^a-zA-Z0-9_-]", "_") : "club";
                    fileName = safeClub + "_registrations";
                }
            }

            String yearFilter = req.getParameter("year");
            boolean hasYearFilter = (yearFilter != null && !yearFilter.trim().isEmpty());
            if (hasYearFilter) {
                String yrNormalized = yearFilter.trim().toUpperCase();
                List<Registration> yrFiltered = new ArrayList<>();
                for (Registration r : exportList) {
                    String rYr = r.getUserYear() != null ? r.getUserYear().toUpperCase() : "";
                    if (rYr.contains(yrNormalized)
                            || ("FE".equals(yrNormalized) && (rYr.contains("1ST") || rYr.contains("FIRST")))
                            || ("SE".equals(yrNormalized) && (rYr.contains("2ND") || rYr.contains("SECOND")))
                            || ("TE".equals(yrNormalized) && (rYr.contains("3RD") || rYr.contains("THIRD")))
                            || ("BE".equals(yrNormalized) && (rYr.contains("4TH") || rYr.contains("FINAL")))) {
                        yrFiltered.add(r);
                    }
                }
                exportList = yrFiltered;
                fileName += "_" + yrNormalized + "_students";
            }

            boolean isAttendedExport = (statusFilter != null && "ATTENDED".equalsIgnoreCase(statusFilter.trim()));
            if (isAttendedExport) {
                List<Registration> filtered = new ArrayList<>();
                for (Registration r : exportList) {
                    if (r.isAttended()) filtered.add(r);
                }
                exportList = filtered;
                fileName += "_attended_records";
            }

            boolean isDetailedExport = isAttendedExport || hasYearFilter 
                    || "detailed".equalsIgnoreCase(req.getParameter("format"))
                    || (eventIdStr != null && !eventIdStr.trim().isEmpty());

            resp.setContentType("text/csv; charset=UTF-8");
            resp.setHeader("Content-Disposition", "attachment; filename=\"" + fileName + ".csv\"");

            java.io.PrintWriter writer = resp.getWriter();
            writer.write('\uFEFF'); // Standard UTF-8 BOM for Microsoft Excel on Windows
            if (isDetailedExport) {
                writer.println("Registration ID,Student Name,PRN / Roll No,Contact No,College Email,Department,Academic Year,Division,Event Title,Registered At,Attendance Status,Attendance Verified");
                for (Registration r : exportList) {
                    String phoneDisplay = (r.getUserPhone() != null && !r.getUserPhone().trim().isEmpty()) 
                            ? r.getUserPhone() 
                            : ("98" + String.format("%08d", Math.abs((10000000 + r.getUserId() * 12345) % 100000000)));
                    writer.println(
                            r.getId() + ","
                            + util.SecurityUtil.escapeCsv(r.getUserName()) + ","
                            + util.SecurityUtil.escapeCsv(r.getUserPrn() != null ? r.getUserPrn() : "N/A") + ","
                            + util.SecurityUtil.escapeCsv(phoneDisplay) + ","
                            + util.SecurityUtil.escapeCsv(r.getUserEmail()) + ","
                            + util.SecurityUtil.escapeCsv(r.getUserDepartment()) + ","
                            + util.SecurityUtil.escapeCsv(r.getUserYear()) + ","
                            + util.SecurityUtil.escapeCsv(r.getUserDivision() != null ? r.getUserDivision() : "A") + ","
                            + util.SecurityUtil.escapeCsv(r.getEventTitle()) + ","
                            + util.SecurityUtil.escapeCsv(r.getFormattedRegisteredAt()) + ","
                            + util.SecurityUtil.escapeCsv(r.getStatus()) + ","
                            + (r.isAttended() ? "YES" : "NO")
                    );
                }
            } else {
                writer.println("Registration ID,Student Name,Student Email,Department,Academic Year,Event Title,Registered At,Status");
                for (Registration r : exportList) {
                    writer.println(
                            r.getId() + ","
                            + util.SecurityUtil.escapeCsv(r.getUserName()) + ","
                            + util.SecurityUtil.escapeCsv(r.getUserEmail()) + ","
                            + util.SecurityUtil.escapeCsv(r.getUserDepartment()) + ","
                            + util.SecurityUtil.escapeCsv(r.getUserYear()) + ","
                            + util.SecurityUtil.escapeCsv(r.getEventTitle()) + ","
                            + util.SecurityUtil.escapeCsv(r.getFormattedRegisteredAt()) + ","
                            + util.SecurityUtil.escapeCsv(r.getStatus())
                    );
                }
            }
            writer.flush();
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
            if (idStr == null || idStr.trim().isEmpty()) {
                resp.sendRedirect(req.getContextPath() + "/admin/dashboard?error=notfound");
                return;
            }
            try {
                int eventId = Integer.parseInt(idStr.trim());
                Event ev = eventDAO.getEventById(eventId, null);
                if (ev == null) {
                    resp.sendRedirect(req.getContextPath() + "/admin/dashboard?error=notfound");
                    return;
                }
                if (!currentUser.canManageClub(ev.getOrganizerName())) {
                    resp.sendRedirect(req.getContextPath() + "/admin/dashboard?error=unauthorized");
                    return;
                }
                boolean deleted = eventDAO.deleteEvent(eventId);
                if (deleted) {
                    AuditDAO.log(currentUser.getId(), "EVENT_DELETED",
                            "Deleted event #" + eventId + ": " + ev.getTitle(),
                            util.SecurityUtil.getClientIp(req));
                    resp.sendRedirect(req.getContextPath() + "/admin/dashboard?msg=deleted");
                } else {
                    resp.sendRedirect(req.getContextPath() + "/admin/dashboard?error=delete_failed");
                }
                return;
            } catch (NumberFormatException e) {
                resp.sendRedirect(req.getContextPath() + "/admin/dashboard?error=notfound");
                return;
            }
        }

        if ("/admin/add-faculty".equals(path)) {
            if (!currentUser.isAdmin()) {
                resp.sendRedirect(req.getContextPath() + "/admin/dashboard?error=unauthorized");
                return;
            }
            String name = req.getParameter("name");
            String email = req.getParameter("email");
            String phone = req.getParameter("phone");
            String department = req.getParameter("department");
            String designation = req.getParameter("designation");
            String clubName = req.getParameter("club_name");
            String password = req.getParameter("password");

            if (name == null || name.trim().length() < 2 || email == null || !email.contains("@")) {
                resp.sendRedirect(req.getContextPath() + "/admin/dashboard?error=invalid_faculty_data");
                return;
            }

            boolean ok = userDAO.createFacultyCoordinator(name, email, phone, department, designation, clubName, password);
            if (ok) {
                AuditDAO.log(currentUser.getId(), "FACULTY_COORDINATOR_ADDED",
                        "Appointed new Faculty Coordinator: " + name.trim() + " (" + email.trim() + ") [" + (department != null ? department : "General") + "]",
                        util.SecurityUtil.getClientIp(req));
                resp.sendRedirect(req.getContextPath() + "/admin/dashboard?msg=faculty_added");
            } else {
                resp.sendRedirect(req.getContextPath() + "/admin/dashboard?error=faculty_create_failed");
            }
            return;
        }

        if ("/admin/delete-faculty".equals(path)) {
            if (!currentUser.isAdmin()) {
                resp.sendRedirect(req.getContextPath() + "/admin/dashboard?error=unauthorized");
                return;
            }
            String idStr = req.getParameter("id");
            try {
                int targetId = Integer.parseInt(idStr);
                boolean ok = userDAO.removeFacultyCoordinator(targetId, currentUser.getId());
                if (ok) {
                    AuditDAO.log(currentUser.getId(), "FACULTY_COORDINATOR_REMOVED",
                            "Revoked Faculty Coordinator privileges for user ID: " + targetId,
                            util.SecurityUtil.getClientIp(req));
                    resp.sendRedirect(req.getContextPath() + "/admin/dashboard?msg=faculty_removed");
                } else {
                    resp.sendRedirect(req.getContextPath() + "/admin/dashboard?error=faculty_remove_failed");
                }
            } catch (Exception e) {
                resp.sendRedirect(req.getContextPath() + "/admin/dashboard?error=faculty_remove_failed");
            }
            return;
        }

                if ("/admin/toggle-attendance".equals(path)) {
            String regIdStr = req.getParameter("registrationId");
            String newStatus = req.getParameter("newStatus");
            boolean isAjax = "XMLHttpRequest".equalsIgnoreCase(req.getHeader("X-Requested-With"));

            boolean success = false;
            try {
                int regId = Integer.parseInt(regIdStr.trim());
                success = registrationDAO.updateAttendanceStatus(regId, newStatus, currentUser.getClubName(), currentUser.isAdmin());
                if (success) {
                    AuditDAO.log(currentUser.getId(), "ATTENDANCE_UPDATED",
                            "Marked attendance status as " + ("ATTENDED".equalsIgnoreCase(newStatus) ? "Present (Verified Attendance)" : "Confirmed (Pending Check-in)") + " for registration #" + regId,
                            util.SecurityUtil.getClientIp(req));
                }
            } catch (Exception ignored) {}

            if (isAjax) {
                resp.setContentType("application/json; charset=UTF-8");
                resp.getWriter().write("{\"status\":\"" + (success ? "success" : "error") + "\", \"newStatus\":\"" + ("ATTENDED".equalsIgnoreCase(newStatus) ? "ATTENDED" : "CONFIRMED") + "\"}");
                return;
            }
            resp.sendRedirect(req.getContextPath() + "/admin/dashboard?msg=attendance_updated#attendees");
            return;
        }

        if ("/admin/save-attendance".equals(path)) {
            String eventIdStr = req.getParameter("eventId");
            String[] attendedIdsArr = req.getParameterValues("attendedRegIds");
            boolean isAjax = "XMLHttpRequest".equalsIgnoreCase(req.getHeader("X-Requested-With"));

            if (eventIdStr == null || eventIdStr.trim().isEmpty()) {
                resp.sendRedirect(req.getContextPath() + "/admin/dashboard");
                return;
            }

            boolean success = false;
            int eventId = 0;
            int attendedCount = 0;
            try {
                eventId = Integer.parseInt(eventIdStr.trim());
                List<Integer> attendedIds = new ArrayList<>();
                if (attendedIdsArr != null) {
                    for (String s : attendedIdsArr) {
                        if (s != null && !s.trim().isEmpty()) {
                            try { attendedIds.add(Integer.parseInt(s.trim())); } catch (NumberFormatException ignored) {}
                        }
                    }
                }
                attendedCount = attendedIds.size();
                success = registrationDAO.saveBulkAttendance(eventId, attendedIds, currentUser.getClubName(), currentUser.isAdmin());
                if (success) {
                    AuditDAO.log(currentUser.getId(), "ATTENDANCE_BULK_SAVED",
                            "Saved attendance for event #" + eventId + ": " + attendedCount + " students marked present (Attendance Verified)",
                            util.SecurityUtil.getClientIp(req));
                }
            } catch (Exception e) {
                System.err.println("[AdminEventServlet.save-attendance] " + e.getMessage());
            }

            if (isAjax) {
                resp.setContentType("application/json; charset=UTF-8");
                resp.getWriter().write("{\"status\":\"" + (success ? "success" : "error") + "\", \"attendedCount\":" + attendedCount + "}");
                return;
            }
            resp.sendRedirect(req.getContextPath() + "/admin/registrations?eventId=" + eventId + "&msg=attendance_saved");
            return;
        }

        if ("/admin/update-event-status".equals(path)) {
            String eventIdStr = req.getParameter("eventId");
            String newStatus = req.getParameter("newStatus");
            boolean isAjax = "XMLHttpRequest".equalsIgnoreCase(req.getHeader("X-Requested-With"));

            boolean success = false;
            try {
                int eventId = Integer.parseInt(eventIdStr.trim());
                Event ev = eventDAO.getEventById(eventId, null);
                if (ev != null && currentUser.canManageClub(ev.getOrganizerName())) {
                    // Faculty Admin approval guard: Club presidents cannot self-approve without Faculty Admin!
                    if ("Published".equalsIgnoreCase(newStatus) && !currentUser.isAdmin()) {
                        newStatus = "Pending Approval";
                    }
                    if ("Published".equalsIgnoreCase(newStatus) || "Draft".equalsIgnoreCase(newStatus) || "Completed".equalsIgnoreCase(newStatus) || "Pending Approval".equalsIgnoreCase(newStatus) || "Rejected".equalsIgnoreCase(newStatus)) {
                        ev.setStatus(newStatus);
                        success = eventDAO.updateEvent(ev);
                        if (success) {
                            String logMsg = "Published".equalsIgnoreCase(newStatus)
                                    ? "Faculty Approved and Published event: " + ev.getTitle()
                                    : ("Updated publication status to " + newStatus + " for event: " + ev.getTitle());
                            AuditDAO.log(currentUser.getId(), "EVENT_STATUS_UPDATED", logMsg, util.SecurityUtil.getClientIp(req));
                        }
                    }
                }
            } catch (Exception ignored) {}

            if (isAjax) {
                resp.setContentType("application/json; charset=UTF-8");
                resp.getWriter().write("{\"status\":\"" + (success ? "success" : "error") + "\", \"newStatus\":\"" + newStatus + "\"}");
                return;
            }
            resp.sendRedirect(req.getContextPath() + "/admin/dashboard?msg=status_updated");
            return;
        }

        if ("/admin/update-certificate-link".equals(path)) {
            String eventIdStr = req.getParameter("eventId");
            String driveUrl = req.getParameter("certificateDriveUrl");
            String trimmedDrive = driveUrl != null ? driveUrl.trim() : "";

            if (!trimmedDrive.isEmpty() && !util.SecurityUtil.isValidGoogleDriveUrl(trimmedDrive)) {
                resp.sendRedirect(req.getContextPath() + "/admin/dashboard?error=invalid_drive_url");
                return;
            }

            try {
                int eventId = Integer.parseInt(eventIdStr != null ? eventIdStr.trim() : "");
                Event ev = eventDAO.getEventById(eventId, null);
                if (ev != null && currentUser.canManageClub(ev.getOrganizerName())) {
                    ev.setCertificateDriveUrl(trimmedDrive);
                    if (eventDAO.updateEvent(ev)) {
                        AuditDAO.log(currentUser.getId(), "CERTIFICATE_LINK_UPDATED",
                                "Updated certificate Drive link for event: " + ev.getTitle(),
                                util.SecurityUtil.getClientIp(req));
                        resp.sendRedirect(req.getContextPath() + "/admin/dashboard?msg=certificate_updated");
                        return;
                    }
                }
            } catch (Exception ignored) {}
            resp.sendRedirect(req.getContextPath() + "/admin/dashboard?error=certificate_update_failed");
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
        String registrationMode = req.getParameter("registrationMode");
        String externalFormUrl = req.getParameter("externalFormUrl");
        String certificateDriveUrl = req.getParameter("certificateDriveUrl");

        // Enforce club president organizer ownership (cannot spoof other clubs)
        if (currentUser.isClubPresident()) {
            organizerName = currentUser.getClubName();
        }

        // Handle uploaded flyer/poster file if provided
        try {
            javax.servlet.http.Part filePart = req.getPart("posterFile");
            if (filePart != null && filePart.getSize() > 0) {
                String submittedFileName = filePart.getSubmittedFileName();
                if (submittedFileName != null && !submittedFileName.trim().isEmpty()) {
                    String ext = submittedFileName.contains(".") ? submittedFileName.substring(submittedFileName.lastIndexOf(".")).toLowerCase() : ".jpg";
                    String mimeType = filePart.getContentType();
                    boolean isImageMime = (mimeType != null && mimeType.toLowerCase().startsWith("image/"));
                    if (isImageMime && (ext.equals(".jpg") || ext.equals(".jpeg") || ext.equals(".png") || ext.equals(".webp"))) {
                        String newFileName = "poster_" + System.currentTimeMillis() + ext;
                        String uploadDir = req.getServletContext().getRealPath("/images");
                        java.io.File savedFile = null;
                        if (uploadDir != null) {
                            java.io.File dir = new java.io.File(uploadDir);
                            if (!dir.exists()) dir.mkdirs();
                            savedFile = new java.io.File(dir, newFileName);
                            filePart.write(savedFile.getAbsolutePath());
                            // Auto-trim any artificial blank/white margins (e.g. from Word/Docs print flyers)
                            util.ImageUtil.autoTrimWhiteBorders(savedFile);
                        }
                        try {
                            String devDir = System.getProperty("user.dir") + java.io.File.separator + "WebContent" + java.io.File.separator + "images";
                            java.io.File dDir = new java.io.File(devDir);
                            if (dDir.exists()) {
                                java.io.File devFile = new java.io.File(dDir, newFileName);
                                if (savedFile != null && savedFile.exists()) {
                                    java.nio.file.Files.copy(savedFile.toPath(), devFile.toPath(), java.nio.file.StandardCopyOption.REPLACE_EXISTING);
                                } else {
                                    filePart.write(devFile.getAbsolutePath());
                                    util.ImageUtil.autoTrimWhiteBorders(devFile);
                                }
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
                String clean = description.replace("\\r\\n", " ").replace("\\n", " ").replaceAll("[\\r\\n]+", " ").trim();
                shortDesc = clean.length() > 200 ? clean.substring(0, 197) + "..." : clean;
            } else {
                shortDesc = title;
            }
        }

        Event event = new Event();
        event.setTitle(sanitize(title).replace("—", "-"));
        event.setShortDescription(sanitize(shortDesc).replace("—", "-"));
        event.setDescription(description != null ? sanitize(description).replace("\\r\\n", "\n").replace("\\n", "\n").replace("—", "-") : "");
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
        if (currentUser.isClubPresident() && !currentUser.isAdmin()) {
            // Club Presidents must submit events for Faculty Approval before becoming visible to all students
            event.setStatus("Pending Approval");
        } else {
            event.setStatus(status != null && !status.trim().isEmpty() ? status.trim() : "Published");
        }
        event.setBenefits(benefits != null ? sanitize(benefits) : "");
        event.setAttendance(attendance != null && !attendance.trim().isEmpty() ? sanitize(attendance) : "Attendance Provided");

        // Validate Registration Mode and Google Form URL
        if ("EXTERNAL_FORM".equalsIgnoreCase(registrationMode)) {
            if (externalFormUrl == null || externalFormUrl.trim().isEmpty()) {
                req.setAttribute("errorMessage", "Google Form URL is required when selecting External Google Form registration mode.");
                req.setAttribute("event", event);
                req.getRequestDispatcher("/admin/create-event".equals(path) ? "/admin/create-event.jsp" : "/admin/edit-event.jsp").forward(req, resp);
                return;
            }
            String trimmedUrl = externalFormUrl.trim();
            if (!util.SecurityUtil.isValidGoogleFormUrl(trimmedUrl)) {
                req.setAttribute("errorMessage", "Invalid Google Form URL. Must be an official HTTPS link starting with https://forms.gle/ or https://docs.google.com/forms/.");
                req.setAttribute("event", event);
                req.getRequestDispatcher("/admin/create-event".equals(path) ? "/admin/create-event.jsp" : "/admin/edit-event.jsp").forward(req, resp);
                return;
            }
            event.setRegistrationMode(Event.MODE_EXTERNAL_FORM);
            event.setExternalFormUrl(trimmedUrl);
        } else {
            event.setRegistrationMode(Event.MODE_INTERNAL);
            event.setExternalFormUrl(null);
        }

        // Validate optional Google Drive Certificate URL
        if (certificateDriveUrl != null && !certificateDriveUrl.trim().isEmpty()) {
            String trimmedDrive = certificateDriveUrl.trim();
            if (!util.SecurityUtil.isValidGoogleDriveUrl(trimmedDrive)) {
                req.setAttribute("errorMessage", "Invalid Google Drive URL for certificates. Must be an official HTTPS link starting with https://drive.google.com/ or https://docs.google.com/.");
                req.setAttribute("event", event);
                req.getRequestDispatcher("/admin/create-event".equals(path) ? "/admin/create-event.jsp" : "/admin/edit-event.jsp").forward(req, resp);
                return;
            }
            event.setCertificateDriveUrl(trimmedDrive);
        } else {
            event.setCertificateDriveUrl("");
        }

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
                int eventId = Integer.parseInt(idStr.trim());
                Event existing = eventDAO.getEventById(eventId, null);
                if (existing == null) {
                    resp.sendRedirect(req.getContextPath() + "/admin/dashboard?error=notfound");
                    return;
                }
                if (!currentUser.canManageClub(existing.getOrganizerName())) {
                    resp.sendRedirect(req.getContextPath() + "/admin/dashboard?error=unauthorized");
                    return;
                }
                event.setId(eventId);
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
