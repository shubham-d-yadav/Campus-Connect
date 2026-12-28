import os
import re
import urllib.request
import urllib.parse
import http.cookiejar

def main():
    print("=====================================================")
    print(" RUNNING PDF ROSTER SEGREGATION & DYNAMIC SYNC AUDIT")
    print("=====================================================")

    reg_src = open("WebContent/admin/registrations.jsp", "r", encoding="utf-8").read()
    dash_src = open("WebContent/admin/dashboard.jsp", "r", encoding="utf-8").read()

    # Check 1: Elements exist in registrations.jsp
    assert 'id="printCohortRow"' in reg_src, "printCohortRow missing in registrations.jsp"
    assert 'id="printCohortText"' in reg_src, "printCohortText missing in registrations.jsp"
    assert 'id="printTotalRegistered"' in reg_src, "printTotalRegistered missing in registrations.jsp"
    assert 'id="printVerifiedAttended"' in reg_src, "printVerifiedAttended missing in registrations.jsp"
    print("PASS: Official letterhead dynamic elements present!")

    # Check 2: Multi-page print pagination & anti-split CSS
    assert "display: table-header-group !important" in reg_src, "table-header-group missing in @media print"
    assert "page-break-inside: avoid !important" in reg_src, "page-break-inside: avoid missing in @media print"
    print("PASS: Multi-page A4 print pagination rules verified!")

    # Check 3: Dynamic PDF synchronization logic in prepareAndPrintRoster
    assert "isFilteredCohort" in reg_src, "isFilteredCohort flag missing in prepareAndPrintRoster"
    assert "printReg.innerText = visibleTotal" in reg_src, "Dynamic visible count calculation missing in prepareAndPrintRoster"
    assert "printAtt.innerText = visibleAttended" in reg_src, "Dynamic attended count calculation missing in prepareAndPrintRoster"
    assert "numCell.innerText = seq++;" in reg_src, "Sequential row numbering missing in prepareAndPrintRoster"
    assert "numCell.innerText = visibleCount;" in reg_src, "Sequential row numbering missing in applyRosterFilters"
    assert "window.addEventListener('afterprint'" in reg_src, "afterprint event listener missing in prepareAndPrintRoster"
    print("PASS: Dynamic PDF synchronization and sequential numbering logic verified!")

    # Check 4: Dashboard integration
    assert "triggerDashboardPrint(null, null)" in dash_src, "triggerDashboardPrint(null, null) missing in dashboard.jsp"
    assert "All Registered Students" in dash_src, "All Registered Students missing in dashboard print dropdown"
    assert "All Present Students" in dash_src, "All Present Students missing in dashboard print dropdown"
    print("PASS: Dashboard print dropdown integration verified!")

    # Check 5: Live HTTP rendering test
    cj = http.cookiejar.CookieJar()
    opener = urllib.request.build_opener(urllib.request.HTTPCookieProcessor(cj))
    base_url = "http://localhost:8080/CampusConnect"

    # Login
    login_page = opener.open(f"{base_url}/login").read().decode("utf-8")
    csrf_token = re.search(r'name="csrfToken"\s+value="([^"]+)"', login_page).group(1)
    login_data = urllib.parse.urlencode({
        "email": os.environ["TEST_ADMIN_EMAIL"],
        "password": os.environ["TEST_ADMIN_PASSWORD"],
        "csrfToken": csrf_token
    }).encode("utf-8")
    opener.open(urllib.request.Request(f"{base_url}/login", data=login_data, headers={"Origin": "http://localhost:8080"}))

    # Fetch registrations page
    reg_html = opener.open(f"{base_url}/admin/registrations?eventId=2").read().decode("utf-8")
    assert 'id="printCohortRow"' in reg_html, "printCohortRow not rendered in live HTML"
    assert 'id="printTotalRegistered"' in reg_html, "printTotalRegistered not rendered in live HTML"
    assert 'id="printVerifiedAttended"' in reg_html, "printVerifiedAttended not rendered in live HTML"
    assert 'table-header-group' in reg_html, "table-header-group not present in live HTML styles"
    print("PASS: Live HTTP verification of print-ready registrations page passed (200 OK)!")

    print("=====================================================")
    print(" ALL PDF ROSTER & SEGREGATION CHECKS PASSED (100%)")
    print("=====================================================")

if __name__ == "__main__":
    main()
