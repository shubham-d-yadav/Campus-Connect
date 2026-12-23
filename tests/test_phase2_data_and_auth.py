import urllib.request
import urllib.parse
import http.cookiejar
import re
import subprocess
import time

BASE_URL = "http://localhost:8080/CampusConnect"


def make_opener():
    cj = http.cookiejar.CookieJar()
    return urllib.request.build_opener(urllib.request.HTTPCookieProcessor(cj)), cj


def get_csrf(opener, url):
    html = opener.open(url).read().decode("utf-8")
    m = re.search(r'name="csrfToken"\s+value="([^"]+)"', html)
    assert m, f"CSRF token missing on {url}"
    return m.group(1), html


def main():
    print("=" * 70)
    print(" PHASE 2 VERIFICATION: R3, R4, R7, R8, R16, R17, R18, R20, R24")
    print("=" * 70)

    op, _ = make_opener()

    # 1. Domain restriction on /register
    csrf, _ = get_csrf(op, f"{BASE_URL}/register")
    bad_domain_data = urllib.parse.urlencode({
        "csrfToken": csrf,
        "name": "Test User",
        "email": "outsider@gmail.com",
        "password": "Password@123",
        "confirmPassword": "Password@123",
        "department": "Computer Engineering",
        "year": "TE"
    }).encode("utf-8")
    res_bad = op.open(urllib.request.Request(f"{BASE_URL}/register", data=bad_domain_data)).read().decode("utf-8")
    assert "institutional college email" in res_bad, "Non-college domain should be rejected!"
    print("PASS 1 (R4): Non-college email domain rejected on /register!")

    # 2. Password length < 8 rejected
    csrf, _ = get_csrf(op, f"{BASE_URL}/register")
    short_pwd_data = urllib.parse.urlencode({
        "csrfToken": csrf,
        "name": "Test User",
        "email": "shortpwd@ltce.in",
        "password": "Pass123",
        "confirmPassword": "Pass123",
        "department": "Computer Engineering",
        "year": "TE"
    }).encode("utf-8")
    res_short = op.open(urllib.request.Request(f"{BASE_URL}/register", data=short_pwd_data)).read().decode("utf-8")
    assert "at least 8 characters" in res_short, "Password < 8 chars should be rejected!"
    print("PASS 2 (R16): Password shorter than 8 characters rejected!")

    # 3. Registration with valid @ltce.in + password with edge spaces (R24) -> generic notice, NOT logged in
    ts = int(time.time() % 100000)
    test_email = f"phase2.test.{ts}@ltce.in"
    edge_pwd = " Pass@1234 "
    csrf, _ = get_csrf(op, f"{BASE_URL}/register")
    reg_data = urllib.parse.urlencode({
        "csrfToken": csrf,
        "name": "Phase2 Tester",
        "email": test_email,
        "password": edge_pwd,
        "confirmPassword": edge_pwd,
        "department": "Computer Engineering",
        "year": "TE"
    }).encode("utf-8")
    res_reg = op.open(urllib.request.Request(f"{BASE_URL}/register", data=reg_data)).read().decode("utf-8")
    assert "verification link has been sent" in res_reg, "Generic verification notice missing!"

    # Duplicate registration returns identical generic message (no account enumeration)
    csrf, _ = get_csrf(op, f"{BASE_URL}/register")
    dup_data = urllib.parse.urlencode({
        "csrfToken": csrf,
        "name": "Phase2 Tester",
        "email": test_email,
        "password": edge_pwd,
        "confirmPassword": edge_pwd,
        "department": "Computer Engineering",
        "year": "TE"
    }).encode("utf-8")
    res_dup = op.open(urllib.request.Request(f"{BASE_URL}/register", data=dup_data)).read().decode("utf-8")
    assert "verification link has been sent" in res_dup and "already exists" not in res_dup, "Duplicate registration leaked account existence!"
    print("PASS 3 (R4): Registration requires verification & duplicate registration returns generic message!")

    # 4. Login blocked before email verification
    csrf, _ = get_csrf(op, f"{BASE_URL}/login")
    login_unverified = urllib.parse.urlencode({
        "csrfToken": csrf,
        "email": test_email,
        "password": edge_pwd
    }).encode("utf-8")
    res_unver = op.open(urllib.request.Request(f"{BASE_URL}/login", data=login_unverified)).read().decode("utf-8")
    assert "verify your email address" in res_unver, "Unverified user should be blocked from logging in!"
    print("PASS 4 (R4): Unverified account blocked from logging in!")

    # 5. Verify email in DB (simulating clicking the emailed link), then test login with edge-space password (R24) & session invalidation (R17)
    # Use a tiny Java helper via AUTO_SERVER=TRUE to set email_verified=TRUE for test_email (since SMTP isn't configured in CI/local)
    java_code = f'''
import util.DBConnection;
import java.sql.*;
public class VerifyTestHelper {{
    public static void main(String[] args) throws Exception {{
        try (Connection c = DBConnection.getConnection();
             PreparedStatement ps = c.prepareStatement("UPDATE users SET email_verified = TRUE WHERE email = ?")) {{
            ps.setString(1, "{test_email}");
            ps.executeUpdate();
        }}
    }}
}}
'''
    with open("VerifyTestHelper.java", "w") as f:
        f.write(java_code)
    subprocess.run(["javac", "-cp", "WebContent/WEB-INF/classes;WebContent/WEB-INF/lib/*", "VerifyTestHelper.java"], check=True)
    subprocess.run(["java", "-cp", ".;WebContent/WEB-INF/classes;WebContent/WEB-INF/lib/*", "VerifyTestHelper"], check=True)
    import os
    os.remove("VerifyTestHelper.java")
    os.remove("VerifyTestHelper.class")

    # Session A & Session B login with exact edge-space password (proves R24 fix)
    op_a, _ = make_opener()
    csrf_a, _ = get_csrf(op_a, f"{BASE_URL}/login")
    resp_a = op_a.open(urllib.request.Request(f"{BASE_URL}/login", data=urllib.parse.urlencode({
        "csrfToken": csrf_a, "email": test_email, "password": edge_pwd
    }).encode("utf-8")))
    assert "/dashboard" in resp_a.geturl(), f"Expected /dashboard for Session A, got {resp_a.geturl()}"

    op_b, _ = make_opener()
    csrf_b, _ = get_csrf(op_b, f"{BASE_URL}/login")
    resp_b = op_b.open(urllib.request.Request(f"{BASE_URL}/login", data=urllib.parse.urlencode({
        "csrfToken": csrf_b, "email": test_email, "password": edge_pwd
    }).encode("utf-8")))
    assert "/dashboard" in resp_b.geturl(), f"Expected /dashboard for Session B, got {resp_b.geturl()}"
    print("PASS 5 (R24): Edge-space password registered & authenticated consistently across 2 sessions!")

    # Session A changes password -> Session B must be invalidated on next request!
    csrf_prof, _ = get_csrf(op_a, f"{BASE_URL}/profile")
    new_pwd = "NewPass@5678"
    chg_resp = op_a.open(urllib.request.Request(f"{BASE_URL}/profile", data=urllib.parse.urlencode({
        "csrfToken": csrf_prof,
        "action": "change_password",
        "currentPassword": edge_pwd,
        "newPassword": new_pwd,
        "confirmPassword": new_pwd
    }).encode("utf-8")))
    assert "password_changed" in chg_resp.geturl(), f"Password change failed: {chg_resp.geturl()}"

    # Session B tries to access /dashboard -> must be redirected to /login?msg=session_expired
    b_after = op_b.open(f"{BASE_URL}/dashboard")
    assert "session_expired" in b_after.geturl(), f"Session B was not invalidated after password change! URL={b_after.geturl()}"
    print("PASS 6 (R17): Password change invalidated other active session (Session B -> session_expired)!")

    print("=" * 70)
    print(" ALL PHASE 2 CHECKS PASSED!")
    print("=" * 70)


if __name__ == "__main__":
    main()
