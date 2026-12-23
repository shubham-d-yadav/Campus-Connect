package controller;

import dao.AuditDAO;
import dao.ClubDAO;
import dao.EventDAO;
import dao.RegistrationDAO;
import dao.UserDAO;
import model.ClubProfile;
import model.Registration;
import model.User;
import util.SecurityUtil;

import javax.servlet.ServletException;
import javax.servlet.annotation.MultipartConfig;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import javax.servlet.http.Part;
import java.io.File;
import java.io.IOException;
import java.util.List;

/**
 * ProfileServlet provides full profile management and account settings for:
 * 1. Students (Avatar, Personal Info, Roll No / PRN, Dept, Division, Password)
 * 2. Club Presidents (Avatar, Handles, Social Portals, Leadership Credentials)
 * 3. Faculty Coordinators / Admins (Avatar, Academic Dept, Credentials, Security)
 */
@WebServlet(urlPatterns = {"/profile", "/settings"})
@MultipartConfig(
        fileSizeThreshold = 1024 * 1024 * 2, // 2MB
        maxFileSize = 1024 * 1024 * 5,      // 5MB
        maxRequestSize = 1024 * 1024 * 10   // 10MB
)
public class ProfileServlet extends HttpServlet {

    private final UserDAO userDAO = new UserDAO();
    private final RegistrationDAO registrationDAO = new RegistrationDAO();
    private final EventDAO eventDAO = new EventDAO();
    private final ClubDAO clubDAO = new ClubDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        User sessionUser = (session != null) ? (User) session.getAttribute("currentUser") : null;

        if (sessionUser == null) {
            resp.sendRedirect(req.getContextPath() + "/login?redirect=" + req.getContextPath() + "/profile");
            return;
        }

        // Fetch fresh record from DB
        User user = userDAO.getUserById(sessionUser.getId());
        if (user == null) {
            user = sessionUser;
        } else {
            session.setAttribute("currentUser", user);
        }

        req.setAttribute("profileUser", user);

        // Scoped telemetry
        if (user.isStudent()) {
            int regCount = registrationDAO.getUserRegistrationCount(user.getId());
            List<Registration> regs = registrationDAO.getRegistrationsByUser(user.getId());
            int attendedCount = 0;
            if (regs != null) {
                for (Registration r : regs) {
                    if (r.isAttended()) attendedCount++;
                }
            }
            req.setAttribute("myRegCount", regCount);
            req.setAttribute("myAttendedCount", attendedCount);
        } else if (user.isClubPresident()) {
            ClubProfile cp = clubDAO.getClubProfile(user.getClubName());
            req.setAttribute("clubProfile", cp);
            req.setAttribute("clubEventsCount", eventDAO.getEventsByClub(user.getClubName()).size());
        } else if (user.isAdmin()) {
            req.setAttribute("totalEventsCount", eventDAO.getAllEventsForAdmin().size());
        }

        SecurityUtil.getOrCreateCsrfToken(session);
        req.getRequestDispatcher("/profile.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        User sessionUser = (session != null) ? (User) session.getAttribute("currentUser") : null;

        if (sessionUser == null) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }

        String action = req.getParameter("action");
        if (action == null || action.trim().isEmpty()) {
            action = "update_profile";
        }

        // CSRF Verification
        String reqCsrf = req.getParameter("csrfToken");
        String sessCsrf = (session != null) ? (String) session.getAttribute("csrfToken") : null;
        if (sessCsrf == null || reqCsrf == null || !sessCsrf.equals(reqCsrf)) {
            resp.sendRedirect(req.getContextPath() + "/profile?error=csrf_invalid");
            return;
        }

