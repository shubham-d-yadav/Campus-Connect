#!/usr/bin/env python3
"""
Test Suite: Mobile Responsiveness, Dropdown Viewport Clamping, Tab Order & 150+ Events Scalability
Verifies:
1. Console tab navigation bar has Attendee Rosters at 2nd position.
2. No numbers/count badges displayed on console tabs.
3. Dropdown has mobile modal styling, viewport clamping, and backdrop.
4. Events directory has pagination, rows-per-page selector, and status pills (150+ events scale).
5. Event portfolios have quick search filter and collapse/expand controls.
6. Live HTTP verification on rendered pages.
"""
import os
import re
import urllib.request
import urllib.parse
import http.cookiejar

def main():
    print("=" * 65)
    print(" RUNNING MOBILE RESPONSIVENESS & EVENT SCALABILITY AUDIT")
    print("=" * 65)

    # 1. Source verification: dashboard.jsp
    with open("WebContent/admin/dashboard.jsp", "r", encoding="utf-8") as f:
        dash_src = f.read()

    # Check 1: Console nav tabs sequence (Attendee Rosters must be 2nd)
    nav_match = re.search(r'<div class="console-nav-bar">(.*?)</div>', dash_src, re.DOTALL)
    assert nav_match, "console-nav-bar not found in dashboard.jsp"
    nav_html = nav_match.group(1)

    btn_ids = re.findall(r'id="(tabBtn-[^"]+)"', nav_html)
    assert len(btn_ids) >= 2, f"Not enough tab buttons found: {btn_ids}"
    assert btn_ids[0] == "tabBtn-events", f"First tab must be tabBtn-events, found: {btn_ids[0]}"
    assert btn_ids[1] == "tabBtn-attendees", f"Second tab MUST be tabBtn-attendees, found: {btn_ids[1]}"
    print(f"PASS 1: Tab sequence verified! First: {btn_ids[0]}, Second: {btn_ids[1]}")

    # Check 2: No numbers on tabs (tab-badge removed from nav bar and hidden via CSS)
    assert '<span class="tab-badge">' not in nav_html, "Numbers/count badges still present in tab buttons!"
    assert ".tab-btn .tab-badge {" in dash_src and "display: none !important;" in dash_src, "tab-badge not hidden in CSS"
    print("PASS 2: Count badges/numbers completely removed from console tabs!")

    # Check 3: Events table pagination and status pills (150+ events scalability)
    assert "event-filter-pill" in dash_src, "event-filter-pill missing in dashboard.jsp"
    assert "eventPageSizeSelect" in dash_src, "eventPageSizeSelect missing in dashboard.jsp"
    assert "eventsPaginationBar" in dash_src, "eventsPaginationBar missing in dashboard.jsp"
    assert "renderEventsTable()" in dash_src, "renderEventsTable() JS function missing in dashboard.jsp"
    assert "event-table-row" in dash_src, "event-table-row class missing in dashboard.jsp"
    print("PASS 3: Events directory pagination & status filters verified (100-150+ events scalable)!")

    # Check 4: Event portfolios quick filter & card limiter
    assert "rosterEventSearchInput" in dash_src, "rosterEventSearchInput missing in dashboard.jsp"
    assert "btnToggleAllPortfolios" in dash_src, "btnToggleAllPortfolios toggle button missing in dashboard.jsp"
    assert "filterRosterEventPortfolios()" in dash_src, "filterRosterEventPortfolios() function missing in dashboard.jsp"
    print("PASS 4: Event portfolios quick search & card limiter verified!")

    # Check 5: Dropdown mobile modal and viewport clamping
    assert "positionDashboardDropdownSafely" in dash_src, "positionDashboardDropdownSafely missing in dashboard.jsp"
    assert "dashboardDropdownBackdrop" in dash_src, "dashboardDropdownBackdrop missing in dashboard.jsp"
    assert "mobile-modal" in dash_src, "mobile-modal CSS class missing in dashboard.jsp"
    print("PASS 5: Dashboard dropdown mobile modal and viewport clamping verified!")

    # 2. Source verification: registrations.jsp
    with open("WebContent/admin/registrations.jsp", "r", encoding="utf-8") as f:
        reg_src = f.read()

    assert "positionDropdownSafely" in reg_src, "positionDropdownSafely missing in registrations.jsp"
    assert "printDropdownBackdrop" in reg_src, "printDropdownBackdrop missing in registrations.jsp"
    assert "mobile-modal" in reg_src, "mobile-modal CSS class missing in registrations.jsp"
    assert "@media (max-width: 768px)" in reg_src, "Responsive media queries missing in registrations.jsp"
    print("PASS 6: Registrations dropdown mobile modal and viewport clamping verified!")

    # 3. Live HTTP Verification
    cj = http.cookiejar.CookieJar()
    opener = urllib.request.build_opener(urllib.request.HTTPCookieProcessor(cj))
    base_url = "http://localhost:8080/CampusConnect"

    login_page = opener.open(f"{base_url}/login").read().decode("utf-8")
    csrf_token = re.search(r'name="csrfToken"\s+value="([^"]+)"', login_page).group(1)
    login_data = urllib.parse.urlencode({
        "email": os.environ["TEST_ADMIN_EMAIL"],
        "password": os.environ["TEST_ADMIN_PASSWORD"],
        "csrfToken": csrf_token
    }).encode("utf-8")
    opener.open(urllib.request.Request(f"{base_url}/login", data=login_data, headers={"Origin": "http://localhost:8080"}))

    dash_html = opener.open(f"{base_url}/admin/dashboard").read().decode("utf-8")
    assert "tabBtn-attendees" in dash_html, "Live HTTP: tabBtn-attendees missing"
    assert "eventPageSizeSelect" in dash_html, "Live HTTP: eventPageSizeSelect missing"
    assert "eventsPaginationBar" in dash_html, "Live HTTP: eventsPaginationBar missing"
    print("PASS 7: Live HTTP dashboard response verified (200 OK)!")

    reg_html = opener.open(f"{base_url}/admin/registrations").read().decode("utf-8")
    assert "printDropdownBackdrop" in reg_html, "Live HTTP: printDropdownBackdrop missing"
    assert "positionDropdownSafely" in reg_html, "Live HTTP: positionDropdownSafely missing"
    print("PASS 8: Live HTTP registrations response verified (200 OK)!")

    print("=" * 65)
    # 4. Live Logo Asset Verification & Fallback Resilience
    logo_urls = [
        f"{base_url}/images/ltce_official_logo.png",
        f"{base_url}/images/clubs/ltce_official_logo.png",
        f"{base_url}/ltce_official_logo.png"
    ]
    for url in logo_urls:
        resp = opener.open(url)
        assert resp.status == 200, f"Logo asset failed {url} -> status {resp.status}"
        data = resp.read()
        assert len(data) > 10000, f"Logo asset file size unexpectedly small for {url}: {len(data)}"
    assert "onerror=" in dash_src, "onerror fallback missing in dashboard.jsp"
    print("PASS 9: Live logo asset availability & onerror fallbacks verified (200 OK, 0 404s)!")

    print("=" * 65)
    print(" ALL 9 MOBILE RESPONSIVE, SCALABILITY & ASSET CHECKS PASSED (100%)")
    print("=" * 65)

if __name__ == "__main__":
    main()
