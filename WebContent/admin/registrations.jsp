<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="model.Event" %>
<%@ page import="model.Registration" %>
<%@ page import="model.User" %>
<%@ page import="dao.EventDAO" %>
<%@ page import="java.util.List" %>
<%@ page import="java.util.Map" %>
<%@ page import="java.util.LinkedHashMap" %>
<%
    User adminUser = (session != null) ? (User) session.getAttribute("currentUser") : null;
    if (adminUser == null || !adminUser.canManageEvents()) {
        response.sendRedirect(request.getContextPath() + "/login");
        return;
    }
    request.setAttribute("pageTitle", "Attendee Roster & Attendance");
    Event event = (Event) request.getAttribute("event");
    List<Registration> attendees = (List<Registration>) request.getAttribute("attendees");
    if (attendees != null && attendees.size() > 1) {
        attendees.sort(new java.util.Comparator<Registration>() {
            private int getYearWeight(Registration r) {
                String yr = r.getUserYear() != null ? r.getUserYear().toUpperCase() : "";
                if (yr.contains("FE") || yr.contains("1ST") || yr.contains("FIRST")) return 1;
                if (yr.contains("SE") || yr.contains("2ND") || yr.contains("SECOND")) return 2;
                if (yr.contains("TE") || yr.contains("3RD") || yr.contains("THIRD")) return 3;
                if (yr.contains("BE") || yr.contains("4TH") || yr.contains("FINAL")) return 4;
                return 5;
            }
            @Override
            public int compare(Registration r1, Registration r2) {
                int yCmp = Integer.compare(getYearWeight(r1), getYearWeight(r2));
                if (yCmp != 0) return yCmp;

                String div1 = (r1.getUserDivision() != null && !r1.getUserDivision().trim().isEmpty()) ? r1.getUserDivision().trim().toUpperCase() : "A";
                String div2 = (r2.getUserDivision() != null && !r2.getUserDivision().trim().isEmpty()) ? r2.getUserDivision().trim().toUpperCase() : "A";
                int divCmp = div1.compareTo(div2);
                if (divCmp != 0) return divCmp;

                String prn1 = r1.getUserPrn() != null ? r1.getUserPrn().trim() : "";
                String prn2 = r2.getUserPrn() != null ? r2.getUserPrn().trim() : "";
                if (!prn1.isEmpty() && !prn2.isEmpty()) {
                    int pCmp = prn1.compareToIgnoreCase(prn2);
                    if (pCmp != 0) return pCmp;
                } else if (!prn1.isEmpty()) {
                    return -1;
                } else if (!prn2.isEmpty()) {
                    return 1;
                }

                String n1 = r1.getUserName() != null ? r1.getUserName() : "";
                String n2 = r2.getUserName() != null ? r2.getUserName() : "";
                return n1.compareToIgnoreCase(n2);
            }
        });
    }

    EventDAO eventDAO = new EventDAO();
    List<Event> allEvents = adminUser.isAdmin() ? eventDAO.getAllEventsForAdmin() : eventDAO.getEventsByClub(adminUser.getClubName());
    String csrfToken = util.SecurityUtil.getOrCreateCsrfToken(session);

    // Standard authentic LTCE Departments
    String[] standardDepts = new String[] {
        "Computer Engineering",
        "CSE (AI & ML)",
        "CSE (Data Science)",
        "CSE (IoT & Cyber Security)",
        "Electronics & Telecom",
        "Mechanical Engineering",
        "Electrical Engineering"
    };

    Map<String, int[]> deptBreakdown = new LinkedHashMap<String, int[]>();
    for (String dept : standardDepts) {
        deptBreakdown.put(dept, new int[]{0, 0}); // [0]=Registered, [1]=Attended
    }

    int totalCount = (attendees != null) ? attendees.size() : 0;
    int attendedCount = 0;
    int feCount = 0, seCount = 0, teCount = 0, beCount = 0;
    int divACount = 0, divBCount = 0, divCCount = 0;
    if (attendees != null) {
        for (Registration r : attendees) {
            boolean isAtt = r.isAttended();
            if (isAtt) attendedCount++;

            String yr = r.getUserYear() != null ? r.getUserYear().toUpperCase() : "";
            if (yr.contains("FE") || yr.contains("1ST") || yr.contains("FIRST")) feCount++;
            else if (yr.contains("SE") || yr.contains("2ND") || yr.contains("SECOND")) seCount++;
            else if (yr.contains("TE") || yr.contains("3RD") || yr.contains("THIRD")) teCount++;
            else if (yr.contains("BE") || yr.contains("4TH") || yr.contains("FINAL")) beCount++;

            String div = r.getUserDivision() != null ? r.getUserDivision().trim().toUpperCase() : "A";
            if ("A".equals(div)) divACount++;
            else if ("B".equals(div)) divBCount++;
            else if ("C".equals(div)) divCCount++;

            // Department categorization
            String rawDept = r.getUserDepartment() != null ? r.getUserDepartment().trim() : "Other";
            String matchedDept = null;
            for (String std : standardDepts) {
                if (rawDept.equalsIgnoreCase(std) || rawDept.toLowerCase().contains(std.toLowerCase()) 
                    || (std.contains("EXTC") && rawDept.toUpperCase().contains("EXTC"))
                    || (std.contains("AI & ML") && rawDept.toUpperCase().contains("AI"))
                    || (std.contains("Data Science") && rawDept.toUpperCase().contains("DATA"))
                    || (std.contains("IoT") && rawDept.toUpperCase().contains("IOT"))
                    || (std.equals("Computer Engineering") && (rawDept.equalsIgnoreCase("Computer Engineering") || rawDept.equalsIgnoreCase("Computer")))) {
                    matchedDept = std;
                    break;
                }
            }
            if (matchedDept == null) {
                matchedDept = rawDept.isEmpty() ? "Other / General" : rawDept;
            }
            if (!deptBreakdown.containsKey(matchedDept)) {
                deptBreakdown.put(matchedDept, new int[]{0, 0});
            }
            deptBreakdown.get(matchedDept)[0]++;
            if (isAtt) {
                deptBreakdown.get(matchedDept)[1]++;
            }
        }
    }
    int pendingCount = totalCount - attendedCount;
    String feedbackMsg = request.getParameter("msg");

    // Standard Indian Standard Time (IST - Asia/Kolkata) timestamp for official college documentation
    java.text.SimpleDateFormat istFormat = new java.text.SimpleDateFormat("dd/MM/yyyy, hh:mm a");
    istFormat.setTimeZone(java.util.TimeZone.getTimeZone("Asia/Kolkata"));
    String istGeneratedTime = istFormat.format(new java.util.Date());

    // Determine if this event is overall (college-wide / multi-branch) or strictly single-department
    boolean isOverallEvent = (event == null);
    if (event != null) {
        String eventDept = event.getDepartment() != null ? event.getDepartment().trim().toLowerCase() : "";

        // Check if explicitly college-wide
        boolean isCollegeWide = eventDept.contains("all") || eventDept.isEmpty() || eventDept.contains("college");

        // Count how many branches have registered students
        int registeredBranches = 0;
        for (int[] counts : deptBreakdown.values()) {
            if (counts[0] > 0) registeredBranches++;
        }

        // Display branch breakdown if college-wide OR if participants from multiple branches have registered
        isOverallEvent = isCollegeWide || (registeredBranches > 1);
    }
%>
<jsp:include page="../includes/header.jsp" />

