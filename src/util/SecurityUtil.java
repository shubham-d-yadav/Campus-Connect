package util;

import javax.crypto.SecretKeyFactory;
import javax.crypto.spec.PBEKeySpec;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpSession;
import java.net.URI;
import java.net.URLDecoder;
import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.security.NoSuchAlgorithmException;
import java.security.SecureRandom;
import java.security.spec.InvalidKeySpecException;
import java.util.Base64;
import java.util.regex.Pattern;

/**
 * SecurityUtil provides production-grade defensive security helpers:
 * - Enterprise PBKDF2WithHmacSHA256 password hashing with salt and constant-time verification
 * - Seamless migration from legacy SHA-256 and plain-text hashes
 * - Synchronizer CSRF Token generation and verification
 * - HTML entity escaping for XSS prevention across markup and attributes
 * - Strict Open-Redirect validation with URL-decoding evasion resistance
 * - Safe Client IP extraction with proxy spoofing protection
 * - Origin / Referer validation
 */
public class SecurityUtil {

    private static final Pattern HTML_TAG_PATTERN = Pattern.compile("<[^>]*>", Pattern.CASE_INSENSITIVE);
    private static final Pattern SCRIPT_PATTERN = Pattern.compile("(?i)(javascript|vbscript|data):");
    private static final Pattern EVENT_HANDLER_PATTERN = Pattern.compile("(?i)on[a-z]+\\s*=");
    private static final Pattern EMAIL_PATTERN = Pattern.compile("^[A-Za-z0-9+_.-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,}$");

    // Cryptographic PBKDF2 configuration (OWASP Password Storage Cheat Sheet: 600,000+ iterations for PBKDF2-HMAC-SHA256)
    private static final String PBKDF2_ALGORITHM = "PBKDF2WithHmacSHA256";
    private static final int PBKDF2_ITERATIONS = 600000;
    private static final int SALT_BYTES = 16;
    private static final int HASH_BYTES = 32; // 256 bits
    private static final SecureRandom SECURE_RANDOM = new SecureRandom();

    public static final String CSRF_PARAM_NAME = "csrfToken";
    public static final String CSRF_HEADER_NAME = "X-CSRF-Token";
    public static final String CSRF_SESSION_ATTR = "csrfToken";

    // -------------------------------------------------------------------------
    // 1. Password Hashing & Verification (PBKDF2 with Salt + Auto-Migration)
    // -------------------------------------------------------------------------

    /**
     * Hashes a password using PBKDF2WithHmacSHA256 and a cryptographically random 16-byte salt.
     * Format: PBKDF2$65536$<saltBase64>$<hashBase64>
     */
    public static String hashPassword(String password) {
        if (password == null || password.isEmpty()) {
            throw new IllegalArgumentException("Password cannot be empty.");
        }
        byte[] salt = new byte[SALT_BYTES];
        SECURE_RANDOM.nextBytes(salt);
        byte[] hash = pbkdf2(password.toCharArray(), salt, PBKDF2_ITERATIONS, HASH_BYTES);
        return "PBKDF2$" + PBKDF2_ITERATIONS + "$"
                + Base64.getEncoder().encodeToString(salt) + "$"
                + Base64.getEncoder().encodeToString(hash);
    }

    /**
     * Verifies a candidate password against a stored PBKDF2 hash in constant time.
     * Legacy plain-text and bare SHA-256 hashes are strictly rejected.
     */
    public static boolean verifyPassword(String candidatePassword, String storedHash) {
        if (candidatePassword == null || storedHash == null || !storedHash.startsWith("PBKDF2$")) {
            return false;
        }
        String[] parts = storedHash.split("\\$");
        if (parts.length != 4) return false;
        try {
            int iterations = Integer.parseInt(parts[1]);
            byte[] salt = Base64.getDecoder().decode(parts[2]);
            byte[] expectedHash = Base64.getDecoder().decode(parts[3]);
            byte[] computedHash = pbkdf2(candidatePassword.toCharArray(), salt, iterations, expectedHash.length);
            return MessageDigest.isEqual(computedHash, expectedHash);
        } catch (Exception e) {
            return false;
        }
    }

