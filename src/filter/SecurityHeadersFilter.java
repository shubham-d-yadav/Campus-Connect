package filter;

import javax.servlet.*;
import javax.servlet.annotation.WebFilter;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;

/**
 * SecurityHeadersFilter attaches production-grade HTTP response headers
 * to protect against clickjacking, MIME sniffing, and information disclosure.
 */
@WebFilter(filterName = "SecurityHeadersFilter", urlPatterns = {"/*"})
public class SecurityHeadersFilter implements Filter {

    @Override
    public void init(FilterConfig filterConfig) throws ServletException {}

    @Override
    public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain)
            throws IOException, ServletException {

        if (request instanceof javax.servlet.http.HttpServletRequest && response instanceof HttpServletResponse) {
            javax.servlet.http.HttpServletRequest req = (javax.servlet.http.HttpServletRequest) request;
            HttpServletResponse res = (HttpServletResponse) response;

            // Anti-Scraping / Offline Downloader Shield:
            // Intercepts and blocks automated web dumpers (HTTrack, CyotekWebCopy, Teleport, SiteSucker, etc.)
            String userAgent = req.getHeader("User-Agent");
            if (userAgent != null && !userAgent.trim().isEmpty()) {
                String uaLower = userAgent.toLowerCase();
                if (uaLower.contains("httrack") || uaLower.contains("cyotek") || 
                    uaLower.contains("webcopy") || uaLower.contains("sitesucker") || 
                    uaLower.contains("teleport") || uaLower.contains("offline explorer") || 
                    uaLower.contains("page-grabber") || uaLower.contains("grabnet") ||
                    uaLower.contains("harvest") || uaLower.contains("webauto") ||
                    uaLower.contains("emailreaper") || uaLower.contains("webbandit")) {
                    res.setStatus(HttpServletResponse.SC_FORBIDDEN);
                    res.setContentType("text/plain;charset=UTF-8");
                    res.getWriter().write("403 Forbidden: Automated harvesting or offline mirroring of CampusConnect is strictly prohibited under institutional security policy.");
                    return;
                }
            }

            // CSRF Defense: Block cross-origin state-changing requests
            String method = req.getMethod();
            if ("POST".equalsIgnoreCase(method) || "PUT".equalsIgnoreCase(method) || "DELETE".equalsIgnoreCase(method)) {
                if (!util.SecurityUtil.isSameOrigin(req)) {
                    res.sendError(HttpServletResponse.SC_FORBIDDEN, "Cross-Origin Request Blocked by CSRF Protection");
                    return;
                }
            }

            // HSTS: Enforce HTTPS when deployed over TLS or behind TLS-terminating reverse proxy
            if (req.isSecure() || "https".equalsIgnoreCase(req.getHeader("X-Forwarded-Proto"))) {
                res.setHeader("Strict-Transport-Security", "max-age=31536000; includeSubDomains");
            }

            // Prevent MIME-type sniffing
            res.setHeader("X-Content-Type-Options", "nosniff");

            // Prevent Clickjacking (iframe embedding)
            res.setHeader("X-Frame-Options", "SAMEORIGIN");

            // Enable browser cross-site scripting filter
            res.setHeader("X-XSS-Protection", "1; mode=block");

            // Control referrer disclosure
            res.setHeader("Referrer-Policy", "strict-origin-when-cross-origin");

            // Restrict access to sensitive device APIs
            res.setHeader("Permissions-Policy", "camera=(), microphone=(), geolocation=()");

            // Anti-Flash / Cross-Domain policy hardening
            res.setHeader("X-Permitted-Cross-Domain-Policies", "none");

            // Cross-Origin Opener Policy to prevent window.opener attacks
            res.setHeader("Cross-Origin-Opener-Policy", "same-origin-allow-popups");

            // Anti-Scraping / No-Archive: Instruct archivers and scrapers not to cache offline copies
            res.setHeader("X-Robots-Tag", "noarchive, noimageindex");

            // Content Security Policy (CSP): Restricts origins for scripts, styles, fonts, frames, and forms
            res.setHeader("Content-Security-Policy", "default-src 'self'; script-src 'self' 'unsafe-inline'; style-src 'self' 'unsafe-inline' https://fonts.googleapis.com; font-src 'self' https://fonts.gstatic.com; img-src 'self' data: https:; connect-src 'self'; frame-ancestors 'self'; form-action 'self' https://docs.google.com https://forms.gle;");

            // Prevent stale browser caching on dynamic HTML/JSP routes so page refresh immediately pulls fresh content
            String uri = req.getRequestURI();
            if (uri != null && !uri.contains("/images/") && !uri.contains("/fonts/") && !uri.endsWith(".png") && !uri.endsWith(".jpg") && !uri.endsWith(".svg")) {
                res.setHeader("Cache-Control", "no-cache, no-store, must-revalidate");
                res.setHeader("Pragma", "no-cache");
                res.setDateHeader("Expires", 0);
            }
        }

        chain.doFilter(request, response);
    }

    @Override
    public void destroy() {}
}
