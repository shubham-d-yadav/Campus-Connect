package controller;

import dao.AuditDAO;
import dao.EventDAO;
import dao.RegistrationDAO;
import model.Event;
import model.Registration;
import model.User;

import javax.servlet.ServletException;
import javax.servlet.annotation.MultipartConfig;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.util.List;

/**
 * RegistrationServlet manages student registrations, cancellations, and saved events.
 */
@WebServlet(urlPatterns = {"/register-event", "/event/external-register", "/cancel-registration", "/my-registrations", "/saved-events", "/toggle-save"})
@MultipartConfig
public class RegistrationServlet extends HttpServlet {

    private final RegistrationDAO registrationDAO = new RegistrationDAO();
    private final EventDAO eventDAO = new EventDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        User currentUser = (session != null) ? (User) session.getAttribute("currentUser") : null;

        if (currentUser == null) {
            resp.sendRedirect(req.getContextPath() + "/login?redirect=" + req.getRequestURI());
            return;
        }

        String servletPath = req.getServletPath();

        if ("/my-registrations".equals(servletPath)) {
            int page = 1;
            String pStr = req.getParameter("page");
            if (pStr != null) {
                try { page = Integer.parseInt(pStr.trim()); } catch (NumberFormatException ignored) {}
            }
            if (page < 1) page = 1;
            int pageSize = 10;
            int totalRegs = registrationDAO.getUserRegistrationCount(currentUser.getId());
            int totalPages = totalRegs > 0 ? (int) Math.ceil((double) totalRegs / pageSize) : 1;
            if (page > totalPages) page = totalPages;

            List<Registration> list = registrationDAO.getRegistrationsByUser(currentUser.getId(), page, pageSize);
            req.setAttribute("registrations", list);
            req.setAttribute("currentPage", page);
            req.setAttribute("totalPages", totalPages);
            req.setAttribute("totalRegs", totalRegs);
            req.getRequestDispatcher("/my-registrations.jsp").forward(req, resp);
        } else if ("/saved-events".equals(servletPath)) {
            List<Event> savedList = eventDAO.getSavedEventsByUser(currentUser.getId());
            req.setAttribute("savedEvents", savedList);
            req.getRequestDispatcher("/saved-events.jsp").forward(req, resp);
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        User currentUser = (session != null) ? (User) session.getAttribute("currentUser") : null;

        String servletPath = req.getServletPath();
        String eventIdParam = req.getParameter("eventId");

        if (currentUser == null) {
            resp.sendRedirect(req.getContextPath() + "/login" + (eventIdParam != null ? "?redirect=" + req.getContextPath() + "/event-details?id=" + eventIdParam : ""));
            return;
        }

        // Enforce Synchronizer CSRF Token verification on state-changing actions
        if (!util.SecurityUtil.isValidCsrfToken(req)) {
            resp.sendError(HttpServletResponse.SC_FORBIDDEN, "Invalid or missing CSRF token");
            return;
        }

        if (eventIdParam == null || eventIdParam.trim().isEmpty()) {
            resp.sendRedirect(req.getContextPath() + "/dashboard");
            return;
        }

        int eventId;
        try {
            eventId = Integer.parseInt(eventIdParam.trim());
        } catch (NumberFormatException e) {
            resp.sendRedirect(req.getContextPath() + "/dashboard");
            return;
        }

        if ("/register-event".equals(servletPath) || "/event/external-register".equals(servletPath)) {
            Event targetEvent = eventDAO.getEventById(eventId, currentUser.getId());
            if (targetEvent == null || (!"Published".equalsIgnoreCase(targetEvent.getStatus()) && !"Demo".equalsIgnoreCase(targetEvent.getStatus()))) {
                resp.sendRedirect(req.getContextPath() + "/dashboard?error=not_available");
                return;
            }
            if (targetEvent.isExternalForm()) {
                String externalUrl = targetEvent.getExternalFormUrl();
                if (externalUrl != null && util.SecurityUtil.isValidGoogleFormUrl(externalUrl)) {
                    // Record registration in CampusConnect so college organizer and faculty have student record & attendance pass!
                    registrationDAO.registerUser(currentUser.getId(), eventId);
                    AuditDAO.log(currentUser.getId(), "EXTERNAL_FORM_REGISTERED",
                            "Student registered via Google Form for event: " + targetEvent.getTitle(),
                            util.SecurityUtil.getClientIp(req));
                    resp.sendRedirect(externalUrl);
                } else {
                    resp.sendRedirect(req.getContextPath() + "/event-details?id=" + eventId);
                }
                return;
            }
            int result = registrationDAO.registerUser(currentUser.getId(), eventId);
            if (result == 1) {
                // Non-blocking asynchronous dispatch of registration confirmation email
                Registration newReg = registrationDAO.getRegistration(currentUser.getId(), eventId);
                int regId = (newReg != null) ? newReg.getId() : eventId;
                util.EmailService.sendRegistrationConfirmation(currentUser.getEmail(), currentUser.getName(), targetEvent, regId);

                resp.sendRedirect(req.getContextPath() + "/event-details?id=" + eventId + "&status=registered_success");
            } else if (result == 0) {
                resp.sendRedirect(req.getContextPath() + "/event-details?id=" + eventId + "&status=already_registered");
            } else if (result == -1) {
                resp.sendRedirect(req.getContextPath() + "/event-details?id=" + eventId + "&status=event_full");
            } else {
                resp.sendRedirect(req.getContextPath() + "/event-details?id=" + eventId + "&status=error");
            }
        } else if ("/cancel-registration".equals(servletPath)) {
            Event cancelEvent = eventDAO.getEventById(eventId, currentUser.getId());
            Registration existingReg = registrationDAO.getRegistration(currentUser.getId(), eventId);
            if (existingReg != null && (existingReg.isAttended() || (cancelEvent != null && (cancelEvent.isPastEvent() || "Completed".equalsIgnoreCase(cancelEvent.getStatus()))))) {
                resp.sendRedirect(req.getContextPath() + "/my-registrations?error=cannot_cancel_completed");
                return;
            }
            boolean wasCancelled = registrationDAO.cancelRegistration(currentUser.getId(), eventId);
            if (wasCancelled && cancelEvent != null) {
                // Non-blocking asynchronous dispatch of cancellation notice
                util.EmailService.sendRegistrationCancellation(currentUser.getEmail(), currentUser.getName(), cancelEvent);
            }
            String referer = req.getHeader("referer");
            if (referer != null && referer.contains("my-registrations")) {
                resp.sendRedirect(req.getContextPath() + "/my-registrations?status=cancelled");
            } else {
                resp.sendRedirect(req.getContextPath() + "/event-details?id=" + eventId + "&status=cancelled");
            }
        } else if ("/toggle-save".equals(servletPath)) {
            boolean isSavedNow = eventDAO.toggleSaveEvent(currentUser.getId(), eventId);
            String ajax = req.getParameter("ajax");
            if ("true".equalsIgnoreCase(ajax)) {
                resp.setContentType("application/json");
                resp.getWriter().write("{\"saved\":" + isSavedNow + "}");
                return;
            }
            String returnUrl = req.getParameter("returnUrl");
            if (util.SecurityUtil.isSafeRedirect(returnUrl, req.getContextPath())) {
                resp.sendRedirect(returnUrl);
            } else {
                resp.sendRedirect(req.getContextPath() + "/event-details?id=" + eventId);
            }
        }
    }
}
