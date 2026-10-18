<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="model.Event" %>
<%@ page import="model.Registration" %>
<%@ page import="model.User" %>
<%@ page import="model.LeadershipHandover" %>
<%@ page import="model.AuditLog" %>
<%@ page import="util.DBConnection" %>
<%@ page import="java.util.List" %>
<%@ page import="java.util.Map" %>
<%
    User adminUser = (session != null) ? (User) session.getAttribute("currentUser") : null;
    if (adminUser == null || !adminUser.canManageEvents()) {
        response.sendRedirect(request.getContextPath() + "/login");
        return;
    }
    request.setAttribute("pageTitle", adminUser.isAdmin() ? "Admin Dashboard" : (adminUser.getClubName() + " Dashboard"));
    Map<String, Integer> stats = (Map<String, Integer>) request.getAttribute("stats");
    List<Event> events = (List<Event>) request.getAttribute("events");
    List<Registration> recentRegs = (List<Registration>) request.getAttribute("recentRegistrations");
    List<LeadershipHandover> pendingHandovers = (List<LeadershipHandover>) request.getAttribute("pendingHandovers");
    List<LeadershipHandover> allHandovers = (List<LeadershipHandover>) request.getAttribute("allHandovers");
    List<LeadershipHandover> clubHandovers = (List<LeadershipHandover>) request.getAttribute("clubHandovers");
    List<AuditLog> recentAuditLogs = (List<AuditLog>) request.getAttribute("recentAuditLogs");
    String msg = request.getParameter("msg");
    String error = request.getParameter("error");
%>
<jsp:include page="../includes/header.jsp" />