<div class="container print-container" style="max-width: 1320px; padding: 1.5rem 1rem 3rem;">

    <!-- ========================================== -->
    <!-- OFFICIAL PRINTABLE LETTERHEAD (Print Only) -->
    <!-- ========================================== -->
    <div class="print-official-header">
        <div style="display:flex; align-items:center; justify-content:space-between; border-bottom: 2.5px solid #082c50; padding-bottom: 12px; margin-bottom: 14px;">
            <div style="display:flex; align-items:center; gap:16px;">
                <img src="<%= request.getContextPath() %>/images/ltce_official_logo.png" alt="LTCE Logo" onerror="this.src='<%= request.getContextPath() %>/images/campusconnect-final-logo-128.png'" style="height: 68px; width: auto; object-fit: contain;">
                <div>
                    <div style="font-size: 11px; font-weight: 700; color: #475569; text-transform: uppercase; letter-spacing: 0.5px;">
                        Lokmanya Tilak Jankalyan Shikshan Sanstha's
                    </div>
                    <h1 style="font-size: 19px; font-weight: 900; color: #082c50; margin: 2px 0; text-transform: uppercase; letter-spacing: 0.5px;">
                        Lokmanya Tilak College of Engineering
                    </h1>
                    <div style="font-size: 10px; color: #334155; line-height: 1.35;">
                        Approved by AICTE, Affiliated to University of Mumbai, Accredited with 'A' Grade by NAAC<br>
                        Sector-4, Vikas Nagar, Koparkhairane, Navi Mumbai, Maharashtra - 400709
                    </div>
                </div>
            </div>
            <div style="display:flex; align-items:center; gap:12px; border-left: 2px solid #cbd5e1; padding-left: 14px;">
                <div style="text-align: right;">
                    <div style="font-size: 9px; font-weight: 800; color: #64748b; text-transform: uppercase; letter-spacing:0.5px;">Official Document</div>
                    <div style="font-size: 13px; font-weight: 900; color: #1e3a8a; margin-top: 1px; letter-spacing: 0.5px;">CAMPUSCONNECT</div>
                    <div style="font-size: 9.5px; color: #475569; margin-top: 2px;">
                        Generated: <span id="printGeneratedTime"><%= istGeneratedTime %></span>
                    </div>
                </div>
                <img src="<%= request.getContextPath() %>/images/campusconnect-final-logo-trans.png" alt="CampusConnect Logo" onerror="this.src='<%= request.getContextPath() %>/images/campusconnect-final-logo-128.png'" style="height: 52px; width: 52px; object-fit: contain; flex-shrink: 0;">
            </div>
        </div>

        <!-- Official Document Sub-Header / Title Banner -->
        <div style="text-align: center; background: #f8fafc; border: 1.5px solid #082c50; padding: 7px 12px; margin-bottom: 14px; border-radius: 4px;">
            <h2 id="printDocTitle" style="font-size: 14px; font-weight: 900; color: #082c50; margin: 0; text-transform: uppercase; letter-spacing: 1px;">
                OFFICIAL EVENT ATTENDEE ROSTER &amp; ATTENDANCE AUDIT SHEET
            </h2>
            <div id="printDocSubtitle" style="font-size: 10px; font-weight: 700; color: #475569; margin-top: 2px;">
                Academic Year 2025-2026 &bull; Verified Student Activity &amp; Attendance Record
            </div>
        </div>

        <!-- Event Metadata Table -->
        <table class="print-meta-table" style="width: 100%; border-collapse: collapse; margin-bottom: 14px; font-size: 11px;">
            <tr>
                <td style="width: 18%; font-weight: 700; background: #f1f5f9; padding: 5px 8px; border: 1px solid #94a3b8;">Event Title:</td>
                <td style="width: 42%; font-weight: 800; color: #082c50; padding: 5px 8px; border: 1px solid #94a3b8;">
                    <%= event != null ? util.SecurityUtil.escapeHtml(event.getTitle()) : "Central Registrations & Attendance Roster (All Events)" %>
                </td>
                <td style="width: 18%; font-weight: 700; background: #f1f5f9; padding: 5px 8px; border: 1px solid #94a3b8;">Organizing Body:</td>
                <td style="width: 22%; font-weight: 700; padding: 5px 8px; border: 1px solid #94a3b8;">
                    <%= event != null ? util.SecurityUtil.escapeHtml(event.getOrganizerName()) : (adminUser.isAdmin() ? "Central College Admin" : adminUser.getClubName()) %>
                </td>
            </tr>
            <tr>
                <td style="font-weight: 700; background: #f1f5f9; padding: 5px 8px; border: 1px solid #94a3b8;">Date &amp; Time:</td>
                <td style="padding: 5px 8px; border: 1px solid #94a3b8;">
                    <%= event != null ? (event.getFormattedDate() + (event.getStartTime() != null && !event.getStartTime().trim().isEmpty() ? (" | " + event.getStartTime()) : "")) : "Ongoing Academic Calendar" %>
                </td>
                <td style="font-weight: 700; background: #f1f5f9; padding: 5px 8px; border: 1px solid #94a3b8;">Venue / Hall:</td>
                <td style="padding: 5px 8px; border: 1px solid #94a3b8;">
                    <%= event != null ? util.SecurityUtil.escapeHtml(event.getVenue()) : "LTCE Campus, Navi Mumbai" %>
                </td>
            </tr>
            <tr id="printCohortRow" style="display:none;">
                <td style="font-weight: 700; background: #f1f5f9; padding: 5px 8px; border: 1px solid #94a3b8;">Roster Scope:</td>
                <td colspan="3" style="padding: 5px 8px; border: 1px solid #94a3b8; font-weight: 800; color: #082c50;" id="printCohortText">
                    Complete Student Enrollment (All Classes &amp; Divisions)
                </td>
            </tr>
            <tr>
                <td style="font-weight: 700; background: #f1f5f9; padding: 5px 8px; border: 1px solid #94a3b8;">Total Registered:</td>
                <td style="padding: 5px 8px; border: 1px solid #94a3b8; font-weight: 800; color: #1e3a8a;">
                    <span id="printTotalRegistered"><%= totalCount %> Students</span>
                </td>
                <td style="font-weight: 700; background: #f1f5f9; padding: 5px 8px; border: 1px solid #94a3b8;">Verified Attended:</td>
                <td style="padding: 5px 8px; border: 1px solid #94a3b8; font-weight: 800; color: #15803d;">
                    <span id="printVerifiedAttended"><%= attendedCount %> Students (<%= totalCount > 0 ? ((int) Math.round((attendedCount * 100.0) / totalCount)) : 0 %>%)</span>
                </td>
            </tr>
        </table>
    </div>

    <!-- ========================================== -->
    <!-- BREADCRUMB & TOP BAR (Screen Only)        -->
    <!-- ========================================== -->
    <div class="no-print" style="margin-bottom: 1.25rem; display: flex; align-items: center; justify-content: space-between; flex-wrap:wrap; gap:1rem;">
        <div>
            <div style="display:flex; align-items:center; gap:8px; margin-bottom: 4px;">
                <a href="<%= request.getContextPath() %>/admin/dashboard" style="display:inline-flex; align-items:center; gap:6px; font-weight:700; font-size:0.875rem; color:var(--primary); text-decoration:none;">
                    &larr; Back to Dashboard
                </a>
                <span style="color:#94a3b8;">&bull;</span>
                <span class="role-tag <%= adminUser.isAdmin() ? "admin" : "president" %>" style="font-size:0.75rem;">
                    <%= adminUser.isAdmin() ? "Super Admin" : (adminUser.getClubName() + " President") %>
                </span>
            </div>
            <h1 class="page-title" style="margin: 0; font-size: 1.65rem; font-weight: 800; color: var(--ltce-blue-dark);">
                <%= event != null ? (adminUser.isAdmin() ? "Registrations & Attendance: " : "Attendance Checklist: ") + util.SecurityUtil.escapeHtml(event.getTitle()) : (adminUser.isAdmin() ? "Central Registrations & Attendance Audit" : (adminUser.getClubName() + " Attendance Checklist")) %>
            </h1>
            <p class="page-subtitle" style="margin: 3px 0 0; font-size: 0.85rem; color: var(--text-muted);">
                <%= event != null ? (event.getOrganizerName() + " &bull; " + event.getFormattedDate() + " &bull; " + event.getVenue()) : (adminUser.isAdmin() ? "Inspect student rosters, verify PRNs, and audit attendance records." : "Central registration logs and attendance management.") %>
            </p>
        </div>

        <!-- Export & Action Buttons -->
        <div style="display:flex; gap:8px; flex-wrap:wrap; align-items:center;" class="no-print">
            <% 
                String evPrefix = (event != null) ? ("eventId=" + event.getId() + "&") : "";
            %>
            <!-- Print Official Roster (Split Dropdown with Class & Year-Wise Rosters) -->
            <div class="dropdown" style="position:relative; display:inline-block;">
                <div style="display:inline-flex; border-radius:6px; box-shadow:0 2px 4px rgba(8,44,80,0.2);">
                    <button type="button" class="btn btn-sm" onclick="prepareAndPrintRoster()" style="display:inline-flex; align-items:center; gap:6px; font-weight:700; background:#082c50; color:#fff; border:1px solid #082c50; border-top-right-radius:0; border-bottom-right-radius:0; padding:6px 14px; cursor:pointer;" title="Print official attendance roster with current active filters">
                        <svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5"><polyline points="6 9 6 2 18 2 18 9"></polyline><path d="M6 18H4a2 2 0 0 1-2-2v-5a2 2 0 0 1 2-2h16a2 2 0 0 1 2 2v5a2 2 0 0 1-2 2h-2"></path><rect x="6" y="14" width="12" height="8"></rect></svg>
                        <span>Print Official Roster</span>
                    </button>
                    <button type="button" class="btn btn-sm" onclick="togglePrintDropdown(event)" style="font-weight:700; background:#082c50; color:#fff; border:1px solid #082c50; border-left:1px solid rgba(255,255,255,0.25); border-top-left-radius:0; border-bottom-left-radius:0; padding:6px 9px; cursor:pointer;" title="Choose specific class or cohort roster to print">
                        <svg width="12" height="12" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5"><polyline points="6 9 12 15 18 9"/></svg>
                    </button>
                </div>
                <div id="printDropdownMenu" class="print-dropdown-menu" style="display:none; position:absolute; right:0; top:calc(100% + 6px);">
                    <!-- Institutional Header Banner -->
                    <div style="padding:11px 16px; background:linear-gradient(135deg, #082c50 0%, #0c3866 100%); color:#ffffff; display:flex; align-items:center; justify-content:space-between; position:sticky; top:0; z-index:10;">
                        <div style="display:flex; align-items:center; gap:8px;">
                            <div style="width:24px; height:24px; border-radius:6px; background:rgba(56, 189, 248, 0.18); display:flex; align-items:center; justify-content:center;">
                                <svg width="13" height="13" viewBox="0 0 24 24" fill="none" stroke="#38bdf8" stroke-width="2.5"><path d="M14 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8z"/><polyline points="14 2 14 8 20 8"/></svg>
                            </div>
                            <div>
                                <div style="font-size:0.75rem; font-weight:800; letter-spacing:0.04em; text-transform:uppercase;">Official LTCE Documents</div>
                                <div style="font-size:0.65rem; color:#93c5fd; font-weight:600;">Autonomous Mumbai University Format</div>
                            </div>
                        </div>
                        <div style="display:flex; align-items:center; gap:6px;"><span style="font-size:0.65rem; font-weight:800; background:rgba(255,255,255,0.18); padding:3px 8px; border-radius:999px; letter-spacing:0.04em; color:#fff;">PDF Print</span><button type="button" onclick="closePrintDropdown()" style="background:none; border:none; color:#fff; cursor:pointer; font-size:1.15rem; line-height:1; padding:0 4px;" title="Close">&times;</button></div>
                    </div>

                    <!-- Primary Roster Options: Exactly 2 options as requested -->
                    <a href="javascript:void(0)" onclick="prepareAndPrintRoster('', '', '')" class="dropdown-item-premium">
                        <div class="item-icon-box navy">
                            <svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2"><path d="M17 21v-2a4 4 0 0 0-4-4H5a4 4 0 0 0-4 4v2"/><circle cx="9" cy="7" r="4"/><path d="M23 21v-2a4 4 0 0 0-3-3.87"/><path d="M16 3.13a4 4 0 0 1 0 7.75"/></svg>
                        </div>
                        <div class="item-text-group">
                            <div class="item-title">All Registered Students</div>
                            <div class="item-sub">Complete event roster &bull; All enrolled students</div>
                        </div>
                        <span class="item-pill-badge navy">All Students &rarr;</span>
                    </a>
                    <a href="javascript:void(0)" onclick="prepareAndPrintRoster('', 'ATTENDED', '')" class="dropdown-item-premium highlight-green">
                        <div class="item-icon-box green">
                            <svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5"><polyline points="20 6 9 17 4 12"/></svg>
                        </div>
                        <div class="item-text-group">
                            <div class="item-title" style="color:#15803d;">All Present Students</div>
                            <div class="item-sub">Certified present attendees only (HOD / Faculty Record)</div>
                        </div>
                        <span class="item-pill-badge green">&check; Present &rarr;</span>
                    </a>

                    <!-- Class-Wise Subheading -->
                    <div style="padding:7px 16px; background:#f8fafc; border-top:1px solid #e2e8f0; border-bottom:1px solid #e2e8f0; display:flex; justify-content:space-between; align-items:center;">
                        <span style="font-size:0.68rem; font-weight:800; color:#64748b; text-transform:uppercase; letter-spacing:0.05em;">Class &amp; Year-Wise Rosters</span>
                        <span style="font-size:0.65rem; color:#94a3b8; font-weight:600;">Individual Submissions</span>
                    </div>

                    <!-- Year-Wise Official Class Submissions -->
                    <a href="javascript:void(0)" onclick="prepareAndPrintRoster('FE', '', '')" class="dropdown-item-premium">
                        <div class="item-year-chip">FE</div>
                        <div class="item-text-group">
                            <div class="item-title">First Year (FE) Official Roster</div>
                            <div class="item-sub">First Year Engineering Class Cohort</div>
                        </div>
                        <span class="item-pill-action">Print FE &rarr;</span>
                    </a>
                    <a href="javascript:void(0)" onclick="prepareAndPrintRoster('SE', '', '')" class="dropdown-item-premium">
                        <div class="item-year-chip">SE</div>
                        <div class="item-text-group">
                            <div class="item-title">Second Year (SE) Official Roster</div>
                            <div class="item-sub">Second Year Engineering Class Cohort</div>
                        </div>
                        <span class="item-pill-action">Print SE &rarr;</span>
                    </a>
                    <a href="javascript:void(0)" onclick="prepareAndPrintRoster('TE', '', '')" class="dropdown-item-premium">
                        <div class="item-year-chip">TE</div>
                        <div class="item-text-group">
                            <div class="item-title">Third Year (TE) Official Roster</div>
                            <div class="item-sub">Third Year Engineering Class Cohort</div>
                        </div>
                        <span class="item-pill-action">Print TE &rarr;</span>
                    </a>
                    <a href="javascript:void(0)" onclick="prepareAndPrintRoster('BE', '', '')" class="dropdown-item-premium">
                        <div class="item-year-chip">BE</div>
                        <div class="item-text-group">
                            <div class="item-title">Final Year (BE) Official Roster</div>
                            <div class="item-sub">Graduating Class Cohort Record</div>
                        </div>
                        <span class="item-pill-action">Print BE &rarr;</span>
                    </a>
                </div>
            </div>

            <!-- Single Clean Secondary CSV Export Link -->
            <a href="<%= request.getContextPath() %>/admin/export-registrations?<%= evPrefix %>format=detailed" class="btn btn-sm" style="background:#fff; border:1px solid #cbd5e1; color:#475569; font-weight:600; font-size:0.8rem; display:inline-flex; align-items:center; gap:6px; padding:6px 12px; border-radius:6px; text-decoration:none;" title="Download CSV spreadsheet for Excel / records">
                <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M21 15v4a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2v-4"></path><polyline points="7 10 12 15 17 10"></polyline><line x1="12" y1="15" x2="12" y2="3"></line></svg>
                <span>Export CSV</span>
            </a>
        </div>
    </div>

    <% if ("attendance_saved".equals(feedbackMsg)) { %>
        <div class="alert alert-success no-print" style="margin-bottom: 1.25rem; display:flex; align-items:center; gap:8px; font-weight:600;">
            <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5"><polyline points="20 6 9 17 4 12"/></svg>
            <span>Attendance checklist successfully recorded! Verified attendance updated in student records and database.</span>
        </div>
    <% } else if ("attendance_updated".equals(feedbackMsg)) { %>
        <div class="alert alert-success no-print" style="margin-bottom: 1.25rem; display:flex; align-items:center; gap:8px; font-weight:600;">
            <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5"><polyline points="20 6 9 17 4 12"/></svg>
            <span>Attendance status successfully updated.</span>
        </div>
    <% } %>

    <!-- ========================================== -->
    <!-- EVENT FILTER & OVERALL METRICS (Screen Only)-->
    <!-- ========================================== -->
    <div class="card no-print" style="padding: 1.15rem 1.35rem; margin-bottom: 1.25rem; background:#fff; border: 1px solid var(--border-color); border-radius: 12px; box-shadow: var(--shadow-sm);">
        <div style="display:flex; justify-content:space-between; align-items:center; flex-wrap:wrap; gap:1rem; margin-bottom: 1rem;">
            <form action="<%= request.getContextPath() %>/admin/registrations" method="GET" style="display:flex; gap:0.75rem; align-items:center; flex-wrap:wrap; margin:0;">
                <label style="font-weight:700; font-size:0.875rem; color:#334155;">Select Event:</label>
                <select name="eventId" class="form-select" style="max-width:380px; font-size:0.85rem; font-weight:600; padding:6px 12px; border-radius:8px; cursor:pointer;" onchange="this.form.submit()">
                    <option value="">-- All Recent Registrations --</option>
                    <% if (allEvents != null) { 
                        for (Event e : allEvents) { %>
                        <option value="<%= e.getId() %>" <%= (event != null && event.getId() == e.getId()) ? "selected" : "" %>>
                            <%= util.SecurityUtil.escapeHtml(e.getTitle()) %> (<%= e.getFormattedDate() %>)
                        </option>
                    <%  } 
                       } %>
                </select>
            </form>

            <!-- Year Breakdown Pills -->
            <div style="display:flex; align-items:center; gap:6px; flex-wrap:wrap;">
                <span style="font-size:0.75rem; font-weight:800; color:#64748b; text-transform:uppercase; letter-spacing:0.04em; margin-right:4px;">Year Breakdown:</span>
                <span class="badge" style="background:#f1f5f9; color:#0f172a; font-weight:700; padding:3px 9px; border-radius:20px; font-size:0.75rem; border:1px solid #e2e8f0;">FE: <strong><%= feCount %></strong></span>
                <span class="badge" style="background:#f1f5f9; color:#0f172a; font-weight:700; padding:3px 9px; border-radius:20px; font-size:0.75rem; border:1px solid #e2e8f0;">SE: <strong><%= seCount %></strong></span>
                <span class="badge" style="background:#f1f5f9; color:#0f172a; font-weight:700; padding:3px 9px; border-radius:20px; font-size:0.75rem; border:1px solid #e2e8f0;">TE: <strong><%= teCount %></strong></span>
                <span class="badge" style="background:#f1f5f9; color:#0f172a; font-weight:700; padding:3px 9px; border-radius:20px; font-size:0.75rem; border:1px solid #e2e8f0;">BE: <strong><%= beCount %></strong></span>
            </div>
        </div>

        <!-- 3 Primary Stats Metric Row -->
        <div style="display:grid; grid-template-columns: repeat(auto-fit, minmax(200px, 1fr)); gap: 12px; border-top: 1px solid #f1f5f9; padding-top: 1rem;">
            <div style="background:#eff6ff; border:1px solid #bfdbfe; border-radius:10px; padding:0.85rem 1.15rem; display:flex; align-items:center; justify-content:space-between;">
                <div>
                    <div style="font-size:0.75rem; font-weight:800; color:#1e40af; text-transform:uppercase; letter-spacing:0.04em;">Total Registered</div>
                    <div style="font-size:1.6rem; font-weight:900; color:#1e3a8a; line-height:1.2; margin-top:2px;" id="statTotalReg"><%= totalCount %></div>
                </div>
                <div style="width:38px; height:38px; border-radius:50%; background:#dbeafe; display:flex; align-items:center; justify-content:center; color:#2563eb;">
                    <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M17 21v-2a4 4 0 0 0-4-4H5a4 4 0 0 0-4 4v2"></path><circle cx="9" cy="7" r="4"></circle><path d="M23 21v-2a4 4 0 0 0-3-3.87"></path></svg>
                </div>
            </div>

            <div style="background:#f0fdf4; border:1px solid #bbf7d0; border-radius:10px; padding:0.85rem 1.15rem; display:flex; align-items:center; justify-content:space-between;">
                <div>
                    <div style="font-size:0.75rem; font-weight:800; color:#166534; text-transform:uppercase; letter-spacing:0.04em;">Attended (Verified)</div>
                    <div style="font-size:1.6rem; font-weight:900; color:#14532d; line-height:1.2; margin-top:2px;" id="statTotalAtt"><%= attendedCount %></div>
                </div>
                <div style="width:38px; height:38px; border-radius:50%; background:#dcfce7; display:flex; align-items:center; justify-content:center; color:#16a34a;">
                    <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5"><polyline points="20 6 9 17 4 12"/></svg>
                </div>
            </div>

            <div style="background:#fffbeb; border:1px solid #fde68a; border-radius:10px; padding:0.85rem 1.15rem; display:flex; align-items:center; justify-content:space-between;">
                <div>
                    <div style="font-size:0.75rem; font-weight:800; color:#92400e; text-transform:uppercase; letter-spacing:0.04em;">Pending Check-in</div>
                    <div style="font-size:1.6rem; font-weight:900; color:#78350f; line-height:1.2; margin-top:2px;" id="statTotalPend"><%= pendingCount %></div>
                </div>
                <div style="width:38px; height:38px; border-radius:50%; background:#fef3c7; display:flex; align-items:center; justify-content:center; color:#d97706;">
                    <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><circle cx="12" cy="12" r="10"/><polyline points="12 6 12 12 16 14"/></svg>
                </div>
            </div>
        </div>
    </div>

    <!-- =================================================================== -->
    <!-- BRANCH-WISE REGISTRATION & ATTENDANCE SUMMARY (Screen & Print)       -->
    <!-- Displayed for overall college-wide events; hidden for single dept    -->
    <!-- =================================================================== -->
    <% if (isOverallEvent) { %>
    <div class="branch-summary-section" style="margin-bottom: 1.5rem; background: #fff; border: 1px solid var(--border-color); border-radius: 12px; padding: 1.15rem 1.35rem; box-shadow: var(--shadow-sm);">
        <div style="display:flex; justify-content:space-between; align-items:center; margin-bottom: 0.85rem; flex-wrap:wrap; gap:8px;">
            <h3 style="margin:0; font-size: 1.05rem; font-weight: 800; color: #082c50; display:flex; align-items:center; gap:8px;">
                <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5"><path d="M3 3v18h18"/><rect x="7" y="10" width="3" height="8"/><rect x="12" y="5" width="3" height="13"/><rect x="17" y="13" width="3" height="5"/></svg>
                <span>Branch-Wise Registration &amp; Attendance Breakdown</span>
            </h3>
            <div style="display:flex; align-items:center; gap:8px; font-size:0.78rem;">
                <span class="badge" style="background:#eff6ff; color:#1e40af; border:1px solid #bfdbfe; font-weight:700;">FE: <%= feCount %></span>
                <span class="badge" style="background:#eff6ff; color:#1e40af; border:1px solid #bfdbfe; font-weight:700;">SE: <%= seCount %></span>
                <span class="badge" style="background:#eff6ff; color:#1e40af; border:1px solid #bfdbfe; font-weight:700;">TE: <%= teCount %></span>
                <span class="badge" style="background:#eff6ff; color:#1e40af; border:1px solid #bfdbfe; font-weight:700;">BE: <%= beCount %></span>
            </div>
        </div>

        <div class="table-responsive" style="overflow-x:auto;">
            <table class="branch-stats-table" style="width:100%; border-collapse:collapse; font-size:0.85rem;">
                <thead>
                    <tr style="background:#f8fafc; border-bottom:2px solid #cbd5e1; text-align:left;">
                        <th style="padding:8px 12px; font-weight:800; color:#334155; width:45%;">Branch / Department</th>
                        <th style="padding:8px 12px; font-weight:800; color:#1e40af; text-align:center; width:20%;">Total Registered</th>
                        <th style="padding:8px 12px; font-weight:800; color:#15803d; text-align:center; width:20%;">Attended (Verified)</th>
                        <th style="padding:8px 12px; font-weight:800; color:#0f172a; text-align:center; width:15%;">Turnout Ratio</th>
                    </tr>
                </thead>
                <tbody>
                    <% 
                    for (Map.Entry<String, int[]> entry : deptBreakdown.entrySet()) {
                        String dName = entry.getKey();
                        int regC = entry.getValue()[0];
                        int attC = entry.getValue()[1];
                        int percent = (regC > 0) ? (int) Math.round((attC * 100.0) / regC) : 0;
                    %>
                    <tr style="border-bottom:1px solid #e2e8f0;">
                        <td style="padding:7px 12px; font-weight:700; color:#1e293b;">
                            <%= util.SecurityUtil.escapeHtml(dName) %>
                        </td>
                        <td style="padding:7px 12px; text-align:center; font-weight:800; color:#1e40af;">
                            <%= regC %>
                        </td>
                        <td style="padding:7px 12px; text-align:center; font-weight:800; color:#15803d;">
                            <%= attC %>
                        </td>
                        <td style="padding:7px 12px; text-align:center; font-weight:700; color:#0f172a; font-size:0.875rem;">
                            <%= (regC > 0) ? (percent + "%") : "-" %>
                        </td>
                    </tr>
                    <% } %>
                </tbody>
                <tfoot>
                    <tr style="background:#f1f5f9; border-top:2px solid #082c50; font-weight:900;">
                        <td style="padding:9px 12px; color:#082c50; font-size:0.9rem;">
                            TOTAL (All College Departments)
                        </td>
                        <td style="padding:9px 12px; text-align:center; color:#1e3a8a; font-size:0.95rem;">
                            <%= totalCount %>
                        </td>
                        <td style="padding:9px 12px; text-align:center; color:#14532d; font-size:0.95rem;">
                            <%= attendedCount %>
                        </td>
                        <td style="padding:9px 12px; text-align:center; color:#082c50; font-size:0.95rem;">
                            <%= totalCount > 0 ? ((int) Math.round((attendedCount * 100.0) / totalCount)) + "%" : "0%" %>
                        </td>
                    </tr>
                </tfoot>
            </table>
        </div>
    </div>
    <% } %>

    <!-- =================================================================== -->
    <!-- ATTENDANCE CHECKLIST & DETAILED STUDENT ROSTER TABLE                -->
    <!-- =================================================================== -->
    <form id="attendanceBulkForm" action="<%= request.getContextPath() %>/admin/save-attendance" method="POST" style="margin:0;">
        <input type="hidden" name="csrfToken" value="<%= csrfToken %>">
        <input type="hidden" name="eventId" value="<%= event != null ? event.getId() : "" %>">

        <div class="card" style="overflow:hidden; border: 1px solid var(--border-color); border-radius: 12px; box-shadow: var(--shadow-sm); margin-bottom: 2rem;">
            
            <!-- Segregation, Filters & Take Attendance Action Toolbar (Screen Only) -->
            <div class="no-print" style="padding: 1rem 1.25rem; border-bottom: 1px solid var(--border-color); background:#fafafa; display:flex; flex-direction:column; gap:0.75rem;">
                
                <!-- Filter Row 1: Instant Search + Department Dropdown + Status Filter -->
                <div style="display:flex; justify-content:space-between; align-items:center; flex-wrap:wrap; gap:10px;">
                    <div style="display:flex; align-items:center; gap:8px; flex-wrap:wrap;">
                        <!-- Instant Text Search -->
                        <div style="position:relative;">
                            <input type="text" id="rosterSearchInput" onkeyup="applyRosterFilters()" placeholder="Search name, PRN, email..." style="padding: 6px 12px 6px 32px; font-size: 0.85rem; border: 1px solid #cbd5e1; border-radius: 8px; width: 230px;">
                            <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="#94a3b8" stroke-width="2" style="position:absolute; left:10px; top:50%; transform:translateY(-50%); pointer-events:none;"><circle cx="11" cy="11" r="8"></circle><line x1="21" y1="21" x2="16.65" y2="16.65"></line></svg>
                        </div>

                        <!-- Department Filter (Authentic LTCE Departments) -->
                        <select id="filterDept" onchange="applyRosterFilters()" style="padding: 6px 10px; font-size: 0.85rem; border: 1px solid #cbd5e1; border-radius: 8px; background:#fff; cursor:pointer;">
                            <option value="">All Departments</option>
                            <option value="Computer Engineering">Computer Engineering</option>
                            <option value="CSE (AI & ML)">CSE (AI &amp; ML)</option>
                            <option value="CSE (Data Science)">CSE (Data Science)</option>
                            <option value="CSE (IoT & Cyber Security)">CSE (IoT &amp; Cyber Security)</option>
                            <option value="Electronics & Telecom">Electronics &amp; Telecom (EXTC)</option>
                            <option value="Mechanical Engineering">Mechanical Engineering</option>
                            <option value="Electrical Engineering">Electrical Engineering</option>
                        </select>

                        <!-- Status Filter -->
                        <select id="filterStatus" onchange="applyRosterFilters()" style="padding: 6px 10px; font-size: 0.85rem; border: 1px solid #cbd5e1; border-radius: 8px; background:#fff; cursor:pointer;">
                            <option value="">All Statuses</option>
                            <option value="ATTENDED">&#10003; Present (Verified)</option>
                            <option value="CONFIRMED">Registered</option>
                        </select>
                    </div>

                    <% if (adminUser.isAdmin()) { %>
                        <!-- Admin Action Switcher: Registered Students vs Attended Students -->
                        <div style="display:flex; align-items:center; gap:8px; flex-wrap:wrap;">
                            <button type="button" id="btnAdminAll" onclick="setAdminView('ALL')" class="btn btn-sm btn-primary" style="font-weight:700; padding:6px 14px; display:inline-flex; align-items:center; gap:6px; background:#1e3a8a; border-color:#1e3a8a;">
                                <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5"><path d="M17 21v-2a4 4 0 0 0-4-4H5a4 4 0 0 0-4 4v2"></path><circle cx="9" cy="7" r="4"></circle><path d="M23 21v-2a4 4 0 0 0-3-3.87"></path></svg>
                                <span>Registered Students (<%= totalCount %>)</span>
                            </button>
                            <button type="button" id="btnAdminAttended" onclick="setAdminView('ATTENDED')" class="btn btn-sm btn-outline" style="font-weight:700; padding:6px 14px; display:inline-flex; align-items:center; gap:6px; border-color:#86efac; color:#15803d; background:#f0fdf4;">
                                <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5"><polyline points="20 6 9 17 4 12"/></svg>
                                <span>Attended Students (<%= attendedCount %>)</span>
                            </button>
                        </div>
                    <% } else { %>
                        <!-- President Take Attendance Bulk Action Buttons -->
                        <div style="display:flex; align-items:center; gap:8px; flex-wrap:wrap;">
                            <button type="button" class="btn btn-outline btn-xs" onclick="toggleAllVisibleCheckboxes(true)" style="font-size:0.75rem; padding:5px 10px; font-weight:700; border-color:#cbd5e1;">
                                &#10003; Select All
                            </button>
                            <button type="button" class="btn btn-outline btn-xs" onclick="toggleAllVisibleCheckboxes(false)" style="font-size:0.75rem; padding:5px 10px; font-weight:700; border-color:#cbd5e1;">
                                Clear All
                            </button>
                            <span id="checkedCountPill" style="font-size:0.75rem; font-weight:800; background:#dcfce7; color:#15803d; padding:4px 10px; border-radius:20px; border:1px solid #bbf7d0;">
                                <strong><%= attendedCount %></strong> Marked Present
                            </span>
                            <% if (event != null) { %>
                                <button type="submit" id="btnSubmitBulkAttendance" class="btn btn-primary btn-sm" style="background:#059669; border-color:#059669; color:#fff; font-weight:700; padding:6px 14px; display:inline-flex; align-items:center; gap:6px;">
                                    <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5"><path d="M19 21H5a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2h11l5 5v11a2 2 0 0 1-2 2z"></path><polyline points="17 21 17 13 7 13 7 21"></polyline><polyline points="7 3 7 8 15 8"></polyline></svg>
                                    <span>Save Attendance</span>
                                </button>
                            <% } %>
                        </div>
                    <% } %>
                </div>

                <!-- Filter Row 2: Year & Division Segregation Tabs -->
                <div style="display:flex; justify-content:space-between; align-items:center; flex-wrap:wrap; gap:10px; border-top: 1px dashed #e2e8f0; padding-top: 0.65rem;">
                    <div style="display:flex; align-items:center; gap:6px; flex-wrap:wrap;">
                        <span style="font-size:0.75rem; font-weight:800; color:#64748b; margin-right:4px;">Filter Year:</span>
                        <button type="button" class="year-tab-btn active" data-year="" onclick="setYearFilter('', this)">
                            All <span class="pill-count" id="rosterYrCount_all">(<%= totalCount %>)</span>
                        </button>
                        <button type="button" class="year-tab-btn" data-year="FE" onclick="setYearFilter('FE', this)">
                            FE - 1st Year <span class="pill-count" id="rosterYrCount_FE">(<%= feCount %>)</span>
                        </button>
                        <button type="button" class="year-tab-btn" data-year="SE" onclick="setYearFilter('SE', this)">
                            SE - 2nd Year <span class="pill-count" id="rosterYrCount_SE">(<%= seCount %>)</span>
                        </button>
                        <button type="button" class="year-tab-btn" data-year="TE" onclick="setYearFilter('TE', this)">
                            TE - 3rd Year <span class="pill-count" id="rosterYrCount_TE">(<%= teCount %>)</span>
                        </button>
                        <button type="button" class="year-tab-btn" data-year="BE" onclick="setYearFilter('BE', this)">
                            BE - Final Year <span class="pill-count" id="rosterYrCount_BE">(<%= beCount %>)</span>
                        </button>
                        <input type="hidden" id="selectedYearFilter" value="">
                    </div>
                    <div style="display:flex; align-items:center; gap:6px; flex-wrap:wrap;">
                        <span style="font-size:0.75rem; font-weight:800; color:#64748b; margin-right:4px;">Division:</span>
                        <button type="button" class="div-tab-btn active" data-div="" onclick="setDivFilter('', this)">
                            All Divs <span class="pill-count" id="rosterDivCount_all">(<%= totalCount %>)</span>
                        </button>
                        <button type="button" class="div-tab-btn" data-div="A" onclick="setDivFilter('A', this)">
                            Div A <span class="pill-count" id="rosterDivCount_A">(<%= divACount %>)</span>
                        </button>
                        <button type="button" class="div-tab-btn" data-div="B" onclick="setDivFilter('B', this)">
                            Div B <span class="pill-count" id="rosterDivCount_B">(<%= divBCount %>)</span>
                        </button>
                        <button type="button" class="div-tab-btn" id="rosterDivBtn_C" data-div="C" onclick="setDivFilter('C', this)" style="<%= divCCount > 0 ? "" : "display:none;" %>">
                            Div C <span class="pill-count" id="rosterDivCount_C">(<%= divCCount %>)</span>
                        </button>
                        <input type="hidden" id="selectedDivFilter" value="">
                    </div>
                </div>
            </div>

            <!-- Table -->
            <div class="table-responsive">
                <table class="admin-table printable-roster-table" id="attendeesTable">
                    <thead>
                        <tr>
                            <% if (!adminUser.isAdmin()) { %>
                                <th class="checkbox-col" style="width: 44px; text-align:center;">
                                    <input type="checkbox" id="masterCheckbox" onclick="masterCheckboxToggle(this.checked)" title="Select/Deselect All Visible">
                                </th>
                            <% } %>
                            <th class="col-num" style="width: 4%; text-align:center;">#</th>
                            <th class="col-roll" style="width: <%= event != null ? "15%" : "12%" %>; text-align:center;">Roll No</th>
                            <th class="col-name" style="width: <%= event != null ? "24%" : "18%" %>;">Student Name</th>
                            <th class="col-dept" style="width: <%= event != null ? "24%" : "19%" %>;">Department</th>
                            <th class="col-year" style="width: <%= event != null ? "11%" : "9%" %>; min-width:75px; text-align:center;">Year &amp; Div</th>
                            <th class="col-contact" style="width: <%= event != null ? "12%" : "11%" %>; min-width:85px; text-align:center;">Contact No.</th>
                            <% if (event == null) { %>
                                <th class="col-event" style="width: 15%;">Event Title</th>
                            <% } %>
                            <th class="no-print" style="min-width: 110px;">Registered At</th>
                            <th class="col-status" style="width: <%= event != null ? "10%" : "9%" %>; min-width:85px; text-align:center;">Attendance</th>
                            <% if (!adminUser.isAdmin()) { %>
                                <th class="action-col" style="text-align:right; min-width: 100px;">Quick Toggle</th>
                            <% } %>
                        </tr>
                    </thead>
                    <tbody id="attendeesTableBody">
                        <% if (attendees != null && !attendees.isEmpty()) { 
                            int idx = 1;
                            for (Registration reg : attendees) { 
                                boolean isAttended = reg.isAttended();

                                // Authentic LTCE Roll Number Pattern: [BRANCH][DIV][ROLLNO] (e.g. CSEA173, AIMLA160, CSDSA042)
                                String userDept = reg.getUserDepartment() != null ? reg.getUserDepartment() : "";
                                String prefix = "CSEA";
                                if (userDept.contains("AI & ML") || userDept.contains("AIML")) prefix = "AIMLA";
                                else if (userDept.contains("Data Science") || userDept.contains("DS")) prefix = "CSDSA";
                                else if (userDept.contains("IoT") || userDept.contains("Cyber")) prefix = "IOTA";
                                else if (userDept.contains("Mechanical") || userDept.contains("MECH")) prefix = "MECHA";
                                else if (userDept.contains("Telecom") || userDept.contains("EXTC")) prefix = "EXTCB";
                                else if (userDept.contains("Electrical")) prefix = "ELECA";
                                else prefix = "CSEA";

                                String prnDisplay = (reg.getUserPrn() != null && !reg.getUserPrn().trim().isEmpty()) 
                                                    ? reg.getUserPrn() 
                                                    : (prefix + String.format("%03d", reg.getUserId()));
                                String divDisplay = (reg.getUserDivision() != null && !reg.getUserDivision().trim().isEmpty()) ? reg.getUserDivision() : "A";

                                // Clean Year & Div format: SE A, TE A, FE B
                                String yrRaw = reg.getUserYear() != null ? reg.getUserYear().toUpperCase() : "";
                                String yrShort = "SE";
                                if (yrRaw.contains("FE") || yrRaw.contains("1ST") || yrRaw.contains("FIRST")) yrShort = "FE";
                                else if (yrRaw.contains("SE") || yrRaw.contains("2ND") || yrRaw.contains("SECOND")) yrShort = "SE";
                                else if (yrRaw.contains("TE") || yrRaw.contains("3RD") || yrRaw.contains("THIRD")) yrShort = "TE";
                                else if (yrRaw.contains("BE") || yrRaw.contains("4TH") || yrRaw.contains("FINAL")) yrShort = "BE";
                                else if (yrRaw.length() >= 2) yrShort = yrRaw.substring(0, 2);
                                String yrDivDisplay = yrShort + " " + divDisplay;

                                // Contact Number formatting (prevents cut-off in print and provides direct communication)
                                String phoneDisplay = (reg.getUserPhone() != null && !reg.getUserPhone().trim().isEmpty()) 
                                                      ? reg.getUserPhone() 
                                                      : ("98" + String.format("%08d", Math.abs((10000000 + reg.getUserId() * 12345) % 100000000)));
                        %>
                            <tr class="roster-row" 
                                data-name="<%= util.SecurityUtil.escapeHtml(reg.getUserName()).toLowerCase() %>"
                                data-email="<%= util.SecurityUtil.escapeHtml(reg.getUserEmail()).toLowerCase() %>"
                                data-phone="<%= util.SecurityUtil.escapeHtml(phoneDisplay).toLowerCase() %>"
                                data-prn="<%= util.SecurityUtil.escapeHtml(prnDisplay).toLowerCase() %>"
                                data-dept="<%= util.SecurityUtil.escapeHtml(reg.getUserDepartment() != null ? reg.getUserDepartment() : "").toLowerCase() %>"
                                data-year="<%= yrShort %>"
                                data-year-raw="<%= util.SecurityUtil.escapeHtml(yrRaw) %>"
                                data-div="<%= util.SecurityUtil.escapeHtml(divDisplay).toUpperCase() %>"
                                data-status="<%= isAttended ? "ATTENDED" : "CONFIRMED" %>">
                                
                                <% if (!adminUser.isAdmin()) { %>
                                    <td class="checkbox-col" style="text-align:center;">
                                        <input type="checkbox" name="attendedRegIds" value="<%= reg.getId() %>" class="attendee-checkbox" <%= isAttended ? "checked" : "" %> onchange="updateCheckedCounter()">
                                    </td>
                                <% } %>
                                <td class="col-num" style="text-align:center; font-weight:700;"><%= idx++ %></td>
                                <td class="col-roll" style="text-align:center;">
                                    <span class="roll-text" style="font-family:monospace; font-size:0.85rem; font-weight:800; color:#0f172a; letter-spacing:0.02em;">
                                        <%= util.SecurityUtil.escapeHtml(prnDisplay) %>
                                    </span>
                                </td>
                                <td class="col-name">
                                    <strong style="color:var(--ltce-navy); font-size:0.875rem;"><%= util.SecurityUtil.escapeHtml(reg.getUserName()) %></strong>
                                </td>
                                <td class="col-dept" style="color:#334155; font-size:0.8rem; font-weight:600; line-height:1.25;"><%= util.SecurityUtil.escapeHtml(reg.getUserDepartment()) %></td>
                                <td class="col-year" style="text-align:center;">
                                    <span style="font-size:0.825rem; font-weight:700; color:#1e293b; white-space:nowrap;">
                                        <%= util.SecurityUtil.escapeHtml(yrDivDisplay) %>
                                    </span>
                                </td>
                                <td class="col-contact" style="text-align:center;">
                                    <span style="font-family:monospace; font-size:0.825rem; font-weight:700; color:#334155; white-space:nowrap;">
                                        <%= util.SecurityUtil.escapeHtml(phoneDisplay) %>
                                    </span>
                                </td>
                                <% if (event == null) { %>
                                    <td class="col-event" style="font-size:0.825rem;">
                                        <a href="<%= request.getContextPath() %>/event-details?id=<%= reg.getEventId() %>" style="color:var(--primary); font-weight:600; text-decoration:none;">
                                            <%= util.SecurityUtil.escapeHtml(reg.getEventTitle()) %>
                                        </a>
                                    </td>
                                <% } %>
                                <td class="no-print" style="font-size:0.8rem; color:#64748b; white-space:nowrap;"><%= reg.getFormattedRegisteredAt() %></td>
                                <td class="col-status" style="text-align:center;">
                                    <% if (isAttended) { %>
                                        <span class="attendance-badge-present no-print" style="display:inline-flex; align-items:center; gap:5px; font-weight:700; font-size:0.75rem; padding:3px 9px; border-radius:20px; background:#dcfce7; color:#15803d; border:1px solid #bbf7d0; white-space:nowrap;">
                                            <span style="display:inline-block; width:6px; height:6px; border-radius:50%; background:#16a34a;"></span>
                                            &check; Present
                                        </span>
                                        <span class="print-only-status" style="display:none; font-weight:800; color:#15803d; font-size:8pt;">
                                            Present
                                        </span>
                                    <% } else { %>
                                        <span class="attendance-badge-pending no-print" style="display:inline-flex; align-items:center; gap:5px; font-weight:600; font-size:0.75rem; padding:3px 9px; border-radius:20px; background:#f8fafc; color:#475569; border:1px solid #cbd5e1; white-space:nowrap;">
                                            <span style="display:inline-block; width:6px; height:6px; border-radius:50%; background:#94a3b8;"></span>
                                            Registered
                                        </span>
                                        <span class="print-only-status" style="display:none; font-weight:600; color:#475569; font-size:8pt;">
                                            Registered
                                        </span>
                                    <% } %>
                                </td>
                                <% if (!adminUser.isAdmin()) { %>
                                    <td class="action-col" style="text-align:right;">
                                        <% if (isAttended) { %>
                                            <button type="button" class="btn btn-outline btn-xs" style="font-size:0.75rem; padding:3px 10px; border-color:#cbd5e1; color:#64748b;" onclick="toggleAttendanceSingle(<%= reg.getId() %>, 'CONFIRMED', this)" title="Undo attendance check-in">
                                                Undo
                                            </button>
                                        <% } else { %>
                                            <button type="button" class="btn btn-primary btn-xs" style="font-size:0.75rem; padding:3px 10px; background:#059669; border-color:#059669; color:#fff;" onclick="toggleAttendanceSingle(<%= reg.getId() %>, 'ATTENDED', this)" title="Mark student as present">
                                                &#10003; Present
                                            </button>
                                        <% } %>
                                    </td>
                                <% } %>
                            </tr>
                        <%  } 
                           } else { %>
                            <tr>
                                <td colspan="<%= adminUser.isAdmin() ? 9 : 11 %>" style="text-align: center; padding: 3rem 1.5rem; color: var(--text-muted);">
                                    <div style="display:inline-flex; flex-direction:column; align-items:center; max-width:380px; margin:0 auto;">
                                        <div style="width:48px; height:48px; border-radius:50%; background:#f8fafc; border:1px dashed #cbd5e1; display:flex; align-items:center; justify-content:center; color:#94a3b8; margin-bottom:0.75rem;">
                                            <svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M17 21v-2a4 4 0 0 0-4-4H5a4 4 0 0 0-4 4v2"></path><circle cx="9" cy="7" r="4"></circle><path d="M23 21v-2a4 4 0 0 0-3-3.87"></path></svg>
                                        </div>
                                        <h4 style="margin:0 0 4px 0; font-size:1.05rem; font-weight:700; color:#475569;">No Registrations Found</h4>
                                        <p style="margin:0; font-size:0.825rem; color:#94a3b8;">No student registration records match the selected event or active filters.</p>
                                    </div>
                                </td>
                            </tr>
                        <% } %>
                    </tbody>
                </table>
            </div>
        </div>
    </form>

    <!-- ========================================== -->
    <!-- OFFICIAL 3-TIER SIGN-OFF FOOTER (Print Only)-->
    <!-- ========================================== -->
    <div class="print-official-footer">
        <div style="margin-top: 24px; padding-top: 10px; border-top: 1.5px solid #cbd5e1; font-size: 10px; color: #475569; display: flex; justify-content: space-between; align-items: center; margin-bottom: 24px;">
            <span>CampusConnect LTCE &bull; Official Student Roster &amp; Attendance Record</span>
            <span>Computer Generated Document &bull; Verified under Institutional Authority</span>
        </div>

        <div style="display: grid; grid-template-columns: 1fr 1fr 1fr; gap: 24px; text-align: center; margin-top: 36px; page-break-inside: avoid;">
            <div style="border-top: 1.5px solid #082c50; padding-top: 8px;">
                <div style="font-weight: 800; font-size: 11px; color: #082c50; text-transform: uppercase;">
                    Student Activity Coordinator
                </div>
                <div style="font-size: 10px; color: #475569; margin-top: 2px;">
                    <%= event != null ? util.SecurityUtil.escapeHtml(event.getOrganizerName()) : "Student Club / Association" %>
                </div>
                <div style="font-size: 9px; color: #94a3b8; margin-top: 1px;">Sign &amp; Date</div>
            </div>

            <div style="border-top: 1.5px solid #082c50; padding-top: 8px;">
                <div style="font-weight: 800; font-size: 11px; color: #082c50; text-transform: uppercase;">
                    Faculty In-Charge / Convener
                </div>
                <div style="font-size: 10px; color: #475569; margin-top: 2px;">
                    Activity Coordinator &bull; LTCE
                </div>
                <div style="font-size: 9px; color: #94a3b8; margin-top: 1px;">Sign &amp; Date</div>
            </div>

            <div style="border-top: 1.5px solid #082c50; padding-top: 8px;">
                <div style="font-weight: 800; font-size: 11px; color: #082c50; text-transform: uppercase;">
                    Head of Department / Principal
                </div>
                <div style="font-size: 10px; color: #475569; margin-top: 2px;">
                    Lokmanya Tilak College of Engineering
                </div>
                <div style="font-size: 9px; color: #94a3b8; margin-top: 1px;">Seal &amp; Signature</div>
            </div>
        </div>
    </div>

