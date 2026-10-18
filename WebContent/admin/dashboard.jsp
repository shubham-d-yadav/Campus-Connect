<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="model.Event" %>
<%@ page import="model.Registration" %>
<%@ page import="model.User" %>
<%@ page import="model.LeadershipHandover" %>
<%@ page import="model.AuditLog" %>
<%@ page import="model.ClubProfile" %>
<%@ page import="dao.ClubDAO" %>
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
    List<User> facultyCoordinators = (List<User>) request.getAttribute("facultyCoordinators");
    if (facultyCoordinators == null && adminUser.isAdmin()) {
        facultyCoordinators = new dao.UserDAO().getAllFacultyCoordinators();
    }
    ClubProfile clubProfile = (ClubProfile) request.getAttribute("clubProfile");
    if (clubProfile == null && adminUser.isClubPresident()) {
        clubProfile = new ClubDAO().getClubProfile(adminUser.getClubName());
    }
    String clubLogo = adminUser.getClubLogo();
    String themeColor = adminUser.getClubThemeColor();
    String themeLightBg = adminUser.getClubThemeLightBg();
    String csrfToken = util.SecurityUtil.getOrCreateCsrfToken(session);
    String msg = request.getParameter("msg");
    String error = request.getParameter("error");
%>
<jsp:include page="../includes/header.jsp" />

