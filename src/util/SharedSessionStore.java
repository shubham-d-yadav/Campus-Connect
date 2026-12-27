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
import java.util.Collections;

/**
 * Externalized DB-backed session store (`shared_sessions`) enforcing:
 * - Browser-session cookie (no Max-Age, cleared when browser closes)
 * - 30-minute sliding idle timeout (DB touch throttled to once per 60s)
 * - 8-hour absolute max for students; 30-minute max for admin/faculty/president roles
 * - Periodic cleanup of expired rows and non-swallowed SQL error logging
 */
public final class SharedSessionStore {

    public static final String COOKIE_NAME = "CC_SHARED_SID";
    public static final long IDLE_TIMEOUT_MS = 30L * 60L * 1000L;       // 30 minutes
    public static final long STUDENT_ABSOLUTE_MAX_MS = 8L * 60L * 60L * 1000L; // 8 hours
    public static final long ADMIN_ABSOLUTE_MAX_MS = 30L * 60L * 1000L; // 30 minutes max for privileged roles
    private static final long TOUCH_THROTTLE_MS = 60L * 1000L;          // Update DB at most once per minute
    private static final long CLEANUP_INTERVAL_MS = 60L * 1000L;
    private static volatile long lastCleanupMs = 0L;
    private static final SecureRandom RANDOM = new SecureRandom();

    private SharedSessionStore() {}

    public static String createAndSetCookie(HttpServletRequest req, HttpServletResponse resp, User user, String csrfToken) {
        if (user == null) return null;
        long now = System.currentTimeMillis();
        maybeCleanupExpired(now);

        byte[] raw = new byte[32];
        RANDOM.nextBytes(raw);
        String token = Base64.getUrlEncoder().withoutPadding().encodeToString(raw);
        String tokenHash = SecurityUtil.hashToken(token);

        boolean privileged = user.isAdmin() || user.isClubPresident();
        long maxLifeMs = privileged ? ADMIN_ABSOLUTE_MAX_MS : STUDENT_ABSOLUTE_MAX_MS;
        Timestamp nowTs = new Timestamp(now);
        Timestamp expiresAt = new Timestamp(now + maxLifeMs);

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(
                     "INSERT INTO shared_sessions (session_token, user_id, session_version, csrf_token, expires_at, created_at, last_active_at) " +
                     "VALUES (?, ?, ?, ?, ?, ?, ?)")) {
            ps.setString(1, tokenHash);
            ps.setInt(2, user.getId());
            ps.setInt(3, user.getSessionVersion());
            ps.setString(4, csrfToken);
            ps.setTimestamp(5, expiresAt);
            ps.setTimestamp(6, nowTs);
            ps.setTimestamp(7, nowTs);
            ps.executeUpdate();
        } catch (SQLException e) {
            AppLogger.log("ERROR", "SHARED_SESSION_CREATE_FAILED", "Failed to persist shared session",
                    Collections.singletonMap("error", e.getClass().getSimpleName()));
            return null;
        }

