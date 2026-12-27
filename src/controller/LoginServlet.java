package controller;

import dao.UserDAO;
import model.User;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;

/**
 * LoginServlet handles student and admin login/logout operations.
 */
@WebServlet(urlPatterns = {"/login", "/logout"})
public class LoginServlet extends HttpServlet {

    private final UserDAO userDAO = new UserDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String servletPath = req.getServletPath();

        if ("/logout".equals(servletPath)) {
            HttpSession session = req.getSession(false);
            if (session != null) {
                User loggedOutUser = (User) session.getAttribute("currentUser");
                if (loggedOutUser != null) {
                    dao.AuditDAO.log(loggedOutUser.getId(), "LOGOUT", "User signed out", util.SecurityUtil.getClientIp(req));
                }
                session.invalidate();
            }
            util.SharedSessionStore.invalidate(req, resp);
            javax.servlet.http.Cookie cookie = new javax.servlet.http.Cookie("JSESSIONID", "");
            cookie.setPath(req.getContextPath().isEmpty() ? "/" : req.getContextPath());
            cookie.setMaxAge(0);
            cookie.setHttpOnly(true);
            resp.addCookie(cookie);
            resp.sendRedirect(req.getContextPath() + "/login?msg=logged_out");
            return;
        }

        // Initialize session and CSRF token for login form
        util.SecurityUtil.getOrCreateCsrfToken(req.getSession(true));

        // If already logged in, redirect to appropriate home
        HttpSession session = req.getSession(false);
        if (session != null && session.getAttribute("currentUser") != null) {
            User user = (User) session.getAttribute("currentUser");
            if (user.isAdmin() || user.isClubPresident()) {
                if (user.isProfileClaimed()) {
                    resp.sendRedirect(req.getContextPath() + "/admin/dashboard");
                } else {
                    resp.sendRedirect(req.getContextPath() + "/president/claim-profile");
                }
            } else {
                resp.sendRedirect(req.getContextPath() + "/dashboard");
            }
            return;
        }

