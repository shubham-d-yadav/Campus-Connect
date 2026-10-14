# CampusConnect: Application Security Architecture & Defensive Audit

---

## 1. Defensive Security Posture: Enterprise Defense-in-Depth

CampusConnect implements an industry-standard **Defense-in-Depth** security architecture designed to resist common web vulnerabilities as defined by the **OWASP Top 10 (2021)**:

```
                            +-------------------------------------------------+
                            |          Incoming HTTP Client Request           |
                            +-------------------------------------------------+
                                                     |
                                                     v
                            +-------------------------------------------------+
                            | 1. HTTP Security Headers Filter                 |
                            |    - Content-Security-Policy                    |
                            |    - X-Frame-Options: DENY                      |
                            |    - X-Content-Type-Options: nosniff            |
                            |    - Referrer-Policy: strict-origin             |
                            +-------------------------------------------------+
                                                     |
                                                     v
                            +-------------------------------------------------+
                            | 2. Synchronizer CSRF & Origin Verification     |
                            |    - Cryptographic 32-byte session tokens       |
                            |    - Origin / Referer domain matching           |
                            +-------------------------------------------------+
                                                     |
                                                     v
                            +-------------------------------------------------+
                            | 3. Role-Based Access Filter (`/admin/*`)        |
                            |    - Enforces ADMIN / PRESIDENT roles           |
                            |    - Prevents direct JSP template leakage       |
                            +-------------------------------------------------+
                                                     |
                                                     v
                            +-------------------------------------------------+
                            | 4. Controller & Cryptography Layer              |
                            |    - PBKDF2WithHmacSHA256 (65,536 iterations)   |
                            |    - Session Fixation: req.changeSessionId()    |
                            |    - Safe Redirection & Open-Redirect Defense   |
                            +-------------------------------------------------+
                                                     |
                                                     v
                            +-------------------------------------------------+
                            | 5. Database Layer (DAOs)                        |
                            |    - 100% Parameterized PreparedStatements      |
                            |    - Zero SQL concatenation                     |
                            |    - Pessimistic Row Locking (FOR UPDATE)       |
                            |    - Safe CSV Formula Neutralization            |
                            +-------------------------------------------------+
```

---

## 2. Authentication & Password Cryptography

### PBKDF2 with HMAC-SHA256 Implementation
User passwords are never stored in plain text. Passwords are cryptographically salted and hashed in `src/util/SecurityUtil.java`:
* **Algorithm:** `PBKDF2WithHmacSHA256`
* **Iterations:** `65,536` (conforms to current OWASP recommendations)
* **Salt:** 16 cryptographically random bytes generated via `java.security.SecureRandom`
* **Derived Key Length:** 256 bits (32 bytes)
* **Storage Format:** Standardized modular format:
  `PBKDF2$65536$<base64_salt>$<base64_hash>`

```java
public static String hashPassword(String password) {
    byte[] salt = new byte[16];
    SECURE_RANDOM.nextBytes(salt);
    byte[] hash = pbkdf2(password.toCharArray(), salt, 65536, 32);
    return "PBKDF2$65536$" + Base64.getEncoder().encodeToString(salt) + "$" + Base64.getEncoder().encodeToString(hash);
}
```

### Constant-Time Verification & Side-Channel Defense
To eliminate **timing attacks** (where an attacker deduces characters based on computation time differences), password comparison uses `MessageDigest.isEqual()`:

```java
return MessageDigest.isEqual(computedHash, expectedHash);
```

### Transparent Auto-Migration of Legacy Accounts
If a user authenticates with an old SHA-256 hash or legacy plain-text seed password, `UserDAO.authenticate()` verifies the credential and immediately upgrades the database record to a PBKDF2 salted hash without requiring the student to reset their password:

```java
if (util.SecurityUtil.needsPasswordUpgrade(storedHash)) {
    upgradePassword(rs.getInt("id"), util.SecurityUtil.hashPassword(password));
}
```

---

## 3. Session Security & Fixation Defense

### Session Fixation Elimination
A common vulnerability occurs when a user keeps the same session identifier before and after logging in. CampusConnect eliminates this in `LoginServlet.java`:

```java
// Session Fixation Defense: Generates new JSESSIONID upon authentication
req.changeSessionId();
```

### Session Configuration (`WebContent/WEB-INF/web.xml`)
* **Session Timeout:** 30 minutes of inactivity.
* **HttpOnly Flag:** Enforced via `<http-only>true</http-only>` to block client-side JavaScript access via `document.cookie` (mitigating session hijacking via XSS).
* **Tracking Mode:** Strictly set to `COOKIE` (disables URL session rewriting, e.g., `;jsessionid=...` which leaks in access logs).

---

## 4. Role-Based Access Control (RBAC) & Boundary Isolation

### Filter-Level Protection (`AdminAuthFilter.java`)
Configured in `web.xml` on `/admin/*`, `AdminAuthFilter` intercepts both servlet calls and direct JSP requests:
* If the user session is absent: Redirects to `/login?redirect=...`.
* If the user has role `STUDENT`: Redirects to `/dashboard?error=unauthorized`.
* Permitted roles: `ADMIN` and `PRESIDENT`.

### Domain Boundary Isolation (Club President Scoping)
Club presidents cannot tamper with events belonging to competing student chapters. In `AdminEventServlet.java`:

```java
if (!currentUser.canManageClub(event.getOrganizerName())) {
    resp.sendRedirect(req.getContextPath() + "/admin/dashboard?error=unauthorized");
    return;
}
```

---

## 5. Cross-Site Request Forgery (CSRF) Protection

### Synchronizer Token Pattern
1. Every authenticated session generates a cryptographically secure 32-byte token stored in `session.getAttribute("csrfToken")`.
2. All state-modifying HTML forms include a hidden CSRF token input:
   ```html
   <input type="hidden" name="csrfToken" value="${sessionScope.csrfToken}">
   ```
3. On incoming POST requests, `SecurityUtil.isValidCsrfToken(req)` compares the parameter or `X-CSRF-Token` header against the session attribute in constant time.

### Origin / Referer Verification
`SecurityUtil.isSameOrigin(req)` performs secondary defense-in-depth by matching the `Origin` and `Referer` headers against the server host, accounting for reverse proxies (`X-Forwarded-Host`) and loopback interfaces.

---

## 6. Injection Defense Matrix

| Vulnerability Type | Attack Vector | CampusConnect Engineered Defense |
| :--- | :--- | :--- |
| **SQL Injection (SQLi)** | `' OR 1=1 --` injected into login, search, or filters. | **100% PreparedStatement Parameterization**: Zero dynamic SQL string concatenation. All user inputs bound via `ps.setString()`, `ps.setInt()`, or `ps.setObject()`. |
| **Cross-Site Scripting (XSS)** | `<script>alert(1)</script>` in event description or name. | **Defensive HTML Entity Escaping (`SecurityUtil.escapeHtml()`)**: Characters `&`, `<`, `>`, `"`, `'` are replaced with safe entities (`&amp;`, `&lt;`, etc.). Input sanitization strips dangerous tags. |
| **Formula Injection (CSV Injection)** | `=cmd|' /C calc'!A0` injected in name exported to Excel. | **Safe CSV Sanitization (`SecurityUtil.escapeCsv()`)**: Prepends single quote (`'`) if text begins with `=`, `+`, `-`, `@`, or `\t`, preventing spreadsheet formula execution. |
| **Open Redirection** | `GET /login?redirect=https://evil-phishing.com` | **Strict Whitelist & Decoded URL Validation (`SecurityUtil.isSafeRedirect()`)**: Rejects protocol schemes (`:`), backslashes (`\`), double slashes (`//`), and URL-encoding bypasses. |
| **Google Form Phishing** | Malicious URLs submitted as external event registration forms. | **Strict Regex Verification (`SecurityUtil.isValidGoogleFormUrl()`)**: Restricts URLs strictly to `https://forms.gle/...` and `https://docs.google.com/forms/...`. |

---

## 7. HTTP Security Headers (`SecurityHeadersFilter.java`)

Every HTTP response emitted by the application contains defensive headers:

```http
X-Frame-Options: DENY
X-Content-Type-Options: nosniff
X-XSS-Protection: 1; mode=block
Referrer-Policy: strict-origin-when-cross-origin
Permissions-Policy: camera=(), microphone=(), geolocation=()
Content-Security-Policy: default-src 'self'; script-src 'self' 'unsafe-inline'; style-src 'self' 'unsafe-inline' https://fonts.googleapis.com; font-src 'self' https://fonts.gstatic.com; img-src 'self' data: https:;
```

---

## 8. Automated Security Test Harness (`tests/test_security_audit.ps1`)

The repository includes a comprehensive automated PowerShell test suite verifying all 15 security defenses against a live Tomcat instance:

```powershell
powershell -ExecutionPolicy Bypass -File tests/test_security_audit.ps1
```

* **Test 1:** Unauthenticated Admin Route & Direct JSP Interception (Verified HTTP 302 to Login).
* **Test 2:** Student Login, Session Fixation Defense & PBKDF2 Upgrade (Verified `JSESSIONID` changes).
* **Test 3:** RBAC Role Escalation Attempt (Verified Student rejected from `/admin/*`).
* **Test 4:** CSRF Token Missing & Tampered Post Rejection (Verified HTTP 403 / Redirect).
* **Test 5:** SQL Injection in Login Parameters (Verified safe parameterized rejection).
* **Test 6:** SQL Injection in Catalog Search & Filter (Verified parameterized safety).
* **Test 7:** Stored XSS Script Tag Neutralization (Verified entity escaping).
* **Test 8:** Open Redirect via Parameter & URL-Encoded Bypass (Verified rejected).
* **Test 9:** CSV Formula Injection Sanitization (Verified quote escaping).
* **Test 10:** Club President Cross-Club Isolation (Verified cannot edit external club events).
* **Test 11:** Google Form Phishing URL Rejection (Verified invalid domains rejected).
* **Test 12:** HTTP Security Headers Presence (CSP, X-Frame-Options, X-Content-Type-Options).
* **Test 13:** Session Cookie HttpOnly Verification (Verified HttpOnly set).
* **Test 14:** Custom 404 & 500 Error Page Leakage Defense (No raw Tomcat stack traces).
* **Test 15:** Concurrent Race Condition Zero Overbooking (Verified capacity invariant holds).
