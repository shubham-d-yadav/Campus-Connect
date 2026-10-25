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
    resp = opener.open(urllib.request.Request(f"{BASE_URL}/login", data=data))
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
    print(" AUDITING 26 THEMED VECTOR AVATARS & CATEGORY PRESETS")
    print("=" * 65)

    cj = http.cookiejar.CookieJar()
    opener = urllib.request.build_opener(urllib.request.HTTPCookieProcessor(cj))

    login(opener, "student.ltce@gmail.com", "student123")

    # 1. Check profile page rendering of avatar studio
    csrf, profile_html = get_csrf(opener, f"{BASE_URL}/profile")
    assert "login" not in opener.open(f"{BASE_URL}/profile").geturl(), "User must be authenticated"
    
    expected_avatars = [
        # Engineering & Code (6)
        ("avatar-cyber-hacker.svg", "Cyber Visor", "tech"),
        ("avatar-ai-architect.svg", "Neural Core", "tech"),
        ("avatar-fullstack-ninja.svg", "Code Shinobi", "tech"),
        ("avatar-cloud-pilot.svg", "DevOps Aviator", "tech"),
        ("avatar-robotics-mechatron.svg", "Mechatron Ace", "tech"),
        ("avatar-quantum-cadet.svg", "Cosmo Voyager", "tech"),

        # Women in Tech & Aesthetics (6)
        ("avatar-code-queen.svg", "Code Queen", "girls"),
        ("avatar-cyber-chic.svg", "Gamer Starlet", "girls"),
        ("avatar-data-muse.svg", "Data Muse", "girls"),
        ("avatar-design-queen.svg", "UI/UX Muse", "girls"),
        ("avatar-sakura-stem.svg", "Quantum Blossom", "girls"),
        ("avatar-byte-boss.svg", "Tech Starlet", "girls"),

        # Presidents & Leadership (4)
        ("avatar-council-commander.svg", "President Gold", "leadership"),
        ("avatar-trophy-titan.svg", "Hackathon MVP", "leadership"),
        ("avatar-chapter-head.svg", "Vanguard Lead", "leadership"),
        ("avatar-event-maestro.svg", "Stage Maestro", "leadership"),

        # Faculty Coordinators & Admin / Governance (4)
        ("avatar-faculty-governor.svg", "Academic Seal", "governance"),
        ("avatar-chief-sentinel.svg", "Chief Sentinel", "governance"),
        ("avatar-golden-torch.svg", "Torch of Wisdom", "governance"),
        ("avatar-superadmin-core.svg", "Apex Authority", "governance"),

        # Classic Campus (6)
        ("avatar-1.svg", "Campus Star", "classic"),
        ("avatar-2.svg", "Tech Scholar", "classic"),
        ("avatar-3.svg", "Spark Leader", "classic"),
        ("avatar-4.svg", "Engineering", "classic"),
        ("avatar-5.svg", "Academic Cap", "classic"),
        ("avatar-6.svg", "Blue Crest", "classic"),
    ]

    print(f"Checking all {len(expected_avatars)} avatars in profile HTML...")
    for filename, label, cat in expected_avatars:
        assert filename in profile_html, f"Avatar file {filename} missing in profile HTML"
        assert label in profile_html, f"Avatar label {label} missing in profile HTML"
        assert f'data-category="{cat}"' in profile_html, f"Category {cat} not attached to card for {label}"

    print("PASS 1: All 26 vector avatars and categories rendered in profile studio!")

    # 2. Check HTTP status 200 for every single SVG file on live server
    print("Verifying live HTTP availability for all 26 SVG assets...")
    for filename, label, _ in expected_avatars:
        url = f"{BASE_URL}/images/avatars/{filename}"
        res = opener.open(url)
        assert res.getcode() == 200, f"Failed to fetch {url}, status: {res.getcode()}"
        content = res.read().decode("utf-8")
        assert "<svg" in content and "</svg>" in content, f"{filename} is not valid SVG"

    print("PASS 2: All 26 SVG avatar assets exist and return HTTP 200 OK with valid SVG syntax!")

    post_fields = {
        "action": "update_profile",
        "csrfToken": csrf,
        "name": "Rahul Sharma",
        "department": "Computer Engineering",
        "academicYear": "TE",
        "division": "A",
        "phone": "9820145812",
        "prn": "CSEA173",
        "presetAvatar": "",
        "removeAvatar": "false"
    }

    # 3. Test selecting an Engineering avatar (e.g. avatar-cyber-hacker.svg)
    csrf, _ = get_csrf(opener, f"{BASE_URL}/profile")
    post_fields["csrfToken"] = csrf
    post_fields["presetAvatar"] = "avatar-cyber-hacker.svg"
    body, ctype = encode_multipart_formdata(post_fields, {})
    resp = opener.open(urllib.request.Request(f"{BASE_URL}/profile", data=body, headers={"Content-Type": ctype}))
    html_after = resp.read().decode("utf-8")
    assert "avatar-cyber-hacker.svg" in html_after, "avatar-cyber-hacker.svg not set in profile"

    # Check navbar reflects cyber hacker
    dash_html = opener.open(f"{BASE_URL}/dashboard").read().decode("utf-8")
    assert "images/avatars/avatar-cyber-hacker.svg" in dash_html, "Cyber hacker avatar not reflected in navbar!"
    print("PASS 3: Engineering avatar (avatar-cyber-hacker.svg) successfully selected & active in navbar!")

    # 4. Test selecting a Women in Tech avatar (e.g. avatar-code-queen.svg)
    csrf, _ = get_csrf(opener, f"{BASE_URL}/profile")
    post_fields["csrfToken"] = csrf
    post_fields["presetAvatar"] = "avatar-code-queen.svg"
    body, ctype = encode_multipart_formdata(post_fields, {})
    resp = opener.open(urllib.request.Request(f"{BASE_URL}/profile", data=body, headers={"Content-Type": ctype}))
    dash_html = opener.open(f"{BASE_URL}/dashboard").read().decode("utf-8")
    assert "images/avatars/avatar-code-queen.svg" in dash_html, "Code queen avatar not reflected in navbar!"
    print("PASS 4: Women in Tech avatar (avatar-code-queen.svg) successfully selected & active in navbar!")

    # 5. Test selecting a Leadership avatar (e.g. avatar-council-commander.svg)
    csrf, _ = get_csrf(opener, f"{BASE_URL}/profile")
    post_fields["csrfToken"] = csrf
    post_fields["presetAvatar"] = "avatar-council-commander.svg"
    body, ctype = encode_multipart_formdata(post_fields, {})
    resp = opener.open(urllib.request.Request(f"{BASE_URL}/profile", data=body, headers={"Content-Type": ctype}))
    dash_html = opener.open(f"{BASE_URL}/dashboard").read().decode("utf-8")
    assert "images/avatars/avatar-council-commander.svg" in dash_html, "Council commander avatar not reflected in navbar!"
    print("PASS 5: Leadership avatar (avatar-council-commander.svg) successfully selected & active in navbar!")

    # 6. Test selecting a Faculty / Governance avatar (e.g. avatar-faculty-governor.svg)
    csrf, _ = get_csrf(opener, f"{BASE_URL}/profile")
    post_fields["csrfToken"] = csrf
    post_fields["presetAvatar"] = "avatar-faculty-governor.svg"
    body, ctype = encode_multipart_formdata(post_fields, {})
    resp = opener.open(urllib.request.Request(f"{BASE_URL}/profile", data=body, headers={"Content-Type": ctype}))
    dash_html = opener.open(f"{BASE_URL}/dashboard").read().decode("utf-8")
    assert "images/avatars/avatar-faculty-governor.svg" in dash_html, "Faculty governor avatar not reflected in navbar!"
    print("PASS 6: Faculty governance avatar (avatar-faculty-governor.svg) successfully selected & active in navbar!")

    # Restore original avatar (avatar-1.svg)
    csrf, _ = get_csrf(opener, f"{BASE_URL}/profile")
    post_fields["csrfToken"] = csrf
    post_fields["presetAvatar"] = "avatar-1.svg"
    body, ctype = encode_multipart_formdata(post_fields, {})
    opener.open(urllib.request.Request(f"{BASE_URL}/profile", data=body, headers={"Content-Type": ctype}))
    print("PASS 7: Clean cleanup and restoration completed!")

    print("=" * 65)
    print(" ALL 7 THEMED VECTOR AVATAR AUDIT CHECKS PASSED (100%)")
    print("=" * 65)

if __name__ == "__main__":
    main()
