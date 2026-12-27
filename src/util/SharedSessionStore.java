package util;

import dao.UserDAO;
import model.User;

import javax.servlet.http.Cookie;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.security.SecureRandom;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Timestamp;
import java.util.Base64;

/**
 * Externalized DB-backed session store (`shared_sessions`) so authenticated sessions
 * can be validated and re-hydrated across Tomcat restarts or multiple app instances.
 */
public final class SharedSessionStore {

    public static final String COOKIE_NAME = "CC_SHARED_SID";
    private static final long SESSION_TTL_MS = 4L * 60 * 60 * 1000L; // 4 hours
    private static final SecureRandom RANDOM = new SecureRandom();

    private SharedSessionStore() {}

    public static String createAndSetCookie(HttpServletRequest req, HttpServletResponse resp, User user, String csrfToken) {
        if (user == null) return null;
        byte[] raw = new byte[32];
        RANDOM.nextBytes(raw);
        String token = Base64.getUrlEncoder().withoutPadding().encodeToString(raw);
        String tokenHash = SecurityUtil.hashToken(token);
        Timestamp expiresAt = new Timestamp(System.currentTimeMillis() + SESSION_TTL_MS);

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(
                     "INSERT INTO shared_sessions (session_token, user_id, session_version, csrf_token, expires_at) VALUES (?, ?, ?, ?, ?)")) {
            ps.setString(1, tokenHash);
            ps.setInt(2, user.getId());
            ps.setInt(3, user.getSessionVersion());
            ps.setString(4, csrfToken);
            ps.setTimestamp(5, expiresAt);
            ps.executeUpdate();
        } catch (SQLException e) {
            System.err.println("[SharedSessionStore.create] " + e.getMessage());
            return null;
        }

        Cookie cookie = new Cookie(COOKIE_NAME, token);
        cookie.setHttpOnly(true);
        cookie.setPath(req.getContextPath().isEmpty() ? "/" : req.getContextPath());
        cookie.setMaxAge((int) (SESSION_TTL_MS / 1000L));
        if (req.isSecure() || "https".equalsIgnoreCase(req.getHeader("X-Forwarded-Proto"))) {
            cookie.setSecure(true);
        }
        resp.addCookie(cookie);
        return token;
    }

    public static HttpSession tryHydrateSession(HttpServletRequest req, UserDAO userDAO) {
        String rawToken = extractCookie(req);
        if (rawToken == null || rawToken.isEmpty()) return null;

        String tokenHash = SecurityUtil.hashToken(rawToken);
        String sql = "SELECT user_id, session_version, csrf_token, expires_at FROM shared_sessions WHERE session_token = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, tokenHash);
            try (ResultSet rs = ps.executeQuery()) {
                if (!rs.next()) return null;
                Timestamp expiresAt = rs.getTimestamp("expires_at");
                if (expiresAt == null || expiresAt.before(new Timestamp(System.currentTimeMillis()))) {
                    deleteByHash(tokenHash);
                    return null;
                }
                int userId = rs.getInt("user_id");
                int storedVer = rs.getInt("session_version");
                String csrfToken = rs.getString("csrf_token");

                User user = userDAO.getUserById(userId);
                if (user == null || user.getSessionVersion() != storedVer) {
                    deleteByHash(tokenHash);
                    return null;
                }
                user.setPassword(null);
                HttpSession session = req.getSession(true);
                session.setAttribute("currentUser", user);
                session.setAttribute("sessionVersion", user.getSessionVersion());
                if (csrfToken != null && !csrfToken.isEmpty()) {
                    session.setAttribute(SecurityUtil.CSRF_SESSION_ATTR, csrfToken);
                } else {
                    SecurityUtil.getOrCreateCsrfToken(session);
                }
                return session;
            }
        } catch (SQLException e) {
            System.err.println("[SharedSessionStore.tryHydrateSession] " + e.getMessage());
            return null;
        }
    }

    public static void invalidate(HttpServletRequest req, HttpServletResponse resp) {
        String rawToken = extractCookie(req);
        if (rawToken != null && !rawToken.isEmpty()) {
            deleteByHash(SecurityUtil.hashToken(rawToken));
        }
        Cookie clear = new Cookie(COOKIE_NAME, "");
        clear.setHttpOnly(true);
        clear.setPath(req.getContextPath().isEmpty() ? "/" : req.getContextPath());
        clear.setMaxAge(0);
        resp.addCookie(clear);
    }

    public static void invalidateAllForUser(int userId) {
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement("DELETE FROM shared_sessions WHERE user_id = ?")) {
            ps.setInt(1, userId);
            ps.executeUpdate();
        } catch (SQLException ignored) {}
    }

    private static void deleteByHash(String tokenHash) {
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement("DELETE FROM shared_sessions WHERE session_token = ?")) {
            ps.setString(1, tokenHash);
            ps.executeUpdate();
        } catch (SQLException ignored) {}
    }

    private static String extractCookie(HttpServletRequest req) {
        Cookie[] cookies = req.getCookies();
        if (cookies == null) return null;
        for (Cookie c : cookies) {
            if (COOKIE_NAME.equals(c.getName())) {
                return c.getValue();
            }
        }
        return null;
    }
}
