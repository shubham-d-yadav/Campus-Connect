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
 * RegisterServlet handles new student account registrations.
 */
@WebServlet("/register")
public class RegisterServlet extends HttpServlet {

    private final UserDAO userDAO = new UserDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        // Initialize CSRF token
        util.SecurityUtil.getOrCreateCsrfToken(req.getSession(true));

        HttpSession session = req.getSession(false);
        if (session != null && session.getAttribute("currentUser") != null) {
            resp.sendRedirect(req.getContextPath() + "/dashboard");
            return;
        }
        req.getRequestDispatcher("/register.jsp").forward(req, resp);
    }

    // IP-based rate limiting on registration to prevent bot flooding
    private static final java.util.concurrent.ConcurrentHashMap<String, long[]> regAttempts = new java.util.concurrent.ConcurrentHashMap<>();
    private static final int MAX_REG_ATTEMPTS = 5;
    private static final long REG_LOCK_WINDOW_MS = 10 * 60 * 1000; // 10 minutes

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        if (!util.SecurityUtil.isValidCsrfToken(req)) {
            resp.sendError(HttpServletResponse.SC_FORBIDDEN, "Invalid or missing CSRF token.");
            return;
        }

        String clientIp = util.SecurityUtil.getClientIp(req);
        long now = System.currentTimeMillis();

        if (regAttempts.size() > 500) {
            regAttempts.entrySet().removeIf(e -> (now - e.getValue()[1] >= REG_LOCK_WINDOW_MS));
        }

        long[] ipData = regAttempts.get(clientIp);
        if (ipData != null) {
            if (now - ipData[1] < REG_LOCK_WINDOW_MS && ipData[0] >= MAX_REG_ATTEMPTS) {
                long remainingMin = Math.max(1, (REG_LOCK_WINDOW_MS - (now - ipData[1])) / 60000);
                req.setAttribute("errorMessage", "Too many account registrations from this network. Please wait " + remainingMin + " minutes.");
                req.getRequestDispatcher("/register.jsp").forward(req, resp);
                return;
            } else if (now - ipData[1] >= REG_LOCK_WINDOW_MS) {
                regAttempts.remove(clientIp);
            }
        }

        String name = req.getParameter("name");
        String email = req.getParameter("email");
        String password = req.getParameter("password");
        String confirmPassword = req.getParameter("confirmPassword");
        String department = req.getParameter("department");
        String year = req.getParameter("year");

        // Validation
        if (name == null || name.trim().isEmpty() ||
            email == null || email.trim().isEmpty() ||
            password == null || password.trim().isEmpty() ||
            department == null || department.trim().isEmpty() ||
            year == null || year.trim().isEmpty()) {
            
            req.setAttribute("errorMessage", "All fields are required. Please fill in all information.");
            setFormAttributes(req, name, email, department, year);
            req.getRequestDispatcher("/register.jsp").forward(req, resp);
            return;
        }

        String trimmedEmail = email.trim().toLowerCase(java.util.Locale.ROOT);
        if (!util.SecurityUtil.isAllowedCollegeEmail(trimmedEmail)) {
            req.setAttribute("errorMessage", "Registration requires a valid institutional college email address.");
            setFormAttributes(req, name, email, department, year);
            req.getRequestDispatcher("/register.jsp").forward(req, resp);
            return;
        }

        if (name.trim().length() > 100 || trimmedEmail.length() > 100 || password.length() > 128) {
            req.setAttribute("errorMessage", "Input length exceeds allowed limits.");
            setFormAttributes(req, name, email, department, year);
            req.getRequestDispatcher("/register.jsp").forward(req, resp);
            return;
        }

        if (password.length() < 8) {
            req.setAttribute("errorMessage", "Password must be at least 8 characters long.");
            setFormAttributes(req, name, email, department, year);
            req.getRequestDispatcher("/register.jsp").forward(req, resp);
            return;
        }

        if (!password.equals(confirmPassword)) {
            req.setAttribute("errorMessage", "Passwords do not match. Please try again.");
            setFormAttributes(req, name, email, department, year);
            req.getRequestDispatcher("/register.jsp").forward(req, resp);
            return;
        }

        // Generic response to prevent account enumeration
        String genericNotice = "If this email is eligible and not yet verified, a verification link has been sent to your inbox.";

        if (userDAO.emailExists(trimmedEmail)) {
            dao.AuditDAO.log(null, "REGISTER_DUPLICATE_ATTEMPT", "Registration attempted for existing email", clientIp);
            req.setAttribute("successMessage", genericNotice);
            req.getRequestDispatcher("/register.jsp").forward(req, resp);
            return;
        }

        User newUser = new User();
        newUser.setName(util.SecurityUtil.sanitize(name.trim()));
        newUser.setEmail(trimmedEmail);
        // R24: Hash exact password without silent .trim() so registration and login match identically
        newUser.setPassword(UserDAO.hashPassword(password));
        newUser.setRole("STUDENT");
        newUser.setDepartment(util.SecurityUtil.sanitize(department.trim()));
        newUser.setYear(util.SecurityUtil.sanitize(year.trim()));
        newUser.setEmailVerified(false);

        String rawToken = util.SecurityUtil.generateVerificationToken();
        String tokenHash = util.SecurityUtil.hashToken(rawToken);
        java.sql.Timestamp expiresAt = new java.sql.Timestamp(System.currentTimeMillis() + 24L * 60 * 60 * 1000);

        boolean success = userDAO.registerWithVerification(newUser, tokenHash, expiresAt, false);

        if (success) {
            String baseUrl = req.getScheme() + "://" + req.getServerName()
                    + ((req.getServerPort() == 80 || req.getServerPort() == 443) ? "" : ":" + req.getServerPort())
                    + req.getContextPath();
            String verifyUrl = baseUrl + "/verify-email?token=" + rawToken;
            util.EmailService.sendVerificationEmail(newUser.getEmail(), newUser.getName(), verifyUrl);
            dao.AuditDAO.log(newUser.getId(), "REGISTER_SUCCESS", "Student registered (pending email verification)", clientIp);

            req.setAttribute("successMessage", genericNotice);
            req.getRequestDispatcher("/register.jsp").forward(req, resp);
        } else {
            req.setAttribute("errorMessage", "Failed to create account due to a database error. Please try again.");
            setFormAttributes(req, name, email, department, year);
            req.getRequestDispatcher("/register.jsp").forward(req, resp);
        }
    }

    private String sanitize(String input) {
        if (input == null) return "";
        return input.replaceAll("<[^>]*>", "").trim();
    }

    private void setFormAttributes(HttpServletRequest req, String name, String email, String department, String year) {
        req.setAttribute("enteredName", name);
        req.setAttribute("enteredEmail", email);
        req.setAttribute("enteredDepartment", department);
        req.setAttribute("enteredYear", year);
    }
}
