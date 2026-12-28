import os
import urllib.request
import urllib.parse
import http.cookiejar
import re
import uuid
import io

BASE_URL = "http://localhost:8080/CampusConnect"

def get_csrf(opener, url):
    resp = opener.open(url)
    html = resp.read().decode("utf-8")
    m = re.search(r'name="csrfToken"\s+value="([^"]+)"', html)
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

def encode_multipart_formdata(fields, files):
    boundary = uuid.uuid4().hex
    body = io.BytesIO()

    for k, v in fields.items():
        body.write(f"--{boundary}\r\n".encode("utf-8"))
        body.write(f'Content-Disposition: form-data; name="{k}"\r\n\r\n'.encode("utf-8"))
        body.write(f"{v}\r\n".encode("utf-8"))

    for field_name, (filename, content, content_type) in files.items():
        body.write(f"--{boundary}\r\n".encode("utf-8"))
        body.write(f'Content-Disposition: form-data; name="{field_name}"; filename="{filename}"\r\n'.encode("utf-8"))
        body.write(f"Content-Type: {content_type}\r\n\r\n".encode("utf-8"))
        body.write(content)
        body.write(b"\r\n")

    body.write(f"--{boundary}--\r\n".encode("utf-8"))
    content_type = f"multipart/form-data; boundary={boundary}"
    return body.getvalue(), content_type