        if ("change_password".equals(action)) {
            handlePasswordChange(req, resp, sessionUser);
        } else if ("update_club_links".equals(action)) {
            handleClubLinks(req, resp, sessionUser);
        } else {
            handleProfileUpdate(req, resp, sessionUser);
        }
    }

    private void handleProfileUpdate(HttpServletRequest req, HttpServletResponse resp, User sessionUser) throws ServletException, IOException {
        String name = req.getParameter("name");
        String phone = req.getParameter("phone");
        String department = req.getParameter("department");
        String academicYear = req.getParameter("academicYear");
        String division = req.getParameter("division");
        String prn = req.getParameter("prn");
        String presetAvatar = req.getParameter("presetAvatar");
        String removeAvatar = req.getParameter("removeAvatar");

        if (name == null || name.trim().isEmpty()) {
            resp.sendRedirect(req.getContextPath() + "/profile?error=name_required");
            return;
        }

        String newAvatarFileName = null;
        boolean avatarModified = false;

        // Check if user requested photo removal
        if ("true".equalsIgnoreCase(removeAvatar)) {
            newAvatarFileName = "";
            avatarModified = true;
        }

        // Check preset avatar selection
        if (!avatarModified && presetAvatar != null && !presetAvatar.trim().isEmpty()) {
            String pClean = presetAvatar.trim();
            // Validate allowed presets
            if (pClean.matches("avatar-[a-zA-Z0-9_-]+\\.svg")) {
                newAvatarFileName = pClean;
                avatarModified = true;
            }
        }

        // Check file upload (highest priority if uploaded)
        try {
            Part filePart = req.getPart("avatarFile");
            if (filePart != null && filePart.getSize() > 0) {
                String submittedName = filePart.getSubmittedFileName();
                if (submittedName != null && !submittedName.trim().isEmpty()) {
                    String ext = submittedName.contains(".") 
                            ? submittedName.substring(submittedName.lastIndexOf(".")).toLowerCase() 
                            : ".jpg";
                    String mime = filePart.getContentType();
                    boolean isImg = (mime != null && (mime.toLowerCase().startsWith("image/") || mime.equalsIgnoreCase("image/svg+xml")));

                    if (isImg && (ext.equals(".jpg") || ext.equals(".jpeg") || ext.equals(".png") || ext.equals(".webp") || ext.equals(".svg"))) {
                        String generatedName = "avatar_" + sessionUser.getId() + "_" + System.currentTimeMillis() + ext;

                        // 1. Live serving directory in Tomcat
                        String liveDir = req.getServletContext().getRealPath("/images/avatars");
                        if (liveDir != null) {
                            File dir = new File(liveDir);
                            if (!dir.exists()) dir.mkdirs();
                            filePart.write(new File(dir, generatedName).getAbsolutePath());
                        }

                        // 2. Source WebContent directory for deployment persistence
                        try {
                            String srcDir = System.getProperty("user.dir") + File.separator + "WebContent" + File.separator + "images" + File.separator + "avatars";
                            File sDir = new File(srcDir);
                            if (sDir.exists()) {
                                filePart.write(new File(sDir, generatedName).getAbsolutePath());
                            }
                        } catch (Exception ignored) {}

                        newAvatarFileName = generatedName;
                        avatarModified = true;
                    }
                }
            }
        } catch (Exception e) {
            System.err.println("[ProfileServlet.avatarUpload] " + e.getMessage());
        }

        // If avatar was not modified, keep existing by passing null
        String avatarParam = avatarModified ? newAvatarFileName : null;

        // Clean division fallback
        String cleanDiv = sessionUser.isAdmin() ? null : ((division != null && !division.trim().isEmpty()) ? division.trim().toUpperCase() : sessionUser.getDivision());
        String cleanYear = (academicYear != null && !academicYear.trim().isEmpty()) ? academicYear.trim() : (sessionUser.isAdmin() ? "Faculty Coordinator" : sessionUser.getYear());

        boolean updated = userDAO.updateUserProfile(
                sessionUser.getId(),
                name.trim(),
                phone != null ? phone.trim() : "",
                department != null ? department.trim() : sessionUser.getDepartment(),
                cleanYear,
                cleanDiv,
                prn != null ? prn.trim() : sessionUser.getPrn(),
                avatarParam
        );

        if (updated) {
            User fresh = userDAO.getUserById(sessionUser.getId());
            if (fresh != null) {
                req.getSession().setAttribute("currentUser", fresh);
            }
            AuditDAO.log(sessionUser.getId(), "PROFILE_UPDATED", "Updated personal profile information and avatar", req.getRemoteAddr());
            resp.sendRedirect(req.getContextPath() + "/profile?msg=profile_updated");
        } else {
            resp.sendRedirect(req.getContextPath() + "/profile?error=update_failed");
        }
    }

    private void handlePasswordChange(HttpServletRequest req, HttpServletResponse resp, User sessionUser) throws ServletException, IOException {
        String currentPassword = req.getParameter("currentPassword");
        String newPassword = req.getParameter("newPassword");
        String confirmPassword = req.getParameter("confirmPassword");

        if (currentPassword == null || currentPassword.trim().isEmpty()) {
            resp.sendRedirect(req.getContextPath() + "/profile?error=current_password_required#security");
            return;
        }

        if (newPassword == null || newPassword.length() < 8) {
            resp.sendRedirect(req.getContextPath() + "/profile?error=weak_password#security");
            return;
        }

        if (!newPassword.equals(confirmPassword)) {
            resp.sendRedirect(req.getContextPath() + "/profile?error=password_mismatch#security");
            return;
        }

        boolean success = userDAO.changeUserPassword(sessionUser.getId(), currentPassword, newPassword);
        if (success) {
            int newVersion = userDAO.getSessionVersion(sessionUser.getId());
            if (newVersion > 0) {
                req.getSession().setAttribute("sessionVersion", newVersion);
                sessionUser.setSessionVersion(newVersion);
            }
            // Non-blocking asynchronous security alert dispatch
            util.EmailService.sendPasswordChangedAlert(sessionUser.getEmail(), sessionUser.getName(), util.SecurityUtil.getClientIp(req));
            AuditDAO.log(sessionUser.getId(), "PASSWORD_CHANGED", "User successfully changed password via profile settings", util.SecurityUtil.getClientIp(req));
            resp.sendRedirect(req.getContextPath() + "/profile?msg=password_changed#security");
        } else {
            resp.sendRedirect(req.getContextPath() + "/profile?error=invalid_current_password#security");
        }
    }

    private void handleClubLinks(HttpServletRequest req, HttpServletResponse resp, User sessionUser) throws ServletException, IOException {
        if (!sessionUser.isClubPresident() && !sessionUser.isAdmin()) {
            resp.sendRedirect(req.getContextPath() + "/profile?error=unauthorized#club");
            return;
        }

        String targetClub = sessionUser.getClubName();
        if (targetClub == null || targetClub.trim().isEmpty()) {
            targetClub = req.getParameter("clubName");
        }
        if (targetClub == null || targetClub.trim().isEmpty()) {
            resp.sendRedirect(req.getContextPath() + "/profile?error=club_not_found#club");
            return;
        }

        String websiteUrl = req.getParameter("websiteUrl");
        String instagramUrl = req.getParameter("instagramUrl");
        String linkedinUrl = req.getParameter("linkedinUrl");
        String twitterUrl = req.getParameter("twitterUrl");
        String clubDescription = req.getParameter("clubDescription");

        ClubProfile cp = clubDAO.getClubProfile(targetClub);
        if (cp == null) {
            cp = new ClubProfile();
            cp.setClubName(targetClub);
            cp.setDisplayName(targetClub);
        }

        cp.setWebsiteUrl(websiteUrl != null && !websiteUrl.trim().isEmpty() ? websiteUrl.trim() : null);
        cp.setInstagramUrl(instagramUrl != null && !instagramUrl.trim().isEmpty() ? instagramUrl.trim() : null);
        cp.setLinkedinUrl(linkedinUrl != null && !linkedinUrl.trim().isEmpty() ? linkedinUrl.trim() : null);
        cp.setTwitterUrl(twitterUrl != null && !twitterUrl.trim().isEmpty() ? twitterUrl.trim() : null);
        if (clubDescription != null) {
            cp.setDescription(clubDescription.trim());
        }

        boolean saved = clubDAO.saveOrUpdateProfile(cp, sessionUser.getId());
        if (saved) {
            AuditDAO.log(sessionUser.getId(), "CLUB_PROFILE_UPDATED", "Updated official handles for " + targetClub, req.getRemoteAddr());
            resp.sendRedirect(req.getContextPath() + "/profile?msg=club_updated#club");
        } else {
            resp.sendRedirect(req.getContextPath() + "/profile?error=club_update_failed#club");
        }
    }
}