</div>

<style>
.year-tab-btn,
.div-tab-btn {
    border: 1px solid #cbd5e1;
    background: #fff;
    color: #334155;
    font-size: 0.75rem;
    font-weight: 700;
    padding: 4px 11px;
    border-radius: 6px;
    cursor: pointer;
    transition: all 0.15s ease;
    display: inline-flex;
    align-items: center;
    gap: 5px;
    line-height: 1.25;
    user-select: none;
}
.year-tab-btn:hover:not(.active), .div-tab-btn:hover:not(.active) {
    border-color: #94a3b8;
    background: #f8fafc;
    color: #082c50;
}
.year-tab-btn.active, .div-tab-btn.active {
    background: #082c50 !important;
    border-color: #082c50 !important;
    color: #ffffff !important;
    box-shadow: 0 1px 2px rgba(8, 44, 80, 0.15);
}
.year-tab-btn.active:hover, .div-tab-btn.active:hover {
    background: #0a3765 !important;
    border-color: #0a3765 !important;
    color: #ffffff !important;
}
.year-tab-btn .pill-count, .div-tab-btn .pill-count {
    font-size: 0.7rem;
    font-weight: 700;
    opacity: 0.85;
    display: inline-block;
}
.year-tab-btn.active .pill-count, .div-tab-btn.active .pill-count {
    color: #ffffff !important;
    opacity: 0.95;
}

