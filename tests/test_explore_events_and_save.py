import os
import urllib.request
import urllib.parse
import http.cookiejar
import re

BASE_URL = "http://localhost:8080/CampusConnect"

def get_csrf(opener, url):
    resp = opener.open(url)
    html = resp.read().decode("utf-8")
    m = re.search(r'name="csrfToken"\s+value="([^"]+)"', html)
    if not m:
        m = re.search(r'var csrfToken = "([^"]+)"', html)
    assert m, f"CSRF token not found on {url}"
    return m.group(1), html

def login(opener, email, password):
    csrf, _ = get_csrf(opener, f"{BASE_URL}/login")
    data = urllib.parse.urlencode({
        "csrfToken": csrf,
        "email": email,
        "password": password
    }).encode("utf-8")
    resp = opener.open(urllib.request.Request(f"{BASE_URL}/login", data=data, headers={"Origin": "http://localhost:8080"}))
    return resp.read().decode("utf-8")

def main():
    print("=" * 65)
    print(" AUDITING EXPLORE EVENTS ACTIVE STATE & SAVE BOOKMARK FLOW")
    print("=" * 65)

    cj = http.cookiejar.CookieJar()
    opener = urllib.request.build_opener(urllib.request.HTTPCookieProcessor(cj))

    login(opener, os.environ["TEST_STUDENT_EMAIL"], os.environ["TEST_STUDENT_PASSWORD"])

    # 1. CHECK EXPLORE EVENTS ACTIVE ON /dashboard
    dash_html = opener.open(f"{BASE_URL}/dashboard").read().decode("utf-8")
    
    # Must have active on Explore Events
    assert re.search(r'<a href="[^"]*dashboard" class="nav-item active"[^>]*>.*?Explore Events', dash_html, re.DOTALL), \
        "Explore Events link MUST have 'active' class on /dashboard!"
    print("PASS 1: Explore Events has active class on /dashboard!")

    # Must NOT have pure black background
    assert "#040e1d" not in dash_html, "Featured card must not use pitch black #040e1d"
    assert "linear-gradient(135deg, #071e3d" in open("WebContent/css/style.css", encoding="utf-8").read(), \
        "Featured card must use rich Imperial Navy gradient in style.css"
    print("PASS 2: Featured card background updated from pitch black to rich Imperial Navy gradient!")

    # Must have student-hero-banner with clean design (no unwanted developer badge or cohort/PRN clutter)
    assert "student-hero-banner" in dash_html, "student-hero-banner missing in dashboard.jsp"
    assert "Engineering &amp; Developer Access" not in dash_html and "Engineering & Developer Access" not in dash_html, \
        "Engineering & Developer Access badge must be removed from dashboard"
    assert "Cohort:" not in dash_html and "PRN:" not in dash_html, \
        "Cohort and PRN text must be removed from dashboard subtitle"
    assert 'class="saved-count-val"' in dash_html, "saved-count-val element missing in dashboard"
    print("PASS 3: Clean, uncluttered student header verified without cohort/PRN clutter!")

    # 2. CHECK ACTIVE STATES ON OTHER PAGES (NO CONFLICTS)
    # On /clubs.jsp
    clubs_html = opener.open(f"{BASE_URL}/clubs.jsp").read().decode("utf-8")
    assert 'class="nav-item nav-clubs-item active"' in clubs_html or 'class="nav-item nav-clubs-item active' in clubs_html, \
        "Clubs & Chapters must be active on /clubs.jsp"
    assert not re.search(r'<a href="[^"]*dashboard" class="nav-item active"[^>]*>.*?Explore Events', clubs_html, re.DOTALL), \
        "Explore Events must NOT be active on /clubs.jsp"
    print("PASS 4: Clubs & Chapters is active on /clubs.jsp (no conflicts)!")

    # On /saved-events
    saved_html = opener.open(f"{BASE_URL}/saved-events").read().decode("utf-8")
    assert not re.search(r'<a href="[^"]*dashboard" class="nav-item active"[^>]*>.*?Explore Events', saved_html, re.DOTALL), \
        "Explore Events must NOT be active on /saved-events"
    assert 'class="nav-item active"' in saved_html, "Saved link must be active on /saved-events"
    print("PASS 5: Saved link is active on /saved-events (no conflicts)!")

    # 3. TEST ASYNC SAVE / BOOKMARK FLOW
    post_csrf = re.search(r'var csrfToken = "([^"]+)"', dash_html).group(1)
    ev_match = re.search(r'event-details\?id=(\d+)', dash_html)
    assert ev_match, "No event-details link found on /dashboard"
    test_event_id = ev_match.group(1)

    # Step A: Toggle Save ON
    params = urllib.parse.urlencode({"eventId": test_event_id, "ajax": "true", "csrfToken": post_csrf}).encode("utf-8")
    req = urllib.request.Request(f"{BASE_URL}/toggle-save", data=params, headers={
        "Content-Type": "application/x-www-form-urlencoded; charset=UTF-8",
        "X-CSRF-Token": post_csrf,
        "Origin": "http://localhost:8080"
    })
    res = opener.open(req)
    assert res.getcode() == 200, f"Expected 200 OK from /toggle-save, got {res.getcode()}"
    json_resp = res.read().decode("utf-8")
    assert '"saved":true' in json_resp or '"saved": true' in json_resp or '"saved":false' in json_resp, \
        f"Invalid JSON returned by /toggle-save: {json_resp}"
    
    # Ensure it is currently saved
    if '"saved":false' in json_resp:
        # Toggle once more to make it true
        res = opener.open(req)
        json_resp = res.read().decode("utf-8")
        assert '"saved":true' in json_resp, "Failed to toggle event to saved=true"

    # Verify event appears on /saved-events
    saved_page = opener.open(f"{BASE_URL}/saved-events").read().decode("utf-8")
    assert f"id={test_event_id}" in saved_page, f"Event {test_event_id} missing on /saved-events"
    print("PASS 6: Asynchronous save event toggle succeeds and persists in /saved-events!")

    # Step B: Toggle Save OFF (Cleanup)
    res = opener.open(req)
    json_resp = res.read().decode("utf-8")
    assert '"saved":false' in json_resp, "Failed to toggle event back to saved=false"
    print("PASS 7: Asynchronous save event toggle cleans up cleanly!")

    # 4. VERIFY ADMIN DASHBOARD DOES NOT HIGHLIGHT EXPLORE EVENTS
    admin_cj = http.cookiejar.CookieJar()
    admin_opener = urllib.request.build_opener(urllib.request.HTTPCookieProcessor(admin_cj))
    login(admin_opener, os.environ["TEST_ADMIN_EMAIL"], os.environ["TEST_ADMIN_PASSWORD"])
    admin_dash = admin_opener.open(f"{BASE_URL}/admin/dashboard").read().decode("utf-8")
    assert not re.search(r'<a href="[^"]*dashboard" class="nav-item active"[^>]*>.*?Explore Events', admin_dash, re.DOTALL), \
        "Explore Events must NOT be active when on /admin/dashboard"
    assert "Admin Console" in admin_dash, "Admin Console missing on admin dashboard"
    print("PASS 8: Admin Console active without double-highlighting Explore Events!")

    print("=" * 65)
    print(" ALL 8 EXPLORE EVENTS & SAVE BOOKMARK CHECKS PASSED (100%)")
    print("=" * 65)

if __name__ == "__main__":
    main()
