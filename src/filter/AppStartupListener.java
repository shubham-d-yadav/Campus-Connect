package filter;

import util.DBConnection;

import javax.servlet.ServletContextEvent;
import javax.servlet.ServletContextListener;
import javax.servlet.SessionCookieConfig;
import javax.servlet.annotation.WebListener;

/**
 * Configures secure session cookie attributes on startup based on environment mode.
 * HttpOnly is always enabled; Secure is enabled in production (default) and
 * disabled only when CAMPUSCONNECT_ENV=development for local HTTP testing.
 */
@WebListener
public class AppStartupListener implements ServletContextListener {

    @Override
    public void contextInitialized(ServletContextEvent sce) {
        SessionCookieConfig cookieConfig = sce.getServletContext().getSessionCookieConfig();
        cookieConfig.setHttpOnly(true);
        cookieConfig.setSecure(DBConnection.isStrictProduction());
        if (DBConnection.isStrictProduction()) {
            String allowedOrigins = System.getenv("ALLOWED_ORIGINS");
            if (allowedOrigins == null || allowedOrigins.trim().isEmpty()) {
                util.AppLogger.error("CONFIG_MISSING",
                        "ALLOWED_ORIGINS environment variable is not set in production; cross-origin requests will be rejected.");
            }
        }
    }

    @Override
    public void contextDestroyed(ServletContextEvent sce) {
        DBConnection.shutdown();
    }
}
