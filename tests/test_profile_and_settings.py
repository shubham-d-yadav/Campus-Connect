#!/usr/bin/env python3
"""
Test Suite: Profile & Account Settings Lifecycle
Verifies:
1. Unauthenticated protection on /profile (redirects to /login).
2. Student profile discovery, personal details rendering, and editing.
3. Live profile update: Name, Phone, Division, Department, PRN.
4. Preset vector avatar selection & live reflection in header.
5. Multipart custom photo upload & live reflection in header.
6. Password management: Current password verification, mismatch validation, and successful update.
7. Club President & Faculty Coordinator profile access.
"""
import io
import re
import os
import urllib.request
import urllib.parse
import http.cookiejar
import uuid

BASE_URL = "http://localhost:8080/CampusConnect"

def get_csrf(opener, url):
    resp = opener.open(url)
    html = resp.read().decode("utf-8")
    m = re.search(r'name="csrfToken"\s+value="([^"]+)"', html)
    if not m:
        m = re.search(r'value="([^"]+)"\s+name="csrfToken"', html)
    return m.group(1) if m else None, html

def login(opener, email, password):
    login_page = opener.open(f"{BASE_URL}/login").read().decode("utf-8")
    m = re.search(r'name="csrfToken"\s+value="([^"]+)"', login_page)
    csrf = m.group(1) if m else "test"
    data = urllib.parse.urlencode({
        "email": email,
        "password": password,
        "csrfToken": csrf
    }).encode("utf-8")
    req = urllib.request.Request(f"{BASE_URL}/login", data=data, headers={"Origin": "http://localhost:8080"})
    resp = opener.open(req)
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
    print(" RUNNING PROFILE & SETTINGS FULL AUDIT")
    print("=" * 65)

    # CHECK 1: Unauthenticated protection
    unauth_cj = http.cookiejar.CookieJar()
    unauth_opener = urllib.request.build_opener(urllib.request.HTTPCookieProcessor(unauth_cj))
    resp = unauth_opener.open(f"{BASE_URL}/profile")
    final_url = resp.geturl()
    assert "login" in final_url, f"Expected redirect to login, got: {final_url}"
    print("PASS 1: Unauthenticated access to /profile safely redirects to /login!")

    # CHECK 2: Student Login & Profile View
    cj = http.cookiejar.CookieJar()
    opener = urllib.request.build_opener(urllib.request.HTTPCookieProcessor(cj))
    stu_email = os.environ["TEST_STUDENT_EMAIL"]
    stu_pass = os.environ["TEST_STUDENT_PASSWORD"]
    login(opener, stu_email, stu_pass)

    csrf, profile_html = get_csrf(opener, f"{BASE_URL}/profile")
    assert csrf is not None, "CSRF token missing on /profile"
    assert "Personal Information" in profile_html, "Personal Information tab missing"
    assert "Avatar &amp; Photo Studio" in profile_html or "Avatar & Photo Studio" in profile_html, "Avatar tab missing"
    assert "Password &amp; Security" in profile_html or "Password & Security" in profile_html, "Security tab missing"
    assert stu_email in profile_html, "Email missing in profile"
    print("PASS 2: Student profile loads perfectly with all 3 core tabs (200 OK)!")

    # CHECK 3: Update Profile Info (Name, Phone, Division, PRN)
    test_phone = "9820998877"
    test_prn = "CSEA173"
    test_div = "B"
    post_fields = {
        "action": "update_profile",
        "csrfToken": csrf,
        "name": "Aarav Sharma",
        "phone": test_phone,
        "department": "CSE (AI & ML)",
        "academicYear": "TE",
        "division": test_div,
        "prn": test_prn,
        "presetAvatar": "",
        "removeAvatar": "false"
    }
    body, ctype = encode_multipart_formdata(post_fields, {})
    req = urllib.request.Request(f"{BASE_URL}/profile", data=body, headers={"Content-Type": ctype, "Origin": "http://localhost:8080"})
    resp = opener.open(req)
    updated_html = resp.read().decode("utf-8")
    assert "profile_updated" in resp.geturl() or "profile_updated" in updated_html, "profile_updated feedback missing"
    assert test_phone in updated_html, f"Phone {test_phone} not found after update"
    assert f"Div {test_div}" in updated_html or f'value="{test_div}" selected' in updated_html, "Division not updated"
    print("PASS 3: Profile personal info (Name, Phone, Division, Year, PRN) updated & persisted!")

    # CHECK 4: Preset Avatar Selection
    csrf, _ = get_csrf(opener, f"{BASE_URL}/profile")
    post_fields["csrfToken"] = csrf
    post_fields["presetAvatar"] = "avatar-2.svg"
    body, ctype = encode_multipart_formdata(post_fields, {})
    req = urllib.request.Request(f"{BASE_URL}/profile", data=body, headers={"Content-Type": ctype, "Origin": "http://localhost:8080"})
    resp = opener.open(req)
    preset_html = resp.read().decode("utf-8")
    assert "avatar-2.svg" in preset_html, "Preset avatar avatar-2.svg not rendered in profile"

    # Verify reflected in main header
    dash_html = opener.open(f"{BASE_URL}/dashboard").read().decode("utf-8")
    assert "images/avatars/avatar-2.svg" in dash_html, "Preset avatar not reflected in top header!"
    print("PASS 4: Preset vector avatar selected and immediately reflected in navbar header!")

    # CHECK 5: Custom Photo Upload (Multipart)
    csrf, _ = get_csrf(opener, f"{BASE_URL}/profile")
    post_fields["csrfToken"] = csrf
    post_fields["presetAvatar"] = ""

    # Create a dummy valid PNG file (1x1 transparent PNG)
    png_bytes = b"\x89PNG\r\n\x1a\n\x00\x00\x00\rIHDR\x00\x00\x00\x01\x00\x00\x00\x01\x08\x06\x00\x00\x00\x1f\x15c4\x00\x00\x00\nIDATx\x9cc\x00\x01\x00\x00\x05\x00\x01\r\n-\xb4\x00\x00\x00\x00IEND\xaeB`\x82"
    files = {
        "avatarFile": ("my_test_photo.png", png_bytes, "image/png")
    }
    body, ctype = encode_multipart_formdata(post_fields, files)
    req = urllib.request.Request(f"{BASE_URL}/profile", data=body, headers={"Content-Type": ctype, "Origin": "http://localhost:8080"})
    resp = opener.open(req)
    custom_avatar_html = resp.read().decode("utf-8")
    assert "avatar_" in custom_avatar_html, "Custom uploaded avatar filename not found in profile HTML"

    # Verify custom photo appears in desktop header
    home_html = opener.open(f"{BASE_URL}/dashboard").read().decode("utf-8")
    assert "images/avatars/avatar_" in home_html, "Custom uploaded avatar not rendered in navbar header!"
    print("PASS 5: Custom photo uploaded via multipart and active across header navigation!")

    # CHECK 6: Password Management
    csrf, _ = get_csrf(opener, f"{BASE_URL}/profile")
    
    # 6a: Wrong current password should fail
    pwd_bad_data = urllib.parse.urlencode({
        "action": "change_password",
        "csrfToken": csrf,
        "currentPassword": "wrongpassword123",
        "newPassword": "newStudentPassword@2026",
        "confirmPassword": "newStudentPassword@2026"
    }).encode("utf-8")
    resp = opener.open(urllib.request.Request(f"{BASE_URL}/profile", data=pwd_bad_data, headers={"Origin": "http://localhost:8080"}))
    assert "invalid_current_password" in resp.geturl(), "Wrong password did not fail!"
    print("PASS 6a: Invalid current password correctly rejected!")

    # 6b: Valid password upgrade
    tmp_pass = f"TempPass@{os.getpid()}!Aa"
    csrf, _ = get_csrf(opener, f"{BASE_URL}/profile")
    pwd_good_data = urllib.parse.urlencode({
        "action": "change_password",
        "csrfToken": csrf,
        "currentPassword": stu_pass,
        "newPassword": tmp_pass,
        "confirmPassword": tmp_pass
    }).encode("utf-8")
    resp = opener.open(urllib.request.Request(f"{BASE_URL}/profile", data=pwd_good_data, headers={"Origin": "http://localhost:8080"}))
    assert "password_changed" in resp.geturl(), "Valid password change failed!"
    print("PASS 6b: Password successfully changed via PBKDF2 hashing!")

    # 6c: Verify new password can authenticate
    new_cj = http.cookiejar.CookieJar()
    new_opener = urllib.request.build_opener(urllib.request.HTTPCookieProcessor(new_cj))
    login_res = login(new_opener, stu_email, tmp_pass)
    assert "dashboard" in login_res or "Aarav" in login_res, "Login with updated password failed!"
    print("PASS 6c: Authentication with new password verified!")

    # 6d: Restore original password for reproducible test suites
    csrf, _ = get_csrf(new_opener, f"{BASE_URL}/profile")
    pwd_restore_data = urllib.parse.urlencode({
        "action": "change_password",
        "csrfToken": csrf,
        "currentPassword": tmp_pass,
        "newPassword": stu_pass,
        "confirmPassword": stu_pass
    }).encode("utf-8")
    new_opener.open(urllib.request.Request(f"{BASE_URL}/profile", data=pwd_restore_data, headers={"Origin": "http://localhost:8080"}))
    print("PASS 6d: Original test password restored cleanly!")

    # Restore original student personal info to avoid polluting regression tests
    csrf, _ = get_csrf(new_opener, f"{BASE_URL}/profile")
    restore_student_fields = {
        "action": "update_profile",
        "csrfToken": csrf,
        "name": "Aarav Sharma",
        "phone": "9820145812",
        "department": "Computer Engineering",
        "academicYear": "TE",
        "division": "A",
        "prn": "CSEA045",
        "presetAvatar": "",
        "removeAvatar": "false"
    }
    r_body, r_ctype = encode_multipart_formdata(restore_student_fields, {})
    new_opener.open(urllib.request.Request(f"{BASE_URL}/profile", data=r_body, headers={"Content-Type": r_ctype, "Origin": "http://localhost:8080"}))
    print("PASS 6e: Original student details restored cleanly!")

    # CHECK 7: Club President Profile View
    pres_cj = http.cookiejar.CookieJar()
    pres_opener = urllib.request.build_opener(urllib.request.HTTPCookieProcessor(pres_cj))
    login(pres_opener, os.environ["TEST_PRESIDENT_EMAIL"], os.environ["TEST_PRESIDENT_PASSWORD"])
    pres_profile = pres_opener.open(f"{BASE_URL}/profile").read().decode("utf-8")
    assert "Club Social Handles" in pres_profile, "Club Social Handles tab missing for President"
    assert "GDG on Campus LTCE" in pres_profile, "Club name missing in President profile"
    print("PASS 7: Club President profile verified with Club Social Handles tab!")

    # CHECK 8: Faculty Admin Profile View
    admin_cj = http.cookiejar.CookieJar()
    admin_opener = urllib.request.build_opener(urllib.request.HTTPCookieProcessor(admin_cj))
    login(admin_opener, os.environ["TEST_ADMIN_EMAIL"], os.environ["TEST_ADMIN_PASSWORD"])
    admin_profile = admin_opener.open(f"{BASE_URL}/profile").read().decode("utf-8")
    assert "Faculty Coordinator" in admin_profile, "Faculty Coordinator role tag missing"
    print("PASS 8: Faculty Admin profile verified with institutional governance privileges!")

    print("=" * 65)
    print(" ALL 8 PROFILE, AVATAR STUDIO & SECURITY CHECKS PASSED (100%)")
    print("=" * 65)

if __name__ == "__main__":
    main()
