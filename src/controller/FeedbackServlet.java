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
 * FeedbackServlet handles mandatory post-event feedback submission.
 * Only students whose attendance has been verified (status = ATTENDED)
 * for a completed event may submit feedback to unlock certificate access.
 */
@WebServlet("/submit-feedback")
public class FeedbackServlet extends HttpServlet {

    private final EventDAO eventDAO = new EventDAO();
    private final RegistrationDAO registrationDAO = new RegistrationDAO();
    private final FeedbackDAO feedbackDAO = new FeedbackDAO();

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        User currentUser = (session != null) ? (User) session.getAttribute("currentUser") : null;
        boolean isAjax = "XMLHttpRequest".equalsIgnoreCase(req.getHeader("X-Requested-With"));

        if (currentUser == null) {
            if (isAjax) {
                resp.setStatus(HttpServletResponse.SC_UNAUTHORIZED);
                resp.setContentType("application/json; charset=UTF-8");
                resp.getWriter().write("{\"status\":\"error\",\"message\":\"Authentication required.\"}");
            } else {
                resp.sendRedirect(req.getContextPath() + "/login");
            }
            return;
        }

        if (!util.SecurityUtil.isValidCsrfToken(req)) {
            resp.sendError(HttpServletResponse.SC_FORBIDDEN, "Invalid or missing CSRF token");
            return;
        }

        String eventIdParam = req.getParameter("eventId");
        String ratingParam = req.getParameter("rating");
        String commentsParam = req.getParameter("comments");
        String redirectTarget = req.getParameter("redirect");

        int eventId;
        int rating;
        try {
            eventId = Integer.parseInt(eventIdParam != null ? eventIdParam.trim() : "");
            rating = Integer.parseInt(ratingParam != null ? ratingParam.trim() : "");
        } catch (NumberFormatException e) {
            sendErrorResponse(req, resp, isAjax, redirectTarget, HttpServletResponse.SC_BAD_REQUEST, "invalid_feedback");
            return;
        }

        if (rating < 1 || rating > 5) {
            sendErrorResponse(req, resp, isAjax, redirectTarget, HttpServletResponse.SC_BAD_REQUEST, "invalid_rating");
            return;
        }

        Event ev = eventDAO.getEventById(eventId, currentUser.getId());
        if (ev == null || (!"Completed".equalsIgnoreCase(ev.getStatus()) && !ev.isPastEvent())) {
            sendErrorResponse(req, resp, isAjax, redirectTarget, HttpServletResponse.SC_FORBIDDEN, "event_not_completed");
            return;
        }

        Registration reg = registrationDAO.getRegistration(currentUser.getId(), eventId);
        if (reg == null || !reg.isAttended()) {
            sendErrorResponse(req, resp, isAjax, redirectTarget, HttpServletResponse.SC_FORBIDDEN, "attendance_required");
            return;
        }

        String cleanComments = commentsParam != null ? util.SecurityUtil.sanitize(commentsParam) : "";
        if (cleanComments.length() > 1000) {
            cleanComments = cleanComments.substring(0, 1000);
        }

        int result = feedbackDAO.submitFeedback(currentUser.getId(), eventId, rating, cleanComments);
        if (result == 1) {
            AuditDAO.log(currentUser.getId(), "FEEDBACK_SUBMITTED",
                    "Submitted mandatory feedback (rating " + rating + "/5) for event: " + ev.getTitle(),
                    util.SecurityUtil.getClientIp(req));
        } else if (result < 0) {
            sendErrorResponse(req, resp, isAjax, redirectTarget, HttpServletResponse.SC_INTERNAL_SERVER_ERROR, "feedback_error");
            return;
        }

        String msgCode = (result == 0) ? "feedback_already_submitted" : "feedback_submitted";
        if (isAjax) {
            resp.setContentType("application/json; charset=UTF-8");
            resp.getWriter().write("{\"status\":\"success\",\"code\":\"" + msgCode + "\"}");
            return;
        }

        String safeRedirect = resolveSafeRedirect(req, redirectTarget, eventId);
        String sep = safeRedirect.contains("?") ? "&" : "?";
        resp.sendRedirect(safeRedirect + sep + "msg=" + msgCode);
    }

    private void sendErrorResponse(HttpServletRequest req, HttpServletResponse resp, boolean isAjax,
                                   String redirectTarget, int httpCode, String errorCode) throws IOException {
        if (isAjax) {
            resp.setStatus(httpCode);
            resp.setContentType("application/json; charset=UTF-8");
            resp.getWriter().write("{\"status\":\"error\",\"code\":\"" + errorCode + "\"}");
            return;
        }
        String safeRedirect = resolveSafeRedirect(req, redirectTarget, 0);
        String sep = safeRedirect.contains("?") ? "&" : "?";
        resp.sendRedirect(safeRedirect + sep + "error=" + errorCode);
    }

    private String resolveSafeRedirect(HttpServletRequest req, String redirectTarget, int eventId) {
        String cp = req.getContextPath();
        if ("event-details".equalsIgnoreCase(redirectTarget) && eventId > 0) {
            return cp + "/event-details?id=" + eventId;
        }
        return cp + "/my-registrations";
    }
}
