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
import java.security.SecureRandom;
import java.util.concurrent.ConcurrentHashMap;

/**
 * ForgotPasswordServlet handles secure 6-digit OTP recovery for all roles
 * (Students, Club Presidents, and Faculty Super Admins) with dual rate-limiting.
 */
@WebServlet(urlPatterns = {"/forgot-password"})
public class ForgotPasswordServlet extends HttpServlet {

    private final UserDAO userDAO = new UserDAO();
    private static final SecureRandom SECURE_RANDOM = new SecureRandom();

    // Dual-bucket rate limiting against brute-force recovery: key -> [attemptCount, timestamp]
    private static final ConcurrentHashMap<String, long[]> ipLimits = new ConcurrentHashMap<>();
    private static final ConcurrentHashMap<String, long[]> emailLimits = new ConcurrentHashMap<>();
    private static final int MAX_REQUESTS_PER_WINDOW = 4;
    private static final long WINDOW_MS = 15 * 60 * 1000; // 15 minutes

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        HttpSession session = req.getSession(true);
        SecurityUtil.getOrCreateCsrfToken(session);

        String email = req.getParameter("email");
        if (email == null || email.trim().isEmpty()) {
            email = (String) session.getAttribute("recoveryEmail");
        }
        if (email != null) {
            req.setAttribute("enteredEmail", email.trim().toLowerCase());
            // Simulated OTP is strictly restricted to non-production offline demo mode when SMTP is not configured
            if (!util.DBConnection.isStrictProduction() && !util.EmailService.isSmtpConfigured()) {
                String simulatedOtp = EmailService.getLatestSimulatedOtp(email.trim());
                if (simulatedOtp != null) {
                    req.setAttribute("simulatedOtp", simulatedOtp);
                }
            }
        }

