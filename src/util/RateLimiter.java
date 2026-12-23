package util;

import java.util.concurrent.ConcurrentHashMap;

/**
 * Thread-safe, memory-bounded sliding-window rate limiter.
 * Uses separate buckets for IP, (IP + account), and account to tolerate
 * campus-wide NAT while preventing targeted brute force and indefinite victim lockouts.
 */
public class RateLimiter {

    private static final int MAX_ENTRIES = 10_000;
    private final ConcurrentHashMap<String, long[]> buckets = new ConcurrentHashMap<>();

    public boolean isBlocked(String key, int maxAttempts, long windowMs) {
        if (key == null || key.isEmpty()) return false;
        long now = System.currentTimeMillis();
        long[] data = buckets.get(key);
        if (data == null) return false;
        if (now - data[1] >= windowMs) {
            buckets.remove(key);
            return false;
        }
        return data[0] >= maxAttempts;
    }

    public long remainingSeconds(String key, long windowMs) {
        if (key == null || key.isEmpty()) return 0;
        long now = System.currentTimeMillis();
        long[] data = buckets.get(key);
        if (data == null) return 0;
        long remainingMs = windowMs - (now - data[1]);
        return remainingMs > 0 ? Math.max(1, remainingMs / 1000) : 0;
    }

    public void recordAttempt(String key, long windowMs) {
        if (key == null || key.isEmpty()) return;
        long now = System.currentTimeMillis();
        if (buckets.size() > MAX_ENTRIES) {
            buckets.entrySet().removeIf(e -> (now - e.getValue()[1]) >= windowMs);
        }
        buckets.compute(key, (k, v) -> {
            if (v == null || (now - v[1] >= windowMs)) {
                return new long[]{1L, now};
            }
            return new long[]{v[0] + 1L, v[1]};
        });
    }

    public void reset(String key) {
        if (key != null && !key.isEmpty()) {
            buckets.remove(key);
        }
    }
}