<div class="container">

    <!-- Admin Top Banner / Club Council Portal Hero -->
    <div style="position:relative; overflow:hidden; background: <%= themeLightBg %>; border: 1px solid #e2e8f0; border-radius: 12px; padding: 1.5rem 1.75rem; margin-bottom: 2rem; box-shadow: 0 4px 16px rgba(0,0,0,0.03); display:flex; justify-content:space-between; align-items:center; flex-wrap:wrap; gap:1.25rem;">
        <div style="position: absolute; top:0; left:0; right:0; height: 5px; background: <%= adminUser.getClubThemeGradientBar() %>;"></div>
        <div style="display:flex; align-items:center; gap:1.25rem;">
            <% if (adminUser.isClubPresident()) { %>
                <img src="<%= request.getContextPath() %>/images/clubs/<%= clubLogo %>" alt="<%= util.SecurityUtil.escapeHtml(adminUser.getClubName()) %>" style="width: 58px; height: 58px; border-radius: 50%; object-fit: contain; border: 2.5px solid <%= themeColor %>; background: #fff; padding: 4px; box-shadow: 0 4px 12px rgba(0,0,0,0.1); flex-shrink: 0;">
            <% } else { %>
                <div style="width: 54px; height: 54px; border-radius: 50%; background: #eff6ff; border: 2px solid #1e3a8a; display: flex; align-items: center; justify-content: center; color: #1e3a8a; flex-shrink: 0;">
                    <svg width="26" height="26" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round"><path d="M12 22s8-4 8-10V5l-8-3-8 3v7c0 6 8 10 8 10z"></path></svg>
                </div>
            <% } %>
            <div>
                <div style="display:flex; align-items:center; gap:8px; flex-wrap:wrap;">
                    <span class="role-tag <%= adminUser.isAdmin() ? "admin" : "president" %>" style="font-weight:700; background: #fff; border: 1px solid <%= themeColor %>44; color: <%= themeColor %>;">
                        <%= adminUser.isAdmin() ? "Super Admin Governance" : (util.SecurityUtil.escapeHtml(adminUser.getClubName()) + " Official Council") %>
                    </span>
                    <span style="font-size:0.8rem; color:var(--text-muted);">&bull; Lokmanya Tilak College of Engineering</span>
                </div>
                <h1 class="page-title" style="margin-top:4px; font-size:1.85rem; font-weight:800; color:var(--ltce-navy); line-height:1.2;">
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
        </div>

        <div style="display:flex; gap:10px; flex-wrap:wrap; align-items:center;">
            <% if (adminUser.isClubPresident() || adminUser.isAdmin()) { %>
                <button type="button" class="btn btn-outline" onclick="openClubLinksModal('<%= adminUser.isAdmin() ? "GDG on Campus LTCE" : util.SecurityUtil.escapeHtml(adminUser.getClubName()) %>', '<%= adminUser.isAdmin() ? "GDG on Campus LTCE" : util.SecurityUtil.escapeHtml(adminUser.getClubName()) %>')" style="display:inline-flex; align-items:center; gap:6px; font-weight:700; border-color:<%= themeColor %>; color:<%= themeColor %>; background:#fff;" title="Edit Official Handles & Links">
                    <svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2"><path d="M11 4H4a2 2 0 0 0-2 2v14a2 2 0 0 0 2 2h14a2 2 0 0 0 2-2v-7"></path><path d="M18.5 2.5a2.121 2.121 0 0 1 3 3L12 15l-4 1 1-4 9.5-9.5z"></path></svg>
                    <span>Edit Club Handles</span>
                </button>
            <% } %>
            <a href="<%= request.getContextPath() %>/admin/create-event" class="btn btn-primary" style="display:inline-flex; align-items:center; gap:6px; font-weight:700; background:<%= themeColor %>; border-color:<%= themeColor %>;">
                <svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5"><line x1="12" y1="5" x2="12" y2="19"></line><line x1="5" y1="12" x2="19" y2="12"></line></svg>
                <span>Post New Event</span>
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
    <% if ("links_updated".equals(msg)) { %>
        <div class="alert alert-success">
            &#10003; <strong>Success:</strong> Official club social handles and web links updated successfully.
        </div>
    <% } %>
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
    <% } else if ("faculty_added".equals(msg)) { %>
        <div class="alert alert-success">
            &#10003; <strong>Faculty Coordinator Added:</strong> New Faculty Coordinator credentials have been registered with full administrative governance rights!
        </div>
    <% } else if ("faculty_removed".equals(msg)) { %>
        <div class="alert alert-info">
            Faculty Coordinator administrative privileges have been revoked.
        </div>
    <% } %>

    <% if ("invalid_faculty_data".equals(error)) { %>
        <div class="alert alert-danger">
            <strong>Error:</strong> Please provide a valid faculty legal name and valid college email address.
        </div>
    <% } else if ("faculty_create_failed".equals(error)) { %>
        <div class="alert alert-danger">
            <strong>Error:</strong> Failed to save faculty coordinator credentials to the database.
        </div>
    <% } else if ("faculty_remove_failed".equals(error)) { %>
        <div class="alert alert-danger">
            <strong>Notice:</strong> Cannot remove the primary system Super Admin or yourself.
        </div>
    <% } else if (error != null) { %>
        <div class="alert alert-danger">
            <strong>Notice:</strong> <%= util.SecurityUtil.escapeHtml(error) %>
        </div>
    <% } %>

    <style>
        .admin-metrics-grid .metric-card {
            transition: transform 0.22s cubic-bezier(0.16, 1, 0.3, 1), box-shadow 0.22s cubic-bezier(0.16, 1, 0.3, 1), border-color 0.22s ease;
            cursor: default;
            position: relative;
            overflow: hidden;
            border-radius: 12px;
        }
        .admin-metrics-grid .metric-card:hover {
            transform: translateY(-3px);
            box-shadow: 0 10px 24px rgba(0, 0, 0, 0.08), 0 2px 6px rgba(0, 0, 0, 0.04);
            border-color: #cbd5e1;
        }
        .admin-metrics-grid .metric-card:hover .metric-icon-box {
            transform: scale(1.08);
        }
        .metric-icon-box {
            transition: transform 0.22s cubic-bezier(0.16, 1, 0.3, 1);
        }
        .metric-icon-box.red {
            background: #fee2e2;
            color: #dc2626;
        }
        .live-pulse-dot {
            display: inline-block;
            width: 7px;
            height: 7px;
            border-radius: 50%;
            background: #16a34a;
            box-shadow: 0 0 0 0 rgba(22, 163, 74, 0.7);
            animation: pulseDot 2s infinite cubic-bezier(0.66, 0, 0, 1);
            flex-shrink: 0;
        }
        @keyframes pulseDot {
            0% { transform: scale(0.95); box-shadow: 0 0 0 0 rgba(22, 163, 74, 0.7); }
            70% { transform: scale(1); box-shadow: 0 0 0 6px rgba(22, 163, 74, 0); }
            100% { transform: scale(0.95); box-shadow: 0 0 0 0 rgba(22, 163, 74, 0); }
        }
        .admin-table tbody tr {
            transition: background-color 0.15s ease;
        }
        .admin-table tbody tr:hover {
            background-color: #f8fafc;
        }
    </style>

    <!-- 4 Overview Metric Cards (Interactive, Live Pulse, Micro-interactions) -->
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
                <div style="font-size:0.72rem; color:#64748b; font-weight:600; margin-top:2px;">Published on Campus</div>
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
                <div style="font-size:0.72rem; color:#16a34a; font-weight:700; margin-top:2px; display:flex; align-items:center; gap:5px;"><span class="live-pulse-dot"></span> Live &amp; Accepting</div>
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
                <div style="font-size:0.72rem; color:#d97706; font-weight:600; margin-top:2px;">Confirmed Passes</div>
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
                <div style="font-size:0.72rem; color:#64748b; font-weight:600; margin-top:2px;">Concluded Sessions</div>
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
                    <h3 style="font-size: 1.15rem; font-weight: 800; color: var(--ltce-navy); margin:0; display:flex; align-items:center; gap:8px;">
                        <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="#2563eb" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M3 21h18M3 10h18M5 10v11M19 10v11M9 10v11M15 10v11M12 2l10 5H2l10-5z"></path></svg>
                        <span>Leadership Succession &amp; Faculty Approvals</span>
                    </h3>
                    <p style="font-size:0.8rem; color:var(--text-muted); margin:2px 0 0;">
                        Review outgoing student nominations for club presidencies, authorize tenures, or exercise direct faculty appointment.
                    </p>
                </div>
                <div style="display:flex; gap:8px; flex-wrap:wrap; align-items:center;">
                    <button type="button" class="btn btn-outline btn-sm" onclick="toggleAddFacultyModal()" style="font-size:0.8rem; font-weight:700; border-color:#16a34a; color:#15803d; background:#f0fdf4; display:inline-flex; align-items:center; gap:5px;">
                        <svg width="13" height="13" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5"><line x1="12" y1="5" x2="12" y2="19"></line><line x1="5" y1="12" x2="19" y2="12"></line></svg>
                        <span>+ Add Faculty Coordinator</span>
                    </button>
                    <button type="button" class="btn btn-outline btn-sm" onclick="toggleDirectAppointModal()" style="font-size:0.8rem; font-weight:700;">
                        + Direct Appoint Lead (Faculty Override)
                    </button>
                </div>
            </div>

            <!-- Add Faculty Coordinator Collapsible Panel -->
            <div id="addFacultyPanel" style="display:none; padding: 1.25rem 1.5rem; background: #f0fdf4; border-bottom: 1px solid var(--border-color);">
                <div style="margin-bottom:1rem;">
                    <strong style="color:#166534; font-size:0.95rem; display:inline-flex; align-items:center; gap:6px;">
                        <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="#16a34a" stroke-width="2.5"><path d="M16 21v-2a4 4 0 0 0-4-4H5a4 4 0 0 0-4 4v2"></path><circle cx="9" cy="7" r="4"></circle><line x1="20" y1="8" x2="20" y2="14"></line><line x1="23" y1="11" x2="17" y2="11"></line></svg>
                        <span>Appoint / Register New Faculty Coordinator</span>
                    </strong>
                    <p style="font-size:0.8rem; color:#4b7256; margin:2px 0 0;">
                        Grant institutional moderation and event authorization rights to a faculty member or departmental incharge.
                    </p>
                </div>
                <form action="<%= request.getContextPath() %>/admin/add-faculty" method="POST">
                    <input type="hidden" name="csrfToken" value="<%= util.SecurityUtil.getOrCreateCsrfToken(session) %>">

                    <div style="display:grid; grid-template-columns: repeat(auto-fit, minmax(200px, 1fr)); gap:12px; margin-bottom:12px;">
                        <div>
                            <label class="form-label" style="font-size:0.775rem;">Faculty Full Name</label>
                            <input type="text" name="name" class="form-control" placeholder="e.g. Dr. Snehal Junnarkar" required style="font-size:0.85rem;">
                        </div>
                        <div>
                            <label class="form-label" style="font-size:0.775rem;">Official College Email</label>
                            <input type="email" name="email" class="form-control" placeholder="faculty@ltce.in" required style="font-size:0.85rem;">
                        </div>
                        <div>
                            <label class="form-label" style="font-size:0.775rem;">Department / Wing</label>
                            <select name="department" class="form-control" required style="font-size:0.85rem;">
                                <option value="Computer Engineering">Computer Engineering</option>
                                <option value="CSE (AI &amp; ML)">CSE (AI &amp; ML)</option>
                                <option value="CSE (Data Science)">CSE (Data Science)</option>
                                <option value="Mechanical Engineering">Mechanical Engineering</option>
                                <option value="Electrical Engineering">Electrical Engineering</option>
                                <option value="Electronics &amp; Telecom (EXTC)">Electronics &amp; Telecom (EXTC)</option>
                                <option value="Institution Innovation Council (IIC)">Institution Innovation Council (IIC)</option>
                                <option value="Training &amp; Placement Cell">Training &amp; Placement Cell</option>
                                <option value="Applied Science &amp; Humanities">Applied Science &amp; Humanities</option>
                                <option value="Faculty Administration">Faculty Administration</option>
                            </select>
                        </div>
                        <div>
                            <label class="form-label" style="font-size:0.775rem;">Designation / Title</label>
                            <input type="text" name="designation" class="form-control" placeholder="e.g. Faculty Coordinator / HOD / Professor" value="Faculty Coordinator" required style="font-size:0.85rem;">
                        </div>
                    </div>

                    <div style="display:grid; grid-template-columns: repeat(auto-fit, minmax(180px, 1fr)); gap:12px; margin-bottom:12px;">
                        <div>
                            <label class="form-label" style="font-size:0.775rem;">Associated Club (Scope)</label>
                            <select name="club_name" class="form-control" style="font-size:0.85rem;">
                                <option value="ALL">Central College Governance (All Clubs)</option>
                                <option value="CESA">CESA Computer Engg</option>
                                <option value="AIMSA">AIMSA (CSE AI &amp; ML)</option>
                                <option value="GDG on Campus LTCE">GDG on Campus LTCE</option>
                                <option value="DSSA">DSSA (Data Science)</option>
                                <option value="CSI">CSI Student Chapter</option>
                                <option value="GFG Chapter">GFG Student Chapter</option>
                                <option value="E-CELL">E-CELL LTCE</option>
                                <option value="Technical Vidya">Technical Vidya</option>
                                <option value="The English Club">The English Club</option>
                                <option value="IIC">IIC LTCE (Innovation Council)</option>
                                <option value="T&P Cell">T&amp;P Cell (Placement Wing)</option>
                                <option value="AWS Cloud Club">AWS Cloud Club LTCE</option>
                            </select>
                        </div>
                        <div>
                            <label class="form-label" style="font-size:0.775rem;">10-Digit Mobile (Optional)</label>
                            <input type="tel" name="phone" class="form-control" placeholder="Mobile Number" pattern="[0-9]{10}" style="font-size:0.85rem;">
                        </div>
                        <div>
                            <label class="form-label" style="font-size:0.775rem;">Initial Password</label>
                            <input type="text" name="password" class="form-control" placeholder="Default: Welcome@LTCE2026" value="Welcome@LTCE2026" style="font-size:0.85rem;">
                        </div>
                    </div>

                    <div style="display:flex; justify-content:flex-end; gap:8px;">
                        <button type="button" class="btn btn-outline btn-sm" onclick="toggleAddFacultyModal()">Cancel</button>
                        <button type="submit" class="btn btn-primary btn-sm" style="font-weight:700; background:#16a34a; border-color:#16a34a;">+ Register Faculty Coordinator</button>
                    </div>
                </form>
            </div>

            <!-- Direct Appointment Collapsible Panel -->
            <div id="directAppointPanel" style="display:none; padding: 1.25rem 1.5rem; background: #f8fafc; border-bottom: 1px solid var(--border-color);">
                <div style="margin-bottom:1rem;">
                    <strong style="color:var(--ltce-navy); font-size:0.95rem; display:inline-flex; align-items:center; gap:6px;">
                        <svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="#2563eb" stroke-width="2.5"><polygon points="13 2 3 14 12 14 11 22 21 10 12 10 13 2"></polygon></svg>
                        <span>Direct Lead Appointment (Faculty Override)</span>
                    </strong>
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

        <!-- Faculty Coordinators & Academic Mentors Council -->
        <div class="card" style="margin-bottom: 2rem; border-top: 4px solid #16a34a;">
            <div style="padding: 1.25rem 1.5rem; border-bottom: 1px solid var(--border-color); display:flex; justify-content:space-between; align-items:center; flex-wrap:wrap; gap:10px;">
                <div>
                    <h3 style="font-size: 1.15rem; font-weight: 800; color: var(--ltce-navy); margin:0; display:flex; align-items:center; gap:8px;">
                        <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="#16a34a" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M17 21v-2a4 4 0 0 0-4-4H5a4 4 0 0 0-4 4v2"></path><circle cx="9" cy="7" r="4"></circle><path d="M23 21v-2a4 4 0 0 0-3-3.87"></path><path d="M16 3.13a4 4 0 0 1 0 7.75"></path></svg>
                        <span>Faculty Coordinators &amp; Academic Mentors</span>
                    </h3>
                    <p style="font-size:0.8rem; color:var(--text-muted); margin:2px 0 0;">
                        Authorized professors and departmental mentors holding central administrative governance and event moderation rights.
                    </p>
                </div>
                <button type="button" class="btn btn-outline btn-sm" onclick="toggleAddFacultyModal()" style="font-size:0.8rem; font-weight:700; border-color:#16a34a; color:#15803d; background:#f0fdf4;">
                    + Appoint Faculty Coordinator
                </button>
            </div>

            <div class="table-responsive">
                <table class="admin-table">
                    <thead>
                        <tr>
                            <th style="min-width:160px;">Faculty Name</th>
                            <th style="min-width:180px;">Official Email</th>
                            <th style="min-width:180px;">Department</th>
                            <th style="min-width:160px;">Designation</th>
                            <th style="min-width:160px;">Governance Scope</th>
                            <th>Status</th>
                            <th style="text-align:right;">Actions</th>
                        </tr>
                    </thead>
                    <tbody>
                        <% if (facultyCoordinators != null && !facultyCoordinators.isEmpty()) { 
                            for (User fc : facultyCoordinators) { 
                                boolean isRootAdmin = "admin@campusconnect.com".equalsIgnoreCase(fc.getEmail());
                                boolean isSelf = fc.getId() == adminUser.getId();
                        %>
                            <tr>
                                <td>
                                    <div style="display:flex; align-items:center; gap:8px;">
                                        <div style="width:32px; height:32px; border-radius:50%; background:#f0fdf4; border:1.5px solid #86efac; color:#16a34a; display:flex; align-items:center; justify-content:center; font-weight:700; font-size:0.85rem; flex-shrink:0;">
                                            <%= fc.getName().substring(0, 1).toUpperCase() %>
                                        </div>
                                        <div>
                                            <strong style="color:var(--ltce-navy); font-size:0.9rem;"><%= util.SecurityUtil.escapeHtml(fc.getName()) %></strong>
                                            <% if (isRootAdmin) { %>
                                                <span style="font-size:0.65rem; background:#eff6ff; color:#1d4ed8; font-weight:700; padding:1px 6px; border-radius:4px; margin-left:4px;">Primary Super Admin</span>
                                            <% } else if (isSelf) { %>
                                                <span style="font-size:0.65rem; background:#fef3c7; color:#b45309; font-weight:700; padding:1px 6px; border-radius:4px; margin-left:4px;">You</span>
                                            <% } %>
                                        </div>
                                    </div>
                                </td>
                                <td style="font-size:0.825rem; color:#475569;">
                                    <%= util.SecurityUtil.escapeHtml(fc.getEmail()) %>
                                    <% if (fc.getPhone() != null && !fc.getPhone().trim().isEmpty()) { %>
                                        <div style="font-size:0.72rem; color:#94a3b8;"><%= util.SecurityUtil.escapeHtml(fc.getPhone()) %></div>
                                    <% } %>
                                </td>
                                <td style="font-size:0.825rem; color:#334155; font-weight:600;"><%= util.SecurityUtil.escapeHtml(fc.getDepartment() != null ? fc.getDepartment() : "General Administration") %></td>
                                <td style="font-size:0.825rem; color:#475569;"><%= util.SecurityUtil.escapeHtml(fc.getAcademicYear() != null ? fc.getAcademicYear() : "Faculty Coordinator") %></td>
                                <td>
                                    <% if (fc.getClubName() != null && !fc.getClubName().trim().isEmpty()) { %>
                                        <span class="role-tag" style="background:#f1f5f9; color:#0f172a; font-weight:700; font-size:0.72rem;">
                                            <%= util.SecurityUtil.escapeHtml(fc.getClubName()) %>
                                        </span>
                                    <% } else { %>
                                        <span class="role-tag" style="background:#eff6ff; color:#1d4ed8; font-weight:700; font-size:0.72rem;">
                                            Central College-Wide
                                        </span>
                                    <% } %>
                                </td>
                                <td>
                                    <span class="seat-status-pill open" style="font-size:0.72rem;">
                                        &#10003; Active Admin
                                    </span>
                                </td>
                                <td style="text-align:right;">
                                    <% if (!isRootAdmin && !isSelf) { %>
                                        <form action="<%= request.getContextPath() %>/admin/delete-faculty" method="POST" style="margin:0; display:inline;" onsubmit="return confirm('Revoke Faculty Coordinator access for <%= util.SecurityUtil.escapeHtml(fc.getName()) %>?');">
                                            <input type="hidden" name="csrfToken" value="<%= csrfToken %>">
                                            <input type="hidden" name="id" value="<%= fc.getId() %>">
                                            <button type="submit" class="btn btn-outline btn-xs" style="color:#dc2626; border-color:#fca5a5; background:#fff; font-size:0.72rem;" title="Revoke Administrative Access">
                                                Revoke
                                            </button>
                                        </form>
                                    <% } else { %>
                                        <span style="font-size:0.75rem; color:#94a3b8;">Protected</span>
                                    <% } %>
                                </td>
                            </tr>
                        <%  } 
                           } else { %>
                            <tr>
                                <td colspan="7" style="text-align:center; padding:1.5rem; color:var(--text-muted);">
                                    No additional faculty coordinators registered yet. Click &quot;+ Add Faculty Coordinator&quot; above to appoint.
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
                    <h3 style="font-size: 1.1rem; font-weight: 700; color: var(--ltce-navy); margin:0; display:flex; align-items:center; gap:8px;">
                        <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="#2563eb" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><rect x="3" y="11" width="18" height="11" rx="2" ry="2"></rect><path d="M7 11V7a5 5 0 0 1 10 0v4"></path></svg>
                        <span>Institutional Compliance &amp; Security Audit Trail</span>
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
                            <td colspan="7" style="text-align: center; padding: 3rem 1.5rem;">
                                <div style="display:inline-flex; flex-direction:column; align-items:center; max-width:380px; margin:0 auto;">
                                    <div style="width:54px; height:54px; border-radius:50%; background: #f1f5f9; display:flex; align-items:center; justify-content:center; color:#64748b; margin-bottom:0.85rem;">
                                        <svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                                            <rect x="3" y="4" width="18" height="18" rx="2" ry="2"></rect>
                                            <line x1="16" y1="2" x2="16" y2="6"></line>
                                            <line x1="8" y1="2" x2="8" y2="6"></line>
                                            <line x1="3" y1="10" x2="21" y2="10"></line>
                                        </svg>
                                    </div>
                                    <h4 style="margin:0 0 6px 0; font-size:1.05rem; font-weight:700; color:var(--ltce-navy);">No Events Published Yet</h4>
                                    <p style="margin:0 0 1rem 0; font-size:0.85rem; color:#64748b; line-height:1.4;">Get your club active on CampusConnect! Publish upcoming workshops, hackathons, and seminars for LTCE students.</p>
                                    <a href="<%= request.getContextPath() %>/admin/create-event" class="btn btn-primary btn-sm" style="background:<%= themeColor %>; border-color:<%= themeColor %>; font-weight:700; display:inline-flex; align-items:center; gap:6px;">
                                        <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5"><line x1="12" y1="5" x2="12" y2="19"></line><line x1="5" y1="12" x2="19" y2="12"></line></svg>
                                        <span>Create Your First Event</span>
                                    </a>
                                </div>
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
                            <td colspan="6" style="text-align: center; padding: 2.75rem 1.5rem;">
                                <div style="display:inline-flex; flex-direction:column; align-items:center; max-width:360px; margin:0 auto;">
                                    <div style="width:50px; height:50px; border-radius:50%; background: #f8fafc; border: 1px dashed #cbd5e1; display:flex; align-items:center; justify-content:center; color:#94a3b8; margin-bottom:0.75rem;">
                                        <svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round">
                                            <path d="M17 21v-2a4 4 0 0 0-4-4H5a4 4 0 0 0-4 4v2"></path>
                                            <circle cx="9" cy="7" r="4"></circle>
                                            <path d="M23 21v-2a4 4 0 0 0-3-3.87"></path>
                                            <path d="M16 3.13a4 4 0 0 1 0 7.75"></path>
                                        </svg>
                                    </div>
                                    <h4 style="margin:0 0 4px 0; font-size:1rem; font-weight:700; color:#475569;">No Registrations Recorded Yet</h4>
                                    <p style="margin:0; font-size:0.825rem; color:#94a3b8;">When students register for your club events, their passes and roll details will populate here in real time.</p>
                                </div>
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
                    <h3 style="font-size: 1.05rem; font-weight: 700; color: var(--ltce-navy); margin:2px 0 0; display:flex; align-items:center; gap:8px;">
                        <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="<%= themeColor %>" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M17 21v-2a4 4 0 0 0-4-4H5a4 4 0 0 0-4 4v2"></path><circle cx="9" cy="7" r="4"></circle><path d="M23 21v-2a4 4 0 0 0-3-3.87"></path><path d="M16 3.13a4 4 0 0 1 0 7.75"></path></svg>
                        <span>Leadership Succession &amp; Handover Nomination</span>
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

    <!-- ========================================================================================= -->
    <!-- SECONDARY DOWN-SIDE SECTION: OFFICIAL CLUB HANDLES & PUBLIC DIRECTORY PRESENCE -->
    <!-- ========================================================================================= -->
    <% if (adminUser.isClubPresident() || adminUser.isAdmin()) { 
        String targetClubName = adminUser.isAdmin() ? "GDG on Campus LTCE" : adminUser.getClubName();
        ClubProfile displayProfile = clubProfile;
    %>
        <div class="card" style="position:relative; overflow:hidden; margin-top: 2.5rem; margin-bottom: 2rem; border-radius:12px; padding: 1.25rem 1.5rem; background: #fff; box-shadow: 0 2px 12px rgba(0,0,0,0.03); border: 1px solid #e2e8f0;">
            <!-- Brand Theme Gradient Stripe -->
            <div style="position: absolute; top:0; left:0; right:0; height: 4px; background: <%= adminUser.getClubThemeGradientBar() %>;"></div>

            <div style="display:flex; justify-content:space-between; align-items:center; flex-wrap:wrap; gap:12px; margin-bottom: 1rem; border-bottom: 1px solid #f1f5f9; padding-bottom: 0.75rem;">
                <div style="display:flex; align-items:center; gap:12px;">
                    <img src="<%= request.getContextPath() %>/images/clubs/<%= clubLogo %>" alt="<%= targetClubName %>" style="width:38px; height:38px; border-radius:50%; object-fit:contain; border:2px solid <%= themeColor %>; background:#fff; padding:2px; box-shadow:0 2px 6px rgba(0,0,0,0.08); flex-shrink:0;">
                    <div>
                        <div style="display:flex; align-items:center; gap:8px;">
                            <h3 style="font-size: 1.05rem; font-weight: 800; color: var(--ltce-navy); margin:0;">
                                Official Handles &amp; Public Directory Links
                            </h3>
                            <span style="font-size:0.68rem; font-weight:700; text-transform:uppercase; letter-spacing:0.04em; background:#f1f5f9; color:#64748b; padding:2px 8px; border-radius:4px;">Secondary Settings</span>
                        </div>
                        <p style="font-size:0.8rem; color:#64748b; margin:2px 0 0;">
                            Live links visible to all students on the campus directory (<a href="<%= request.getContextPath() %>/clubs" target="_blank" style="color:<%= themeColor %>; font-weight:600; text-decoration:none;">clubs.jsp &rarr;</a>) and registration pages.
                        </p>
                    </div>
                </div>
                <button type="button" class="btn btn-outline btn-sm" onclick="openClubLinksModal('<%= util.SecurityUtil.escapeHtml(targetClubName) %>', '<%= util.SecurityUtil.escapeHtml(targetClubName) %>')" style="font-weight:700; border-color:<%= themeColor %>; color:<%= themeColor %>; background:#fff; display:inline-flex; align-items:center; gap:6px;">
                    <svg width="13" height="13" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5"><path d="M11 4H4a2 2 0 0 0-2 2v14a2 2 0 0 0 2 2h14a2 2 0 0 0 2-2v-7"></path><path d="M18.5 2.5a2.121 2.121 0 0 1 3 3L12 15l-4 1 1-4 9.5-9.5z"></path></svg>
                    <span>Edit Handles &amp; Links</span>
                </button>
            </div>

            <!-- Live Social Links Badges Strip -->
            <div style="display:grid; grid-template-columns: repeat(auto-fit, minmax(210px, 1fr)); gap:10px;">
                <!-- Website -->
                <div style="padding:10px 12px; background:#f8fafc; border:1px solid #e2e8f0; border-radius:8px; display:flex; align-items:center; gap:10px;">
                    <div style="width:32px; height:32px; border-radius:6px; background:#e0f2fe; color:#0369a1; display:flex; align-items:center; justify-content:center; flex-shrink:0;">
                        <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><circle cx="12" cy="12" r="10"/><line x1="2" y1="12" x2="22" y2="12"/><path d="M12 2a15.3 15.3 0 0 1 4 10 15.3 15.3 0 0 1-4 10 15.3 15.3 0 0 1 4-10z"/></svg>
                    </div>
                    <div style="overflow:hidden; flex:1;">
                        <div style="font-size:0.68rem; font-weight:700; color:#64748b; text-transform:uppercase;">Official Website</div>
                        <% if (displayProfile != null && displayProfile.hasWebsite()) { %>
                            <a href="<%= util.SecurityUtil.escapeHtml(displayProfile.getWebsiteUrl()) %>" target="_blank" rel="noopener" style="font-size:0.8rem; font-weight:600; color:#0369a1; text-decoration:none; display:block; white-space:nowrap; overflow:hidden; text-overflow:ellipsis;" title="<%= util.SecurityUtil.escapeHtml(displayProfile.getWebsiteUrl()) %>">
                                <%= util.SecurityUtil.escapeHtml(displayProfile.getWebsiteUrl().replace("https://", "").replace("http://", "")) %> &rarr;
                            </a>
                        <% } else { %>
                            <span style="font-size:0.775rem; color:#cbd5e1;">&mdash;</span>
                        <% } %>
                    </div>
                </div>

                <!-- LinkedIn -->
                <div style="padding:10px 12px; background:#f8fafc; border:1px solid #e2e8f0; border-radius:8px; display:flex; align-items:center; gap:10px;">
                    <div style="width:32px; height:32px; border-radius:6px; background:#eff6ff; color:#0a66c2; display:flex; align-items:center; justify-content:center; flex-shrink:0;">
                        <svg width="16" height="16" viewBox="0 0 24 24" fill="currentColor"><path d="M20.447 20.452h-3.554v-5.569c0-1.328-.027-3.037-1.852-3.037-1.853 0-2.136 1.445-2.136 2.939v5.667H9.351V9h3.414v1.561h.046c.477-.9 1.637-1.85 3.37-1.85 3.601 0 4.267 2.37 4.267 5.455v6.286zM5.337 7.433c-1.144 0-2.063-.926-2.063-2.065 0-1.138.92-2.063 2.063-2.063 1.14 0 2.064.925 2.064 2.063 0 1.139-.925 2.065-2.064 2.065zm1.782 13.019H3.555V9h3.564v11.452z"/></svg>
                    </div>
                    <div style="overflow:hidden; flex:1;">
                        <div style="font-size:0.68rem; font-weight:700; color:#64748b; text-transform:uppercase;">LinkedIn Org</div>
                        <% if (displayProfile != null && displayProfile.hasLinkedin()) { %>
                            <a href="<%= util.SecurityUtil.escapeHtml(displayProfile.getLinkedinUrl()) %>" target="_blank" rel="noopener" style="font-size:0.8rem; font-weight:600; color:#0a66c2; text-decoration:none; display:block; white-space:nowrap; overflow:hidden; text-overflow:ellipsis;" title="<%= util.SecurityUtil.escapeHtml(displayProfile.getLinkedinUrl()) %>">
                                <%= util.SecurityUtil.escapeHtml(displayProfile.getLinkedinUrl().replace("https://www.linkedin.com/company/", "").replace("https://linkedin.com/company/", "").replace("/", "")) %> &rarr;
                            </a>
                        <% } else { %>
                            <span style="font-size:0.775rem; color:#cbd5e1;">&mdash;</span>
                        <% } %>
                    </div>
                </div>

                <!-- Instagram -->
                <div style="padding:10px 12px; background:#f8fafc; border:1px solid #e2e8f0; border-radius:8px; display:flex; align-items:center; gap:10px;">
                    <div style="width:32px; height:32px; border-radius:6px; background:#fdf2f8; color:#db2777; display:flex; align-items:center; justify-content:center; flex-shrink:0;">
                        <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2"><rect x="2.5" y="2.5" width="19" height="19" rx="5" ry="5"/><circle cx="12" cy="12" r="4.2"/><circle cx="17.2" cy="6.8" r="1.1" fill="currentColor" stroke="none"/></svg>
                    </div>
                    <div style="overflow:hidden; flex:1;">
                        <div style="font-size:0.68rem; font-weight:700; color:#64748b; text-transform:uppercase;">Instagram</div>
                        <% if (displayProfile != null && displayProfile.hasInstagram()) { %>
                            <a href="<%= util.SecurityUtil.escapeHtml(displayProfile.getInstagramUrl()) %>" target="_blank" rel="noopener" style="font-size:0.8rem; font-weight:600; color:#db2777; text-decoration:none; display:block; white-space:nowrap; overflow:hidden; text-overflow:ellipsis;" title="<%= util.SecurityUtil.escapeHtml(displayProfile.getInstagramUrl()) %>">
                                @<%= util.SecurityUtil.escapeHtml(displayProfile.getInstagramUrl().replace("https://www.instagram.com/", "").replace("https://instagram.com/", "").replace("/", "")) %> &rarr;
                            </a>
                        <% } else { %>
                            <span style="font-size:0.775rem; color:#cbd5e1;">&mdash;</span>
                        <% } %>
                    </div>
                </div>

                <!-- Twitter / X -->
                <div style="padding:10px 12px; background:#f8fafc; border:1px solid #e2e8f0; border-radius:8px; display:flex; align-items:center; gap:10px;">
                    <div style="width:32px; height:32px; border-radius:6px; background:#f1f5f9; color:#0f172a; display:flex; align-items:center; justify-content:center; flex-shrink:0;">
                        <svg width="15" height="15" viewBox="0 0 24 24" fill="currentColor"><path d="M18.244 2.25h3.308l-7.227 8.26 8.502 11.24H16.17l-5.214-6.817L4.99 21.75H1.68l7.73-8.835L1.254 2.25H8.08l4.713 6.231zm-1.161 17.52h1.833L7.084 4.126H5.117z"/></svg>
                    </div>
                    <div style="overflow:hidden; flex:1;">
                        <div style="font-size:0.68rem; font-weight:700; color:#64748b; text-transform:uppercase;">𝕏 / Twitter</div>
                        <% if (displayProfile != null && displayProfile.hasTwitter()) { %>
                            <a href="<%= util.SecurityUtil.escapeHtml(displayProfile.getTwitterUrl()) %>" target="_blank" rel="noopener" style="font-size:0.8rem; font-weight:600; color:#0f172a; text-decoration:none; display:block; white-space:nowrap; overflow:hidden; text-overflow:ellipsis;" title="<%= util.SecurityUtil.escapeHtml(displayProfile.getTwitterUrl()) %>">
                                @<%= util.SecurityUtil.escapeHtml(displayProfile.getTwitterUrl().replace("https://x.com/", "").replace("https://twitter.com/", "").replace("/", "")) %> &rarr;
                            </a>
                        <% } else { %>
                            <span style="font-size:0.775rem; color:#cbd5e1;">&mdash;</span>
                        <% } %>
                    </div>
                </div>
            </div>
        </div>
    <% } %>

</div>

<!-- In-Dashboard Club Handles Management Modal -->
<div id="clubLinksModal" style="display:none; position:fixed; top:0; left:0; width:100%; height:100%; background:rgba(15, 23, 42, 0.65); backdrop-filter:blur(4px); z-index:9999; align-items:center; justify-content:center; padding:1rem;">
    <div class="card" style="position:relative; overflow:hidden; width:100%; max-width:540px; max-height:92vh; overflow-y:auto; padding:1.75rem; border-radius:12px; box-shadow:0 20px 40px rgba(0,0,0,0.25); background:#fff;">
        <div style="position: absolute; top:0; left:0; right:0; height: 4px; background: <%= adminUser.getClubThemeGradientBar() %>;"></div>
        <div style="display:flex; justify-content:space-between; align-items:center; margin-bottom:1.25rem; border-bottom:1px solid #e2e8f0; padding-bottom:0.75rem;">
            <div style="display:flex; align-items:center; gap:10px;">
                <img src="<%= request.getContextPath() %>/images/clubs/<%= clubLogo %>" alt="Club Logo" style="width:36px; height:36px; border-radius:50%; object-fit:contain; border:2px solid <%= themeColor %>; padding:2px; flex-shrink:0;">
                <div>
                    <h3 id="modalClubTitle" style="margin:0; font-size:1.15rem; font-weight:800; color:var(--ltce-blue-dark);">Edit Official Handles</h3>
                    <span id="modalClubSubtitle" style="font-size:0.75rem; color:#64748b;">Configure official web portals and social handles for students</span>
                </div>
            </div>
            <button type="button" onclick="closeClubLinksModal()" style="background:none; border:none; font-size:1.5rem; cursor:pointer; color:#94a3b8; line-height:1;">&times;</button>
        </div>

        <form id="modalClubForm" onsubmit="submitClubLinksForm(event)">
            <input type="hidden" id="modalClubName" name="clubName" value="<%= adminUser.isAdmin() ? "GDG on Campus LTCE" : util.SecurityUtil.escapeHtml(adminUser.getClubName()) %>">
            <input type="hidden" id="modalDisplayName" name="displayName" value="<%= adminUser.isAdmin() ? "GDG on Campus LTCE" : util.SecurityUtil.escapeHtml(adminUser.getClubName()) %>">
            <input type="hidden" name="csrfToken" value="<%= csrfToken %>">
            <input type="hidden" name="redirectUrl" value="<%= request.getContextPath() %>/admin/dashboard">

            <div class="form-group" style="margin-bottom:1rem;">
                <label class="form-label" style="font-weight:700; font-size:0.82rem; display:flex; align-items:center; gap:6px;">
                    <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="#2563eb" stroke-width="2"><circle cx="12" cy="12" r="10"></circle><line x1="2" y1="12" x2="22" y2="12"></line><path d="M12 2a15.3 15.3 0 0 1 4 10 15.3 15.3 0 0 1-4 10 15.3 15.3 0 0 1-4-10 15.3 15.3 0 0 1 4-10z"></path></svg>
                    <span>Official Web Portal / Site</span>
                </label>
                <input type="url" id="modalWebsiteUrl" name="websiteUrl" class="form-control" placeholder="https://" value="<%= (clubProfile != null && clubProfile.getWebsiteUrl() != null) ? util.SecurityUtil.escapeHtml(clubProfile.getWebsiteUrl()) : "" %>">
            </div>

            <div class="form-group" style="margin-bottom:1rem;">
                <label class="form-label" style="font-weight:700; font-size:0.82rem; display:flex; align-items:center; gap:6px;">
                    <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="#0a66c2" stroke-width="2"><path d="M16 8a6 6 0 0 1 6 6v7h-4v-7a2 2 0 0 0-2-2 2 2 0 0 0-2 2v7h-4v-7a6 6 0 0 1 6-6z"></path><rect x="2" y="9" width="4" height="12"></rect><circle cx="4" cy="4" r="2"></circle></svg>
                    <span>LinkedIn Organization URL</span>
                </label>
                <input type="url" id="modalLinkedinUrl" name="linkedinUrl" class="form-control" placeholder="https://linkedin.com/company/..." value="<%= (clubProfile != null && clubProfile.getLinkedinUrl() != null) ? util.SecurityUtil.escapeHtml(clubProfile.getLinkedinUrl()) : "" %>">
            </div>

            <div class="form-group" style="margin-bottom:1rem;">
                <label class="form-label" style="font-weight:700; font-size:0.82rem; display:flex; align-items:center; gap:6px;">
                    <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="#e1306c" stroke-width="2"><rect x="2" y="2" width="20" height="20" rx="5" ry="5"></rect><path d="M16 11.37A4 4 0 1 1 12.63 8 4 4 0 0 1 16 11.37z"></path><line x1="17.5" y1="6.5" x2="17.51" y2="6.5"></line></svg>
                    <span>Instagram Profile URL</span>
                </label>
                <input type="url" id="modalInstagramUrl" name="instagramUrl" class="form-control" placeholder="https://instagram.com/..." value="<%= (clubProfile != null && clubProfile.getInstagramUrl() != null) ? util.SecurityUtil.escapeHtml(clubProfile.getInstagramUrl()) : "" %>">
            </div>

            <div class="form-group" style="margin-bottom:1rem;">
                <label class="form-label" style="font-weight:700; font-size:0.82rem; display:flex; align-items:center; gap:6px;">
                    <svg width="14" height="14" viewBox="0 0 24 24" fill="currentColor"><path d="M18.244 2.25h3.308l-7.227 8.26 8.502 11.24H16.17l-5.214-6.817L4.99 21.75H1.68l7.73-8.835L1.254 2.25H8.08l4.713 6.231zm-1.161 17.52h1.833L7.084 4.126H5.117z"/></svg>
                    <span>X / Twitter Profile URL</span>
                </label>
                <input type="url" id="modalTwitterUrl" name="twitterUrl" class="form-control" placeholder="https://x.com/..." value="<%= (clubProfile != null && clubProfile.getTwitterUrl() != null) ? util.SecurityUtil.escapeHtml(clubProfile.getTwitterUrl()) : "" %>">
            </div>

            <div class="form-group" style="margin-bottom:1rem;">
                <label class="form-label" style="font-weight:700; font-size:0.82rem; display:flex; align-items:center; gap:6px;">
                    <svg width="14" height="14" viewBox="0 0 24 24" fill="currentColor"><path d="M12 0C5.37 0 0 5.37 0 12c0 5.31 3.435 9.795 8.205 11.385.6.105.825-.255.825-.57 0-.285-.015-1.23-.015-2.235-3.015.555-3.795-.735-4.035-1.41-.135-.345-.72-1.41-1.23-1.695-.42-.225-1.02-.78-.015-.795.945-.015 1.62.87 1.845 1.23 1.08 1.815 2.805 1.305 3.495.99.105-.78.42-1.305.765-1.605-2.67-.3-5.46-1.335-5.46-5.925 0-1.305.465-2.385 1.23-3.225-.12-.3-.54-1.53.12-3.18 0 0 1.005-.315 3.3 1.23.96-.27 1.98-.405 3-.405s2.04.135 3 .405c2.295-1.56 3.3-1.23 3.3-1.23.66 1.65.24 2.88.12 3.18.765.84 1.23 1.905 1.23 3.225 0 4.605-2.805 5.625-5.475 5.925.435.375.81 1.095.81 2.22 0 1.605-.015 2.895-.015 3.3 0 .315.225.69.825.57A12.02 12.02 0 0 0 24 12c0-6.63-5.37-12-12-12z"/></svg>
                    <span>GitHub Organization URL (Optional)</span>
                </label>
                <input type="url" id="modalGithubUrl" name="githubUrl" class="form-control" placeholder="https://github.com/..." value="<%= (clubProfile != null && clubProfile.getGithubUrl() != null) ? util.SecurityUtil.escapeHtml(clubProfile.getGithubUrl()) : "" %>">
            </div>

            <div class="form-group" style="margin-bottom:1.25rem;">
                <label class="form-label" style="font-weight:700; font-size:0.82rem; display:flex; align-items:center; gap:6px;">
                    <svg width="14" height="14" viewBox="0 0 24 24" fill="currentColor"><path d="M20.317 4.37a19.791 19.791 0 0 0-4.885-1.515.074.074 0 0 0-.079.037c-.21.375-.444.864-.608 1.25a18.27 18.27 0 0 0-5.487 0 12.64 12.64 0 0 0-.617-1.25.077.077 0 0 0-.079-.037A19.736 19.736 0 0 0 3.677 4.37a.07.07 0 0 0-.032.027C.533 9.046-.32 13.58.099 18.057a.082.082 0 0 0 .031.057 19.9 19.9 0 0 0 5.993 3.03.078.078 0 0 0 .084-.028c.462-.63.874-1.295 1.226-1.994.021-.041.001-.09-.041-.106a13.107 13.107 0 0 1-1.872-.892.077.077 0 0 1-.008-.128 10.2 10.2 0 0 0 .372-.292.074.074 0 0 1 .077-.01c3.929 1.793 8.18 1.793 12.061 0a.074.074 0 0 1 .078.01c.12.098.246.198.373.292a.077.077 0 0 1-.006.127 12.299 12.299 0 0 1-1.873.894.077.077 0 0 0-.041.107c.36.698.772 1.362 1.225 1.993a.076.076 0 0 0 .084.028 19.839 19.839 0 0 0 6.002-3.03.077.077 0 0 0 .032-.054c.5-5.177-.838-9.674-3.549-13.66a.061.061 0 0 0-.031-.028zM8.02 15.33c-1.183 0-2.157-1.085-2.157-2.419 0-1.333.956-2.419 2.157-2.419 1.21 0 2.176 1.096 2.157 2.42 0 1.333-.956 2.418-2.157 2.418zm7.975 0c-1.183 0-2.157-1.085-2.157-2.419 0-1.333.955-2.419 2.157-2.419 1.21 0 2.176 1.096 2.157 2.42 0 1.333-.946 2.418-2.157 2.418z"/></svg>
                    <span>Discord Server / Community Invite (Optional)</span>
                </label>
                <input type="url" id="modalDiscordUrl" name="discordUrl" class="form-control" placeholder="https://discord.gg/..." value="<%= (clubProfile != null && clubProfile.getDiscordUrl() != null) ? util.SecurityUtil.escapeHtml(clubProfile.getDiscordUrl()) : "" %>">
            </div>

            <div id="modalAlertMsg" style="display:none; padding:8px 12px; border-radius:6px; font-size:0.8rem; margin-bottom:1rem;"></div>

            <div style="display:flex; justify-content:space-between; align-items:center; border-top:1px solid #e2e8f0; padding-top:1rem;">
                <a href="<%= request.getContextPath() %>/clubs" target="_blank" style="font-size:0.75rem; color:#64748b; text-decoration:none;">Preview on Directory &rarr;</a>
                <div style="display:flex; gap:8px;">
                    <button type="button" class="btn btn-outline btn-sm" onclick="closeClubLinksModal()">Cancel</button>
                    <button type="submit" id="modalSaveBtn" class="btn btn-primary btn-sm" style="font-weight:700; background:<%= themeColor %>; border-color:<%= themeColor %>; display:inline-flex; align-items:center; gap:6px;">
                        <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2"><path d="M19 21H5a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2h11l5 5v11a2 2 0 0 1-2 2z"></path><polyline points="17 21 17 13 7 13 7 21"></polyline><polyline points="7 3 7 8 15 8"></polyline></svg>
                        <span>Save Official Handles</span>
                    </button>
                </div>
            </div>
        </form>
    </div>
</div>

<script>
function toggleAddFacultyModal() {
    var p = document.getElementById('addFacultyPanel');
    if (p) {
        var isHidden = (p.style.display === 'none' || p.style.display === '');
        p.style.display = isHidden ? 'block' : 'none';
        if (isHidden) {
            p.scrollIntoView({ behavior: 'smooth', block: 'nearest' });
        }
    }
}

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

function openClubLinksModal(clubKey, displayName) {
    const modal = document.getElementById('clubLinksModal');
    if (!modal) return;
    if (displayName) {
        document.getElementById('modalClubTitle').innerText = 'Edit ' + displayName;
    }
    if (clubKey) {
        document.getElementById('modalClubName').value = clubKey;
    }
    document.getElementById('modalAlertMsg').style.display = 'none';

    // Clear all inputs first so no previous or wrong data shows
    document.getElementById('modalWebsiteUrl').value = '';
    document.getElementById('modalInstagramUrl').value = '';
    document.getElementById('modalLinkedinUrl').value = '';
    document.getElementById('modalTwitterUrl').value = '';
    document.getElementById('modalGithubUrl').value = '';
    document.getElementById('modalDiscordUrl').value = '';

    // Fetch existing details via AJAX to ensure latest DB values
    fetch('<%= request.getContextPath() %>/admin/club-links?format=json&club=' + encodeURIComponent(clubKey || '<%= adminUser.isAdmin() ? "GDG on Campus LTCE" : adminUser.getClubName() %>'))
        .then(res => res.json())
        .then(data => {
            if (data && data.clubName) {
                document.getElementById('modalWebsiteUrl').value = data.websiteUrl || '';
                document.getElementById('modalInstagramUrl').value = data.instagramUrl || '';
                document.getElementById('modalLinkedinUrl').value = data.linkedinUrl || '';
                document.getElementById('modalTwitterUrl').value = data.twitterUrl || '';
                document.getElementById('modalGithubUrl').value = data.githubUrl || '';
                document.getElementById('modalDiscordUrl').value = data.discordUrl || '';
            }
        }).catch(e => console.error(e));

    modal.style.display = 'flex';
}

function closeClubLinksModal() {
    const modal = document.getElementById('clubLinksModal');
    if (modal) modal.style.display = 'none';
}

function submitClubLinksForm(e) {
    e.preventDefault();
    const btn = document.getElementById('modalSaveBtn');
    btn.disabled = true;
    btn.innerText = 'Saving...';
    const form = document.getElementById('modalClubForm');
    const formData = new FormData(form);
    const params = new URLSearchParams(formData);

    fetch('<%= request.getContextPath() %>/admin/update-club-links', {
        method: 'POST',
        headers: { 'Content-Type': 'application/x-www-form-urlencoded', 'X-Requested-With': 'XMLHttpRequest' },
        body: params.toString()
    })
    .then(res => res.json())
    .then(data => {
        btn.disabled = false;
        btn.innerText = 'Save Official Handles';
        const alertBox = document.getElementById('modalAlertMsg');
        if (data.status === 'success') {
            alertBox.style.display = 'block';
            alertBox.style.background = '#f0fdf4';
            alertBox.style.color = '#166534';
            alertBox.style.border = '1px solid #bbf7d0';
            alertBox.innerHTML = '&#10003; ' + data.message;
            setTimeout(() => {
                window.location.reload();
            }, 800);
        } else {
            alertBox.style.display = 'block';
            alertBox.style.background = '#fef2f2';
            alertBox.style.color = '#991b1b';
            alertBox.style.border = '1px solid #fecaca';
            alertBox.innerText = data.message || 'Error saving changes.';
        }
    })
    .catch(err => {
        btn.disabled = false;
        btn.innerText = 'Save Official Handles';
        form.submit();
    });
}
</script>

<jsp:include page="../includes/footer.jsp" />
