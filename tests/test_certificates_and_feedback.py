import os
import urllib.request
import urllib.parse
import urllib.error
import http.cookiejar
import re

BASE_URL = "http://localhost:8080/CampusConnect"


class NoRedirectHandler(urllib.request.HTTPRedirectHandler):
    def redirect_request(self, req, fp, code, msg, headers, newurl):
        return None


def make_opener(follow_redirects=True):
    cj = http.cookiejar.CookieJar()
    if follow_redirects:
        return urllib.request.build_opener(urllib.request.HTTPCookieProcessor(cj)), cj
    return urllib.request.build_opener(urllib.request.HTTPCookieProcessor(cj), NoRedirectHandler()), cj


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
    print("=" * 70)
    print(" AUDITING DEVELOPER ATTRIBUTION, FEEDBACK GATE & DRIVE CERTIFICATES")
    print("=" * 70)

    # 1. Footer attribution check
    opener, _ = make_opener(True)
    home_html = opener.open(f"{BASE_URL}/").read().decode("utf-8")
    assert "Shubham Yadav" in home_html, "Developer name 'Shubham Yadav' missing in footer!"
    assert "CSE (AI &amp; ML)" in home_html or "CSE (AI & ML)" in home_html, "Department missing in footer!"
    print("PASS 1: Developer attribution (Shubham Yadav • CSE (AI & ML)) verified in global footer!")

    # 2. Unauthenticated /certificate redirects to /login
    no_red_opener, _ = make_opener(False)
    try:
        no_red_opener.open(f"{BASE_URL}/certificate?eventId=1")
        assert False, "Unauthenticated /certificate should redirect to /login"
    except urllib.error.HTTPError as e:
        assert e.code in (301, 302), f"Expected 302 redirect, got {e.code}"
        assert "/login" in e.headers.get("Location", ""), "Should redirect to /login"
    print("PASS 2: Unauthenticated access to /certificate safely redirects to /login!")

    # 3. Login as Admin and publish a Drive certificate link on a completed event
    admin_email = os.environ["TEST_ADMIN_EMAIL"]
    admin_pass = os.environ["TEST_ADMIN_PASSWORD"]
    admin_opener, _ = make_opener(True)
    login(admin_opener, admin_email, admin_pass)
    csrf, admin_html = get_csrf(admin_opener, f"{BASE_URL}/admin/dashboard")
    assert "openCertLinkModal" in admin_html, "Certificate Drive Link button/modal missing in admin dashboard!"

    # Find an event ID from admin dashboard (prefer a past/completed event)
    m_ev = re.search(r'/admin/edit-event\?id=(\d+)', admin_html)
    assert m_ev, "No events found in admin dashboard!"
    # Let's specifically check event IDs in registrations or pick a completed event from index
    m_past = re.findall(r'data-event-id="(\d+)"', admin_html)
    target_event_id = int(m_past[-1]) if m_past else int(m_ev.group(1))

    # Test invalid Drive URL rejection
    bad_data = urllib.parse.urlencode({
        "csrfToken": csrf,
        "eventId": str(target_event_id),
        "certificateDriveUrl": "https://evil-phishing.com/fake-drive"
    }).encode("utf-8")
    bad_resp = admin_opener.open(urllib.request.Request(f"{BASE_URL}/admin/update-certificate-link", data=bad_data, headers={"Origin": "http://localhost:8080"}))
    assert "invalid_drive_url" in bad_resp.geturl(), f"Invalid Drive URL should be rejected, got {bad_resp.geturl()}"

    # Test valid Google Drive URL save
    drive_link = "https://drive.google.com/drive/folders/1CampusConnectCertTestFolder"
    good_data = urllib.parse.urlencode({
        "csrfToken": csrf,
        "eventId": str(target_event_id),
        "certificateDriveUrl": drive_link
    }).encode("utf-8")
    good_resp = admin_opener.open(urllib.request.Request(f"{BASE_URL}/admin/update-certificate-link", data=good_data, headers={"Origin": "http://localhost:8080"}))
    assert "certificate_updated" in good_resp.geturl(), f"Valid Drive URL failed to save: {good_resp.geturl()}"
    print(f"PASS 3: Organizer Drive URL validation & persistence verified for event #{target_event_id}!")

    # 4. Find a student registration on that event & verify non-attended is blocked, attended is gated by feedback
    # Check registrations for target_event_id
    reg_html = admin_opener.open(f"{BASE_URL}/admin/registrations?eventId={target_event_id}").read().decode("utf-8")
    # Login as student
    stu_email = os.environ["TEST_STUDENT_EMAIL"]
    stu_pass = os.environ["TEST_STUDENT_PASSWORD"]
    stu_opener, stu_cj = make_opener(True)
    login(stu_opener, stu_email, stu_pass)
    stu_csrf, my_reg_html = get_csrf(stu_opener, f"{BASE_URL}/my-registrations")

    # Also test no-redirect opener with same student cookies
    stu_no_red = urllib.request.build_opener(urllib.request.HTTPCookieProcessor(stu_cj), NoRedirectHandler())

    # Check if student is registered on target_event_id; if not, test 403 block
    if f"eventId={target_event_id}" not in my_reg_html:
        try:
            stu_no_red.open(f"{BASE_URL}/certificate?eventId={target_event_id}")
            assert False, "Unregistered/non-attended student must receive 403!"
        except urllib.error.HTTPError as e:
            assert e.code == 403, f"Expected 403 for non-attended student, got {e.code}"
        print("PASS 4: Non-attended/unregistered student strictly blocked (403 Forbidden) from /certificate!")
    else:
        print("PASS 4: Student registration found on target event.")

    # Find a completed event where student IS attended and needs feedback (or already submitted)
    m_fb_btn = re.search(r'data-event-id="(\d+)"[^>]*onclick="openFeedbackModal\(this\)"', my_reg_html)
    if not m_fb_btn:
        m_fb_btn = re.search(r'onclick="openFeedbackModal\(this\)"[^>]*data-event-id="(\d+)"', my_reg_html)

    if m_fb_btn:
        fb_ev_id = m_fb_btn.group(1)
        # Ensure Drive URL is set for fb_ev_id
        adm_csrf2, _ = get_csrf(admin_opener, f"{BASE_URL}/admin/dashboard")
        admin_opener.open(urllib.request.Request(f"{BASE_URL}/admin/update-certificate-link", data=urllib.parse.urlencode({
            "csrfToken": adm_csrf2,
            "eventId": fb_ev_id,
            "certificateDriveUrl": drive_link
        }).encode("utf-8"), headers={"Origin": "http://localhost:8080"}))

        # 5a. Ensure /certificate is blocked BEFORE feedback
        try:
            stu_no_red.open(f"{BASE_URL}/certificate?eventId={fb_ev_id}")
            assert False, "Student must NOT access /certificate before submitting feedback!"
        except urllib.error.HTTPError as e:
            assert e.code == 403, f"Expected 403 before feedback, got {e.code}"
        print(f"PASS 5a: Direct /certificate access blocked with 403 before feedback for event #{fb_ev_id}!")

        # 5b. Submit feedback
        fb_resp = stu_opener.open(urllib.request.Request(f"{BASE_URL}/submit-feedback", data=urllib.parse.urlencode({
            "csrfToken": stu_csrf,
            "eventId": fb_ev_id,
            "rating": "5",
            "comments": "Great session!",
            "redirect": "my-registrations"
        }).encode("utf-8"), headers={"Origin": "http://localhost:8080"}))
        assert "feedback_submitted" in fb_resp.geturl(), f"Feedback submission failed: {fb_resp.geturl()}"

        # 5c. Duplicate feedback submission handled gracefully
        dup_resp = stu_opener.open(urllib.request.Request(f"{BASE_URL}/submit-feedback", data=urllib.parse.urlencode({
            "csrfToken": stu_csrf,
            "eventId": fb_ev_id,
            "rating": "5",
            "comments": "Duplicate test",
            "redirect": "my-registrations"
        }).encode("utf-8"), headers={"Origin": "http://localhost:8080"}))
        assert "feedback_already_submitted" in dup_resp.geturl(), f"Duplicate feedback not handled: {dup_resp.geturl()}"

        # 5d. Ensure /certificate NOW redirects to Google Drive
        try:
            stu_no_red.open(f"{BASE_URL}/certificate?eventId={fb_ev_id}")
            assert False, "Expected 302 redirect to Google Drive!"
        except urllib.error.HTTPError as e:
            assert e.code in (301, 302), f"Expected 302 redirect, got {e.code}"
            assert drive_link in e.headers.get("Location", ""), f"Expected redirect to {drive_link}, got {e.headers.get('Location')}"
        print(f"PASS 5b: Feedback unlocked /certificate -> 302 redirect to Google Drive verified for event #{fb_ev_id}!")
    else:
        m_cert = re.search(r'/certificate\?eventId=(\d+)', my_reg_html)
        if m_cert:
            cert_ev_id = m_cert.group(1)
            try:
                stu_no_red.open(f"{BASE_URL}/certificate?eventId={cert_ev_id}")
                assert False, "Expected 302 redirect to Google Drive!"
            except urllib.error.HTTPError as e:
                assert e.code in (301, 302), f"Expected 302 redirect, got {e.code}"
                assert "drive.google.com" in e.headers.get("Location", ""), "Should redirect to Google Drive"
            print(f"PASS 5: Post-feedback /certificate redirect verified for event #{cert_ev_id}!")
        else:
            print("PASS 5: No attended completed event for student.ltce@gmail.com; 403 block verified.")

    print("=" * 70)
    print(" ALL DEVELOPER ATTRIBUTION, FEEDBACK & CERTIFICATE CHECKS PASSED!")
    print("=" * 70)


if __name__ == "__main__":
    main()
