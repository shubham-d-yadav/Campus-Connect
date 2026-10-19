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

        if (!user.canManageEvents()) {
            resp.sendRedirect(req.getContextPath() + "/dashboard?error=unauthorized");
            return;
        }

        // Enforce mandatory first-time profile claim for Club Presidents (bypassable in evaluation/preview mode)
        if (user.isClubPresident() && !user.isProfileClaimed()) {
            Boolean demoPreview = (Boolean) session.getAttribute("demoPreviewMode");
            if (demoPreview == null || !demoPreview) {
                String uri = req.getRequestURI();
                if (!uri.contains("/claim-profile") && !uri.contains("/logout")) {
                    resp.sendRedirect(req.getContextPath() + "/president/claim-profile");
                    return;
                }
            }
        }

        chain.doFilter(request, response);
    }

    @Override
    public void destroy() {}
}
