<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="model.Event" %>
<%@ page import="model.Registration" %>
<%@ page import="model.User" %>
<%@ page import="dao.EventDAO" %>
<%@ page import="java.util.List" %>
<%
    User adminUser = (session != null) ? (User) session.getAttribute("currentUser") : null;
    if (adminUser == null || !adminUser.canManageEvents()) {
        response.sendRedirect(request.getContextPath() + "/login");
        return;
    }
    request.setAttribute("pageTitle", "Attendee Roster & Attendance");
    Event event = (Event) request.getAttribute("event");
    List<Registration> attendees = (List<Registration>) request.getAttribute("attendees");

    EventDAO eventDAO = new EventDAO();
    List<Event> allEvents = adminUser.isAdmin() ? eventDAO.getAllEventsForAdmin() : eventDAO.getEventsByClub(adminUser.getClubName());
    String csrfToken = util.SecurityUtil.getOrCreateCsrfToken(session);

    int totalCount = (attendees != null) ? attendees.size() : 0;
    int attendedCount = 0;
    int feCount = 0, seCount = 0, teCount = 0, beCount = 0;
    if (attendees != null) {
        for (Registration r : attendees) {
            if (r.isAttended()) attendedCount++;
            String yr = r.getUserYear() != null ? r.getUserYear().toUpperCase() : "";
            if (yr.contains("FE") || yr.contains("1ST") || yr.contains("FIRST")) feCount++;
            else if (yr.contains("SE") || yr.contains("2ND") || yr.contains("SECOND")) seCount++;
            else if (yr.contains("TE") || yr.contains("3RD") || yr.contains("THIRD")) teCount++;
            else if (yr.contains("BE") || yr.contains("4TH") || yr.contains("FINAL")) beCount++;
        }
    }
    int pendingCount = totalCount - attendedCount;
    String feedbackMsg = request.getParameter("msg");
%>
<jsp:include page="../includes/header.jsp" />