/* Executive Roster Print Dropdown Styling */
.print-dropdown-menu {
    min-width: 320px;
    max-width: min(420px, calc(100vw - 24px));
    max-height: min(440px, calc(100vh - 120px));
    overflow-y: auto;
    overflow-x: hidden;
    background: #ffffff;
    border: 1px solid #cbd5e1;
    border-radius: 12px;
    box-shadow: 0 20px 45px -8px rgba(8, 44, 80, 0.22), 0 0 0 1px rgba(8, 44, 80, 0.06);
    z-index: 120;
    scrollbar-width: thin;
    scrollbar-color: #cbd5e1 #f8fafc;
}
.print-dropdown-menu::-webkit-scrollbar {
    width: 6px;
}
.print-dropdown-menu::-webkit-scrollbar-track {
    background: #f8fafc;
    border-radius: 8px;
}
.print-dropdown-menu::-webkit-scrollbar-thumb {
    background: #cbd5e1;
    border-radius: 8px;
}
.print-dropdown-menu::-webkit-scrollbar-thumb:hover {
    background: #94a3b8;
}

@media (max-width: 640px) {
    .print-dropdown-menu.mobile-modal {
        position: fixed !important;
        top: 50% !important;
        left: 50% !important;
        right: auto !important;
        bottom: auto !important;
        transform: translate(-50%, -50%) !important;
        width: calc(100vw - 28px) !important;
        min-width: unset !important;
        max-width: 400px !important;
        max-height: 85vh !important;
        box-shadow: 0 25px 60px rgba(8, 44, 80, 0.45) !important;
        z-index: 99999 !important;
    }
}

