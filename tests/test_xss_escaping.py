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

    # 1. Admin login & test ?status=';alert(1)// on /admin/registrations
    cj = http.cookiejar.CookieJar()
    opener = urllib.request.build_opener(urllib.request.HTTPCookieProcessor(cj))
    with opener.open(BASE + "/login", timeout=10) as r:
        csrf = extract_csrf(r.read().decode("utf-8", errors="replace"))
    form = urllib.parse.urlencode({
        "email": os.environ["TEST_ADMIN_EMAIL"],
        "password": os.environ["TEST_ADMIN_PASSWORD"],
        "csrfToken": csrf,
    }).encode()
    opener.open(urllib.request.Request(BASE + "/login", data=form, headers={"Origin": "http://localhost:8080"}), timeout=10).read()

    payload = "';alert(1)//"
    with opener.open(f"{BASE}/admin/registrations?status={urllib.parse.quote(payload)}", timeout=10) as r:
        reg_html = r.read().decode("utf-8", errors="replace")
    assert payload not in reg_html, "Reflected JS payload ';alert(1)// must not appear in /admin/registrations response!"
    print("[PASS] Item 1: ?status=';alert(1)// whitelisted & escaped on /admin/registrations")

    # 2. Seed event with <b>x</b> in title and verify HTML escaping on /events and /event-details
    java_code = (
        'import dao.EventDAO; import model.Event; import java.sql.Date;'
        'public class XssTitleSeed {'
        '  public static void main(String[] a) throws Exception {'
        '    EventDAO d = new EventDAO();'
        '    if ("seed".equals(a[0])) {'
        '      Event e = new Event();'
        '      e.setTitle("<b>x</b> XSS Probe Event");'
        '      e.setShortDescription("<i>desc</i>");'
        '      e.setDescription("<b>full</b>");'
        '      e.setCategory("Workshop"); e.setDepartment("All"); e.setEligibleYear("All");'
        '      e.setEventDate(Date.valueOf("2027-12-01")); e.setStartTime("10:00"); e.setEndTime("12:00");'
        '      e.setVenue("<u>Hall</u>"); e.setOrganizerName("<b>Org</b>"); e.setOrganizerContact("x@ltce.in");'
        '      e.setRegistrationDeadline(Date.valueOf("2027-11-30")); e.setMaxParticipants(50);'
        '      e.setEligibility("All"); e.setImage("default_event.jpg"); e.setStatus("Published"); e.setCreatedBy(1);'
        '      d.createEvent(e); System.out.println("XSS_ID=" + e.getId());'
        '    } else { d.deleteEvent(Integer.parseInt(a[1])); }'
        '  }'
        '}'
    )
    seed_path = os.path.join(ROOT_DIR, "scratch", "XssTitleSeed.java")
    os.makedirs(os.path.dirname(seed_path), exist_ok=True)
    with open(seed_path, "w", encoding="utf-8") as f:
        f.write(java_code)

    subprocess.run(["javac", "-cp", CP, seed_path], cwd=ROOT_DIR, env=env, check=True)
    out = subprocess.check_output(["java", "-cp", f"scratch;{CP}", "XssTitleSeed", "seed"], cwd=ROOT_DIR, env=env, text=True)
    ev_id = int([l.split("=")[1] for l in out.splitlines() if l.startswith("XSS_ID=")][0])

    try:
        with opener.open(f"{BASE}/event-details?id={ev_id}", timeout=10) as r:
            det_html = r.read().decode("utf-8", errors="replace")
        assert "<b>x</b> XSS Probe Event" not in det_html, "Raw <b>x</b> title must NOT render unescaped!"
        assert "&lt;b&gt;x&lt;/b&gt; XSS Probe Event" in det_html, "Escaped &lt;b&gt;x&lt;/b&gt; title expected!"

        with opener.open(f"{BASE}/dashboard?search=XSS+Probe+Event", timeout=10) as r:
            dash_html = r.read().decode("utf-8", errors="replace")
        assert "<b>x</b> XSS Probe Event" not in dash_html, "Raw <b>x</b> title must NOT render unescaped on /dashboard!"
        assert "&lt;b&gt;x&lt;/b&gt; XSS Probe Event" in dash_html, "Escaped &lt;b&gt;x&lt;/b&gt; title expected on /dashboard!"
        print("[PASS] Item 2: <b>x</b> in event title HTML-escaped on /event-details and /dashboard")
    finally:
        subprocess.run(["java", "-cp", f"scratch;{CP}", "XssTitleSeed", "cleanup", str(ev_id)], cwd=ROOT_DIR, env=env, check=False)
        for p in (seed_path, seed_path.replace(".java", ".class")):
            if os.path.exists(p):
                os.remove(p)

    print("ALL XSS ESCAPING CHECKS PASSED!")


if __name__ == "__main__":
    main()