        req.getRequestDispatcher("/forgot-password.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        HttpSession session = req.getSession(true);
        String clientIp = SecurityUtil.getClientIp(req);
        String action = req.getParameter("action");

        // CSRF Verification
        String csrfToken = req.getParameter("csrfToken");
        if (!SecurityUtil.verifyCsrfToken(session, csrfToken)) {
            req.setAttribute("errorMessage", "Security validation expired. Please refresh the page and try again.");
            req.getRequestDispatcher("/forgot-password.jsp").forward(req, resp);
            return;
        }

        long now = System.currentTimeMillis();

        if ("request_otp".equalsIgnoreCase(action)) {
            String email = req.getParameter("email");
            String normalizedEmail = (email != null) ? email.trim().toLowerCase() : "";

            if (normalizedEmail.isEmpty() || !normalizedEmail.contains("@")) {
                req.setAttribute("errorMessage", "Please provide a valid college or registered email address.");
                req.getRequestDispatcher("/forgot-password.jsp").forward(req, resp);
                return;
            }

            // 1. IP Rate Limiting Check
            if (isRateLimited(ipLimits, clientIp, now)) {
                req.setAttribute("errorMessage", "Too many recovery attempts from this network. Please wait a few minutes.");
                req.getRequestDispatcher("/forgot-password.jsp").forward(req, resp);
                return;
            }

            // 2. Email Rate Limiting Check
            if (isRateLimited(emailLimits, normalizedEmail, now)) {
                req.setAttribute("errorMessage", "A recovery code was recently requested for this account. Please wait or check your inbox.");
                req.setAttribute("step", "verify");
                req.setAttribute("enteredEmail", normalizedEmail);
                req.getRequestDispatcher("/forgot-password.jsp").forward(req, resp);
                return;
            }

            User user = userDAO.getUserByEmail(normalizedEmail);
            if (user != null) {
                // Generate 6-digit cryptographic OTP
                String otp = String.format("%06d", SECURE_RANDOM.nextInt(1000000));
                userDAO.savePasswordResetOtp(user.getId(), otp, 15);

                // Dispatch Email / Notification
                EmailService.sendPasswordResetOtp(normalizedEmail, user.getName(), otp, clientIp);
                AuditDAO.log(user.getId(), "OTP_REQUESTED", "Password recovery code requested from IP: " + clientIp, clientIp);

                // Track Rate Limits
                recordAttempt(ipLimits, clientIp, now);
                recordAttempt(emailLimits, normalizedEmail, now);
            } else {
                // Defense against account enumeration: delay slightly and pretend dispatched
                try { Thread.sleep(300); } catch (InterruptedException ignored) {}
                AuditDAO.log(null, "OTP_REQUEST_UNKNOWN", "Password recovery requested for non-existent email: " + normalizedEmail, clientIp);
            }

            session.setAttribute("recoveryEmail", normalizedEmail);
            resp.sendRedirect(req.getContextPath() + "/forgot-password?step=verify&email=" + java.net.URLEncoder.encode(normalizedEmail, "UTF-8") + "&msg=code_sent");

        } else if ("verify_reset".equalsIgnoreCase(action)) {
            String email = req.getParameter("email");
            String otp = req.getParameter("otp");
            String newPassword = req.getParameter("newPassword");
            String confirmPassword = req.getParameter("confirmPassword");
            String normalizedEmail = (email != null) ? email.trim().toLowerCase() : "";

            req.setAttribute("step", "verify");
            req.setAttribute("enteredEmail", normalizedEmail);

            if (normalizedEmail.isEmpty() || otp == null || otp.trim().isEmpty()) {
                req.setAttribute("errorMessage", "Please enter both the registered email and the 6-digit security code.");
                req.getRequestDispatcher("/forgot-password.jsp").forward(req, resp);
                return;
            }

            if (newPassword == null || newPassword.trim().length() < 6) {
                req.setAttribute("errorMessage", "New password must be at least 6 characters in length.");
                req.getRequestDispatcher("/forgot-password.jsp").forward(req, resp);
                return;
            }

            if (!newPassword.equals(confirmPassword)) {
                req.setAttribute("errorMessage", "The passwords entered do not match. Please re-enter.");
                req.getRequestDispatcher("/forgot-password.jsp").forward(req, resp);
                return;
            }

            Integer userId = userDAO.verifyResetOtp(normalizedEmail, otp.trim());
            if (userId != null) {
                String hashedPassword = SecurityUtil.hashPassword(newPassword);
                userDAO.updatePassword(userId, hashedPassword);
                userDAO.markResetOtpUsed(userId);

                AuditDAO.log(userId, "PASSWORD_RESET_SUCCESS", "Password reset successfully completed from IP: " + clientIp, clientIp);
                EmailService.sendSecurityAlert(normalizedEmail, "Password Reset Confirmation", "Your CampusConnect account password has been successfully updated.");

                // Clean session attributes
                session.removeAttribute("recoveryEmail");
                session.invalidate();

                resp.sendRedirect(req.getContextPath() + "/login?msg=pwd_reset_success");
            } else {
                AuditDAO.log(null, "PASSWORD_RESET_FAILED", "Failed recovery code entered for email: " + normalizedEmail, clientIp);
                req.setAttribute("errorMessage", "Invalid, expired, or exhausted recovery code. Please check your code or request a new one.");
                req.getRequestDispatcher("/forgot-password.jsp").forward(req, resp);
            }
        } else {
            resp.sendRedirect(req.getContextPath() + "/forgot-password");
        }
    }

    private boolean isRateLimited(ConcurrentHashMap<String, long[]> map, String key, long now) {
        long[] data = map.get(key);
        if (data == null) return false;
        if (now - data[1] >= WINDOW_MS) {
            map.remove(key);
            return false;
        }
        return data[0] >= MAX_REQUESTS_PER_WINDOW;
    }

    private void recordAttempt(ConcurrentHashMap<String, long[]> map, String key, long now) {
        map.compute(key, (k, v) -> {
            if (v == null || (now - v[1] >= WINDOW_MS)) {
                return new long[]{1, now};
            } else {
                return new long[]{v[0] + 1, now};
            }
        });
    }
}