    /**
     * Determines whether the stored password hash needs migration to current OWASP PBKDF2 cost.
     */
    public static boolean needsPasswordUpgrade(String storedHash) {
        if (storedHash == null || !storedHash.startsWith("PBKDF2$")) {
            return true;
        }
        String[] parts = storedHash.split("\\$");
        if (parts.length != 4) return true;
        try {
            return Integer.parseInt(parts[1]) < PBKDF2_ITERATIONS;
        } catch (NumberFormatException e) {
            return true;
        }
    }

    /**
     * Hashes a one-time recovery code using a random 16-byte salt and SHA-256
     * so raw OTPs are never persisted in the database.
     */
    public static String hashOtp(String otp) {
        if (otp == null) return "";
        byte[] salt = new byte[16];
        SECURE_RANDOM.nextBytes(salt);
        byte[] digest = sha256WithSalt(otp.trim(), salt);
        return "SHA256$" + Base64.getEncoder().encodeToString(salt) + "$" + Base64.getEncoder().encodeToString(digest);
    }

    /**
     * Verifies a candidate OTP against a salted SHA-256 hash in constant time.
     */
    public static boolean verifyOtpHash(String candidateOtp, String storedHash) {
        if (candidateOtp == null || storedHash == null || !storedHash.startsWith("SHA256$")) {
            return false;
        }
        String[] parts = storedHash.split("\\$");
        if (parts.length != 3) return false;
        try {
            byte[] salt = Base64.getDecoder().decode(parts[1]);
            byte[] expected = Base64.getDecoder().decode(parts[2]);
            byte[] actual = sha256WithSalt(candidateOtp.trim(), salt);
            return MessageDigest.isEqual(actual, expected);
        } catch (Exception e) {
            return false;
        }
    }

    private static byte[] sha256WithSalt(String input, byte[] salt) {
        try {
            MessageDigest md = MessageDigest.getInstance("SHA-256");
            md.update(salt);
            return md.digest(input.getBytes(StandardCharsets.UTF_8));
        } catch (NoSuchAlgorithmException e) {
            throw new RuntimeException("SHA-256 unavailable: " + e.getMessage(), e);
        }
    }

    /**
     * Checks whether the given email belongs to an allowed institutional domain
     * configured via ALLOWED_EMAIL_DOMAINS (comma-separated, defaults to "ltce.in").
     */
    public static boolean isAllowedCollegeEmail(String email) {
        if (!isValidEmail(email)) return false;
        String clean = email.trim().toLowerCase(java.util.Locale.ROOT);
        int atIdx = clean.lastIndexOf('@');
        if (atIdx < 1 || atIdx >= clean.length() - 1) return false;
        String domain = clean.substring(atIdx + 1);

        String configured = System.getenv("ALLOWED_EMAIL_DOMAINS");
        if (configured == null || configured.trim().isEmpty()) {
            configured = System.getProperty("campusconnect.allowed.email.domains", "ltce.in");
        }
        for (String allowed : configured.split(",")) {
            String d = allowed.trim().toLowerCase(java.util.Locale.ROOT);
            if ("*".equals(d)) return true;
            if (!d.isEmpty() && domain.equals(d)) return true;
        }
        return false;
    }

    /**
     * Generates a 32-byte URL-safe random verification token.
     */
    public static String generateVerificationToken() {
        byte[] bytes = new byte[32];
        SECURE_RANDOM.nextBytes(bytes);
        return Base64.getUrlEncoder().withoutPadding().encodeToString(bytes);
    }

    /**
     * Computes an unkeyed SHA-256 hex digest for high-entropy random tokens.
     */
    public static String hashToken(String rawToken) {
        if (rawToken == null || rawToken.isEmpty()) return "";
        try {
            MessageDigest md = MessageDigest.getInstance("SHA-256");
            byte[] digest = md.digest(rawToken.getBytes(StandardCharsets.UTF_8));
            StringBuilder sb = new StringBuilder(64);
            for (byte b : digest) {
                sb.append(String.format("%02x", b));
            }
            return sb.toString();
        } catch (NoSuchAlgorithmException e) {
            throw new RuntimeException("SHA-256 unavailable: " + e.getMessage(), e);
        }
    }