<div class="container" style="max-width: 1320px; padding: 1.5rem 1rem 3rem;">

    <!-- Breadcrumb & Top Bar -->
    <div style="margin-bottom: 1.25rem; display: flex; align-items: center; justify-content: space-between; flex-wrap:wrap; gap:1rem;">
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
                <%= event != null ? (event.getOrganizerName() + " &bull; " + event.getFormattedDate() + " &bull; " + event.getVenue()) : (adminUser.isAdmin() ? "Inspect student rosters, verify PRNs, and audit duty leave records." : "Central registration logs and duty leave attendance management.") %>
            </p>
        </div>

        <!-- Export & Action Buttons -->
        <div style="display:flex; gap:8px; flex-wrap:wrap; align-items:center;">
            <% if (event != null) { %>
                <a href="<%= request.getContextPath() %>/admin/export-registrations?eventId=<%= event.getId() %>&status=ATTENDED" class="btn btn-outline btn-sm" style="background:#f0fdf4; border-color:#86efac; color:#15803d; font-weight:700; display:inline-flex; align-items:center; gap:6px;" title="Export only students who attended this event (for official duty leave)">
                    <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5"><polyline points="20 6 9 17 4 12"/></svg>
                    <span>Download Attended (CSV)</span>
                </a>
                <a href="<%= request.getContextPath() %>/admin/export-registrations?eventId=<%= event.getId() %>" class="btn btn-outline btn-sm" style="font-weight:600; display:inline-flex; align-items:center; gap:6px;" title="Export complete list of registered students">
                    <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M21 15v4a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2v-4"></path><polyline points="7 10 12 15 17 10"></polyline><line x1="12" y1="15" x2="12" y2="3"></line></svg>
                    <span>Download All (CSV)</span>
                </a>
            <% } else { %>
                <a href="<%= request.getContextPath() %>/admin/export-registrations?status=ATTENDED" class="btn btn-outline btn-sm" style="background:#f0fdf4; border-color:#86efac; color:#15803d; font-weight:700;" title="Download all attended students across events">
                    &#10003; Download Attended (CSV)
                </a>
                <a href="<%= request.getContextPath() %>/admin/export-registrations" class="btn btn-outline btn-sm" style="font-weight:600;">
                    Download All (CSV)
                </a>
            <% } %>
            <button type="button" class="btn btn-secondary btn-sm" onclick="window.print()" style="display:inline-flex; align-items:center; gap:6px; font-weight:600;">
                <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><polyline points="6 9 6 2 18 2 18 9"></polyline><path d="M6 18H4a2 2 0 0 1-2-2v-5a2 2 0 0 1 2-2h16a2 2 0 0 1 2 2v5a2 2 0 0 1-2 2h-2"></path><rect x="6" y="14" width="12" height="8"></rect></svg>
                <span>Print Roster</span>
            </button>
        </div>
    </div>

    <% if ("attendance_saved".equals(feedbackMsg)) { %>
        <div class="alert alert-success" style="margin-bottom: 1.25rem; display:flex; align-items:center; gap:8px; font-weight:600;">
            <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5"><polyline points="20 6 9 17 4 12"/></svg>
            <span>Attendance checklist successfully recorded! Verified duty leave updated in student records and database.</span>
        </div>
    <% } else if ("attendance_updated".equals(feedbackMsg)) { %>
        <div class="alert alert-success" style="margin-bottom: 1.25rem; display:flex; align-items:center; gap:8px; font-weight:600;">
            <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5"><polyline points="20 6 9 17 4 12"/></svg>
            <span>Attendance status successfully updated.</span>
        </div>
    <% } %>

    <!-- Event Filter & Overall Metrics Card -->
    <div class="card" style="padding: 1.15rem 1.35rem; margin-bottom: 1.25rem; background:#fff; border: 1px solid var(--border-color); border-radius: 12px; box-shadow: var(--shadow-sm);">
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
                    <div style="font-size:0.75rem; font-weight:800; color:#166534; text-transform:uppercase; letter-spacing:0.04em;">Attended (Duty Leave)</div>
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

    <!-- Attendance Form & Interactive Checklist Table Card -->
    <form id="attendanceBulkForm" action="<%= request.getContextPath() %>/admin/save-attendance" method="POST" style="margin:0;">
        <input type="hidden" name="csrfToken" value="<%= csrfToken %>">
        <input type="hidden" name="eventId" value="<%= event != null ? event.getId() : "" %>">

        <div class="card" style="overflow:hidden; border: 1px solid var(--border-color); border-radius: 12px; box-shadow: var(--shadow-sm); margin-bottom: 2rem;">
            
            <!-- Segregation, Filters & Take Attendance Action Toolbar -->
            <div style="padding: 1rem 1.25rem; border-bottom: 1px solid var(--border-color); background:#fafafa; display:flex; flex-direction:column; gap:0.75rem;">
                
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
                            <option value="ATTENDED">&#10003; Present (Duty Leave)</option>
                            <option value="CONFIRMED">&#9203; Pending Check-in</option>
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

                <!-- Filter Row 2: Year Segregation Tabs -->
                <div style="display:flex; align-items:center; gap:6px; flex-wrap:wrap; border-top: 1px dashed #e2e8f0; padding-top: 0.65rem;">
                    <span style="font-size:0.75rem; font-weight:800; color:#64748b; margin-right:4px;">Filter Year:</span>
                    <button type="button" class="year-tab-btn active" onclick="setYearFilter('', this)">All (<%= totalCount %>)</button>
                    <button type="button" class="year-tab-btn" onclick="setYearFilter('FE', this)">FE - 1st Year (<%= feCount %>)</button>
                    <button type="button" class="year-tab-btn" onclick="setYearFilter('SE', this)">SE - 2nd Year (<%= seCount %>)</button>
                    <button type="button" class="year-tab-btn" onclick="setYearFilter('TE', this)">TE - 3rd Year (<%= teCount %>)</button>
                    <button type="button" class="year-tab-btn" onclick="setYearFilter('BE', this)">BE - Final Year (<%= beCount %>)</button>
                    <input type="hidden" id="selectedYearFilter" value="">
                </div>
            </div>

            <!-- Table -->
            <div class="table-responsive">
                <table class="admin-table" id="attendeesTable">
                    <thead>
                        <tr>
                            <% if (!adminUser.isAdmin()) { %>
                                <th style="width: 44px; text-align:center;">
                                    <input type="checkbox" id="masterCheckbox" onclick="masterCheckboxToggle(this.checked)" title="Select/Deselect All Visible">
                                </th>
                            <% } %>
                            <th style="width: 45px;">#</th>
                            <th style="min-width: 150px;">Student Name</th>
                            <th style="min-width: 120px;">Roll No</th>
                            <th style="min-width: 170px;">College Email</th>
                            <th style="min-width: 160px;">Department</th>
                            <th style="min-width: 110px;">Academic Year</th>
                            <th style="min-width: 80px;">Division</th>
                            <th style="min-width: 150px;">Event Title</th>
                            <th style="min-width: 120px;">Registered At</th>
                            <th style="min-width: 150px;">Attendance Status</th>
                            <% if (!adminUser.isAdmin()) { %>
                                <th style="text-align:right; min-width: 110px;">Quick Toggle</th>
                            <% } %>
                        </tr>
                    </thead>
                    <tbody id="attendeesTableBody">
                        <% if (attendees != null && !attendees.isEmpty()) { 
                            int idx = 1;
                            for (Registration reg : attendees) { 
                                boolean isAttended = reg.isAttended();
                                String prnDisplay = (reg.getUserPrn() != null && !reg.getUserPrn().trim().isEmpty()) ? reg.getUserPrn() : ("AIMLA" + String.format("%03d", reg.getUserId()));
                                String divDisplay = (reg.getUserDivision() != null && !reg.getUserDivision().trim().isEmpty()) ? reg.getUserDivision() : "A";
                        %>
                            <tr class="roster-row" 
                                data-name="<%= util.SecurityUtil.escapeHtml(reg.getUserName()).toLowerCase() %>"
                                data-email="<%= util.SecurityUtil.escapeHtml(reg.getUserEmail()).toLowerCase() %>"
                                data-prn="<%= util.SecurityUtil.escapeHtml(prnDisplay).toLowerCase() %>"
                                data-dept="<%= util.SecurityUtil.escapeHtml(reg.getUserDepartment() != null ? reg.getUserDepartment() : "").toLowerCase() %>"
                                data-year="<%= util.SecurityUtil.escapeHtml(reg.getUserYear() != null ? reg.getUserYear() : "").toUpperCase() %>"
                                data-status="<%= reg.getStatus() %>">
                                
                                <% if (!adminUser.isAdmin()) { %>
                                    <td style="text-align:center;">
                                        <input type="checkbox" name="attendedRegIds" value="<%= reg.getId() %>" class="attendee-checkbox" <%= isAttended ? "checked" : "" %> onchange="updateCheckedCounter()">
                                    </td>
                                <% } %>
                                <td><%= idx++ %></td>
                                <td>
                                    <strong style="color:var(--ltce-navy); font-size:0.9rem;"><%= util.SecurityUtil.escapeHtml(reg.getUserName()) %></strong>
                                </td>
                                <td>
                                    <span class="badge" style="background:#f8fafc; color:#0f172a; font-size:0.78rem; font-family:monospace; font-weight:800; padding:3px 8px; border-radius:5px; border:1px solid #cbd5e1; white-space:nowrap; letter-spacing:0.04em;">
                                        <%= util.SecurityUtil.escapeHtml(prnDisplay) %>
                                    </span>
                                </td>
                                <td style="color:#64748b; font-size:0.825rem;"><%= util.SecurityUtil.escapeHtml(reg.getUserEmail()) %></td>
                                <td style="color:#334155; font-size:0.825rem; font-weight:600;"><%= util.SecurityUtil.escapeHtml(reg.getUserDepartment()) %></td>
                                <td>
                                    <span class="badge" style="background:#f8fafc; color:#1e293b; border:1px solid #cbd5e1; font-size:0.75rem; font-weight:700; padding:2px 8px; border-radius:6px; white-space:nowrap;">
                                        <%= util.SecurityUtil.escapeHtml(reg.getUserYear()) %>
                                    </span>
                                </td>
                                <td>
                                    <span class="badge" style="background:#fef3c7; color:#92400e; font-size:0.725rem; font-weight:800; padding:2px 8px; border-radius:6px; border:1px solid #fde68a; white-space:nowrap;">
                                        Div <%= util.SecurityUtil.escapeHtml(divDisplay) %>
                                    </span>
                                </td>
                                <td style="font-size:0.825rem;">
                                    <a href="<%= request.getContextPath() %>/event-details?id=<%= reg.getEventId() %>" style="color:var(--primary); font-weight:600; text-decoration:none;">
                                        <%= util.SecurityUtil.escapeHtml(reg.getEventTitle()) %>
                                    </a>
                                </td>
                                <td style="font-size:0.8rem; color:#64748b; white-space:nowrap;"><%= reg.getFormattedRegisteredAt() %></td>
                                <td>
                                    <% if (isAttended) { %>
                                        <span class="attendance-badge-present" style="display:inline-flex; align-items:center; gap:5px; font-weight:700; font-size:0.75rem; padding:3px 9px; border-radius:20px; background:#dcfce7; color:#15803d; border:1px solid #bbf7d0; white-space:nowrap;">
                                            &#10003; Present (Duty Leave)
                                        </span>
                                    <% } else { %>
                                        <span class="attendance-badge-pending" style="display:inline-flex; align-items:center; gap:5px; font-weight:600; font-size:0.75rem; padding:3px 9px; border-radius:20px; background:#fef3c7; color:#92400e; border:1px solid #fde68a; white-space:nowrap;">
                                            &#9203; Pending Check-in
                                        </span>
                                    <% } %>
                                </td>
                                <% if (!adminUser.isAdmin()) { %>
                                    <td style="text-align:right;">
                                        <% if (isAttended) { %>
                                            <button type="button" class="btn btn-outline btn-xs" style="font-size:0.75rem; padding:3px 10px; border-color:#cbd5e1; color:#64748b;" onclick="toggleAttendanceSingle(<%= reg.getId() %>, 'CONFIRMED', this)" title="Undo attendance check-in">
                                                Undo
                                            </button>
                                        <% } else { %>
                                            <button type="button" class="btn btn-primary btn-xs" style="font-size:0.75rem; padding:3px 10px; background:#059669; border-color:#059669; color:#fff;" onclick="toggleAttendanceSingle(<%= reg.getId() %>, 'ATTENDED', this)" title="Grant verified duty leave attendance">
                                                &#10003; Present
                                            </button>
                                        <% } %>
                                    </td>
                                <% } %>
                            </tr>
                        <%  } 
                           } else { %>
                            <tr>
                                <td colspan="<%= adminUser.isAdmin() ? 10 : 12 %>" style="text-align: center; padding: 3rem 1.5rem; color: var(--text-muted);">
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
</div>

<style>
.year-tab-btn {
    border: 1px solid #cbd5e1;
    background: #fff;
    color: #475569;
    font-size: 0.75rem;
    font-weight: 700;
    padding: 3px 10px;
    border-radius: 6px;
    cursor: pointer;
    transition: all 0.15s ease;
}
.year-tab-btn:hover {
    border-color: #94a3b8;
    color: #0f172a;
}
.year-tab-btn.active {
    background: var(--primary, #082c50);
    border-color: var(--primary, #082c50);
    color: #fff;
}
</style>

<!-- Roster Filtering & Attendance Scripts -->
<script>
function setYearFilter(year, btn) {
    document.getElementById('selectedYearFilter').value = year;
    var tabs = document.querySelectorAll('.year-tab-btn');
    tabs.forEach(function(t) { t.classList.remove('active'); });
    if (btn) btn.classList.add('active');
    applyRosterFilters();
}

function applyRosterFilters() {
    var search = (document.getElementById('rosterSearchInput').value || '').toLowerCase().trim();
    var dept = (document.getElementById('filterDept').value || '').toLowerCase().trim();
    var status = (document.getElementById('filterStatus').value || '').trim();
    var year = (document.getElementById('selectedYearFilter').value || '').toUpperCase().trim();

    var rows = document.querySelectorAll('#attendeesTableBody tr.roster-row');
    var visibleCount = 0;

    rows.forEach(function(row) {
        var rName = row.getAttribute('data-name') || '';
        var rEmail = row.getAttribute('data-email') || '';
        var rPrn = row.getAttribute('data-prn') || '';
        var rDept = row.getAttribute('data-dept') || '';
        var rYear = row.getAttribute('data-year') || '';
        var rStatus = row.getAttribute('data-status') || '';

        var matchesSearch = !search || rName.indexOf(search) !== -1 || rEmail.indexOf(search) !== -1 || rPrn.indexOf(search) !== -1 || rDept.indexOf(search) !== -1;
        var matchesDept = !dept || rDept.indexOf(dept) !== -1;
        var matchesStatus = !status || rStatus === status;
        var matchesYear = !year || rYear.indexOf(year) !== -1;

        if (matchesSearch && matchesDept && matchesStatus && matchesYear) {
            row.style.display = '';
            visibleCount++;
        } else {
            row.style.display = 'none';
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

window.addEventListener('DOMContentLoaded', function() {
    var urlParams = new URLSearchParams(window.location.search);
    var initStatus = urlParams.get('status') || '<%= request.getAttribute("initialStatus") != null ? request.getAttribute("initialStatus") : "" %>';
    if (initStatus === 'ATTENDED') {
        setAdminView('ATTENDED');
    }
});
</script>

<jsp:include page="../includes/footer.jsp" />
