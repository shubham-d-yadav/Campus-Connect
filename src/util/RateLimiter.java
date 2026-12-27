package util;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.concurrent.ConcurrentHashMap;

/**
 * Shared, database-backed sliding-window rate limiter (R10/R18).
 * Persists counters in `rate_limits` so limits hold across restarts and multiple instances,
 * with a bounded in-memory fallback if the database is temporarily unavailable.
 */
public class RateLimiter {

    private static final int MAX_LOCAL_ENTRIES = 10_000;
    private static final long CLEANUP_INTERVAL_MS = 60_000L;
    private static volatile long lastCleanupMs = 0L;

    private final ConcurrentHashMap<String, long[]> localFallback = new ConcurrentHashMap<>();

    public boolean isBlocked(String key, int maxAttempts, long windowMs) {
        if (key == null || key.isEmpty()) return false;
        long now = System.currentTimeMillis();
        String dbKey = boundKey(key);

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(
                     "SELECT attempts, window_start_ms FROM rate_limits WHERE rate_key = ?")) {
            ps.setString(1, dbKey);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    int attempts = rs.getInt("attempts");
                    long startMs = rs.getLong("window_start_ms");
                    if (now - startMs >= windowMs) {
                        reset(dbKey);
                        return false;
                    }
                    return attempts >= maxAttempts;
                }
                return false;
            }
        } catch (SQLException e) {
            return isBlockedLocal(dbKey, maxAttempts, windowMs, now);
        }
    }

    public long remainingSeconds(String key, long windowMs) {
        if (key == null || key.isEmpty()) return 0;
        long now = System.currentTimeMillis();
        String dbKey = boundKey(key);

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(
                     "SELECT window_start_ms FROM rate_limits WHERE rate_key = ?")) {
            ps.setString(1, dbKey);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    long startMs = rs.getLong("window_start_ms");
                    long remainingMs = windowMs - (now - startMs);
                    return remainingMs > 0 ? Math.max(1L, remainingMs / 1000L) : 0L;
                }
                return 0L;
            }
        } catch (SQLException e) {
            long[] data = localFallback.get(dbKey);
            if (data == null) return 0L;
            long remainingMs = windowMs - (now - data[1]);
            return remainingMs > 0 ? Math.max(1L, remainingMs / 1000L) : 0L;
        }
    }

    public void recordAttempt(String key, long windowMs) {
        if (key == null || key.isEmpty()) return;
        long now = System.currentTimeMillis();
        long expiresAt = now + windowMs;
        long cutoff = now - windowMs;
        String dbKey = boundKey(key);
        maybeCleanupExpired(now);

        String upsertSql =
                "INSERT INTO rate_limits (rate_key, attempts, window_start_ms, expires_at_ms) " +
                "VALUES (?, 1, ?, ?) " +
                "ON DUPLICATE KEY UPDATE " +
                "attempts = CASE WHEN window_start_ms <= ? THEN 1 ELSE attempts + 1 END, " +
                "window_start_ms = CASE WHEN window_start_ms <= ? THEN ? ELSE window_start_ms END, " +
                "expires_at_ms = ?";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(upsertSql)) {
            ps.setString(1, dbKey);
            ps.setLong(2, now);
            ps.setLong(3, expiresAt);
            ps.setLong(4, cutoff);
            ps.setLong(5, cutoff);
            ps.setLong(6, now);
            ps.setLong(7, expiresAt);
            ps.executeUpdate();
        } catch (SQLException e) {
            recordAttemptLocal(dbKey, windowMs, now);
        }
    }

    public void reset(String key) {
        if (key == null || key.isEmpty()) return;
        String dbKey = boundKey(key);
        localFallback.remove(dbKey);
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement("DELETE FROM rate_limits WHERE rate_key = ?")) {
            ps.setString(1, dbKey);
            ps.executeUpdate();
        } catch (SQLException ignored) {}
    }

    private void maybeCleanupExpired(long now) {
        if (now - lastCleanupMs < CLEANUP_INTERVAL_MS) return;
        lastCleanupMs = now;
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement("DELETE FROM rate_limits WHERE expires_at_ms < ?")) {
            ps.setLong(1, now);
            ps.executeUpdate();
        } catch (SQLException ignored) {}
    }

    private boolean isBlockedLocal(String key, int maxAttempts, long windowMs, long now) {
        long[] data = localFallback.get(key);
        if (data == null) return false;
        if (now - data[1] >= windowMs) {
            localFallback.remove(key);
            return false;
        }
        return data[0] >= maxAttempts;
    }

    private void recordAttemptLocal(String key, long windowMs, long now) {
        if (localFallback.size() > MAX_LOCAL_ENTRIES) {
            localFallback.entrySet().removeIf(e -> (now - e.getValue()[1]) >= windowMs);
        }
        localFallback.compute(key, (k, v) -> {
            if (v == null || (now - v[1] >= windowMs)) {
                return new long[]{1L, now};
            }
            return new long[]{v[0] + 1L, v[1]};
        });
    }

    private static String boundKey(String key) {
        return key.length() > 250 ? key.substring(0, 250) : key;
    }
}
