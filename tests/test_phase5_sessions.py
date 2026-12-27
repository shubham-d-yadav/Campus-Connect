import http.cookiejar
import os
import re
import subprocess
import urllib.parse
import urllib.request

BASE = os.environ.get("CAMPUSCONNECT_BASE_URL", "http://localhost:8080/CampusConnect")
ROOT_DIR = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
CP = "tests;WebContent/WEB-INF/classes;lib/*;WebContent/WEB-INF/lib/*"


def extract_csrf(html):
    m = re.search(r'name="csrfToken"\s+value="([^"]+)"', html)
    return m.group(1) if m else ""


def main():
    env = os.environ.copy()
    env["CAMPUSCONNECT_ENV"] = "development"
    subprocess.run(["javac", "-cp", CP, "tests/LoadSeedHelper.java"], cwd=ROOT_DIR, env=env, check=True)
    seed_out = subprocess.check_output(["java", "-cp", CP, "LoadSeedHelper", "seed"], cwd=ROOT_DIR, env=env, text=True)
    event_id = int([l.split("=")[1] for l in seed_out.splitlines() if l.startswith("EVENT_ID=")][0])

    try:
        cj = http.cookiejar.CookieJar()
        opener = urllib.request.build_opener(urllib.request.HTTPCookieProcessor(cj))

        with opener.open(BASE + "/login", timeout=10) as r:
            csrf = extract_csrf(r.read().decode("utf-8", errors="replace"))

        form = urllib.parse.urlencode({"email": "load_stu_0@ltce.in", "password": "LoadTest@123", "csrfToken": csrf}).encode()
        req = urllib.request.Request(BASE + "/login", data=form, headers={
            "Content-Type": "application/x-www-form-urlencoded",
            "Origin": "http://localhost:8080",
        })
        with opener.open(req, timeout=10) as r:
            r.read()
            assert "/login" not in r.geturl(), f"Login failed, redirected to {r.geturl()}"

        # Verify CC_SHARED_SID is a session cookie (expires is None / discard=True)
        shared_cookies = [c for c in cj if c.name == "CC_SHARED_SID"]
        assert shared_cookies, "CC_SHARED_SID cookie not set on login"
        assert shared_cookies[0].expires is None, f"CC_SHARED_SID must be a session cookie (no Max-Age), got expires={shared_cookies[0].expires}"
        saved_sid_val = shared_cookies[0].value
        print("[PASS] CC_SHARED_SID is a browser-session cookie (no Max-Age)")

        # 1. Close-browser simulation (fresh opener with no cookies) -> logged out
        fresh_opener = urllib.request.build_opener(urllib.request.HTTPCookieProcessor(http.cookiejar.CookieJar()))
        with fresh_opener.open(BASE + "/profile", timeout=10) as r:
            assert "/login" in r.geturl(), f"Close-browser without cookie should redirect to /login, got {r.geturl()}"
        print("[PASS] Close-browser (no cookie) -> logged out")

        # 2. Logout invalidates CC_SHARED_SID even if replayed
        with opener.open(BASE + "/logout", timeout=10) as r:
            r.read()

        replay_req = urllib.request.Request(BASE + "/profile", headers={"Cookie": f"CC_SHARED_SID={saved_sid_val}"})
        with fresh_opener.open(replay_req, timeout=10) as r:
            assert "/login" in r.geturl(), f"Replayed CC_SHARED_SID after logout must be rejected, got {r.geturl()}"
        print("[PASS] Logout deletes shared_sessions row & rejects replay")
        print("ALL PHASE 5 SESSION HTTP CHECKS PASSED!")
    finally:
        subprocess.run(["java", "-cp", CP, "LoadSeedHelper", "cleanup", str(event_id)], cwd=ROOT_DIR, env=env, check=False)


if __name__ == "__main__":
    main()
