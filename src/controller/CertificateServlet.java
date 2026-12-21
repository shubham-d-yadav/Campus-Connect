package controller;

import dao.AuditDAO;
import dao.EventDAO;
import dao.FeedbackDAO;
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

/**
 * CertificateServlet enforces backend authorization before granting access
 * to an event's certificate Google Drive link:
 * 1. Authenticated student session
 * 2. Event exists and is completed
 * 3. Student's attendance status is ATTENDED
 * 4. Student has submitted mandatory event feedback
 * 5. Valid Google Drive certificate link is configured by the organizer
 */
@WebServlet("/certificate")
public class CertificateServlet extends HttpServlet {

    private final EventDAO eventDAO = new EventDAO();
    private final RegistrationDAO registrationDAO = new RegistrationDAO();
    private final FeedbackDAO feedbackDAO = new FeedbackDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        User currentUser = (session != null) ? (User) session.getAttribute("currentUser") : null;

        String eventIdParam = req.getParameter("eventId");
        if (currentUser == null) {
            String redirect = req.getContextPath() + "/my-registrations";
            resp.sendRedirect(req.getContextPath() + "/login?redirect=" + redirect);
            return;
        }

        if (eventIdParam == null || eventIdParam.trim().isEmpty()) {
            resp.sendError(HttpServletResponse.SC_BAD_REQUEST, "Missing eventId parameter.");
            return;
        }

        int eventId;
        try {
            eventId = Integer.parseInt(eventIdParam.trim());
        } catch (NumberFormatException e) {
            resp.sendError(HttpServletResponse.SC_BAD_REQUEST, "Invalid eventId parameter.");
            return;
        }

        Event ev = eventDAO.getEventById(eventId, currentUser.getId());
        if (ev == null) {
            resp.sendError(HttpServletResponse.SC_NOT_FOUND, "Event not found.");
            return;
        }

        if (!"Completed".equalsIgnoreCase(ev.getStatus()) && !ev.isPastEvent()) {
            resp.sendError(HttpServletResponse.SC_FORBIDDEN, "Certificates are only available after event completion.");
            return;
        }

        Registration reg = registrationDAO.getRegistration(currentUser.getId(), eventId);
        if (reg == null || !reg.isAttended()) {
            resp.sendError(HttpServletResponse.SC_FORBIDDEN, "Certificates are restricted to students with verified attendance.");
            return;
        }

        if (!feedbackDAO.hasSubmittedFeedback(currentUser.getId(), eventId)) {
            resp.sendError(HttpServletResponse.SC_FORBIDDEN, "Mandatory event feedback must be submitted before accessing certificates.");
            return;
        }

        String driveUrl = ev.getCertificateDriveUrl();
        if (driveUrl == null || driveUrl.isEmpty() || !util.SecurityUtil.isValidGoogleDriveUrl(driveUrl)) {
            resp.sendError(HttpServletResponse.SC_NOT_FOUND, "Certificate Google Drive link has not been published by the organizer yet.");
            return;
        }

        AuditDAO.log(currentUser.getId(), "CERTIFICATE_ACCESSED",
                "Accessed certificate Drive link for event: " + ev.getTitle(),
                util.SecurityUtil.getClientIp(req));

        resp.sendRedirect(driveUrl);
    }
}
