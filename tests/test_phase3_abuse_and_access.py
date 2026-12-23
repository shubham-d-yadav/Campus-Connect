import http.cookiejar
import os
import re
import struct
import urllib.error
import urllib.parse
import urllib.request
import zlib

BASE = os.environ.get("CAMPUSCONNECT_BASE_URL", "http://localhost:8080/CampusConnect")

cj = http.cookiejar.CookieJar()
opener = urllib.request.build_opener(urllib.request.HTTPCookieProcessor(cj))


def fetch(path, data=None, headers=None):
    req = urllib.request.Request(BASE + path, data=data, headers=headers or {})
    try:
        resp = opener.open(req, timeout=15)
        return resp.getcode(), resp.geturl(), resp.read().decode("utf-8", errors="replace")
    except urllib.error.HTTPError as e:
        return e.code, e.geturl(), e.read().decode("utf-8", errors="replace")


def extract_csrf(html):
    m = re.search(r'name="csrfToken"\s+value="([^"]+)"', html)
    return m.group(1) if m else ""


def test_r13_csrf_and_origin():
    code, _, html = fetch("/login")
    assert code == 200, f"GET /login failed: {code}"
    csrf = extract_csrf(html)
    assert csrf, "No CSRF token found on /login"

    form = urllib.parse.urlencode({"email": "x@ltce.in", "password": "wrong", "csrfToken": csrf}).encode()

    # 1. Missing Origin and Referer -> MUST be 403
    c1, _, _ = fetch("/login", data=form, headers={"Content-Type": "application/x-www-form-urlencoded"})
    assert c1 == 403, f"Expected 403 when Origin & Referer missing, got {c1}"

    # 2. Wildcard *.onrender.com evil host -> MUST be 403
    c2, _, _ = fetch("/login", data=form, headers={
        "Content-Type": "application/x-www-form-urlencoded",
        "Origin": "https://evil-attacker.onrender.com",
    })
    assert c2 == 403, f"Expected 403 for unapproved *.onrender.com Origin, got {c2}"

    # 3. Valid Origin but bad CSRF token -> MUST be 403
    bad_form = urllib.parse.urlencode({"email": "x@ltce.in", "password": "wrong", "csrfToken": "bad-token"}).encode()
    c3, _, _ = fetch("/login", data=bad_form, headers={
        "Content-Type": "application/x-www-form-urlencoded",
        "Origin": "http://localhost:8080",
    })
    assert c3 == 403, f"Expected 403 for invalid CSRF token on /login, got {c3}"

    # 4. /register without CSRF token -> MUST be 403
    c4, _, _ = fetch("/register", data=bad_form, headers={
        "Content-Type": "application/x-www-form-urlencoded",
        "Origin": "http://localhost:8080",
    })
    assert c4 == 403, f"Expected 403 for invalid CSRF token on /register, got {c4}"

    print("[PASS] R13 CSRF & exact-host Origin enforcement")


def test_r5_rate_limiting():
    code, _, html = fetch("/login")
    assert code == 200
    csrf = extract_csrf(html)
    target_email = "ratelimit_probe@ltce.in"
    blocked = False
    for i in range(7):
        form = urllib.parse.urlencode({"email": target_email, "password": "wrongpass", "csrfToken": csrf}).encode()
        c, _, body = fetch("/login", data=form, headers={
            "Content-Type": "application/x-www-form-urlencoded",
            "Origin": "http://localhost:8080",
            "X-Forwarded-For": "203.0.113.55",
        })
        assert c == 200, f"Unexpected HTTP {c} during login attempt {i+1}"
        if "Too many failed login attempts" in body or "temporarily protected" in body:
            blocked = True
            break
    assert blocked, "Expected rate-limiter lockout message after 5 failed attempts"
    print("[PASS] R5 RateLimiter blocks repeated failed logins")


def make_tiny_png():
    def chunk(tag, data):
        return struct.pack("!I", len(data)) + tag + data + struct.pack("!I", zlib.crc32(tag + data) & 0xFFFFFFFF)
    ihdr = struct.pack("!IIBBBBB", 2, 2, 8, 2, 0, 0, 0)
    raw = b"\x00\xff\x00\x00\xff\x00\x00\x00\xff\x00\x00\xff\x00\xff"
    return b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", ihdr) + chunk(b"IDAT", zlib.compress(raw)) + chunk(b"IEND", b"")


def main():
    test_r13_csrf_and_origin()
    test_r5_rate_limiting()
    print("ALL PHASE 3 HTTP CHECKS PASSED!")


if __name__ == "__main__":
    main()
