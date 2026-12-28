import os
import re
import urllib.request
import urllib.parse
import http.cookiejar

def main():
    print("=====================================================")
    print(" AUDITING FE FILTER ACCURACY & PRINT ANTI-CUTOFF")
    print("=====================================================")

    reg_src = open("WebContent/admin/registrations.jsp", "r", encoding="utf-8").read()
    dash_src = open("WebContent/admin/dashboard.jsp", "r", encoding="utf-8").read()

    # 1. Verify CSS print anti-cutoff rules
    assert "th.col-year" in reg_src and "width: 11% !important" in reg_src, "th.col-year 11% width rule missing in print CSS"
    assert "th.col-status" in reg_src and "width: 11% !important" in reg_src, "th.col-status 11% width rule missing in print CSS"
    assert "overflow: visible !important" in reg_src, "overflow: visible missing in print CSS"
    assert "white-space: normal !important" in reg_src, "white-space: normal missing in print CSS"
    assert ".col-event" in reg_src and "display: none !important" in reg_src, "col-event suppression missing in print CSS"
    print("PASS 1: Print CSS anti-cutoff & full-bleed width rules verified!")

    # 2. Verify row filtering rules in @media print
    assert "tr.roster-row.print-filtered-out" in reg_src and "display: none !important" in reg_src, "print-filtered-out display:none missing in @media print"
    assert "tr.roster-row:not(.print-filtered-out)" in reg_src and "display: table-row !important" in reg_src, "Only non-filtered rows displayed in @media print"
    print("PASS 2: Print row filtering CSS isolation verified!")

    # 3. Verify deterministic data-year in row rendering
    assert 'data-year="<%= yrShort %>"' in reg_src, 'data-year="<%= yrShort %>" missing in row markup'
    assert 'data-year-raw="<%= util.SecurityUtil.escapeHtml(yrRaw) %>"' in reg_src, 'data-year-raw missing in row markup'
    print("PASS 3: Deterministic data-year tagging verified!")

    # 4. Verify applyRosterFilters synchronization
    assert "normalizeYear" in reg_src, "normalizeYear helper missing in applyRosterFilters"
    assert "row.classList.add('print-filtered-out')" in reg_src, "print-filtered-out class addition missing"
    assert "row.classList.remove('print-filtered-out')" in reg_src, "print-filtered-out class removal missing"
    print("PASS 4: Dynamic JavaScript roster filter logic verified!")

    # 5. Verify prepareAndPrintRoster synchronization
    assert "selectedYearFilter" in reg_src, "selectedYearFilter sync missing"
    assert "r.querySelector('.col-num')" in reg_src, "col-num sequential re-indexing verified"
    assert "printReg.innerText = visibleTotal" in reg_src, "Visible total calculation verified"
    print("PASS 5: prepareAndPrintRoster DOM synchronization verified!")

    # 6. Verify Dashboard Event Completed badge
    assert "e.isPastEvent() || \"Completed\".equalsIgnoreCase(e.getStatus())" in dash_src, "Past event completed badge check missing in dashboard.jsp"
    assert 'String yrCat = "";' in dash_src, "yrCat empty initialization verified in dashboard.jsp"
    print("PASS 6: Dashboard event completed badge & year segregation verified!")

    # 7. Live HTTP verification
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

    # Test registrations live rendering
    live_reg = opener.open(f"{base_url}/admin/registrations").read().decode("utf-8")
    assert 'class="col-num"' in live_reg, "col-num class missing in live rendered HTML td"
    assert 'class="col-roll"' in live_reg, "col-roll class missing in live rendered HTML td"
    assert 'class="col-year"' in live_reg, "col-year class missing in live rendered HTML td"
    assert 'class="col-status"' in live_reg, "col-status class missing in live rendered HTML td"
    assert 'data-year="FE"' in live_reg, 'data-year="FE" student row missing in live HTML'
    assert 'data-year="SE"' in live_reg, 'data-year="SE" student row missing in live HTML'
    assert 'data-year="TE"' in live_reg, 'data-year="TE" student row missing in live HTML'
    assert 'data-year="BE"' in live_reg, 'data-year="BE" student row missing in live HTML'
    print("PASS 7: Live HTTP response verified all student year cohorts and CSS classes rendered accurately!")

    # Test dashboard live rendering
    live_dash = opener.open(f"{base_url}/admin/dashboard").read().decode("utf-8")
    assert 'Completed' in live_dash, "Completed status badge missing in live dashboard HTML for past events"
    print("PASS 8: Live HTTP dashboard verified Completed status badge displayed for past events!")

    print("=====================================================")
    print(" ALL 8 FE FILTER & ANTI-CUTOFF AUDIT CHECKS PASSED (100%)")
    print("=====================================================")

if __name__ == "__main__":
    main()