<div class="container">

    <!-- Admin Top Banner -->
    <div style="display:flex; justify-content:space-between; align-items:center; flex-wrap:wrap; gap:1.25rem; margin-bottom: 2rem;">
        <div>
            <div style="display:flex; align-items:center; gap:8px;">
                <span class="role-tag <%= adminUser.isAdmin() ? "admin" : "president" %>" style="font-weight:700;">
                    <%= adminUser.isAdmin() ? "🛡️ Faculty Super Admin Portal" : ("🏛️ " + util.SecurityUtil.escapeHtml(adminUser.getClubName()) + " Council Portal") %>
                </span>
                <span style="font-size:0.8rem; color:var(--text-muted);">&bull; Lokmanya Tilak College of Engineering</span>
            </div>
            <h1 class="page-title" style="margin-top:6px; font-size:1.85rem; font-weight:800; color:var(--ltce-navy);">
                Welcome, <%= util.SecurityUtil.escapeHtml(adminUser.getName()) %>
            </h1>
            <p class="page-subtitle" style="font-size:0.9rem; color:#64748b; margin-top:2px;">
                <% if (adminUser.isAdmin()) { %>
                    Central faculty governance across all LTCE clubs, event moderation, student attendee rosters, and leadership transitions.
                <% } else { %>
                    Official council portal for <strong><%= util.SecurityUtil.escapeHtml(adminUser.getClubName()) %></strong> &bull; <%= "ORGANIZER".equalsIgnoreCase(adminUser.getSlotType()) ? "Organizer" : (adminUser.isCoLead() ? "Co-Lead" : "President") %> (<%= util.SecurityUtil.escapeHtml(adminUser.getDepartment()) %>).
                <% } %>
            </p>
        </div>

        <div style="display:flex; gap:10px; flex-wrap:wrap; align-items:center;">
            <a href="<%= request.getContextPath() %>/admin/create-event" class="btn btn-primary" style="display:inline-flex; align-items:center; gap:6px; font-weight:700;">
                <svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5"><line x1="12" y1="5" x2="12" y2="19"></line><line x1="5" y1="12" x2="19" y2="12"></line></svg>
                <span>Create New Event</span>
            </a>
            <a href="<%= request.getContextPath() %>/admin/registrations" class="btn btn-secondary" style="display:inline-flex; align-items:center; gap:6px; font-weight:600;">
                <svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M17 21v-2a4 4 0 0 0-4-4H5a4 4 0 0 0-4 4v2"></path><circle cx="9" cy="7" r="4"></circle><path d="M23 21v-2a4 4 0 0 0-3-3.87"></path><path d="M16 3.13a4 4 0 0 1 0 7.75"></path></svg>
                <span>View Attendees</span>
            </a>
            <a href="<%= request.getContextPath() %>/admin/export-registrations" class="btn btn-outline" style="display:inline-flex; align-items:center; gap:6px; border-color:#cbd5e1; background:#fff; font-weight:600;" title="Export Attendee List as CSV">
                <svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M21 15v4a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2v-4"></path><polyline points="7 10 12 15 17 10"></polyline><line x1="12" y1="15" x2="12" y2="3"></line></svg>
                <span>Export CSV</span>
            </a>
        </div>
    </div>

    <!-- Feedback messages -->
    <% if ("created".equals(msg)) { %>
        <div class="alert alert-success">
            &#10003; <strong>Success:</strong> Event has been published and is now live across student dashboards!
        </div>
    <% } else if ("updated".equals(msg)) { %>
        <div class="alert alert-success">
            &#10003; <strong>Success:</strong> Event details were updated successfully.
        </div>
    <% } else if ("deleted".equals(msg)) { %>
        <div class="alert alert-info">
            Event has been removed from the directory.
        </div>
    <% } else if ("profile_claimed".equals(msg)) { %>
        <div class="alert alert-success">
            &#10003; <strong>Profile Verified:</strong> Your official president identity, contact details, and private credentials have been successfully updated!
        </div>
    <% } else if ("handover_submitted".equals(msg)) { %>
        <div class="alert alert-success">
            &#10003; <strong>Succession Application Submitted:</strong> Your leadership handover nomination has been submitted for Faculty Super Admin review and approval.
        </div>
    <% } else if ("handover_approved".equals(msg)) { %>
        <div class="alert alert-success">
            &#10003; <strong>Leadership Transition Authorized:</strong> The new club president credentials have been issued and active leadership transferred.
        </div>
    <% } else if ("handover_rejected".equals(msg)) { %>
        <div class="alert alert-warning">
            The leadership handover application has been rejected.
        </div>
    <% } else if ("direct_appoint_success".equals(msg)) { %>
        <div class="alert alert-success">
            &#10003; <strong>Direct Appointment Confirmed:</strong> New club leadership credentials have been successfully issued via Faculty Override.
        </div>
    <% } %>

    <% if (error != null) { %>
        <div class="alert alert-danger">
            <strong>Notice:</strong> <%= util.SecurityUtil.escapeHtml(error) %>
        </div>
    <% } %>

    <!-- 4 Overview Metric Cards -->
    <div class="admin-metrics-grid">
        <div class="metric-card">
            <div class="metric-icon-box blue">
                <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                    <rect x="3" y="4" width="18" height="18" rx="2" ry="2"></rect>
                    <line x1="16" y1="2" x2="16" y2="6"></line>
                    <line x1="8" y1="2" x2="8" y2="6"></line>
                    <line x1="3" y1="10" x2="21" y2="10"></line>
                </svg>
            </div>
            <div>
                <div class="metric-label">Total Events</div>
                <div class="metric-number"><%= (stats != null && stats.get("totalEvents") != null) ? stats.get("totalEvents") : 0 %></div>
            </div>
        </div>

        <div class="metric-card">
            <div class="metric-icon-box green">
                <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                    <circle cx="12" cy="12" r="10"></circle>
                    <polyline points="12 6 12 12 16 14"></polyline>
                </svg>
            </div>
            <div>
                <div class="metric-label">Upcoming Events</div>
                <div class="metric-number"><%= (stats != null && stats.get("upcomingEvents") != null) ? stats.get("upcomingEvents") : 0 %></div>
            </div>
        </div>

        <div class="metric-card">
            <div class="metric-icon-box amber">
                <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                    <path d="M17 21v-2a4 4 0 0 0-4-4H5a4 4 0 0 0-4 4v2"></path>
                    <circle cx="9" cy="7" r="4"></circle>
                    <path d="M23 21v-2a4 4 0 0 0-3-3.87"></path>
                    <path d="M16 3.13a4 4 0 0 1 0 7.75"></path>
                </svg>
            </div>
            <div>
                <div class="metric-label">Total Registrations</div>
                <div class="metric-number"><%= (stats != null && stats.get("totalRegistrations") != null) ? stats.get("totalRegistrations") : 0 %></div>
            </div>
        </div>

        <div class="metric-card">
            <div class="metric-icon-box red">
                <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                    <path d="M22 11.08V12a10 10 0 1 1-5.93-9.14"></path>
                    <polyline points="22 4 12 14.01 9 11.01"></polyline>
                </svg>
            </div>
            <div>
                <div class="metric-label">Completed Events</div>
                <div class="metric-number"><%= (stats != null && stats.get("pastEvents") != null) ? stats.get("pastEvents") : 0 %></div>
            </div>
        </div>
    </div>

    <!-- ========================================================================================= -->
    <!-- SUPER ADMIN ONLY: Leadership Succession Approvals & Direct Appointment Override -->
    <!-- ========================================================================================= -->
    <% if (adminUser.isAdmin()) { %>
        <div class="card" style="margin-bottom: 2rem; border-top: 4px solid #2563eb;">
            <div style="padding: 1.25rem 1.5rem; border-bottom: 1px solid var(--border-color); display:flex; justify-content:space-between; align-items:center; flex-wrap:wrap; gap:10px;">
                <div>
                    <h3 style="font-size: 1.15rem; font-weight: 800; color: var(--ltce-navy); margin:0;">
                        🏛️ Leadership Succession &amp; Faculty Approvals
                    </h3>
                    <p style="font-size:0.8rem; color:var(--text-muted); margin:2px 0 0;">
                        Review outgoing student nominations for club presidencies, authorize tenures, or exercise direct faculty appointment.
                    </p>
                </div>
                <button type="button" class="btn btn-outline btn-sm" onclick="toggleDirectAppointModal()" style="font-size:0.8rem; font-weight:700;">
                    + Direct Appoint Lead (Faculty Override)
                </button>
            </div>

            <!-- Direct Appointment Collapsible Panel -->
            <div id="directAppointPanel" style="display:none; padding: 1.25rem 1.5rem; background: #f8fafc; border-bottom: 1px solid var(--border-color);">
                <div style="margin-bottom:1rem;">
                    <strong style="color:var(--ltce-navy); font-size:0.95rem;">⚡ Direct Lead Appointment (Faculty Override)</strong>
                    <p style="font-size:0.8rem; color:var(--text-muted); margin:2px 0 0;">
                        Use this if an outgoing student lead graduated or is unavailable to initiate digital handover.
                    </p>
                </div>
                <form action="<%= request.getContextPath() %>/admin/handover" method="POST">
                    <input type="hidden" name="csrfToken" value="<%= util.SecurityUtil.getOrCreateCsrfToken(session) %>">
                    <input type="hidden" name="action" value="direct_appoint">

                    <div style="display:grid; grid-template-columns: repeat(auto-fit, minmax(200px, 1fr)); gap:12px; margin-bottom:12px;">
                        <div>
                            <label class="form-label" style="font-size:0.775rem;">Club Chapter</label>
                            <select name="club_name" class="form-control" required style="font-size:0.85rem;">
                                <option value="GDG on Campus LTCE">GDG on Campus LTCE</option>
                                <option value="AIMSA">AIMSA (CSE AI &amp; ML)</option>
                                <option value="CESA">CESA Computer Engg</option>
                                <option value="DSSA">DSSA (Data Science)</option>
                                <option value="CSI">CSI Student Chapter</option>
                                <option value="GFG Chapter">GFG Student Chapter</option>
                                <option value="E-CELL">E-CELL LTCE</option>
                                <option value="Technical Vidya">Technical Vidya</option>
                                <option value="The English Club">The English Club</option>
                                <option value="IIC">IIC LTCE (Innovation Council)</option>
                                <option value="T&P Cell">T&amp;P Cell (Placement Wing)</option>
                            </select>
                        </div>
                        <div>
                            <label class="form-label" style="font-size:0.775rem;">Slot Type</label>
                            <select name="slot_type" class="form-control" required style="font-size:0.85rem;">
                                <option value="LEAD">Main Lead / President (Slot 1)</option>
                                <option value="CO_LEAD">Co-Lead / Vice President (Slot 2)</option>
                            </select>
                        </div>
                        <div>
                            <label class="form-label" style="font-size:0.775rem;">Nominee Legal Name</label>
                            <input type="text" name="name" class="form-control" placeholder="Student Full Name" required style="font-size:0.85rem;">
                        </div>
                        <div>
                            <label class="form-label" style="font-size:0.775rem;">College Email</label>
                            <input type="email" name="email" class="form-control" placeholder="student@ltce.in" required style="font-size:0.85rem;">
                        </div>
                    </div>

                    <div style="display:grid; grid-template-columns: repeat(auto-fit, minmax(180px, 1fr)); gap:12px; margin-bottom:12px;">
                        <div>
                            <label class="form-label" style="font-size:0.775rem;">10-Digit Phone</label>
                            <input type="tel" name="phone" class="form-control" placeholder="Mobile Number" pattern="[0-9]{10}" style="font-size:0.85rem;">
                        </div>
                        <div>
                            <label class="form-label" style="font-size:0.775rem;">PRN / Roll No.</label>
                            <input type="text" name="prn" class="form-control" placeholder="e.g. 2022016400..." style="font-size:0.85rem;">
                        </div>
                        <div>
                            <label class="form-label" style="font-size:0.775rem;">Department</label>
                            <input type="text" name="department" class="form-control" placeholder="e.g. Computer Engineering" value="Computer Engineering" style="font-size:0.85rem;">
                        </div>
                        <div>
                            <label class="form-label" style="font-size:0.775rem;">Academic Year</label>
                            <input type="text" name="academic_year" class="form-control" placeholder="e.g. TE - 3rd Year" value="TE - 3rd Year" style="font-size:0.85rem;">
                        </div>
                    </div>

                    <div style="display:flex; justify-content:flex-end; gap:8px;">
                        <button type="button" class="btn btn-outline btn-sm" onclick="toggleDirectAppointModal()">Cancel</button>
                        <button type="submit" class="btn btn-primary btn-sm" style="font-weight:700;">Issue Official Appointment</button>
                    </div>
                </form>
            </div>

            <!-- Pending Handovers Table -->
            <div class="table-responsive">
                <table class="admin-table">
                    <thead>
                        <tr>
                            <th>Club Chapter</th>
                            <th>Slot</th>
                            <th>Outgoing Lead</th>
                            <th>Nominated Successor</th>
                            <th>Contact &amp; PRN</th>
                            <th>Nominated At</th>
                            <th style="text-align:right;">Faculty Action</th>
                        </tr>
                    </thead>
                    <tbody>
                        <% if (pendingHandovers != null && !pendingHandovers.isEmpty()) { 
                            for (LeadershipHandover h : pendingHandovers) { 
                        %>
                            <tr>
                                <td><strong style="color:var(--ltce-navy);"><%= util.SecurityUtil.escapeHtml(h.getClubName()) %></strong></td>
                                <td><span class="role-tag" style="background:#eff6ff; color:#1e40af; font-size:0.7rem;"><%= h.getSlotType() %></span></td>
                                <td style="font-size:0.85rem; color:#475569;"><%= util.SecurityUtil.escapeHtml(h.getOutgoingUserName() != null ? h.getOutgoingUserName() : "System Pre-seed") %></td>
                                <td>
                                    <strong style="color:var(--ltce-blue);"><%= util.SecurityUtil.escapeHtml(h.getSuccessorName()) %></strong>
                                    <div style="font-size:0.775rem; color:#64748b;"><%= util.SecurityUtil.escapeHtml(h.getSuccessorEmail()) %></div>
                                </td>
                                <td style="font-size:0.8rem; color:#475569;">
                                    PRN: <strong><%= util.SecurityUtil.escapeHtml(h.getSuccessorPrn()) %></strong><br>
                                    Tel: <%= util.SecurityUtil.escapeHtml(h.getSuccessorPhone()) %>
                                </td>
                                <td style="font-size:0.8rem; color:#64748b;"><%= h.getFormattedRequestedAt() %></td>
                                <td style="text-align:right;">
                                    <div style="display:inline-flex; gap:6px;">
                                        <form action="<%= request.getContextPath() %>/admin/handover" method="POST" style="margin:0;">
                                            <input type="hidden" name="csrfToken" value="<%= util.SecurityUtil.getOrCreateCsrfToken(session) %>">
                                            <input type="hidden" name="action" value="approve_handover">
                                            <input type="hidden" name="id" value="<%= h.getId() %>">
                                            <button type="submit" class="btn btn-primary btn-xs" style="background:#16a34a; border-color:#15803d; font-weight:700;">
                                                &#10003; Approve
                                            </button>
                                        </form>
                                        <form action="<%= request.getContextPath() %>/admin/handover" method="POST" style="margin:0;" onsubmit="return confirm('Reject this handover request?');">
                                            <input type="hidden" name="csrfToken" value="<%= util.SecurityUtil.getOrCreateCsrfToken(session) %>">
                                            <input type="hidden" name="action" value="reject_handover">
                                            <input type="hidden" name="id" value="<%= h.getId() %>">
                                            <button type="submit" class="btn btn-danger btn-xs" style="background:#fee2e2; color:#b91c1c; border-color:#fecaca;">
                                                &times; Reject
                                            </button>
                                        </form>
                                    </div>
                                </td>
                            </tr>
                        <%  } 
                           } else { %>
                            <tr>
                                <td colspan="7" style="text-align:center; padding:1.75rem; color:var(--text-muted); font-size:0.875rem;">
                                    No pending handover nominations. All active club tenures are verified.
                                </td>
                            </tr>
                        <% } %>
                    </tbody>
                </table>
            </div>
        </div>

        <!-- Super Admin Security Audit Trail Collapsible Card -->
        <div class="card" style="margin-bottom: 2rem;">
            <div style="padding: 1.15rem 1.5rem; border-bottom: 1px solid var(--border-color); display:flex; justify-content:space-between; align-items:center;">
                <div>
                    <h3 style="font-size: 1.1rem; font-weight: 700; color: var(--ltce-navy); margin:0;">
                        🔒 Institutional Compliance &amp; Security Audit Trail
                    </h3>
                    <p style="font-size:0.775rem; color:var(--text-muted); margin:2px 0 0;">
                        Immutable audit logs for password resets, identity claims, role transitions, and event moderation.
                    </p>
                </div>
                <span class="role-tag" style="background:#f1f5f9; color:#475569; font-size:0.7rem;">Live Logging</span>
            </div>

            <div class="table-responsive">
                <table class="admin-table">
                    <thead>
                        <tr>
                            <th style="min-width:140px;">Timestamp</th>
                            <th style="min-width:140px;">Initiating User</th>
                            <th style="min-width:180px;">Action</th>
                            <th>Details</th>
                            <th style="min-width:120px;">IP Address</th>
                        </tr>
                    </thead>
                    <tbody>
                        <% if (recentAuditLogs != null && !recentAuditLogs.isEmpty()) { 
                            for (AuditLog log : recentAuditLogs) { 
                        %>
                            <tr>
                                <td style="font-size:0.8rem; color:#64748b;"><%= log.getFormattedTimestamp() %></td>
                                <td style="font-size:0.825rem;">
                                    <strong><%= util.SecurityUtil.escapeHtml(log.getUserName()) %></strong>
                                    <span style="font-size:0.7rem; color:#94a3b8;">(<%= log.getUserRole() %>)</span>
                                </td>
                                <td>
                                    <span class="role-tag" style="font-size:0.7rem; background:#f8fafc; border:1px solid #cbd5e1; color:#334155;">
                                        <%= util.SecurityUtil.escapeHtml(log.getAction()) %>
                                    </span>
                                </td>
                                <td style="font-size:0.825rem; color:#334155;"><%= util.SecurityUtil.escapeHtml(log.getDetails()) %></td>
                                <td style="font-size:0.775rem; font-family:monospace; color:#64748b;"><%= util.SecurityUtil.escapeHtml(log.getIpAddress()) %></td>
                            </tr>
                        <%  } 
                           } else { %>
                            <tr>
                                <td colspan="5" style="text-align:center; padding:1.5rem; color:var(--text-muted);">
                                    Audit logging initialized. System operations are actively tracked.
                                </td>
                            </tr>
                        <% } %>
                    </tbody>
                </table>
            </div>
        </div>
    <% } %>

    <!-- Managed Events Table -->
    <div class="card" style="margin-bottom: 2rem; overflow:hidden;">
        <div style="padding: 1.25rem 1.5rem; border-bottom: 1px solid var(--border-color); display:flex; justify-content:space-between; align-items:center;">
            <h3 style="font-size: 1.15rem; font-weight: 700; color: var(--secondary);">
                <%= adminUser.isAdmin() ? "All Platform Events Directory" : ("Events Managed by " + adminUser.getClubName()) %>
            </h3>
            <span style="font-size:0.85rem; color:var(--text-muted);"><%= events != null ? events.size() : 0 %> Events Listed</span>
        </div>

        <div class="table-responsive">
            <table class="admin-table">
                <thead>
                    <tr>
                        <th style="min-width: 200px;">Event Title</th>
                        <th>Category</th>
                        <th>Department</th>
                        <th style="min-width: 110px;">Date &amp; Time</th>
                        <th>Venue</th>
                        <th>Status</th>
                        <th style="min-width: 120px; text-align:right;">Actions</th>
                    </tr>
                </thead>
                <tbody>
                    <% if (events != null && !events.isEmpty()) { 
                        for (Event e : events) { 
                    %>
                        <tr>
                            <td>
                                <a href="<%= request.getContextPath() %>/event-details?id=<%= e.getId() %>" style="font-weight: 700; color: var(--ltce-blue-dark); text-decoration:none;">
                                    <%= util.SecurityUtil.escapeHtml(e.getTitle()) %>
                                </a>
                                <div style="font-size:0.75rem; color:#64748b; margin-top:2px;">
                                    Org: <%= util.SecurityUtil.escapeHtml(e.getOrganizerName()) %>
                                </div>
                            </td>
                            <td><span class="role-tag" style="background:#eff6ff; color:#1e40af; font-size:0.75rem;"><%= util.SecurityUtil.escapeHtml(e.getCategory()) %></span></td>
                            <td style="font-size:0.825rem; color:#475569;"><%= util.SecurityUtil.escapeHtml(e.getDepartment()) %></td>
                            <td style="font-size:0.825rem;">
                                <strong><%= e.getFormattedDate() %></strong>
                                <div style="font-size:0.75rem; color:#64748b;"><%= util.SecurityUtil.escapeHtml(e.getStartTime()) %></div>
                            </td>
                            <td style="font-size:0.825rem; color:#475569;"><%= util.SecurityUtil.escapeHtml(e.getVenue()) %></td>
                            <td>
                                <% if ("Published".equalsIgnoreCase(e.getStatus())) { %>
                                    <span class="seat-status-pill open" style="font-size:0.725rem;">Published</span>
                                <% } else if ("Draft".equalsIgnoreCase(e.getStatus())) { %>
                                    <span class="seat-status-pill closed" style="font-size:0.725rem; background:#f1f5f9; color:#475569;">Draft</span>
                                <% } else { %>
                                    <span class="seat-status-pill closed" style="font-size:0.725rem;"><%= util.SecurityUtil.escapeHtml(e.getStatus()) %></span>
                                <% } %>
                            </td>
                            <td style="text-align:right;">
                                <div style="display:inline-flex; gap:6px;">
                                    <a href="<%= request.getContextPath() %>/admin/edit-event?id=<%= e.getId() %>" class="btn btn-outline btn-xs" style="padding: 4px 8px;" title="Edit">
                                        &#9998; Edit
                                    </a>
                                    <form action="<%= request.getContextPath() %>/admin/delete-event" method="POST" onsubmit="return confirm('Are you sure you want to delete this event?');" style="display:inline; margin:0;">
                                        <input type="hidden" name="csrfToken" value="<%= util.SecurityUtil.getOrCreateCsrfToken(session) %>">
                                        <input type="hidden" name="id" value="<%= e.getId() %>">
                                        <button type="submit" class="btn btn-danger btn-xs" style="background:#fee2e2; color:#b91c1c; border-color:#fecaca;" title="Delete">
                                            &times;
                                        </button>
                                    </form>
                                </div>
                            </td>
                        </tr>
                    <%  } 
                       } else { %>
                        <tr>
                            <td colspan="7" style="text-align: center; padding: 2.5rem; color: var(--text-muted);">
                                No events found. Create your first event!
                            </td>
                        </tr>
                    <% } %>
                </tbody>
            </table>
        </div>
    </div>

    <!-- Recent Student Registrations Feed -->
    <div class="card" style="overflow:hidden;">
        <div style="padding: 1.25rem 1.5rem; border-bottom: 1px solid var(--border-color); display:flex; justify-content:space-between; align-items:center;">
            <h3 style="font-size: 1.15rem; font-weight: 700; color: var(--secondary);">Recent Registrations</h3>
            <a href="<%= request.getContextPath() %>/admin/registrations" style="font-size:0.85rem; font-weight:600;">View Attendee Directory &rarr;</a>
        </div>

        <div class="table-responsive">
            <table class="admin-table">
                <thead>
                    <tr>
                        <th style="min-width: 150px;">Student Name</th>
                        <th style="min-width: 180px;">College Email</th>
                        <th style="min-width: 180px;">Department &amp; Year</th>
                        <th style="min-width: 200px;">Event</th>
                        <th style="min-width: 140px;">Registered At</th>
                        <th>Status</th>
                    </tr>
                </thead>
                <tbody>
                    <% if (recentRegs != null && !recentRegs.isEmpty()) { 
                        for (Registration reg : recentRegs) { 
                    %>
                        <tr>
                            <td><strong style="color:var(--ltce-navy);"><%= util.SecurityUtil.escapeHtml(reg.getUserName()) %></strong></td>
                            <td style="color:#64748b; font-size:0.825rem;"><%= util.SecurityUtil.escapeHtml(reg.getUserEmail()) %></td>
                            <td style="color:#475569; font-size:0.825rem;"><%= util.SecurityUtil.escapeHtml(reg.getUserDepartment()) %> (<%= util.SecurityUtil.escapeHtml(reg.getUserYear()) %>)</td>
                            <td>
                                <a href="<%= request.getContextPath() %>/event-details?id=<%= reg.getEventId() %>" style="font-weight:600; color:var(--primary); font-size:0.875rem;">
                                    <%= util.SecurityUtil.escapeHtml(reg.getEventTitle()) %>
                                </a>
                            </td>
                            <td style="font-size:0.8rem; color:#64748b;"><%= reg.getFormattedRegisteredAt() %></td>
                            <td>
                                <span class="seat-status-pill open" style="font-size:0.725rem;">&#10003; <%= util.SecurityUtil.escapeHtml(reg.getStatus()) %></span>
                            </td>
                        </tr>
                    <%  } 
                       } else { %>
                        <tr>
                            <td colspan="6" style="text-align: center; padding: 2.5rem; color: var(--text-muted);">
                                No student registrations recorded yet.
                            </td>
                        </tr>
                    <% } %>
                </tbody>
            </table>
        </div>
    </div>

    <!-- ========================================================================================= -->
    <!-- CLUB PRESIDENT ONLY: Handover & Succession Nomination Card (End-of-Term Priority) -->
    <!-- ========================================================================================= -->
    <% if (adminUser.isClubPresident()) { %>
        <div class="card" style="margin-top: 2rem; margin-bottom: 2rem; border: 1px solid #e2e8f0; background: #f8fafc; border-radius: 10px; padding: 1.25rem 1.5rem;">
            <div style="display:flex; justify-content:space-between; align-items:center; flex-wrap:wrap; gap:12px;">
                <div>
                    <div style="display:flex; align-items:center; gap:6px;">
                        <span style="font-size:0.72rem; font-weight:700; color:#64748b; text-transform:uppercase; letter-spacing:0.04em;">End-of-Tenure Governance</span>
                    </div>
                    <h3 style="font-size: 1.05rem; font-weight: 700; color: var(--ltce-navy); margin:2px 0 0;">
                        🏛️ Leadership Succession &amp; Handover Nomination
                    </h3>
                    <p style="font-size: 0.8rem; color: var(--text-muted); margin: 3px 0 0; max-width:650px;">
                        Preparing to pass on the leadership baton for the next academic tenure? Nominate your eligible junior successor for official Super Admin (Faculty Coordinator) authorization.
                    </p>
                </div>
                <button type="button" class="btn btn-outline btn-sm" onclick="togglePresidentHandoverModal()" style="font-weight:600; font-size:0.8rem; background:#fff; border-color:#cbd5e1;">
                    Nominate Next Successor &rarr;
                </button>
            </div>

            <div id="presidentHandoverPanel" style="display:none; margin-top:1.25rem; padding-top:1.25rem; border-top:1px solid #e2e8f0;">
                <form action="<%= request.getContextPath() %>/admin/handover" method="POST">
                    <input type="hidden" name="csrfToken" value="<%= util.SecurityUtil.getOrCreateCsrfToken(session) %>">
                    <input type="hidden" name="action" value="initiate_handover">

                    <div style="display:grid; grid-template-columns: repeat(auto-fit, minmax(220px, 1fr)); gap:12px; margin-bottom:12px;">
                        <div>
                            <label class="form-label" style="font-size:0.775rem;">Successor Full Name</label>
                            <input type="text" name="successor_name" class="form-control" placeholder="Candidate's Name" required style="font-size:0.85rem;">
                        </div>
                        <div>
                            <label class="form-label" style="font-size:0.775rem;">Successor College Email</label>
                            <input type="email" name="successor_email" class="form-control" placeholder="candidate@ltce.in" required style="font-size:0.85rem;">
                        </div>
                        <div>
                            <label class="form-label" style="font-size:0.775rem;">10-Digit Mobile Number</label>
                            <input type="tel" name="successor_phone" class="form-control" placeholder="Mobile Number" pattern="[0-9]{10}" required style="font-size:0.85rem;">
                        </div>
                        <div>
                            <label class="form-label" style="font-size:0.775rem;">College PRN / Roll No.</label>
                            <input type="text" name="successor_prn" class="form-control" placeholder="e.g. 2023016400..." required style="font-size:0.85rem;">
                        </div>
                    </div>

                    <div style="display:grid; grid-template-columns: 1fr 1fr 2fr; gap:12px; margin-bottom:12px;">
                        <div>
                            <label class="form-label" style="font-size:0.775rem;">Department</label>
                            <input type="text" name="department" class="form-control" value="<%= adminUser.getDepartment() %>" required style="font-size:0.85rem;">
                        </div>
                        <div>
                            <label class="form-label" style="font-size:0.775rem;">Academic Year</label>
                            <input type="text" name="academic_year" class="form-control" value="TE - 3rd Year" required style="font-size:0.85rem;">
                        </div>
                        <div>
                            <label class="form-label" style="font-size:0.775rem;">Brief Handover Note for Faculty</label>
                            <input type="text" name="notes" class="form-control" placeholder="e.g. Recommended for upcoming 2026-27 council" style="font-size:0.85rem;">
                        </div>
                    </div>

                    <div style="display:flex; justify-content:flex-end; gap:8px;">
                        <button type="button" class="btn btn-outline btn-sm" onclick="togglePresidentHandoverModal()">Cancel</button>
                        <button type="submit" class="btn btn-primary btn-sm" style="font-weight:700;">Submit for Faculty Approval</button>
                    </div>
                </form>
            </div>
        </div>
    <% } %>

</div>

<script>
function toggleDirectAppointModal() {
    var p = document.getElementById('directAppointPanel');
    if (p) {
        p.style.display = (p.style.display === 'none' || p.style.display === '') ? 'block' : 'none';
    }
}

function togglePresidentHandoverModal() {
    var p = document.getElementById('presidentHandoverPanel');
    if (p) {
        p.style.display = (p.style.display === 'none' || p.style.display === '') ? 'block' : 'none';
    }
}
</script>

<jsp:include page="../includes/footer.jsp" />