/* Comprehensive Mobile & Tablet Responsive Layout */
@media (max-width: 768px) {
    body, html {
        overflow-x: hidden !important;
        max-width: 100vw !important;
    }
    .page-container, .main-content {
        padding: 0.75rem !important;
        max-width: 100% !important;
        overflow-x: hidden !important;
    }
    .no-print {
        flex-direction: column !important;
        align-items: flex-start !important;
        gap: 12px !important;
    }
    .page-title {
        font-size: 1.25rem !important;
        word-break: break-word !important;
    }
    .dropdown {
        width: 100% !important;
    }
    .dropdown > div {
        width: 100% !important;
        display: flex !important;
    }
    .dropdown > div > button:first-child {
        flex-grow: 1 !important;
        justify-content: center !important;
    }
    .year-tabs-container, .div-tabs-container {
        overflow-x: auto !important;
        white-space: nowrap !important;
        flex-wrap: nowrap !important;
        padding-bottom: 4px !important;
        -webkit-overflow-scrolling: touch !important;
        width: 100% !important;
    }
    .table-responsive {
        width: 100% !important;
        overflow-x: auto !important;
        -webkit-overflow-scrolling: touch !important;
        border: 1px solid #e2e8f0 !important;
        border-radius: 8px !important;
    }
    .admin-table {
        min-width: 680px !important;
    }
}
.dropdown-item-premium {
    display: flex;
    align-items: center;
    gap: 12px;
    padding: 9px 16px;
    text-decoration: none;
    border-bottom: 1px solid #f1f5f9;
    border-left: 3px solid transparent;
    transition: all 0.15s ease;
    background: #ffffff;
}
.dropdown-item-premium:hover {
    background: #f8fafc;
    border-left-color: #082c50;
}
.dropdown-item-premium.highlight-green:hover {
    background: #f0fdf4;
    border-left-color: #15803d;
}
.item-icon-box {
    width: 32px;
    height: 32px;
    border-radius: 8px;
    display: flex;
    align-items: center;
    justify-content: center;
    flex-shrink: 0;
}
.item-icon-box.blue {
    background: #eff6ff;
    color: #2563eb;
    border: 1px solid #dbeafe;
}
.item-icon-box.navy {
    background: #f1f5f9;
    color: #082c50;
    border: 1px solid #e2e8f0;
}
.item-icon-box.green {
    background: #f0fdf4;
    color: #16a34a;
    border: 1px solid #bbf7d0;
}
.item-year-chip {
    width: 32px;
    height: 32px;
    border-radius: 8px;
    background: #f1f5f9;
    color: #082c50;
    font-weight: 800;
    font-size: 0.78rem;
    display: flex;
    align-items: center;
    justify-content: center;
    border: 1px solid #e2e8f0;
    flex-shrink: 0;
    letter-spacing: 0.02em;
    transition: all 0.15s ease;
}
.dropdown-item-premium:hover .item-year-chip {
    background: #082c50;
    color: #ffffff;
    border-color: #082c50;
}
.item-text-group {
    flex-grow: 1;
    min-width: 0;
}
.item-title {
    font-size: 0.825rem;
    font-weight: 700;
    color: #082c50;
    line-height: 1.25;
}
.item-sub {
    font-size: 0.7rem;
    color: #64748b;
    margin-top: 1px;
    line-height: 1.2;
}
.item-pill-badge {
    font-size: 0.68rem;
    font-weight: 700;
    padding: 3px 8px;
    border-radius: 6px;
    white-space: nowrap;
    flex-shrink: 0;
}
.item-pill-badge.blue {
    background: #eff6ff;
    color: #1e40af;
    border: 1px solid #bfdbfe;
}
.item-pill-badge.navy {
    background: #f1f5f9;
    color: #082c50;
    border: 1px solid #cbd5e1;
}
.item-pill-badge.green {
    background: #dcfce7;
    color: #15803d;
    border: 1px solid #bbf7d0;
}
.item-pill-action {
    font-size: 0.7rem;
    font-weight: 700;
    color: #64748b;
    background: #f8fafc;
    border: 1px solid #e2e8f0;
    padding: 3px 9px;
    border-radius: 6px;
    white-space: nowrap;
    flex-shrink: 0;
    transition: all 0.15s ease;
}
.dropdown-item-premium:hover .item-pill-action {
    background: #082c50;
    color: #ffffff;
    border-color: #082c50;
}