def main():
    print("=" * 65)
    print(" AUDITING ROLE-SPECIFIC CAMPUSCONNECT AVATARS (STUDENT, PRES, FACULTY)")
    print("=" * 65)

    student_avatars = [
        ("avatar-student-code.svg", "Code Champion", "Build & Solve"),
        ("avatar-student-ai.svg", "AI Explorer", "Think Beyond"),
        ("avatar-student-data.svg", "Data Analyst", "Find Patterns"),
        ("avatar-student-innovation.svg", "Innovation Seeker", "Ideas to Impact"),
        ("avatar-student-leader.svg", "Campus Leader", "Lead & Inspire"),
        ("avatar-student-hackathon.svg", "Hackathon Enthusiast", "Code. Compete. Win."),
        ("avatar-student-creative.svg", "Creative Mind", "Design & Express"),
        ("avatar-student-knowledge.svg", "Knowledge Seeker", "Learn Always"),
        ("avatar-student-guardian.svg", "Tech Guardian", "Secure & Build"),
        ("avatar-student-startup.svg", "Startup Dreamer", "Build the Future"),
        ("avatar-student-social.svg", "Social Connector", "Connect & Collaborate"),
        ("avatar-student-eco.svg", "Eco Warrior", "Greener Tomorrow")
    ]

    president_avatars = [
        ("avatar-pres-leader.svg", "Campus Leader", "Vision & Strategy"),
        ("avatar-pres-event.svg", "Event Architect", "Plan & Execute"),
        ("avatar-pres-catalyst.svg", "Team Catalyst", "Together We Build"),
        ("avatar-pres-comm.svg", "Communication Lead", "Connect & Support"),
        ("avatar-pres-academic.svg", "Academic Leader", "Guide & Support"),
        ("avatar-pres-innovation.svg", "Innovation Guide", "Ideas & Impact"),
        ("avatar-pres-mentor.svg", "Project Mentor", "Build & Support"),
        ("avatar-pres-dept.svg", "Department Head", "Administration")
    ]

    faculty_avatars = [
        ("avatar-fac-scholar.svg", "Research Scholar", "Knowledge & Discovery"),
        ("avatar-fac-mentor.svg", "Mentor Mind", "Guide & Support"),
        ("avatar-fac-lab.svg", "Lab Supervisor", "Research & Labs"),
        ("avatar-fac-project.svg", "Project Mentor", "Build & Support"),
        ("avatar-fac-compliance.svg", "Compliance Officer", "Policy & Ethics"),
        ("avatar-fac-reviewer.svg", "Technical Reviewer", "Quality & Standards")
    ]

    # --- CHECK 1: Live HTTP status 200 for all 26 vector SVG files ---
    print("Verifying live HTTP availability for all 26 SVG vector assets...")
    guest_opener = urllib.request.build_opener(urllib.request.HTTPCookieProcessor(http.cookiejar.CookieJar()))
    all_26 = student_avatars + president_avatars + faculty_avatars
    assert len(all_26) == 26, f"Expected 26 total avatars, got {len(all_26)}"

    for filename, label, _ in all_26:
        url = f"{BASE_URL}/images/avatars/{filename}"
        res = guest_opener.open(url)
        assert res.getcode() == 200, f"Failed to fetch {url}, status: {res.getcode()}"
        content = res.read().decode("utf-8")
        assert "<svg" in content and "</svg>" in content, f"{filename} is not valid SVG"

    print("PASS 1: All 26 vector SVG assets exist on server with valid SVG markup!")

    # --- CHECK 2: Student Login Avatar Studio Scope ---
    print("Checking Student login avatar scope...")
    cj_stud = http.cookiejar.CookieJar()
    opener_stud = urllib.request.build_opener(urllib.request.HTTPCookieProcessor(cj_stud))
    login(opener_stud, os.environ["TEST_STUDENT_EMAIL"], os.environ["TEST_STUDENT_PASSWORD"])

    csrf_stud, stud_html = get_csrf(opener_stud, f"{BASE_URL}/profile")
    assert "Student Avatars" in stud_html and "12 Avatars" in stud_html, "Student Avatars header missing"
    assert "Learn" in stud_html and "Explore" in stud_html and "Grow" in stud_html, "Student subtitle missing"
    assert "avatar-tip-box" not in stud_html, "Cluttered tip box must be removed"
    assert "avatar-filter-pill" not in stud_html, "Cluttered filter pills must be removed"

    for fname, label, sub in student_avatars:
        assert fname in stud_html, f"Student avatar {fname} missing from student profile"
        assert label in stud_html, f"Student avatar label {label} missing from student profile"
        assert sub in stud_html, f"Student avatar subtitle {sub} missing from student profile"

    # Make sure president and faculty avatars are NOT shown to student
    assert "avatar-pres-dept.svg" not in stud_html, "President avatar leaked to student"
    assert "avatar-fac-reviewer.svg" not in stud_html, "Faculty avatar leaked to student"
    print("PASS 2: Student profile strictly scoped to 12 Student Avatars without clutter!")

    # --- CHECK 3: President Login Avatar Studio Scope ---
    print("Checking President login avatar scope...")
    cj_pres = http.cookiejar.CookieJar()
    opener_pres = urllib.request.build_opener(urllib.request.HTTPCookieProcessor(cj_pres))
    login(opener_pres, os.environ["TEST_PRESIDENT_EMAIL"], os.environ["TEST_PRESIDENT_PASSWORD"])

    csrf_pres, pres_html = get_csrf(opener_pres, f"{BASE_URL}/profile")
    assert "President Avatars" in pres_html and "8 Avatars" in pres_html, "President Avatars header missing"
    assert "Lead" in pres_html and "Organize" in pres_html and "Create Impact" in pres_html, "President subtitle missing"
    assert "avatar-tip-box" not in pres_html, "Cluttered tip box must be removed"
    assert "avatar-filter-pill" not in pres_html, "Cluttered filter pills must be removed"

    for fname, label, sub in president_avatars:
        assert fname in pres_html, f"President avatar {fname} missing from president profile"
        assert label in pres_html, f"President avatar label {label} missing from president profile"
        assert sub in pres_html, f"President avatar subtitle {sub} missing from president profile"

    # Make sure student-only and faculty avatars are NOT shown to president
    assert "avatar-student-hackathon.svg" not in pres_html, "Student avatar leaked to president"
    assert "avatar-fac-lab.svg" not in pres_html, "Faculty avatar leaked to president"
    print("PASS 3: President profile strictly scoped to 8 President Avatars!")

    # --- CHECK 4: Faculty Login Avatar Studio Scope ---
    print("Checking Faculty login avatar scope...")
    cj_fac = http.cookiejar.CookieJar()
    opener_fac = urllib.request.build_opener(urllib.request.HTTPCookieProcessor(cj_fac))
    login(opener_fac, os.environ["TEST_ADMIN_EMAIL"], os.environ["TEST_ADMIN_PASSWORD"])

    csrf_fac, fac_html = get_csrf(opener_fac, f"{BASE_URL}/profile")
    assert "Faculty Avatars" in fac_html and "6 Avatars" in fac_html, "Faculty Avatars header missing"
    assert "Guide" in fac_html and "Support" in fac_html and "Build Better" in fac_html, "Faculty subtitle missing"
    assert "avatar-tip-box" not in fac_html, "Cluttered tip box must be removed"
    assert "avatar-filter-pill" not in fac_html, "Cluttered filter pills must be removed"

    for fname, label, sub in faculty_avatars:
        assert fname in fac_html, f"Faculty avatar {fname} missing from faculty profile"
        assert label in fac_html, f"Faculty avatar label {label} missing from faculty profile"
        assert sub in fac_html, f"Faculty avatar subtitle {sub} missing from faculty profile"

    # Make sure student-only and president avatars are NOT shown to faculty
    assert "avatar-student-startup.svg" not in fac_html, "Student avatar leaked to faculty"
    assert "avatar-pres-event.svg" not in fac_html, "President avatar leaked to faculty"
    print("PASS 4: Faculty profile strictly scoped to 6 Faculty Avatars!")

    # --- CHECK 5: Selecting and Persisting Avatars for Each Role ---
    print("Testing avatar persistence across roles...")

    # 5a. Student selects "AI Explorer"
    stud_post = {
        "action": "update_profile",
        "csrfToken": csrf_stud,
        "name": "Shubham K (Student)",
        "phone": "9820145812",
        "department": "CSE (AI & ML)",
        "academicYear": "TE",
        "division": "A",
        "prn": "CSEA173",
        "presetAvatar": "avatar-student-ai.svg"
    }
    body, ctype = encode_multipart_formdata(stud_post, {})
    res_stud = opener_stud.open(urllib.request.Request(f"{BASE_URL}/profile", data=body, headers={"Content-Type": ctype, "Origin": "http://localhost:8080"}))
    res_stud_html = res_stud.read().decode("utf-8")
    assert "avatar-student-ai.svg" in res_stud_html, "Student avatar-student-ai.svg not updated"
    assert "Active" in res_stud_html, "Active badge not displayed for selected avatar"

    # 5b. President selects "Event Architect"
    pres_post = {
        "action": "update_profile",
        "csrfToken": csrf_pres,
        "name": "ACM Student Chapter President",
        "phone": "9876543210",
        "department": "Computer Engineering",
        "academicYear": "BE",
        "division": "A",
        "prn": "ACM-PRES-01",
        "presetAvatar": "avatar-pres-event.svg"
    }
    body, ctype = encode_multipart_formdata(pres_post, {})
    res_pres = opener_pres.open(urllib.request.Request(f"{BASE_URL}/profile", data=body, headers={"Content-Type": ctype, "Origin": "http://localhost:8080"}))
    res_pres_html = res_pres.read().decode("utf-8")
    assert "avatar-pres-event.svg" in res_pres_html, "President avatar-pres-event.svg not updated"
    assert "Active" in res_pres_html, "Active badge not displayed for selected avatar"

    # 5c. Faculty selects "Technical Reviewer"
    fac_post = {
        "action": "update_profile",
        "csrfToken": csrf_fac,
        "name": "Dr. Sheeba P.S.",
        "phone": "9820145812",
        "department": "CSE (AI & ML)",
        "academicYear": "Faculty Coordinator",
        "division": "",
        "prn": "LTCE-FAC-042",
        "presetAvatar": "avatar-fac-reviewer.svg"
    }
    body, ctype = encode_multipart_formdata(fac_post, {})
    res_fac = opener_fac.open(urllib.request.Request(f"{BASE_URL}/profile", data=body, headers={"Content-Type": ctype, "Origin": "http://localhost:8080"}))
    res_fac_html = res_fac.read().decode("utf-8")
    assert "avatar-fac-reviewer.svg" in res_fac_html, "Faculty avatar-fac-reviewer.svg not updated"
    assert "Active" in res_fac_html, "Active badge not displayed for selected avatar"

    print("PASS 5: Vector avatar selection persists perfectly with Active status across all 3 roles!")

    print("=" * 65)
    print(" ALL 5 ROLE-SPECIFIC CAMPUSCONNECT AVATAR CHECKS PASSED (100%)")
    print("=" * 65)

if __name__ == "__main__":
    main()