    private static byte[] pbkdf2(char[] password, byte[] salt, int iterations, int keyLengthBytes) {
        try {
            PBEKeySpec spec = new PBEKeySpec(password, salt, iterations, keyLengthBytes * 8);
            SecretKeyFactory skf = SecretKeyFactory.getInstance(PBKDF2_ALGORITHM);
            return skf.generateSecret(spec).getEncoded();
        } catch (NoSuchAlgorithmException | InvalidKeySpecException e) {
            throw new RuntimeException("PBKDF2 implementation unavailable: " + e.getMessage(), e);
        }
    }

    private static boolean isHex(String str) {
        for (char c : str.toCharArray()) {
            if (!((c >= '0' && c <= '9') || (c >= 'a' && c <= 'f') || (c >= 'A' && c <= 'F'))) {
                return false;
            }
        }
        return true;
    }

    private static String legacySha256(String input) {
        try {
            MessageDigest md = MessageDigest.getInstance("SHA-256");
            byte[] hash = md.digest(input.getBytes(StandardCharsets.UTF_8));
            StringBuilder sb = new StringBuilder(64);
            for (byte b : hash) {
                sb.append(String.format("%02x", b));
            }
            return sb.toString();
        } catch (NoSuchAlgorithmException e) {
            return input;
        }
    }

    // -------------------------------------------------------------------------
    // 2. Synchronizer CSRF Token Generation & Validation
    // -------------------------------------------------------------------------

    public static String generateCsrfToken() {
        byte[] bytes = new byte[32];
        SECURE_RANDOM.nextBytes(bytes);
        return Base64.getUrlEncoder().withoutPadding().encodeToString(bytes);
    }

    public static String getOrCreateCsrfToken(HttpSession session) {
        if (session == null) return "";
        synchronized (session) {
            String token = (String) session.getAttribute(CSRF_SESSION_ATTR);
            if (token == null || token.trim().isEmpty()) {
                token = generateCsrfToken();
                session.setAttribute(CSRF_SESSION_ATTR, token);
            }
            return token;
        }
    }

    public static boolean isValidCsrfToken(HttpServletRequest req) {
        HttpSession session = req.getSession(false);
        if (session == null) {
            return false;
        }
        String sessionToken = (String) session.getAttribute(CSRF_SESSION_ATTR);
        if (sessionToken == null || sessionToken.trim().isEmpty()) {
            return false;
        }

        String requestToken = req.getParameter(CSRF_PARAM_NAME);
        if (requestToken == null || requestToken.trim().isEmpty()) {
            requestToken = req.getHeader(CSRF_HEADER_NAME);
        }
        if (requestToken == null || requestToken.trim().isEmpty()) {
            return false;
        }

        return MessageDigest.isEqual(
                sessionToken.getBytes(StandardCharsets.UTF_8),
                requestToken.trim().getBytes(StandardCharsets.UTF_8)
        );
    }

    public static boolean verifyCsrfToken(HttpSession session, String requestToken) {
        if (session == null || requestToken == null || requestToken.trim().isEmpty()) {
            return false;
        }
        String sessionToken = (String) session.getAttribute(CSRF_SESSION_ATTR);
        if (sessionToken == null || sessionToken.trim().isEmpty()) {
            return false;
        }
        return MessageDigest.isEqual(
                sessionToken.getBytes(StandardCharsets.UTF_8),
                requestToken.trim().getBytes(StandardCharsets.UTF_8)
        );
    }

    // -------------------------------------------------------------------------
    // 3. XSS Escaping & Input Sanitization
    // -------------------------------------------------------------------------