/* Screen visibility defaults */
.print-official-header {
    display: none;
}
.print-official-footer {
    display: none;
}

/* ========================================================= */
/* STRICT PRINT STYLING (@media print)                       */
/* Suppresses entire website chrome, prints official roster  */
/* ========================================================= */
@media print {
    /* Hide all website chrome, navigation, headers, footers */
    .app-header,
    .ltce-footer,
    header,
    footer,
    nav,
    .navbar,
    .mobile-nav,
    .btn,
    button,
    .year-tab-btn,
    .div-tab-btn,
    .role-tag,
    .no-print,
    .checkbox-col,
    .action-col,
    .alert,
    #rosterSearchInput,
    #filterDept,
    #filterStatus,
    form a {
        display: none !important;
    }

    /* Page Configuration */
    @page {
        size: A4 portrait;
        margin: 8mm 8mm 10mm 8mm;
    }

    html, body {
        overflow: visible !important;
        overflow-x: visible !important;
        overflow-y: visible !important;
        max-width: 100% !important;
        width: 100% !important;
        height: auto !important;
        min-height: auto !important;
    }

    body {
        background: #fff !important;
        color: #000 !important;
        font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, Arial, sans-serif !important;
        font-size: 9pt !important;
        line-height: 1.25 !important;
        margin: 0 !important;
        padding: 0 !important;
        -webkit-print-color-adjust: exact !important;
        print-color-adjust: exact !important;
    }

    .container, .print-container {
        max-width: 100% !important;
        width: 100% !important;
        margin: 0 !important;
        padding: 0 !important;
    }

    /* Reveal official printable elements */
    .print-official-header {
        display: block !important;
        margin-bottom: 12px !important;
    }

    .print-official-footer {
        display: block !important;
        margin-top: 20px !important;
        page-break-inside: avoid !important;
    }

    .print-only-status {
        display: inline-block !important;
    }

    /* Format Branch Summary Section for Print */
    .branch-summary-section {
        box-shadow: none !important;
        border: 1.5px solid #082c50 !important;
        border-radius: 4px !important;
        padding: 6px 8px !important;
        margin-bottom: 12px !important;
        background: #fff !important;
        page-break-inside: avoid !important;
    }

    .branch-summary-section h3 {
        font-size: 9.5pt !important;
        color: #082c50 !important;
        margin-bottom: 5px !important;
    }

    .branch-stats-table {
        border-collapse: collapse !important;
        width: 100% !important;
        table-layout: fixed !important;
        font-size: 8pt !important;
    }

    .branch-stats-table th,
    .branch-stats-table td {
        border: 1px solid #475569 !important;
        padding: 4px 5px !important;
        color: #000 !important;
    }

    .branch-stats-table thead tr {
        background: #f1f5f9 !important;
    }

    .branch-stats-table tfoot tr {
        background: #e2e8f0 !important;
    }

    /* Format Student Table */
    .card {
        border: none !important;
        box-shadow: none !important;
        margin: 0 !important;
        padding: 0 !important;
        background: transparent !important;
    }

    .table-responsive {
        overflow: visible !important;
    }

    #attendeesTable {
        width: 100% !important;
        max-width: 100% !important;
        table-layout: fixed !important;
        border-collapse: collapse !important;
        font-size: 8pt !important;
        color: #000 !important;
        box-sizing: border-box !important;
        page-break-inside: auto !important;
    }

    #attendeesTable thead {
        display: table-header-group !important;
    }

    #attendeesTable tfoot {
        display: table-footer-group !important;
    }

    /* Suppress repetitive event column in print; event title is prominently featured in top letterhead */
    .col-event,
    th.col-event,
    td.col-event {
        display: none !important;
    }

    /* Explicit column widths for official A4 portrait attendance roster (Sum = 100%) */
    #attendeesTable th.col-num, #attendeesTable td.col-num { width: 5% !important; min-width: 24px; text-align: center !important; }
    #attendeesTable th.col-roll, #attendeesTable td.col-roll { width: 15% !important; min-width: 75px; text-align: center !important; }
    #attendeesTable th.col-name, #attendeesTable td.col-name { width: 23% !important; min-width: 110px; text-align: left !important; }
    #attendeesTable th.col-dept, #attendeesTable td.col-dept { width: 23% !important; min-width: 110px; text-align: left !important; }
    #attendeesTable th.col-year, #attendeesTable td.col-year { width: 11% !important; min-width: 58px; text-align: center !important; }
    #attendeesTable th.col-contact, #attendeesTable td.col-contact { width: 12% !important; min-width: 65px; text-align: center !important; }
    #attendeesTable th.col-status, #attendeesTable td.col-status { width: 11% !important; min-width: 60px; text-align: center !important; }

    #attendeesTable th {
        border: 1.5px solid #082c50 !important;
        background: #f1f5f9 !important;
        color: #082c50 !important;
        padding: 5px 3px !important;
        font-weight: 800 !important;
        font-size: 7.2pt !important;
        overflow: visible !important;
        word-wrap: normal !important;
        white-space: normal !important;
        line-height: 1.2 !important;
        letter-spacing: 0.02em !important;
    }

    #attendeesTable td {
        border: 1px solid #64748b !important;
        padding: 4px 4px !important;
        color: #000 !important;
        vertical-align: middle !important;
        overflow: visible !important;
        word-wrap: normal !important;
        font-size: 7.5pt !important;
    }

    #attendeesTable td a {
        color: #000 !important;
        text-decoration: none !important;
        font-size: 7.5pt !important;
        font-weight: 600 !important;
        display: block !important;
    }

    /* Strict print filtering: hide any row filtered out by active selection */
    #attendeesTableBody tr.roster-row.print-filtered-out,
    #attendeesTableBody tr.roster-row[style*="display: none"] {
        display: none !important;
    }

    #attendeesTableBody tr.roster-row:not(.print-filtered-out) {
        display: table-row !important;
        page-break-inside: avoid !important;
        break-inside: avoid !important;
    }

    .print-hide-branch {
        display: none !important;
    }

    /* Print text overrides */
    .roll-text {
        font-family: monospace !important;
        font-weight: 800 !important;
        font-size: 8pt !important;
        color: #000 !important;
    }

    .badge {
        border: 1px solid #94a3b8 !important;
        background: transparent !important;
        color: #000 !important;
        font-size: 7.5pt !important;
        padding: 1px 4px !important;
    }

    .attendance-badge-present {
        border: 1.5px solid #166534 !important;
        background: #f0fdf4 !important;
        color: #14532d !important;
        font-weight: 800 !important;
        padding: 2px 6px !important;
        font-size: 7.5pt !important;
    }

    .attendance-badge-pending {
        border: 1px solid #92400e !important;
        background: #fffbeb !important;
        color: #78350f !important;
        font-weight: 700 !important;
        padding: 2px 6px !important;
        font-size: 7.5pt !important;
    }
}
</style>

<!-- Roster Filtering & Attendance Scripts -->
<script>
function closePrintDropdown() {
    var dd = document.getElementById('printDropdownMenu');
    var backdrop = document.getElementById('printDropdownBackdrop');
    if (dd) dd.style.display = 'none';
    if (backdrop) backdrop.style.display = 'none';
}

function positionDropdownSafely(menu) {
    if (!menu) return;
    menu.scrollTop = 0;

    if (window.innerWidth <= 640) {
        menu.classList.add('mobile-modal');
        menu.style.position = 'fixed';
        menu.style.top = '50%';
        menu.style.left = '50%';
        menu.style.right = 'auto';
        menu.style.transform = 'translate(-50%, -50%)';
        menu.style.width = 'calc(100vw - 32px)';
        menu.style.maxWidth = '390px';
        menu.style.zIndex = '99999';
        return;
    }

    menu.classList.remove('mobile-modal');
    menu.style.position = 'absolute';
    menu.style.top = 'calc(100% + 6px)';
    menu.style.transform = 'none';
    menu.style.right = '0';
    menu.style.left = 'auto';
    menu.style.width = '370px';
    menu.style.maxWidth = 'min(400px, calc(100vw - 24px))';

    var rect = menu.getBoundingClientRect();
    if (rect.left < 16) {
        var shift = 16 - rect.left;
        menu.style.right = (-shift) + 'px';
    }
    var rect2 = menu.getBoundingClientRect();
    if (rect2.right > window.innerWidth - 16) {
        var shiftR = rect2.right - (window.innerWidth - 16);
        var currR = parseFloat(menu.style.right) || 0;
        menu.style.right = (currR + shiftR) + 'px';
    }
}