        req.getRequestDispatcher("/login.jsp").forward(req, resp);
    }

    // Campus-NAT friendly multi-tier rate limiting (bounded cooldown, no indefinite lockout)
    private static final util.RateLimiter ipLimiter = new util.RateLimiter();
    private static final util.RateLimiter ipEmailLimiter = new util.RateLimiter();
    private static final util.RateLimiter emailLimiter = new util.RateLimiter();
    private static final int MAX_IP_ATTEMPTS = 40;
    private static final int MAX_IP_EMAIL_ATTEMPTS = 5;
    private static final int MAX_EMAIL_ATTEMPTS = 15;
    private static final long IP_WINDOW_MS = 5 * 60 * 1000L;
    private static final long PAIR_WINDOW_MS = 3 * 60 * 1000L;
    private static final long EMAIL_WINDOW_MS = 5 * 60 * 1000L;

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        if (!util.SecurityUtil.isValidCsrfToken(req)) {
            resp.sendError(HttpServletResponse.SC_FORBIDDEN, "Invalid or missing CSRF token.");
            return;
        }

        String clientIp = util.SecurityUtil.getClientIp(req);

        // 1. Check IP rate limit (campus-NAT threshold)
        if (ipLimiter.isBlocked(clientIp, MAX_IP_ATTEMPTS, IP_WINDOW_MS)) {
            long remainingSec = ipLimiter.remainingSeconds(clientIp, IP_WINDOW_MS);
            req.setAttribute("errorMessage", "Too many failed login attempts from this network. Please wait " + remainingSec + " seconds before trying again.");
            req.getRequestDispatcher("/login.jsp").forward(req, resp);
            return;
        }

        String email = req.getParameter("email");
        String password = req.getParameter("password");
        String redirectUrl = req.getParameter("redirect");
        String normalizedEmail = email != null ? email.trim().toLowerCase() : "";
        String ipEmailKey = clientIp + "|" + normalizedEmail;

        // 2. Check (IP + Email) and bounded global Email rate limits
        if (!normalizedEmail.isEmpty()) {
            if (ipEmailLimiter.isBlocked(ipEmailKey, MAX_IP_EMAIL_ATTEMPTS, PAIR_WINDOW_MS)) {
                long remainingSec = ipEmailLimiter.remainingSeconds(ipEmailKey, PAIR_WINDOW_MS);
                req.setAttribute("errorMessage", "Too many failed login attempts for this account from your network. Please wait " + remainingSec + " seconds.");
                req.getRequestDispatcher("/login.jsp").forward(req, resp);
                return;
            }
            if (emailLimiter.isBlocked(normalizedEmail, MAX_EMAIL_ATTEMPTS, EMAIL_WINDOW_MS)) {
                long remainingSec = emailLimiter.remainingSeconds(normalizedEmail, EMAIL_WINDOW_MS);
                req.setAttribute("errorMessage", "This account is temporarily protected due to multiple failed login attempts. Please wait " + remainingSec + " seconds.");
                req.getRequestDispatcher("/login.jsp").forward(req, resp);
                return;
            }
        }

        // Validate essentials
        if (normalizedEmail.isEmpty() || password == null || password.trim().isEmpty()) {
            req.setAttribute("errorMessage", "Please provide both email address and password.");
            req.setAttribute("enteredEmail", util.SecurityUtil.escapeHtml(normalizedEmail));
            req.getRequestDispatcher("/login.jsp").forward(req, resp);
            return;
        }

        User user = userDAO.authenticate(normalizedEmail, password);

        if (user != null) {
            if (!user.isEmailVerified()) {
                dao.AuditDAO.log(user.getId(), "LOGIN_BLOCKED_UNVERIFIED", "Blocked login for unverified email", clientIp);
                req.setAttribute("errorMessage", "Please verify your email address using the link sent to your inbox before signing in.");
                req.setAttribute("enteredEmail", util.SecurityUtil.escapeHtml(normalizedEmail));
                req.getRequestDispatcher("/login.jsp").forward(req, resp);
                return;
            }
            if (user.isMustResetPassword()) {
                dao.AuditDAO.log(user.getId(), "LOGIN_BLOCKED_RESET_REQUIRED", "Blocked login for legacy password reset", clientIp);
                req.setAttribute("errorMessage", "A password reset is required for your account. Please use Forgot Password to set a new password.");
                req.setAttribute("enteredEmail", util.SecurityUtil.escapeHtml(normalizedEmail));
                req.getRequestDispatcher("/login.jsp").forward(req, resp);
                return;
            }

            // Reset failed counters on successful login
            ipEmailLimiter.reset(ipEmailKey);
            if (!normalizedEmail.isEmpty()) {
                emailLimiter.reset(normalizedEmail);
            }

            // Session Fixation Defense: Invalidate previous session and generate fresh ID
            HttpSession oldSession = req.getSession(false);
            if (oldSession != null) {
                oldSession.invalidate();
            }
            HttpSession session = req.getSession(true);
            user.setPassword(null); // Never retain password hash in in-memory session
            session.setAttribute("currentUser", user);
            session.setAttribute("sessionVersion", user.getSessionVersion());
            String csrf = util.SecurityUtil.getOrCreateCsrfToken(session);
            util.SharedSessionStore.createAndSetCookie(req, resp, user, csrf);
            dao.AuditDAO.log(user.getId(), "LOGIN_SUCCESS", "Authenticated successfully", clientIp);

            // Generate browser session key to detect browser close / restore
            String sessionBrowserKey = java.util.UUID.randomUUID().toString();
            session.setAttribute("sessionBrowserKey", sessionBrowserKey);
            session.setAttribute("justLoggedIn", true);

            // Safe Open-Redirect Defense
            if (util.SecurityUtil.isSafeRedirect(redirectUrl, req.getContextPath())) {
                resp.sendRedirect(redirectUrl);
                return;
            }

            if (user.isAdmin() || user.isClubPresident()) {
                if (user.isProfileClaimed()) {
                    resp.sendRedirect(req.getContextPath() + "/admin/dashboard");
                } else {
                    resp.sendRedirect(req.getContextPath() + "/president/claim-profile");
                }
            } else {
                resp.sendRedirect(req.getContextPath() + "/dashboard");
            }
        } else {
            ipLimiter.recordAttempt(clientIp, IP_WINDOW_MS);
            if (!normalizedEmail.isEmpty()) {
                ipEmailLimiter.recordAttempt(ipEmailKey, PAIR_WINDOW_MS);
                emailLimiter.recordAttempt(normalizedEmail, EMAIL_WINDOW_MS);
            }

            dao.AuditDAO.log(null, "LOGIN_FAILED", "Failed login attempt", clientIp);
            req.setAttribute("errorMessage", "Invalid email or password. Please verify your credentials.");
            req.setAttribute("enteredEmail", util.SecurityUtil.escapeHtml(normalizedEmail));
            req.getRequestDispatcher("/login.jsp").forward(req, resp);
        }
    }
}