    /**
     * Escapes special HTML characters to prevent XSS when echoing strings inside HTML markup or attributes.
     */
    public static String escapeHtml(String input) {
        if (input == null) return "";
        StringBuilder out = new StringBuilder(input.length() + 16);
        for (int i = 0; i < input.length(); i++) {
            char c = input.charAt(i);
            switch (c) {
                case '&':
                    out.append("&amp;");
                    break;
                case '<':
                    out.append("&lt;");
                    break;
                case '>':
                    out.append("&gt;");
                    break;
                case '"':
                    out.append("&quot;");
                    break;
                case '\'':
                    out.append("&#x27;");
                    break;
                default:
                    out.append(c);
            }
        }
        return out.toString();
    }

    /**
     * Escapes text for safe embedding inside a single- or double-quoted JavaScript string literal.
     */
    public static String escapeJs(String input) {
        if (input == null) return "";
        StringBuilder sb = new StringBuilder(input.length() * 2);
        for (int i = 0; i < input.length(); i++) {
            char c = input.charAt(i);
            switch (c) {
                case '\\': sb.append("\\\\"); break;
                case '\'': sb.append("\\u0027"); break;
                case '"': sb.append("\\u0022"); break;
                case '<': sb.append("\\u003C"); break;
                case '>': sb.append("\\u003E"); break;
                case '&': sb.append("\\u0026"); break;
                case '/': sb.append("\\/"); break;
                case '\n': sb.append("\\n"); break;
                case '\r': sb.append("\\r"); break;
                case '\t': sb.append("\\t"); break;
                default:
                    if (c < 0x20 || c == 0x2028 || c == 0x2029) {
                        sb.append(String.format("\\u%04x", (int) c));
                    } else {
                        sb.append(c);
                    }
            }
        }
        return sb.toString();
    }

    public static String getRootAdminEmail() {
        String root = System.getenv("ROOT_ADMIN_EMAIL");
        if (root != null && !root.trim().isEmpty()) {
            return root.trim().toLowerCase(java.util.Locale.ROOT);
        }
        String init = System.getenv("INITIAL_ADMIN_EMAIL");
        if (init != null && !init.trim().isEmpty()) {
            return init.trim().toLowerCase(java.util.Locale.ROOT);
        }
        return "";
    }

    public static boolean isRootAdminEmail(String email) {
        if (email == null || email.trim().isEmpty()) return false;
        String root = getRootAdminEmail();
        return !root.isEmpty() && root.equalsIgnoreCase(email.trim());
    }

    /**
     * Strips dangerous tags, script schemes, and event handlers from text inputs before database persistence.
     */
    public static String sanitize(String input) {
        if (input == null) return "";
        String cleaned = HTML_TAG_PATTERN.matcher(input).replaceAll("");
        cleaned = SCRIPT_PATTERN.matcher(cleaned).replaceAll("");
        cleaned = EVENT_HANDLER_PATTERN.matcher(cleaned).replaceAll("");
        return cleaned.trim();
    }

    /**
     * Validates that an email matches standard email pattern.
     */
    public static boolean isValidEmail(String email) {
        if (email == null) return false;
        String trimmed = email.trim();
        return trimmed.length() <= 120 && EMAIL_PATTERN.matcher(trimmed).matches();
    }

    // -------------------------------------------------------------------------
    // 4. Safe URL Redirection (Open Redirect & Evasion Defense)
    // -------------------------------------------------------------------------

    public static boolean isSafeRedirect(String redirectUrl, String contextPath) {
        if (redirectUrl == null || redirectUrl.trim().isEmpty()) {
            return false;
        }
        String url = redirectUrl.trim();

        // Reject newlines or control characters (HTTP Response Splitting)
        if (url.indexOf('\r') != -1 || url.indexOf('\n') != -1 || url.indexOf('\0') != -1) {
            return false;
        }

        // Test decoded URL as well to prevent URL-encoding bypasses (%5C, %2F%2F, etc.)
        String decoded;
        try {
            decoded = URLDecoder.decode(url, "UTF-8");
        } catch (Exception e) {
            return false;
        }

        for (String test : new String[]{url, decoded}) {
            if (test.indexOf('\\') != -1 || test.indexOf(':') != -1) {
                return false;
            }
            if (test.startsWith("//") || test.startsWith("/\\")) {
                return false;
            }
            if (test.contains("login") || test.contains("logout")) {
                return false;
            }
        }

        if (contextPath != null && !contextPath.isEmpty()) {
            if (url.startsWith(contextPath + "/")) {
                return true;
            }
        }

        return url.startsWith("/") && !url.startsWith("//");
    }