        Cookie cookie = new Cookie(COOKIE_NAME, token);
        cookie.setHttpOnly(true);
        cookie.setPath(req.getContextPath().isEmpty() ? "/" : req.getContextPath());
        // Session cookie: do NOT set Max-Age so browser deletes it on close
        if (req.isSecure() || "https".equalsIgnoreCase(req.getHeader("X-Forwarded-Proto"))) {
            cookie.setSecure(true);
        }
        resp.addCookie(cookie);
        return token;
    }

    public static HttpSession tryHydrateSession(HttpServletRequest req, HttpServletResponse resp, UserDAO userDAO) {
        String rawToken = extractCookie(req);
        if (rawToken == null || rawToken.isEmpty()) return null;

        long now = System.currentTimeMillis();
        maybeCleanupExpired(now);

        String tokenHash = SecurityUtil.hashToken(rawToken);
        String sql = "SELECT user_id, session_version, csrf_token, expires_at, created_at, last_active_at " +
                     "FROM shared_sessions WHERE session_token = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, tokenHash);
            try (ResultSet rs = ps.executeQuery()) {
                if (!rs.next()) return null;
                Timestamp expiresAt = rs.getTimestamp("expires_at");
                Timestamp createdAt = rs.getTimestamp("created_at");
                Timestamp lastActiveAt = rs.getTimestamp("last_active_at");

                if (expiresAt == null || expiresAt.getTime() <= now) {
                    deleteByHash(tokenHash);
                    clearCookie(req, resp);
                    return null;
                }
                if (lastActiveAt != null && (now - lastActiveAt.getTime()) > IDLE_TIMEOUT_MS) {
                    deleteByHash(tokenHash);
                    clearCookie(req, resp);
                    return null;
                }

                int userId = rs.getInt("user_id");
                int storedVer = rs.getInt("session_version");
                String csrfToken = rs.getString("csrf_token");

                User user = userDAO.getUserById(userId);
                if (user == null || user.getSessionVersion() != storedVer) {
                    deleteByHash(tokenHash);
                    clearCookie(req, resp);
                    return null;
                }

                boolean privileged = user.isAdmin() || user.isClubPresident();
                long absMax = privileged ? ADMIN_ABSOLUTE_MAX_MS : STUDENT_ABSOLUTE_MAX_MS;
                if (createdAt != null && (now - createdAt.getTime()) > absMax) {
                    deleteByHash(tokenHash);
                    clearCookie(req, resp);
                    return null;
                }

                // Throttled sliding idle update (at most once per 60s)
                if (lastActiveAt == null || (now - lastActiveAt.getTime()) >= TOUCH_THROTTLE_MS) {
                    touchSession(tokenHash, now);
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
            AppLogger.log("ERROR", "SHARED_SESSION_READ_FAILED", "Failed to validate shared session",
                    Collections.singletonMap("error", e.getClass().getSimpleName()));
            return null;
        }
    }

    public static void touchIfNeeded(HttpServletRequest req) {
        String rawToken = extractCookie(req);
        if (rawToken == null || rawToken.isEmpty()) return;
        HttpSession session = req.getSession(false);
        if (session == null) return;

        long now = System.currentTimeMillis();
        Object lastTouchObj = session.getAttribute("sharedSessionLastTouchMs");
        if (lastTouchObj instanceof Long && (now - (Long) lastTouchObj) < TOUCH_THROTTLE_MS) {
            return;
        }
        String tokenHash = SecurityUtil.hashToken(rawToken);
        touchSession(tokenHash, now);
        session.setAttribute("sharedSessionLastTouchMs", now);
    }

    private static void touchSession(String tokenHash, long now) {
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(
                     "UPDATE shared_sessions SET last_active_at = ? WHERE session_token = ?")) {
            ps.setTimestamp(1, new Timestamp(now));
            ps.setString(2, tokenHash);
            ps.executeUpdate();
        } catch (SQLException e) {
            AppLogger.log("WARN", "SHARED_SESSION_TOUCH_FAILED", "Failed to update shared session idle timestamp",
                    Collections.singletonMap("error", e.getClass().getSimpleName()));
        }
    }

    public static void invalidate(HttpServletRequest req, HttpServletResponse resp) {
        String rawToken = extractCookie(req);
        if (rawToken != null && !rawToken.isEmpty()) {
            deleteByHash(SecurityUtil.hashToken(rawToken));
        }
        clearCookie(req, resp);
    }

    public static void clearCookie(HttpServletRequest req, HttpServletResponse resp) {
        if (resp == null) return;
        Cookie clear = new Cookie(COOKIE_NAME, "");
        clear.setHttpOnly(true);
        clear.setPath((req != null && !req.getContextPath().isEmpty()) ? req.getContextPath() : "/");
        clear.setMaxAge(0);
        resp.addCookie(clear);
    }

    public static void invalidateAllForUser(int userId) {
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement("DELETE FROM shared_sessions WHERE user_id = ?")) {
            ps.setInt(1, userId);
            ps.executeUpdate();
        } catch (SQLException e) {
            AppLogger.log("ERROR", "SHARED_SESSION_REVOKE_ALL_FAILED", "Failed to revoke shared sessions for user",
                    Collections.singletonMap("error", e.getClass().getSimpleName()));
        }
    }

    private static void deleteByHash(String tokenHash) {
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement("DELETE FROM shared_sessions WHERE session_token = ?")) {
            ps.setString(1, tokenHash);
            ps.executeUpdate();
        } catch (SQLException e) {
            AppLogger.log("ERROR", "SHARED_SESSION_DELETE_FAILED", "Failed to delete shared session row",
                    Collections.singletonMap("error", e.getClass().getSimpleName()));
        }
    }

    private static void maybeCleanupExpired(long now) {
        if (now - lastCleanupMs < CLEANUP_INTERVAL_MS) return;
        lastCleanupMs = now;
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(
                     "DELETE FROM shared_sessions WHERE expires_at < ? OR last_active_at < ?")) {
            ps.setTimestamp(1, new Timestamp(now));
            ps.setTimestamp(2, new Timestamp(now - IDLE_TIMEOUT_MS));
            ps.executeUpdate();
        } catch (SQLException e) {
            AppLogger.log("WARN", "SHARED_SESSION_CLEANUP_FAILED", "Failed to clean up expired shared sessions",
                    Collections.singletonMap("error", e.getClass().getSimpleName()));
        }
    }

    private static String extractCookie(HttpServletRequest req) {
        if (req == null) return null;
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
