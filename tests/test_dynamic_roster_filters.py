import os
import re
import urllib.request
import urllib.parse
import http.cookiejar

def main():
    print("=====================================================")
    print(" RUNNING DYNAMIC ROSTER FILTERS & CSS AUDIT")
    print("=====================================================")

    # 1. Inspect source files
    dash_src = open("WebContent/admin/dashboard.jsp", "r", encoding="utf-8").read()
    reg_src = open("WebContent/admin/registrations.jsp", "r", encoding="utf-8").read()

    # Checks for dashboard.jsp
    assert ".filter-tab-pill.active:hover" in dash_src, "filter-tab-pill.active:hover missing in dashboard.jsp"
    assert "color: #ffffff !important;" in dash_src, "white text color missing in active pill style"
    assert "Filter Table &darr;" not in dash_src, "Old 'Filter Table ↓' still present in dashboard.jsp"
    assert "card-select-hint" in dash_src, "card-select-hint missing in dashboard.jsp"
    assert "countDiv_A" in dash_src, "countDiv_A missing in dashboard.jsp"
    assert "countDiv_B" in dash_src, "countDiv_B missing in dashboard.jsp"
    assert "countYr_FE" in dash_src, "countYr_FE missing in dashboard.jsp"
    assert "divCounts[rowDiv]++;" in dash_src, "dynamic div counting logic missing in dashboard.jsp"
    assert "yrCounts[rowYr]++;" in dash_src, "dynamic yr counting logic missing in dashboard.jsp"
    print("PASS: Source checks for dashboard.jsp passed!")

    # Checks for registrations.jsp
    assert ".year-tab-btn.active:hover" in reg_src, "year-tab-btn.active:hover missing in registrations.jsp"
    assert "rosterDivCount_A" in reg_src, "rosterDivCount_A missing in registrations.jsp"
    assert "rosterDivCount_B" in reg_src, "rosterDivCount_B missing in registrations.jsp"
    assert "rosterYrCount_FE" in reg_src, "rosterYrCount_FE missing in registrations.jsp"
    assert "divCounts[rDiv]++;" in reg_src, "dynamic div counting logic missing in registrations.jsp"
    print("PASS: Source checks for registrations.jsp passed!")

    # 2. Live HTTP verification
    cj = http.cookiejar.CookieJar()
    opener = urllib.request.build_opener(urllib.request.HTTPCookieProcessor(cj))

    base_url = "http://localhost:8080/CampusConnect"

    # Step 1: GET /login to extract CSRF
    req = urllib.request.Request(f"{base_url}/login")
    resp = opener.open(req)
    html = resp.read().decode("utf-8")
    m = re.search(r'name="csrfToken"\s+value="([^"]+)"', html)
    assert m, "CSRF token not found on login page"
    csrf_token = m.group(1)

    # Step 2: POST login
    data = urllib.parse.urlencode({
        "email": os.environ["TEST_ADMIN_EMAIL"],
        "password": os.environ["TEST_ADMIN_PASSWORD"],
        "csrfToken": csrf_token
    }).encode("utf-8")
    login_req = urllib.request.Request(f"{base_url}/login", data=data, headers={"Origin": "http://localhost:8080"})
    opener.open(login_req)

    # Step 3: GET /admin/dashboard
    dash_req = urllib.request.Request(f"{base_url}/admin/dashboard")
    dash_resp = opener.open(dash_req)
    assert dash_resp.status == 200, f"Expected 200 from /admin/dashboard, got {dash_resp.status}"
    dash_live = dash_resp.read().decode("utf-8")
    assert "card-select-hint" in dash_live, "card-select-hint not rendered on dashboard"
    assert "filter-tab-pill" in dash_live, "filter-tab-pill not rendered on dashboard"
    assert "countDiv_A" in dash_live, "countDiv_A not rendered on dashboard"
    print("PASS: Live HTTP verification of /admin/dashboard succeeded (200 OK)!")

    # Step 4: GET /admin/registrations
    reg_req = urllib.request.Request(f"{base_url}/admin/registrations")
    reg_resp = opener.open(reg_req)
    assert reg_resp.status == 200, f"Expected 200 from /admin/registrations, got {reg_resp.status}"
    reg_live = reg_resp.read().decode("utf-8")
    assert "rosterDivCount_A" in reg_live, "rosterDivCount_A not rendered on registrations"
    assert "rosterYrCount_FE" in reg_live, "rosterYrCount_FE not rendered on registrations"
    print("PASS: Live HTTP verification of /admin/registrations succeeded (200 OK)!")

    print("=====================================================")
    print(" ALL DYNAMIC ROSTER & UI POLISH CHECKS PASSED (100%)")
    print("=====================================================")

if __name__ == "__main__":
    main()