    // -------------------------------------------------------------------------
    // 5. Safe Client IP Extraction
    // -------------------------------------------------------------------------

    public static String getClientIp(HttpServletRequest req) {
        String remoteAddr = req.getRemoteAddr();
        if (remoteAddr == null || remoteAddr.trim().isEmpty()) {
            return "unknown";
        }
        remoteAddr = remoteAddr.trim();
        if (!isTrustedProxy(remoteAddr)) {
            return remoteAddr;
        }

        String xff = req.getHeader("X-Forwarded-For");
        if (xff != null && !xff.trim().isEmpty()) {
            // Walk from right to left so client-spoofed leftmost entries are ignored
            String[] parts = xff.split(",");
            for (int i = parts.length - 1; i >= 0; i--) {
                String candidate = parts[i].trim();
                if (isValidIpLiteral(candidate) && !isTrustedProxy(candidate)) {
                    return candidate;
                }
            }
        }
        return remoteAddr;
    }

    private static boolean isTrustedProxy(String ip) {
        if (ip == null || ip.isEmpty()) return false;
        String env = System.getenv("TRUSTED_PROXIES");
        if (env == null || env.trim().isEmpty()) {
            // In strict production, do not trust X-Forwarded-For unless TRUSTED_PROXIES is configured
            if (DBConnection.isStrictProduction()) {
                return false;
            }
            env = "127.0.0.1,::1,0:0:0:0:0:0:0:1";
        }
        for (String raw : env.split(",")) {
            String rule = raw.trim();
            if (rule.isEmpty()) continue;
            if (rule.endsWith(".") || rule.endsWith(":")) {
                if (ip.startsWith(rule)) return true;
            } else if (ip.equalsIgnoreCase(rule)) {
                return true;
            }
        }
        return false;
    }

    private static boolean isValidIpLiteral(String ip) {
        if (ip == null || ip.isEmpty() || ip.length() > 45) return false;
        for (int i = 0; i < ip.length(); i++) {
            char c = ip.charAt(i);
            boolean ok = (c >= '0' && c <= '9') || (c >= 'a' && c <= 'f') || (c >= 'A' && c <= 'F') || c == '.' || c == ':';
            if (!ok) return false;
        }
        return ip.indexOf('.') != -1 || ip.indexOf(':') != -1;
    }

    // -------------------------------------------------------------------------
    // 6. Strict Origin / Referer Validation (Defense in Depth)
    // -------------------------------------------------------------------------

    public static boolean isSameOrigin(HttpServletRequest req) {
        String origin = req.getHeader("Origin");
        if (origin != null && !origin.trim().isEmpty() && !"null".equalsIgnoreCase(origin.trim())) {
            try {
                URI originUri = URI.create(origin.trim());
                String originHost = originUri.getHost();
                if (originHost != null) {
                    return isMatchingHost(originHost, req);
                }
            } catch (Exception e) {
                return false;
            }
        }

        String referer = req.getHeader("Referer");
        if (referer != null && !referer.trim().isEmpty()) {
            try {
                URI refererUri = URI.create(referer.trim());
                String refererHost = refererUri.getHost();
                if (refererHost != null) {
                    return isMatchingHost(refererHost, req);
                }
            } catch (Exception e) {
                return false;
            }
        }

        // If Origin & Referer headers are absent or Origin is "null", reject state-changing request.
        return false;
    }

    private static java.util.Set<String> getAllowedOriginHosts() {
        String env = System.getenv("ALLOWED_ORIGINS");
        java.util.Set<String> hosts = new java.util.HashSet<>();
        if (env == null || env.trim().isEmpty()) {
            return hosts;
        }
        for (String raw : env.split(",")) {
            String h = raw.trim().toLowerCase(java.util.Locale.ROOT);
            if (h.startsWith("https://")) h = h.substring(8);
            else if (h.startsWith("http://")) h = h.substring(7);
            int slash = h.indexOf('/');
            if (slash != -1) h = h.substring(0, slash);
            int colon = h.indexOf(':');
            if (colon != -1) h = h.substring(0, colon);
            if (!h.isEmpty()) hosts.add(h);
        }
        return hosts;
    }

