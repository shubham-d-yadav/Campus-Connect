package filter;

import dao.UserDAO;
import model.User;

import javax.servlet.*;
import javax.servlet.annotation.WebFilter;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;

/**
 * SessionValidationFilter checks authenticated sessions against users.session_version
 * so that password changes or resets immediately invalidate all other active sessions.
 */
@WebFilter(filterName = "SessionValidationFilter", urlPatterns = {"/*"})
public class SessionValidationFilter implements Filter {

    private final UserDAO userDAO = new UserDAO();

    @Override
    public void init(FilterConfig filterConfig) throws ServletException {}

    @Override
    public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain)
            throws IOException, ServletException {
        if (request instanceof HttpServletRequest && response instanceof HttpServletResponse) {
            HttpServletRequest req = (HttpServletRequest) request;
            HttpServletResponse resp = (HttpServletResponse) response;
            String uri = req.getRequestURI();

            // Skip static assets
            if (uri != null && (uri.contains("/images/") || uri.contains("/css/") || uri.contains("/js/") || uri.contains("/fonts/"))) {
                chain.doFilter(request, response);
                return;
            }

            HttpSession session = req.getSession(false);
            if (session == null || session.getAttribute("currentUser") == null) {
                session = util.SharedSessionStore.tryHydrateSession(req, resp, userDAO);
            }
            if (session != null) {
                User user = (User) session.getAttribute("currentUser");
                if (user != null) {
                    Integer sessionVer = (Integer) session.getAttribute("sessionVersion");
                    int dbVer = userDAO.getSessionVersion(user.getId());
                    if (dbVer <= 0 || sessionVer == null || sessionVer.intValue() != dbVer) {
                        session.invalidate();
                        util.SharedSessionStore.invalidate(req, resp);
                        resp.sendRedirect(req.getContextPath() + "/login?msg=session_expired");
                        return;
                    }
                    util.SharedSessionStore.touchIfNeeded(req);
                }
            }
        }
        chain.doFilter(request, response);
    }

    @Override
    public void destroy() {}
}
