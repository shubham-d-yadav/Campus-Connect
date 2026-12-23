import http.cookiejar
import json
import os
import urllib.error
import urllib.request

BASE = os.environ.get("CAMPUSCONNECT_BASE_URL", "http://localhost:8080/CampusConnect")

cj = http.cookiejar.CookieJar()
opener = urllib.request.build_opener(urllib.request.HTTPCookieProcessor(cj))


def fetch(path):
    req = urllib.request.Request(BASE + path)
    try:
        resp = opener.open(req, timeout=15)
        return resp.getcode(), resp.geturl(), resp.read().decode("utf-8", errors="replace")
    except urllib.error.HTTPError as e:
        return e.code, e.geturl(), e.read().decode("utf-8", errors="replace")


def main():
    # 1. Health endpoint check
    for endpoint in ("/health", "/api/health"):
        code, _, body = fetch(endpoint)
        assert code == 200, f"Expected 200 from {endpoint}, got {code}: {body}"
        data = json.loads(body)
        assert data.get("status") == "UP" and data.get("database") == "UP", f"Unexpected health payload: {data}"
    print("[PASS] R20/R21 /health and /api/health return 200 UP")

    # 2. Unauthenticated /admin/dashboard blocked (redirects to /login)
    code, final_url, _ = fetch("/admin/dashboard")
    assert "/login" in final_url, f"Expected redirect to /login for unauthenticated /admin/dashboard, got {final_url}"
    print("[PASS] R9 /admin/dashboard blocks unauthenticated access")

    print("ALL PHASE 4 HTTP CHECKS PASSED!")


if __name__ == "__main__":
    main()
