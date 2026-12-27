import concurrent.futures
import http.cookiejar
import os
import re
import statistics
import subprocess
import time
import urllib.error
import urllib.parse
import urllib.request

BASE = os.environ.get("CAMPUSCONNECT_BASE_URL", "http://localhost:8080/CampusConnect")
ORIGIN = "http://localhost:8080"
ROOT_DIR = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
CP = "tests;WebContent/WEB-INF/classes;lib/*;WebContent/WEB-INF/lib/*"


def extract_csrf(html):
    m = re.search(r'name="csrfToken"\s+value="([^"]+)"', html)
    return m.group(1) if m else ""


def login_and_register(student_idx, event_id=None):
    cj = http.cookiejar.CookieJar()
    opener = urllib.request.build_opener(urllib.request.HTTPCookieProcessor(cj))
    email = f"load_stu_{student_idx % 200}@ltce.in"
    page_ms = 0.0
    login_ms = 0.0
    reg_ms = 0.0

    # 1. GET /login
    t0 = time.perf_counter()
    try:
        with opener.open(urllib.request.Request(BASE + "/login"), timeout=15) as r:
            html = r.read().decode("utf-8", errors="replace")
            if r.getcode() != 200:
                return False, page_ms, login_ms, reg_ms
    except Exception as e:
        return False, page_ms, login_ms, reg_ms, f"GET /login exc: {e}"
    page_ms = (time.perf_counter() - t0) * 1000.0
    csrf = extract_csrf(html)
    if not csrf:
        return False, page_ms, login_ms, reg_ms, "no csrf on /login"

    # 2. POST /login with CSRF
    form = urllib.parse.urlencode({"email": email, "password": "LoadTest@123", "csrfToken": csrf}).encode()
    t1 = time.perf_counter()
    try:
        req = urllib.request.Request(BASE + "/login", data=form, headers={
            "Content-Type": "application/x-www-form-urlencoded",
            "Origin": ORIGIN,
        })
        with opener.open(req, timeout=30) as r:
            r.read()
            if r.getcode() >= 400 or "/login" in r.geturl():
                return False, page_ms, login_ms, reg_ms, f"POST /login code={r.getcode()} url={r.geturl()}"
    except Exception as e:
        return False, page_ms, login_ms, reg_ms, f"POST /login exc: {e}"
    login_ms = (time.perf_counter() - t1) * 1000.0

    # 3. GET /events
    t2 = time.perf_counter()
    try:
        with opener.open(urllib.request.Request(BASE + "/events"), timeout=30) as r:
            ev_html = r.read().decode("utf-8", errors="replace")
            if r.getcode() != 200:
                return False, page_ms, login_ms, reg_ms, f"GET /events code={r.getcode()}"
    except Exception as e:
        return False, page_ms, login_ms, reg_ms, f"GET /events exc: {e}"
    page_ms = (page_ms + (time.perf_counter() - t2) * 1000.0) / 2.0

    # 4. GET /profile for fresh post-login CSRF token, then POST /register-event
    if event_id is not None:
        try:
            with opener.open(urllib.request.Request(f"{BASE}/profile"), timeout=30) as r:
                prof_html = r.read().decode("utf-8", errors="replace")
        except Exception as e:
            return False, page_ms, login_ms, reg_ms, f"GET /profile exc: {e}"
        reg_csrf = extract_csrf(prof_html)
        if not reg_csrf:
            return False, page_ms, login_ms, reg_ms, "no csrf on /profile"
        reg_form = urllib.parse.urlencode({"eventId": str(event_id), "csrfToken": reg_csrf}).encode()
        t3 = time.perf_counter()
        try:
            req = urllib.request.Request(BASE + "/register-event", data=reg_form, headers={
                "Content-Type": "application/x-www-form-urlencoded",
                "Origin": ORIGIN,
            })
            with opener.open(req, timeout=30) as r:
                r.read()
                if r.getcode() >= 400:
                    return False, page_ms, login_ms, reg_ms, f"POST /register-event code={r.getcode()}"
        except Exception as e:
            return False, page_ms, login_ms, reg_ms, f"POST /register-event exc: {e}"
        reg_ms = (time.perf_counter() - t3) * 1000.0

    return True, page_ms, login_ms, reg_ms, ""


def pct95(vals):
    if not vals:
        return 0.0
    s = sorted(vals)
    return s[min(len(s) - 1, int(len(s) * 0.95))]


def run_login_load(name, concurrency, total_logins):
    t0 = time.perf_counter()
    page_lat, login_lat = [], []
    errors = 0
    with concurrent.futures.ThreadPoolExecutor(max_workers=concurrency) as pool:
        for ok, pm, lm, _, err in pool.map(lambda i: login_and_register(i, None), range(total_logins)):
            if not ok:
                errors += 1
                if errors <= 3:
                    print(f"  [ERR] {err}")
            else:
                page_lat.append(pm)
                login_lat.append(lm)
    elapsed = time.perf_counter() - t0
    login_rps = (total_logins - errors) / elapsed if elapsed > 0 else 0.0
    print(f"[{name}] concurrency={concurrency} logins={total_logins} errors={errors} elapsed={elapsed:.2f}s login_rps={login_rps:.1f} page_p95={pct95(page_lat):.1f}ms login_p95={pct95(login_lat):.1f}ms")
    assert errors == 0, f"{name} had {errors} errors"


def main():
    env = os.environ.copy()
    env["CAMPUSCONNECT_ENV"] = "development"

    subprocess.run(["javac", "-cp", CP, "tests/LoadSeedHelper.java"], cwd=ROOT_DIR, env=env, check=True)
    seed_out = subprocess.check_output(
        ["java", "-cp", CP, "LoadSeedHelper", "seed"], cwd=ROOT_DIR, env=env, text=True
    )
    event_id = None
    for line in seed_out.splitlines():
        if line.startswith("EVENT_ID="):
            event_id = int(line.split("=", 1)[1].strip())
    assert event_id is not None, f"Failed to parse EVENT_ID from: {seed_out}"
    print(f"Seeded 200 synthetic students and 50-seat race event ID={event_id}")

    try:
        # 1. Sustained login + page load
        run_login_load("SMOKE_LOGIN", concurrency=2, total_logins=6)
        run_login_load("SUSTAINED_LOGIN_8", concurrency=8, total_logins=40)

        # 2. 200 students racing for 50 seats
        t0 = time.perf_counter()
        errors = 0
        reg_lat = []
        with concurrent.futures.ThreadPoolExecutor(max_workers=25) as pool:
            for ok, _, _, rm, err in pool.map(lambda i: login_and_register(i, event_id), range(200)):
                if not ok:
                    errors += 1
                    if errors <= 3:
                        print(f"  [ERR] {err}")
                else:
                    reg_lat.append(rm)
        elapsed = time.perf_counter() - t0
        p50 = statistics.median(reg_lat) if reg_lat else 0.0
        print(f"[SEAT_RACE_200_FOR_50] elapsed={elapsed:.2f}s errors={errors} reg_p50={p50:.1f}ms reg_p95={pct95(reg_lat):.1f}ms")
        assert errors == 0, f"Seat race had {errors} HTTP errors"

        chk_out = subprocess.check_output(
            ["java", "-cp", CP, "LoadSeedHelper", "check", str(event_id)], cwd=ROOT_DIR, env=env, text=True
        )
        print("[SEAT_RACE_DB_VERIFY]", chk_out.strip())
    finally:
        subprocess.run(["java", "-cp", CP, "LoadSeedHelper", "cleanup", str(event_id)], cwd=ROOT_DIR, env=env, check=False)


if __name__ == "__main__":
    main()
