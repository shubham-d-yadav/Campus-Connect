import urllib.request
import urllib.parse
import http.cookiejar
import re

BASE_URL = "http://localhost:8080/CampusConnect"


def make_opener():
    cj = http.cookiejar.CookieJar()
    return urllib.request.build_opener(urllib.request.HTTPCookieProcessor(cj))


def get_csrf(opener, url):
    html = opener.open(url).read().decode("utf-8")
    m = re.search(r'name="csrfToken"\s+value="([^"]+)"', html)
    assert m, f"CSRF token missing on {url}"
    return m.group(1), html


def main():
    print("=" * 70)
    print(" PHASE 1 VERIFICATION: R1, R2, R6, R15")
    print("=" * 70)

    opener = make_opener()

    # 1. R1 & R6: /login must not expose demo credentials, pills, or evaluatorPreview
    csrf_login, login_html = get_csrf(opener, f"{BASE_URL}/login")
    for forbidden in ["admin123", "ltce@2026", "student123", "evaluatorPreview", "demo-leader-pill", "submitQuickDemoLogin"]:
        assert forbidden not in login_html, f"Forbidden demo/bypass artifact '{forbidden}' still present in /login!"
    print("PASS 1 (R1/R6): /login contains zero demo credentials, pills, or evaluatorPreview!")

    # 2. R2: /forgot-password must never render simulatedOtp or any OTP on the page
    csrf_fp, fp_html = get_csrf(opener, f"{BASE_URL}/forgot-password")
    assert "simulatedOtp" not in fp_html and "Recovery Code:" not in fp_html, "OTP fallback UI still present on /forgot-password!"

    # Request OTP for a test email and verify verify-step page does not contain any 6-digit OTP
    req_data = urllib.parse.urlencode({
        "csrfToken": csrf_fp,
        "action": "request_otp",
        "email": "student.ltce@gmail.com"
    }).encode("utf-8")
    verify_resp = opener.open(urllib.request.Request(f"{BASE_URL}/forgot-password", data=req_data))
    verify_html = verify_resp.read().decode("utf-8")
    assert "Recovery Code:" not in verify_html and "Viva Mode" not in verify_html, "OTP leaked on /forgot-password verify step!"
    assert not re.search(r'Security Code:\s*\d{6}', verify_html), "6-digit OTP rendered on page!"
    print("PASS 2 (R2/R15): /forgot-password never renders or leaks OTP on the page!")

    print("=" * 70)
    print(" PHASE 1 HTTP CHECKS PASSED!")
    print("=" * 70)


if __name__ == "__main__":
    main()
