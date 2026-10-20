package controller;

import dao.ClubDAO;
import model.ClubProfile;
import model.User;
import util.SecurityUtil;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.io.PrintWriter;
import java.util.List;

/**
 * ClubAdminServlet handles administrative configuration of
 * club social handles, official website URLs, and external links.
 * Accessible by Super Admins (all clubs) and Club Presidents (their respective club).
 */
@WebServlet(urlPatterns = {"/admin/club-links", "/admin/update-club-links"})
public class ClubAdminServlet extends HttpServlet {

    private final ClubDAO clubDAO = new ClubDAO();

    private boolean checkAuthorized(HttpServletRequest req, HttpServletResponse resp) throws IOException {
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
        if (!checkAuthorized(req, resp)) return;

        HttpSession session = req.getSession(false);
        User currentUser = (User) session.getAttribute("currentUser");

        String targetClub = req.getParameter("club");
        if (currentUser.isClubPresident() && !currentUser.isAdmin()) {
            targetClub = currentUser.getClubName();
        }

        List<ClubProfile> allProfiles = clubDAO.getAllClubProfiles();
        ClubProfile currentProfile = null;

        if (targetClub != null && !targetClub.trim().isEmpty()) {
            currentProfile = clubDAO.getClubProfile(targetClub);
        }
        if (currentProfile == null && !allProfiles.isEmpty()) {
            currentProfile = allProfiles.get(0);
        }

        // If JSON requested for modal pre-population
        if ("json".equalsIgnoreCase(req.getParameter("format"))) {
            resp.setContentType("application/json;charset=UTF-8");
            PrintWriter out = resp.getWriter();
            if (currentProfile != null) {
                out.print(toJson(currentProfile));
            } else {
                out.print("{\"status\":\"not_found\"}");
            }
            out.flush();
            return;
        }

        req.setAttribute("allProfiles", allProfiles);
        req.setAttribute("currentProfile", currentProfile);
        req.setAttribute("selectedClub", currentProfile != null ? currentProfile.getClubName() : targetClub);

        req.getRequestDispatcher("/admin/club-links.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        if (!checkAuthorized(req, resp)) return;

        boolean isAjax = "XMLHttpRequest".equalsIgnoreCase(req.getHeader("X-Requested-With"))
                || "json".equalsIgnoreCase(req.getParameter("format"));

        // CSRF Verification
        if (!SecurityUtil.isValidCsrfToken(req)) {
            if (isAjax) {
                resp.setStatus(HttpServletResponse.SC_FORBIDDEN);
                resp.setContentType("application/json;charset=UTF-8");
                resp.getWriter().print("{\"status\":\"error\",\"message\":\"Invalid security token. Please refresh.\"}");
            } else {
                resp.sendError(HttpServletResponse.SC_FORBIDDEN, "Invalid CSRF Token");
            }
            return;
        }

        HttpSession session = req.getSession(false);
        User currentUser = (User) session.getAttribute("currentUser");

        String clubName = req.getParameter("clubName");
        if (currentUser.isClubPresident() && !currentUser.isAdmin()) {
            clubName = currentUser.getClubName();
        }

        if (clubName == null || clubName.trim().isEmpty() || !currentUser.canManageClub(clubName)) {
            if (isAjax) {
                resp.setStatus(HttpServletResponse.SC_FORBIDDEN);
                resp.setContentType("application/json;charset=UTF-8");
                resp.getWriter().print("{\"status\":\"error\",\"message\":\"Unauthorized to modify this club's profile.\"}");
            } else {
                resp.sendRedirect(req.getContextPath() + "/admin/dashboard?error=unauthorized");
            }
            return;
        }

        String displayName = req.getParameter("displayName");
        String websiteUrl = req.getParameter("websiteUrl");
        String instagramUrl = req.getParameter("instagramUrl");
        String linkedinUrl = req.getParameter("linkedinUrl");
        String twitterUrl = req.getParameter("twitterUrl");
        String githubUrl = req.getParameter("githubUrl");
        String discordUrl = req.getParameter("discordUrl");
        String description = req.getParameter("description");
        String tags = req.getParameter("tags");

        ClubProfile profile = new ClubProfile();
        profile.setClubName(clubName.trim());
        profile.setDisplayName(displayName != null && !displayName.trim().isEmpty() ? displayName.trim() : clubName.trim());
        profile.setWebsiteUrl(websiteUrl);
        profile.setInstagramUrl(instagramUrl);
        profile.setLinkedinUrl(linkedinUrl);
        profile.setTwitterUrl(twitterUrl);
        profile.setGithubUrl(githubUrl);
        profile.setDiscordUrl(discordUrl);
        if (description != null) {
            profile.setDescription(description.trim());
        }
        if (tags != null) {
            profile.setTags(tags.trim());
        }

        boolean saved = clubDAO.saveOrUpdateProfile(profile, currentUser.getId());

        if (isAjax) {
            resp.setContentType("application/json;charset=UTF-8");
            PrintWriter out = resp.getWriter();
            if (saved) {
                out.print("{\"status\":\"success\",\"message\":\"Club social handles updated successfully!\"}");
            } else {
                out.print("{\"status\":\"error\",\"message\":\"Failed to save changes. Please try again.\"}");
            }
            out.flush();
            return;
        }

        String redirectUrl = req.getParameter("redirectUrl");
        if (redirectUrl != null && !redirectUrl.trim().isEmpty() && (redirectUrl.startsWith(req.getContextPath()) || redirectUrl.startsWith("/"))) {
            resp.sendRedirect(redirectUrl + (redirectUrl.contains("?") ? "&" : "?") + "msg=links_updated");
        } else {
            resp.sendRedirect(req.getContextPath() + "/admin/dashboard?msg=links_updated");
        }
    }

    private String toJson(ClubProfile cp) {
        StringBuilder sb = new StringBuilder("{");
        sb.append("\"id\":").append(cp.getId()).append(",");
        sb.append("\"clubName\":\"").append(escapeJson(cp.getClubName())).append("\",");
        sb.append("\"displayName\":\"").append(escapeJson(cp.getDisplayName())).append("\",");
        sb.append("\"websiteUrl\":\"").append(escapeJson(cp.getWebsiteUrl())).append("\",");
        sb.append("\"instagramUrl\":\"").append(escapeJson(cp.getInstagramUrl())).append("\",");
        sb.append("\"linkedinUrl\":\"").append(escapeJson(cp.getLinkedinUrl())).append("\",");
        sb.append("\"twitterUrl\":\"").append(escapeJson(cp.getTwitterUrl())).append("\",");
        sb.append("\"githubUrl\":\"").append(escapeJson(cp.getGithubUrl())).append("\",");
        sb.append("\"discordUrl\":\"").append(escapeJson(cp.getDiscordUrl())).append("\",");
        sb.append("\"description\":\"").append(escapeJson(cp.getDescription())).append("\",");
        sb.append("\"tags\":\"").append(escapeJson(cp.getTags())).append("\"");
        sb.append("}");
        return sb.toString();
    }

    private String escapeJson(String s) {
        if (s == null) return "";
        return s.replace("\\", "\\\\").replace("\"", "\\\"").replace("\n", "\\n").replace("\r", "");
    }
}