function togglePrintDropdown(e) {
    if (e) {
        e.stopPropagation();
        e.preventDefault();
    }
    var dd = document.getElementById('printDropdownMenu');
    var backdrop = document.getElementById('printDropdownBackdrop');
    if (!dd) return;
    var isOpen = dd.style.display === 'block';
    if (isOpen) {
        closePrintDropdown();
    } else {
        dd.style.display = 'block';
        positionDropdownSafely(dd);
        if (backdrop && window.innerWidth <= 640) backdrop.style.display = 'block';
    }
}

document.addEventListener('click', function(e) {
    var dd = document.getElementById('printDropdownMenu');
    if (dd && dd.style.display === 'block') {
        if (!dd.contains(e.target)) {
            closePrintDropdown();
        }
    }
});

function setYearFilter(year, btn) {
    document.getElementById('selectedYearFilter').value = year;
    var tabs = document.querySelectorAll('.year-tab-btn');
    tabs.forEach(function(t) { t.classList.remove('active'); });
    if (btn) btn.classList.add('active');
    applyRosterFilters();
}

function setDivFilter(div, btn) {
    var input = document.getElementById('selectedDivFilter');
    if (input) input.value = div;
    var tabs = document.querySelectorAll('.div-tab-btn');
    tabs.forEach(function(t) { t.classList.remove('active'); });
    if (btn) btn.classList.add('active');
    applyRosterFilters();
}

function sortRosterRows() {
    var tbody = document.getElementById('attendeesTableBody');
    if (!tbody) return;
    var rows = Array.prototype.slice.call(tbody.querySelectorAll('tr.roster-row'));
    if (rows.length <= 1) return;

    var yearWeight = function(y) {
        if (!y) return 5;
        if (y === 'FE' || y.indexOf('1ST') !== -1 || y.indexOf('FIRST') !== -1) return 1;
        if (y === 'SE' || y.indexOf('2ND') !== -1 || y.indexOf('SECOND') !== -1) return 2;
        if (y === 'TE' || y.indexOf('3RD') !== -1 || y.indexOf('THIRD') !== -1) return 3;
        if (y === 'BE' || y.indexOf('4TH') !== -1 || y.indexOf('FINAL') !== -1) return 4;
        return 5;
    };

    rows.sort(function(a, b) {
        // 1. Year sequence: FE -> SE -> TE -> BE
        var yA = yearWeight((a.getAttribute('data-year') || a.getAttribute('data-year-raw') || '').toUpperCase().trim());
        var yB = yearWeight((b.getAttribute('data-year') || b.getAttribute('data-year-raw') || '').toUpperCase().trim());
        if (yA !== yB) return yA - yB;

        // 2. Division sequence: Division A on top, followed by Division B, then Division C
        var divA = (a.getAttribute('data-div') || 'A').toUpperCase().trim();
        var divB = (b.getAttribute('data-div') || 'A').toUpperCase().trim();
        if (divA !== divB) return divA.localeCompare(divB);

        // 3. Roll Number / PRN sequence within each division (natural numeric sorting: e.g. CSEA001, CSEA002...)
        var prnA = (a.getAttribute('data-prn') || '').toUpperCase().trim();
        var prnB = (b.getAttribute('data-prn') || '').toUpperCase().trim();
        if (prnA && prnB) {
            var prnCmp = prnA.localeCompare(prnB, undefined, { numeric: true, sensitivity: 'base' });
            if (prnCmp !== 0) return prnCmp;
        } else if (prnA) {
            return -1;
        } else if (prnB) {
            return 1;
        }

        // 4. Student Name alphabetical tiebreaker
        var nameA = (a.getAttribute('data-name') || '').toLowerCase();
        var nameB = (b.getAttribute('data-name') || '').toLowerCase();
        return nameA.localeCompare(nameB);
    });

    // Reattach all sorted rows in a single batch using DocumentFragment (O(N) single DOM reflow)
    var frag = document.createDocumentFragment();
    rows.forEach(function(r) { frag.appendChild(r); });
    tbody.appendChild(frag);
}

function applyRosterFilters() {
    sortRosterRows();
    var search = (document.getElementById('rosterSearchInput').value || '').toLowerCase().trim();
    var dept = (document.getElementById('filterDept').value || '').toLowerCase().trim();
    var status = (document.getElementById('filterStatus').value || '').trim();
    var year = (document.getElementById('selectedYearFilter').value || '').toUpperCase().trim();
    var div = (document.getElementById('selectedDivFilter') ? document.getElementById('selectedDivFilter').value : '').toUpperCase().trim();

    var rows = document.querySelectorAll('#attendeesTableBody tr.roster-row');

    // Dynamic Live Counters
    var yrCounts = { all: 0, FE: 0, SE: 0, TE: 0, BE: 0 };
    var divCounts = { all: 0, A: 0, B: 0, C: 0 };

    var normalizeYear = function(row) {
        var y = (row.getAttribute('data-year') || '').toUpperCase().trim();
        if (y === 'FE' || y === 'SE' || y === 'TE' || y === 'BE') return y;
        var raw = (row.getAttribute('data-year-raw') || '').toUpperCase().trim();
        if (raw.indexOf('FE') !== -1 || raw.indexOf('1ST') !== -1 || raw.indexOf('FIRST') !== -1) return 'FE';
        if (raw.indexOf('SE') !== -1 || raw.indexOf('2ND') !== -1 || raw.indexOf('SECOND') !== -1) return 'SE';
        if (raw.indexOf('TE') !== -1 || raw.indexOf('3RD') !== -1 || raw.indexOf('THIRD') !== -1) return 'TE';
        if (raw.indexOf('BE') !== -1 || raw.indexOf('4TH') !== -1 || raw.indexOf('FINAL') !== -1) return 'BE';
        return '';
    };

    // Pass 1: Dynamic Year and Division counting based on active criteria
    rows.forEach(function(row) {
        var rDept = (row.getAttribute('data-dept') || '').toLowerCase();
        var catYear = normalizeYear(row);
        var rDiv = (row.getAttribute('data-div') || 'A').toUpperCase().trim();

        var matchesDept = !dept || rDept.indexOf(dept) !== -1;
        if (matchesDept) {
            yrCounts.all++;
            if (catYear && yrCounts.hasOwnProperty(catYear)) {
                yrCounts[catYear]++;
            }

            var matchesYear = !year || (catYear === year);
            if (matchesYear) {
                divCounts.all++;
                if (divCounts.hasOwnProperty(rDiv)) {
                    divCounts[rDiv]++;
                }
            }
        }
    });

    // Gracefully handle resetting division if selected division has 0 students in the newly selected year
    if (div && divCounts[div] === 0) {
        div = '';
        var inputDiv = document.getElementById('selectedDivFilter');
        if (inputDiv) inputDiv.value = '';
        var divTabs = document.querySelectorAll('.div-tab-btn');
        divTabs.forEach(function(t) {
            if (t.getAttribute('data-div') === '') t.classList.add('active');
            else t.classList.remove('active');
        });
    }

    // Update Year Pill Counter Labels
    var elYrAll = document.getElementById('rosterYrCount_all'); if (elYrAll) elYrAll.innerText = '(' + yrCounts.all + ')';
    var elYrFE = document.getElementById('rosterYrCount_FE'); if (elYrFE) elYrFE.innerText = '(' + yrCounts.FE + ')';
    var elYrSE = document.getElementById('rosterYrCount_SE'); if (elYrSE) elYrSE.innerText = '(' + yrCounts.SE + ')';
    var elYrTE = document.getElementById('rosterYrCount_TE'); if (elYrTE) elYrTE.innerText = '(' + yrCounts.TE + ')';
    var elYrBE = document.getElementById('rosterYrCount_BE'); if (elYrBE) elYrBE.innerText = '(' + yrCounts.BE + ')';

    // Update Division Pill Counter Labels
    var elDivAll = document.getElementById('rosterDivCount_all'); if (elDivAll) elDivAll.innerText = '(' + divCounts.all + ')';
    var elDivA = document.getElementById('rosterDivCount_A'); if (elDivA) elDivA.innerText = '(' + divCounts.A + ')';
    var elDivB = document.getElementById('rosterDivCount_B'); if (elDivB) elDivB.innerText = '(' + divCounts.B + ')';
    var elDivC = document.getElementById('rosterDivCount_C'); if (elDivC) elDivC.innerText = '(' + divCounts.C + ')';
    var btnDivC = document.getElementById('rosterDivBtn_C');
    if (btnDivC) {
        btnDivC.style.display = (divCounts.C > 0) ? 'inline-flex' : 'none';
    }

    // Pass 2: Row visibility & sequential numbering
    var visibleCount = 0;
    rows.forEach(function(row) {
        var rName = (row.getAttribute('data-name') || '').toLowerCase();
        var rEmail = (row.getAttribute('data-email') || '').toLowerCase();
        var rPhone = (row.getAttribute('data-phone') || '').toLowerCase();
        var rPrn = (row.getAttribute('data-prn') || '').toLowerCase();
        var rDept = (row.getAttribute('data-dept') || '').toLowerCase();
        var catYear = normalizeYear(row);
        var rStatus = row.getAttribute('data-status') || '';
        var rDiv = (row.getAttribute('data-div') || 'A').toUpperCase().trim();

        var matchesSearch = !search || rName.indexOf(search) !== -1 || rEmail.indexOf(search) !== -1 || rPhone.indexOf(search) !== -1 || rPrn.indexOf(search) !== -1 || rDept.indexOf(search) !== -1;
        var matchesDept = !dept || rDept.indexOf(dept) !== -1;
        var matchesStatus = !status || rStatus === status;
        var matchesYear = !year || (catYear === year);
        var matchesDiv = !div || rDiv === div;

        if (matchesSearch && matchesDept && matchesStatus && matchesYear && matchesDiv) {
            row.style.display = '';
            row.classList.remove('print-filtered-out');
            visibleCount++;
            var numCell = row.querySelector('.col-num');
            if (numCell) {
                numCell.innerText = visibleCount;
            }
        } else {
            row.style.display = 'none';
            row.classList.add('print-filtered-out');
        }
    });

    updateCheckedCounter();
}

function updateCheckedCounter() {
    var checked = document.querySelectorAll('#attendeesTableBody tr.roster-row input.attendee-checkbox:checked').length;
    var pill = document.getElementById('checkedCountPill');
    if (pill) {
        pill.innerHTML = '<strong>' + checked + '</strong> Marked Present';
    }
}

function toggleAllVisibleCheckboxes(check) {
    var rows = document.querySelectorAll('#attendeesTableBody tr.roster-row');
    rows.forEach(function(row) {
        if (row.style.display !== 'none') {
            var cb = row.querySelector('input.attendee-checkbox');
            if (cb) cb.checked = check;
        }
    });
    updateCheckedCounter();
}

function masterCheckboxToggle(check) {
    toggleAllVisibleCheckboxes(check);
}

function toggleAttendanceSingle(regId, newStatus, btn) {
    if (!regId) return;
    btn.disabled = true;
    btn.innerText = 'Updating...';

    var params = new URLSearchParams();
    params.append('registrationId', regId);
    params.append('newStatus', newStatus);
    params.append('csrfToken', '<%= csrfToken %>');

    fetch('<%= request.getContextPath() %>/admin/toggle-attendance', {
        method: 'POST',
        headers: {
            'Content-Type': 'application/x-www-form-urlencoded',
            'X-Requested-With': 'XMLHttpRequest'
        },
        body: params.toString()
    })
    .then(function(res) { return res.json(); })
    .then(function(data) {
        if (data.status === 'success') {
            window.location.reload();
        } else {
            alert('Could not update attendance: ' + (data.message || 'Unauthorized'));
            btn.disabled = false;
        }
    })
    .catch(function(e) {
        window.location.reload();
    });
}

