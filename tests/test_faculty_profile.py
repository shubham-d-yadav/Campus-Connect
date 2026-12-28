import os
import urllib.request
import urllib.parse
import http.cookiejar
import re

BASE_URL = "http://localhost:8080/CampusConnect"

def get_csrf(opener, url):
    html = opener.open(url).read().decode("utf-8")
    m = re.search(r'name=["\']csrfToken["\']\s+value=["\']([^"\']+)["\']', html)
    return m.group(1) if m else "", html

def login(opener, email, password):
    csrf, _ = get_csrf(opener, f"{BASE_URL}/login")
    data = urllib.parse.urlencode({
        "email": email,
        "password": password,
        "csrfToken": csrf
    }).encode("utf-8")
    resp = opener.open(urllib.request.Request(f"{BASE_URL}/login", data=data, headers={"Origin": "http://localhost:8080"}))
    return resp.read().decode("utf-8")

def test_faculty(email, pwd, expected_name):
    cj = http.cookiejar.CookieJar()
    opener = urllib.request.build_opener(urllib.request.HTTPCookieProcessor(cj))
    login(opener, email, pwd)
    profile_html = opener.open(f"{BASE_URL}/profile").read().decode("utf-8")
    
    print(f"Auditing Faculty: {email}")
    assert expected_name in profile_html, f"Expected clean name '{expected_name}' not found"
    assert "(Faculty Coordinator 1)" not in profile_html, "Found '(Faculty Coordinator 1)' in profile"
    assert "(Faculty Coordinator 2)" not in profile_html, "Found '(Faculty Coordinator 2)' in profile"
    assert "Class Faculty Admin" not in profile_html, "Found 'Class Faculty Admin' in profile"
    assert "(Div A)" not in profile_html, "Found '(Div A)' in faculty metadata"
    assert "Institutional Faculty Profile" in profile_html, "Missing 'Institutional Faculty Profile' card title"
    assert "Faculty Academic Designation" in profile_html, "Missing 'Faculty Academic Designation' field"
    assert "Faculty Staff ID / Office Location" in profile_html, "Missing 'Faculty Staff ID / Office Location' field"
    assert "Year of Study" not in profile_html, "Student field 'Year of Study' must NOT be shown to faculty"
    assert "College PRN / Roll No" not in profile_html, "Student field 'College PRN / Roll No' must NOT be shown to faculty"
    assert "Club Social Handles" not in profile_html, "Student field 'Club Social Handles' must NOT be shown to faculty"
    print(f" PASS: {email} ({expected_name}) strictly treated as faculty with 0 student fields!")

    # Verify navbar in header
    dash_html = opener.open(f"{BASE_URL}/admin/dashboard").read().decode("utf-8")
    assert expected_name in dash_html, f"Clean name {expected_name} missing in header"
    assert "(Faculty Coordinator" not in dash_html, "Header contains '(Faculty Coordinator' in user pill"
    assert "user-pill-sep" in dash_html, "Header missing sleek user pill divider"
    assert "user-pill-icon-btn" in dash_html, "Header missing circular action buttons"
    # Verify center menu doesn't have redundant Profile button
    assert '<li><a href="/CampusConnect/profile" class="nav-item' not in dash_html, "Redundant Profile nav item still present in menu"
    print(f" PASS: Header navbar verified for {email} (no clutter, no truncation, no redundant Profile button)!")

def main():
    print("=" * 65)
    print(" AUDITING FACULTY PROFILE SPECIALIZATION & CLEAN NAVBAR")
    print("=" * 65)
    test_faculty(os.environ["TEST_FACULTY_EMAIL"], os.environ["TEST_FACULTY_PASSWORD"], os.environ.get("TEST_FACULTY_NAME", "Dr. Chaitrali Chaudhari"))
    test_faculty(os.environ["TEST_ADMIN_EMAIL"], os.environ["TEST_ADMIN_PASSWORD"], os.environ.get("TEST_ADMIN_NAME", "Admin"))
    print("=" * 65)
    print(" ALL FACULTY SPECIALIZATION & UI POLISH CHECKS PASSED (100%)")
    print("=" * 65)

if __name__ == "__main__":
    main()
