package filter;

import model.User;

import javax.servlet.*;
import javax.servlet.annotation.WebFilter;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;

/**
 * AdminAuthFilter intercepts all requests targeting /admin/* paths
 * (both servlets and direct JSP requests) and strictly enforces
 * administrative authentication and role authorization.
 */
@WebFilter(filterName = "AdminAuthFilter", urlPatterns = {"/admin/*"})
public class AdminAuthFilter implements Filter {

    @Override
    public void init(FilterConfig filterConfig) throws ServletException {}

    private final dao.UserDAO userDAO = new dao.UserDAO();

    @Override
    public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain)
            throws IOException, ServletException {

        HttpServletRequest req = (HttpServletRequest) request;
        HttpServletResponse resp = (HttpServletResponse) response;

        HttpSession session = req.getSession(false);
        User user = (session != null) ? (User) session.getAttribute("currentUser") : null;

        if (user == null) {
            String targetUri = req.getRequestURI();
            String query = req.getQueryString();
            String redirectUrl = targetUri + (query != null ? "?" + query : "");
            resp.sendRedirect(req.getContextPath() + "/login?redirect=" + java.net.URLEncoder.encode(redirectUrl, "UTF-8"));
            return;
        }

        // Real-time DB verification: Ensure user still exists and role has not been demoted/revoked
        User freshUser = userDAO.getUserById(user.getId());
        if (freshUser == null) {
            session.invalidate();
            resp.sendRedirect(req.getContextPath() + "/login?error=demoted");
            return;
        }
        if (user.canManageEvents() && !freshUser.canManageEvents()) {
            // An admin or president had their management role revoked in real-time
            session.invalidate();
            resp.sendRedirect(req.getContextPath() + "/login?error=demoted");
            return;
        }
        if (!freshUser.canManageEvents()) {
            // Normal student attempting to access admin area
            resp.sendRedirect(req.getContextPath() + "/dashboard?error=unauthorized");
            return;
        }
        freshUser.setPassword(null);
        session.setAttribute("currentUser", freshUser);
        user = freshUser;

        // Enforce mandatory first-time profile claim for Club Presidents and Faculty Admins (bypassed only when evaluator preview is active from quick sign-in)
        if ((user.isClubPresident() || user.isAdmin()) && !user.isProfileClaimed()) {
            Boolean isEvaluator = (Boolean) session.getAttribute("evaluatorPreviewMode");
            if (!Boolean.TRUE.equals(isEvaluator)) {
                String uri = req.getRequestURI();
                if (!uri.contains("/claim-profile") && !uri.contains("/logout")) {
                    resp.sendRedirect(req.getContextPath() + "/president/claim-profile");
                    return;
                }
            } else {
                freshUser.setProfileClaimed(true);
            }
        }

        chain.doFilter(request, response);
    }

    @Override
    public void destroy() {}
}