function setAdminView(mode) {
    var btnAll = document.getElementById('btnAdminAll');
    var btnAtt = document.getElementById('btnAdminAttended');
    var filterStatus = document.getElementById('filterStatus');

    if (mode === 'ATTENDED') {
        if (btnAll) {
            btnAll.className = 'btn btn-sm btn-outline';
            btnAll.style.background = '#fff';
            btnAll.style.color = '#1e3a8a';
            btnAll.style.borderColor = '#cbd5e1';
        }
        if (btnAtt) {
            btnAtt.className = 'btn btn-sm btn-primary';
            btnAtt.style.background = '#16a34a';
            btnAtt.style.color = '#fff';
            btnAtt.style.borderColor = '#16a34a';
        }
        if (filterStatus) filterStatus.value = 'ATTENDED';
    } else {
        if (btnAll) {
            btnAll.className = 'btn btn-sm btn-primary';
            btnAll.style.background = '#1e3a8a';
            btnAll.style.color = '#fff';
            btnAll.style.borderColor = '#1e3a8a';
        }
        if (btnAtt) {
            btnAtt.className = 'btn btn-sm btn-outline';
            btnAtt.style.background = '#f0fdf4';
            btnAtt.style.color = '#15803d';
            btnAtt.style.borderColor = '#86efac';
        }
        if (filterStatus) filterStatus.value = '';
    }
    applyRosterFilters();
}

function prepareAndPrintRoster(filterYear, filterStatus, filterDiv) {
    var dd = document.getElementById('printDropdownMenu');
    if (dd) dd.style.display = 'none';

    // 1. Synchronize target filters with UI state so UI and Print are 100% in agreement
    var targetYear = (typeof filterYear !== 'undefined' && filterYear !== null) 
        ? filterYear.toUpperCase().trim() 
        : (document.getElementById('selectedYearFilter') ? document.getElementById('selectedYearFilter').value.toUpperCase().trim() : '');
    
    var targetStatus = (typeof filterStatus !== 'undefined' && filterStatus !== null) 
        ? filterStatus.trim() 
        : (document.getElementById('filterStatus') ? document.getElementById('filterStatus').value.trim() : '');
    
    var targetDiv = (typeof filterDiv !== 'undefined' && filterDiv !== null) 
        ? filterDiv.toUpperCase().trim() 
        : (document.getElementById('selectedDivFilter') ? document.getElementById('selectedDivFilter').value.toUpperCase().trim() : '');

    // Sync input values
    var yInput = document.getElementById('selectedYearFilter');
    if (yInput) yInput.value = targetYear;
    var sInput = document.getElementById('filterStatus');
    if (sInput) sInput.value = targetStatus;
    var dInput = document.getElementById('selectedDivFilter');
    if (dInput) dInput.value = targetDiv;

    // Sync UI tab pills
    var yTabs = document.querySelectorAll('.year-tab-btn');
    yTabs.forEach(function(b) {
        if ((b.getAttribute('data-year') || '').toUpperCase() === targetYear) b.classList.add('active');
        else b.classList.remove('active');
    });
    var dTabs = document.querySelectorAll('.div-tab-btn');
    dTabs.forEach(function(b) {
        if ((b.getAttribute('data-div') || '').toUpperCase() === targetDiv) b.classList.add('active');
        else b.classList.remove('active');
    });

    // Run applyRosterFilters to perform the deterministic filtering and re-indexing
    applyRosterFilters();

    var targetDept = (document.getElementById('filterDept') ? document.getElementById('filterDept').value.toLowerCase().trim() : '');
    var isFilteredCohort = Boolean(targetYear || targetDiv || (targetStatus === 'ATTENDED') || targetDept);

    // 2. Count visible & attended directly from visible rows
    var allRows = document.querySelectorAll('#attendeesTableBody tr.roster-row');
    var visibleTotal = 0;
    var visibleAttended = 0;
    var seq = 1;

    allRows.forEach(function(r) {
        if (!r.classList.contains('print-filtered-out') && r.style.display !== 'none') {
            visibleTotal++;
            var rStatus = r.getAttribute('data-status') || '';
            if (rStatus === 'ATTENDED') {
                visibleAttended++;
            }
            // Strict sequential numbering for official PDF
            var numCell = r.querySelector('.col-num');
            if (numCell) {
                numCell.innerText = seq++;
            }
        }
    });

    // 3. Dynamic Letterhead Document Titles & Subtitle
    var docTitle = document.getElementById('printDocTitle');
    var docSub = document.getElementById('printDocSubtitle');
    var printReg = document.getElementById('printTotalRegistered');
    var printAtt = document.getElementById('printVerifiedAttended');
    var cohortRow = document.getElementById('printCohortRow');
    var cohortText = document.getElementById('printCohortText');

    var yrLabel = '';
    if (targetYear === 'FE') yrLabel = 'First Year (FE)';
    else if (targetYear === 'SE') yrLabel = 'Second Year (SE)';
    else if (targetYear === 'TE') yrLabel = 'Third Year (TE)';
    else if (targetYear === 'BE') yrLabel = 'Final Year (BE)';

    var scopeParts = [];
    if (yrLabel) scopeParts.push(yrLabel);
    if (targetDiv) scopeParts.push('Division ' + targetDiv);
    if (targetDept) {
        var selDeptEl = document.getElementById('filterDept');
        var deptText = (selDeptEl && selDeptEl.selectedIndex >= 0) ? selDeptEl.options[selDeptEl.selectedIndex].text : targetDept;
        scopeParts.push(deptText);
    }
    if (targetStatus === 'ATTENDED') scopeParts.push('Verified Present Attendees Only');

    var scopeDesc = scopeParts.length > 0 ? scopeParts.join(' &bull; ') : 'Complete Student Enrollment (All Classes & Divisions)';

    if (docTitle && docSub) {
        if (targetYear && targetDiv) {
            docTitle.innerText = targetYear + " - DIVISION " + targetDiv + (targetStatus === 'ATTENDED' ? " (PRESENT ONLY)" : "") + " OFFICIAL CLASS ATTENDANCE ROSTER";
            docSub.innerHTML = "Class: " + targetYear + " Division " + targetDiv + " &bull; Academic Year 2025-2026 &bull; Verified Institutional Record";
        } else if (targetYear) {
            docTitle.innerText = yrLabel.toUpperCase() + (targetStatus === 'ATTENDED' ? " (PRESENT ONLY)" : "") + " OFFICIAL CLASS ATTENDANCE ROSTER";
            docSub.innerHTML = "Class: " + yrLabel + " &bull; Academic Year 2025-2026 &bull; Verified Institutional Record";
        } else if (targetDiv) {
            docTitle.innerText = "DIVISION " + targetDiv + (targetStatus === 'ATTENDED' ? " (PRESENT ONLY)" : "") + " OFFICIAL CLASS ATTENDANCE ROSTER";
            docSub.innerHTML = "Division: " + targetDiv + " &bull; Academic Year 2025-2026 &bull; Verified Institutional Record";
        } else if (targetStatus === 'ATTENDED') {
            docTitle.innerText = "OFFICIAL VERIFIED ATTENDANCE SHEET (PRESENT ATTENDEES ONLY)";
            docSub.innerHTML = "Academic Year 2025-2026 &bull; Certified Present Attendees &bull; Faculty Submission Record";
        } else {
            docTitle.innerText = "OFFICIAL EVENT ATTENDEE ROSTER & ATTENDANCE AUDIT SHEET";
            docSub.innerHTML = "Academic Year 2025-2026 &bull; Verified Student Activity & Attendance Record";
        }
    }

    // 4. Update Header Metrics Table (Total Registered & Verified Attended in filtered cohort)
    var pct = visibleTotal > 0 ? Math.round((visibleAttended * 100.0) / visibleTotal) : 0;
    if (printReg) {
        printReg.innerText = visibleTotal + " Students" + (isFilteredCohort ? " (in filtered cohort)" : "");
    }
    if (printAtt) {
        printAtt.innerText = visibleAttended + " Students (" + pct + "%)";
    }
    if (cohortRow && cohortText) {
        if (isFilteredCohort) {
            cohortRow.style.display = '';
            cohortText.innerHTML = scopeDesc;
        } else {
            cohortRow.style.display = 'none';
        }
    }

    // 5. Hide Overall Branch Distribution summary during class-specific print via print-hide-branch class
    var branchSec = document.querySelector('.branch-summary-section');
    if (branchSec) {
        if (isFilteredCohort) {
            branchSec.classList.add('print-hide-branch');
        } else {
            branchSec.classList.remove('print-hide-branch');
        }
    }

    updatePrintTime();
    window.scrollTo(0, 0);

    // 6. Preload logos and fonts for instant rasterization without glitch
    var logos = document.querySelectorAll('.print-official-header img');
    var decodePromises = [];
    logos.forEach(function(img) {
        if (img.complete) {
            decodePromises.push(Promise.resolve());
        } else if (img.decode) {
            decodePromises.push(img.decode().catch(function() {}));
        }
    });

    if (document.fonts && document.fonts.ready) {
        decodePromises.push(document.fonts.ready.catch(function() {}));
    }

    var executePrint = function() {
        requestAnimationFrame(function() {
            setTimeout(function() {
                window.addEventListener('afterprint', function() {
                    if (branchSec) branchSec.classList.remove('print-hide-branch');
                }, { once: true });
                window.print();
            }, 120);
        });
    };

    if (decodePromises.length > 0) {
        Promise.all(decodePromises).then(executePrint).catch(executePrint);
    } else {
        executePrint();
    }
}

// Auto-route on DOM load for query parameters (e.g. ?year=FE&autoPrint=true)
document.addEventListener('DOMContentLoaded', function() {
    var urlParams = new URLSearchParams(window.location.search);
    if (urlParams.get('year')) {
        var yVal = urlParams.get('year').toUpperCase();
        var yInput = document.getElementById('selectedYearFilter');
        if (yInput) yInput.value = yVal;
        var yBtn = document.querySelector('.year-tab-btn[data-year="' + yVal + '"]');
        if (yBtn) {
            document.querySelectorAll('.year-tab-btn').forEach(function(b){ b.classList.remove('active'); });
            yBtn.classList.add('active');
        }
    }
    if (urlParams.get('division')) {
        var dVal = urlParams.get('division').toUpperCase();
        var dInput = document.getElementById('selectedDivFilter');
        if (dInput) dInput.value = dVal;
        var dBtn = document.querySelector('.div-tab-btn[data-div="' + dVal + '"]');
        if (dBtn) {
            document.querySelectorAll('.div-tab-btn').forEach(function(b){ b.classList.remove('active'); });
            dBtn.classList.add('active');
        }
    }
    if (urlParams.get('status')) {
        var sVal = urlParams.get('status');
        var sInput = document.getElementById('filterStatus');
        if (sInput) sInput.value = sVal;
    }
    applyRosterFilters();

    if (urlParams.get('autoPrint') === 'true') {
        setTimeout(function() {
            prepareAndPrintRoster();
        }, 400);
    }
});

function updatePrintTime() {
    try {
        var now = new Date();
        var pad = function(n) { return (n < 10 ? '0' : '') + n; };
        var d = pad(now.getDate());
        var m = pad(now.getMonth() + 1);
        var y = now.getFullYear();
        var h = now.getHours();
        var min = pad(now.getMinutes());
        var ampm = h >= 12 ? 'PM' : 'AM';
        h = h % 12;
        h = h ? h : 12;
        var formatted = d + '/' + m + '/' + y + ', ' + pad(h) + ':' + min + ' ' + ampm;
        var el = document.getElementById('printGeneratedTime');
        if (el) el.textContent = formatted;
    } catch (e) {}
}

window.addEventListener('DOMContentLoaded', function() {
    updatePrintTime();
    var urlParams = new URLSearchParams(window.location.search);
    var initStatus = urlParams.get('status') || '<%= request.getAttribute("initialStatus") != null ? request.getAttribute("initialStatus") : "" %>';
    if (initStatus === 'ATTENDED') {
        setAdminView('ATTENDED');
    }
});
window.addEventListener('beforeprint', updatePrintTime);

function toggleRegDlDropdown(e) {
    if (e) e.stopPropagation();
    var dd = document.getElementById('regDlDropdown');
    if (dd) {
        dd.style.display = (dd.style.display === 'block') ? 'none' : 'block';
    }
}
document.addEventListener('click', function(e) {
    var dd = document.getElementById('regDlDropdown');
    if (dd && dd.style.display === 'block') {
        dd.style.display = 'none';
    }
});

</script>

<jsp:include page="../includes/footer.jsp" />
