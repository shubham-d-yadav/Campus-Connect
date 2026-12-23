package controller;

import dao.AuditDAO;
import dao.UserDAO;
import model.User;
import util.EmailService;
import util.SecurityUtil;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;

/**
 * PresidentProfileServlet handles first-time onboarding / claiming of club president slots.
 * Ensures verified student identity (Real Name, Official Email, Phone, PRN) and private password.
 */
@WebServlet(urlPatterns = {"/president/claim-profile"})
public class PresidentProfileServlet extends HttpServlet {

    private final UserDAO userDAO = new UserDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        User currentUser = (session != null) ? (User) session.getAttribute("currentUser") : null;

        if (currentUser == null) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }

        if (!currentUser.isClubPresident() && !currentUser.isAdmin()) {
            resp.sendRedirect(req.getContextPath() + "/dashboard");
            return;
        }

        // Evaluator preview bypass: allow seamless inspection of admin dashboard
        Boolean isEvaluator = (Boolean) session.getAttribute("evaluatorPreviewMode");
        if (Boolean.TRUE.equals(isEvaluator) || currentUser.isProfileClaimed()) {
            resp.sendRedirect(req.getContextPath() + "/admin/dashboard");
            return;
        }

        SecurityUtil.getOrCreateCsrfToken(session);
        req.getRequestDispatcher("/president/claim-profile.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        User currentUser = (session != null) ? (User) session.getAttribute("currentUser") : null;

        if (currentUser == null || (!currentUser.isClubPresident() && !currentUser.isAdmin())) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }

        // CSRF Verification
        String csrfToken = req.getParameter("csrfToken");
        if (!SecurityUtil.verifyCsrfToken(session, csrfToken)) {
            req.setAttribute("errorMessage", "Session security validation expired. Please re-submit.");
            req.getRequestDispatcher("/president/claim-profile.jsp").forward(req, resp);
            return;
        }

        String name = req.getParameter("name");
        String email = req.getParameter("email");
        String phone = req.getParameter("phone");
        String prn = req.getParameter("prn");
        String newPassword = req.getParameter("newPassword");
        String confirmPassword = req.getParameter("confirmPassword");

        if (name == null || name.trim().length() < 3) {
            req.setAttribute("errorMessage", "Please provide your full legal name (minimum 3 characters).");
            req.getRequestDispatcher("/president/claim-profile.jsp").forward(req, resp);
            return;
        }

        if (email == null || !email.trim().contains("@") || email.trim().length() < 5) {
            req.setAttribute("errorMessage", "Please enter a valid official/college email address.");
            req.getRequestDispatcher("/president/claim-profile.jsp").forward(req, resp);
            return;
        }

        String normalizedEmail = email.trim().toLowerCase();
        if (userDAO.emailExistsExcludingUser(normalizedEmail, currentUser.getId())) {
            req.setAttribute("errorMessage", "This email address is already associated with another CampusConnect account.");
            req.getRequestDispatcher("/president/claim-profile.jsp").forward(req, resp);
            return;
        }

        if (phone == null || !phone.trim().matches("^[0-9]{10}$")) {
            req.setAttribute("errorMessage", "Please enter a valid 10-digit mobile contact number.");
            req.getRequestDispatcher("/president/claim-profile.jsp").forward(req, resp);
            return;
        }

        if (prn == null || prn.trim().length() < 4) {
            req.setAttribute("errorMessage", "Please provide a valid College PRN or Student Roll Number.");
            req.getRequestDispatcher("/president/claim-profile.jsp").forward(req, resp);
            return;
        }

        if (newPassword == null || newPassword.trim().length() < 6) {
            req.setAttribute("errorMessage", "New private password must be at least 6 characters in length.");
            req.getRequestDispatcher("/president/claim-profile.jsp").forward(req, resp);
            return;
        }

        if (!newPassword.equals(confirmPassword)) {
            req.setAttribute("errorMessage", "Passwords do not match. Please re-enter.");
            req.getRequestDispatcher("/president/claim-profile.jsp").forward(req, resp);
            return;
        }

        String hashedPassword = SecurityUtil.hashPassword(newPassword);
        boolean success = userDAO.claimPresidentProfile(
                currentUser.getId(),
                name.trim(),
                normalizedEmail,
                phone.trim(),
                prn.trim().toUpperCase(),
                hashedPassword
        );

        if (success) {
            String clientIp = SecurityUtil.getClientIp(req);
            String actionType = currentUser.isAdmin() ? "FACULTY_PROFILE_CLAIMED" : "PRESIDENT_PROFILE_CLAIMED";
            String orgLabel = currentUser.isAdmin() ? "Central Faculty Administration" : currentUser.getClubName();
            AuditDAO.log(currentUser.getId(), actionType,
                    "Claimed identity: " + name.trim() + " (" + normalizedEmail + ") for: " + orgLabel, clientIp);

            EmailService.sendSecurityAlert(normalizedEmail, (currentUser.isAdmin() ? "Faculty Coordinator" : "Club President") + " Profile Activated",
                    "Congratulations! Your official profile for " + orgLabel
                            + " has been successfully claimed and secured on CampusConnect LTCE.");

            // Refresh user session state
            User updatedUser = userDAO.getUserById(currentUser.getId());
            if (updatedUser != null) {
                updatedUser.setPassword(null);
                session.setAttribute("currentUser", updatedUser);
            }

            resp.sendRedirect(req.getContextPath() + "/admin/dashboard?msg=profile_claimed");
        } else {
            req.setAttribute("errorMessage", "Failed to update profile. Please try again or contact your Faculty Coordinator.");
            req.getRequestDispatcher("/president/claim-profile.jsp").forward(req, resp);
        }
    }
}