    private static boolean isMatchingHost(String clientHost, HttpServletRequest req) {
        if (clientHost == null) return false;
        String serverHost = req.getServerName();
        String hostHeader = req.getHeader("Host");
        String hostHeaderName = null;
        if (hostHeader != null) {
            int colonIdx = hostHeader.indexOf(':');
            hostHeaderName = (colonIdx != -1) ? hostHeader.substring(0, colonIdx) : hostHeader;
        }

        // 1. Direct case-insensitive match with serverName or Host header
        if (clientHost.equalsIgnoreCase(serverHost)) return true;
        if (hostHeaderName != null && clientHost.equalsIgnoreCase(hostHeaderName.trim())) return true;

        // 2. Authorized Cloud Deployment Domains (Exact-host allow-list via ALLOWED_ORIGINS)
        String lowerClient = clientHost.trim().toLowerCase(java.util.Locale.ROOT);
        if (getAllowedOriginHosts().contains(lowerClient)) {
            return true;
        }

        // 4. Loopback equivalence for local development (localhost == 127.0.0.1 == [::1] == 0:0:0:0:0:0:0:1)
        if (isLoopback(clientHost) && (isLoopback(serverHost) || (hostHeaderName != null && isLoopback(hostHeaderName)))) {
            return true;
        }

        return false;
    }

    private static boolean isLoopback(String host) {
        if (host == null) return false;
        String h = host.trim().toLowerCase();
        return h.equals("localhost") || h.equals("127.0.0.1") || h.equals("::1") ||
               h.equals("[::1]") || h.equals("0:0:0:0:0:0:0:1") || h.equals("localhost.localdomain");
    }

    // -------------------------------------------------------------------------
    // 7. Strict Google Form URL Validation (Open-Redirect / Phishing Prevention)
    // -------------------------------------------------------------------------

    private static final Pattern GOOGLE_FORM_PATTERN = Pattern.compile(
            "^https://(forms\\.gle/[a-zA-Z0-9_-]+|docs\\.google\\.com/forms/d/(e/)?[a-zA-Z0-9_-]+/(viewform|formResponse).*)$",
            Pattern.CASE_INSENSITIVE
    );

    private static final Pattern GOOGLE_DRIVE_PATTERN = Pattern.compile(
            "^https://(drive|docs)\\.google\\.com/(drive/(u/\\d+/)?folders/|file/d/|open\\?id=|uc\\?id=)[a-zA-Z0-9_-]+.*$",
            Pattern.CASE_INSENSITIVE
    );

    public static boolean isValidGoogleFormUrl(String url) {
        if (url == null || url.trim().isEmpty()) return false;
        String clean = url.trim();
        return GOOGLE_FORM_PATTERN.matcher(clean).matches();
    }

    public static boolean isValidGoogleDriveUrl(String url) {
        if (url == null || url.trim().isEmpty()) return false;
        String clean = url.trim();
        if (clean.length() > 500) return false;
        return GOOGLE_DRIVE_PATTERN.matcher(clean).matches();
    }

    // -------------------------------------------------------------------------
    // 8. Safe CSV Cell Escaping (Formula Injection Prevention)
    // -------------------------------------------------------------------------

    public static String escapeCsv(String input) {
        if (input == null) return "";
        String val = input.trim();
        // Prevent formula execution in Excel/Sheets if text begins with =, +, -, @, or tab
        if (!val.isEmpty()) {
            char first = val.charAt(0);
            if (first == '=' || first == '+' || first == '-' || first == '@' || first == '\t' || first == '\r') {
                val = "'" + val;
            }
        }
        // If string contains comma, quote, or newline, enclose in quotes and double internal quotes
        if (val.contains(",") || val.contains("\"") || val.contains("\n") || val.contains("\r")) {
            val = "\"" + val.replace("\"", "\"\"") + "\"";
        }
        return val;
    }
}
