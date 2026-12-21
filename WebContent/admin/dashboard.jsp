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

<style>
/* Dynamic Club Theme Engine */
:root {
    --club-theme: <%= themeColor %>;
    --club-theme-bg: <%= themeLightBg %>;
}
.console-nav-bar .tab-btn.active {
    background: <%= themeColor %> !important;
    border-color: <%= themeColor %> !important;
    color: #ffffff !important;
    box-shadow: 0 4px 14px <%= themeColor %>44 !important;
}
.console-nav-bar .tab-btn:hover:not(.active) {
    border-color: <%= themeColor %>66 !important;
    color: <%= themeColor %> !important;
}
.console-nav-bar .tab-btn.active .tab-badge {
    background: rgba(255, 255, 255, 0.25) !important;
    color: #ffffff !important;
}
.btn-club-primary {
    background: <%= themeColor %> !important;
    border-color: <%= themeColor %> !important;
    color: #ffffff !important;
}
.metric-card {
    border-top: 3px solid <%= themeColor %>33 !important;
    transition: transform 0.2s ease, box-shadow 0.2s ease;
}
.metric-card:hover {
    transform: translateY(-2px);
    box-shadow: 0 8px 20px -4px <%= themeColor %>20 !important;
}
</style>

<div class="container" style="padding-top: 1.75rem; padding-bottom: 3.5rem;">

    <!-- Admin Top Banner / Executive Command Hub Hero -->
    <div style="position:relative; overflow:hidden; background: linear-gradient(135deg, #071e3d 0%, #0d2d56 50%, #082142 100%); border: 1px solid rgba(255, 255, 255, 0.12); border-radius: 16px; padding: 1.85rem 2.25rem; margin-bottom: 1.75rem; box-shadow: 0 16px 36px -8px rgba(8, 44, 80, 0.35), 0 0 0 1px rgba(255, 255, 255, 0.05); display:flex; justify-content:space-between; align-items:center; flex-wrap:wrap; gap:1.25rem; color:#ffffff;">
        <div style="position: absolute; top:0; left:0; right:0; height: 3.5px; background: <%= adminUser.getClubThemeGradientBar() %>;"></div>
        <!-- Ambient micro glow -->
        <div style="position: absolute; right: -60px; top: -60px; width: 280px; height: 280px; background: radial-gradient(circle, rgba(56, 189, 248, 0.14) 0%, transparent 70%); pointer-events: none;"></div>

        <div style="display:flex; align-items:center; gap:1.35rem; position:relative; z-index:2;">
            <% if (adminUser.isClubPresident()) { %>
                <img src="<%= request.getContextPath() %>/images/clubs/<%= clubLogo %>" alt="<%= util.SecurityUtil.escapeHtml(adminUser.getClubName()) %>" onerror="this.onerror=null; this.src='<%= request.getContextPath() %>/images/ltce_official_logo.png';" style="width: 64px; height: 64px; border-radius: 50%; object-fit: contain; border: 2.5px solid <%= themeColor %>; background: #fff; padding: 4px; box-shadow: 0 8px 24px rgba(0,0,0,0.25); flex-shrink: 0;">
            <% } else { %>
                <div style="position:relative; flex-shrink:0;">
                    <img src="<%= request.getContextPath() %>/images/ltce_official_logo.png" alt="Lokmanya Tilak College of Engineering" onerror="this.onerror=null; this.src='<%= request.getContextPath() %>/images/campusconnect-final-logo-128.png';" style="width: 64px; height: 64px; border-radius: 50%; object-fit: contain; border: 2.5px solid #fbbf24; background: #fff; padding: 3px; box-shadow: 0 8px 24px rgba(0,0,0,0.28);">
                </div>
            <% } %>
            <div>
                <div style="display:flex; align-items:center; gap:8px; flex-wrap:wrap;">
                    <% if (adminUser.isAdmin()) { %>
                        <span style="display:inline-flex; align-items:center; gap:6px; background:rgba(251, 191, 36, 0.16); color:#fbbf24; border:1px solid rgba(251, 191, 36, 0.35); padding:3px 10px; border-radius:6px; font-size:0.72rem; font-weight:800; letter-spacing:0.04em; text-transform:uppercase;">
                            <svg width="12" height="12" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5"><path d="M12 22s8-4 8-10V5l-8-3-8 3v7c0 6 8 10 8 10z"></path></svg>
                            <span>Faculty Coordinator</span>
                        </span>
                        <span style="display:inline-flex; align-items:center; gap:4px; background:rgba(255, 255, 255, 0.1); color:#e2e8f0; border:1px solid rgba(255, 255, 255, 0.18); padding:3px 10px; border-radius:6px; font-size:0.72rem; font-weight:700;">
                            Dept. of <%= util.SecurityUtil.escapeHtml(adminUser.getDepartment()) %>
                        </span>
                    <% } else { %>
                        <span style="display:inline-flex; align-items:center; gap:6px; background:rgba(255, 255, 255, 0.12); color:#ffffff; border:1px solid rgba(255, 255, 255, 0.22); padding:3px 10px; border-radius:6px; font-size:0.72rem; font-weight:800; letter-spacing:0.04em; text-transform:uppercase;">
                            <span style="display:inline-block; width:7px; height:7px; border-radius:50%; background:<%= themeColor %>;"></span>
                            <span><%= util.SecurityUtil.escapeHtml(adminUser.getClubName()) %></span>
                        </span>
                        <span style="display:inline-flex; align-items:center; gap:4px; background:<%= themeColor %>25; color:#ffffff; border:1px solid <%= themeColor %>66; padding:3px 10px; border-radius:6px; font-size:0.72rem; font-weight:800; text-transform:uppercase;">
                            <%= "ORGANIZER".equalsIgnoreCase(adminUser.getSlotType()) ? "Official Chapter Organizer" : (adminUser.isCoLead() ? "Vice President & Co-Lead" : "Chapter President & Council Head") %>
                        </span>
                    <% } %>
                    <span style="font-size:0.78rem; color:#94a3b8; font-weight:600;">&bull; Lokmanya Tilak College of Engineering (Autonomous)</span>
                </div>
                <h1 class="page-title" style="margin:6px 0 3px 0; font-size:1.95rem; font-weight:800; color:#ffffff; letter-spacing:-0.025em; line-height:1.2; text-shadow:0 2px 8px rgba(0,0,0,0.25);">
                    Welcome, <%= util.SecurityUtil.escapeHtml(adminUser.getName()) %>
                </h1>
                <p class="page-subtitle" style="font-size:0.86rem; color:#94a3b8; margin:0;">
                    <% if (adminUser.isAdmin()) { %>
                        Autonomous Central Administration Console &bull; Academic Year 2026–27 &bull; Central Faculty Governance
                    <% } else { %>
                        Official Council Workspace &bull; Department of <%= util.SecurityUtil.escapeHtml(adminUser.getDepartment()) %> &bull; Academic Term 2026–27 &bull; <span style="color:#4ade80; font-weight:700;">&#10003; Certified Council</span>
                    <% } %>
                </p>
                <% if (adminUser.isClubPresident() && clubProfile != null) { %>
                    <div style="display:flex; align-items:center; gap:8px; margin-top:8px; flex-wrap:wrap;">
                        <% if (clubProfile.getWebsiteUrl() != null && !clubProfile.getWebsiteUrl().trim().isEmpty()) { %>
                            <a href="<%= util.SecurityUtil.escapeHtml(clubProfile.getWebsiteUrl()) %>" target="_blank" rel="noopener noreferrer" style="font-size:0.75rem; font-weight:700; color:#ffffff; background:rgba(255,255,255,0.1); border:1px solid rgba(255,255,255,0.2); padding:3px 10px; border-radius:20px; display:inline-flex; align-items:center; gap:5px; text-decoration:none;" title="Official Club Portal">
                                <svg width="13" height="13" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><circle cx="12" cy="12" r="10"></circle><line x1="2" y1="12" x2="22" y2="12"></line><path d="M12 2a15.3 15.3 0 0 1 4 10 15.3 15.3 0 0 1-4 10 15.3 15.3 0 0 1 4-10z"></path></svg>
                                <span>Portal</span>
                            </a>
                        <% } %>
                        <% if (clubProfile.getInstagramUrl() != null && !clubProfile.getInstagramUrl().trim().isEmpty()) { %>
                            <a href="<%= util.SecurityUtil.escapeHtml(clubProfile.getInstagramUrl()) %>" target="_blank" rel="noopener noreferrer" style="font-size:0.75rem; font-weight:700; color:#f472b6; background:rgba(244,114,182,0.12); border:1px solid rgba(244,114,182,0.3); padding:3px 10px; border-radius:20px; display:inline-flex; align-items:center; gap:5px; text-decoration:none;" title="Verified Instagram">
                                <svg width="13" height="13" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><rect x="2" y="2" width="20" height="20" rx="5" ry="5"></rect><path d="M16 11.37A4 4 0 1 1 12.63 8 4 4 0 0 1 16 11.37z"></path><line x1="17.5" y1="6.5" x2="17.51" y2="6.5"></line></svg>
                                <span>Instagram</span>
                            </a>
                        <% } %>
                        <% if (clubProfile.getLinkedinUrl() != null && !clubProfile.getLinkedinUrl().trim().isEmpty()) { %>
                            <a href="<%= util.SecurityUtil.escapeHtml(clubProfile.getLinkedinUrl()) %>" target="_blank" rel="noopener noreferrer" style="font-size:0.75rem; font-weight:700; color:#60a5fa; background:rgba(96,165,250,0.12); border:1px solid rgba(96,165,250,0.3); padding:3px 10px; border-radius:20px; display:inline-flex; align-items:center; gap:5px; text-decoration:none;" title="Verified LinkedIn">
                                <svg width="13" height="13" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M16 8a6 6 0 0 1 6 6v7h-4v-7a2 2 0 0 0-2-2 2 2 0 0 0-2 2v7h-4v-7a6 6 0 0 1 6-6z"></path><rect x="2" y="9" width="4" height="12"></rect><circle cx="4" cy="4" r="2"></circle></svg>
                                <span>LinkedIn</span>
                            </a>
                        <% } %>
                    </div>
                <% } %>
            </div>
        </div>

        <div style="display:flex; gap:12px; flex-wrap:wrap; align-items:center; position:relative; z-index:2;">
            <% if (adminUser.isClubPresident()) { %>
                <button type="button" class="btn btn-outline" onclick="openClubLinksModal('<%= util.SecurityUtil.escapeHtml(adminUser.getClubName()) %>', '<%= util.SecurityUtil.escapeHtml(adminUser.getClubName()) %>')" style="display:inline-flex; align-items:center; gap:6px; font-weight:700; border-color:rgba(255,255,255,0.25); color:#ffffff; background:rgba(255,255,255,0.08); backdrop-filter:blur(8px); padding:10px 18px; border-radius:10px;" title="Edit Official Handles & Links">
                    <svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2"><path d="M11 4H4a2 2 0 0 0-2 2v14a2 2 0 0 0 2 2h14a2 2 0 0 0 2-2v-7"></path><path d="M18.5 2.5a2.121 2.121 0 0 1 3 3L12 15l-4 1 1-4 9.5-9.5z"></path></svg>
                    <span>Edit Club Profile</span>
                </button>
            <% } %>
            <a href="<%= request.getContextPath() %>/admin/create-event" class="btn btn-primary" style="display:inline-flex; align-items:center; gap:8px; font-weight:800; background:linear-gradient(135deg, #2563eb, #1d4ed8); border:1px solid #60a5fa; color:#ffffff; padding:10px 22px; border-radius:10px; box-shadow:0 6px 18px rgba(37,99,235,0.38); transition:all 0.2s;">
                <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5"><line x1="12" y1="5" x2="12" y2="19"></line><line x1="5" y1="12" x2="19" y2="12"></line></svg>
                <span>Post New Event</span>
            </a>
            <a href="<%= request.getContextPath() %>/admin/registrations" class="btn btn-outline" style="display:inline-flex; align-items:center; gap:8px; border:1px solid rgba(255,255,255,0.22); background:rgba(255,255,255,0.08); font-weight:700; color:#ffffff; padding:10px 20px; border-radius:10px; backdrop-filter:blur(8px); transition:all 0.2s;" title="Open Official Attendance Roster Portal">
                <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M14 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8z"></path><polyline points="14 2 14 8 20 8"></polyline><line x1="16" y1="13" x2="8" y2="13"></line><line x1="16" y1="17" x2="8" y2="17"></line></svg>
                <span>Official Attendance Rosters</span>
            </a>
        </div>
    </div>

    <!-- Feedback messages with dismiss button -->
    <% if (msg != null && !msg.trim().isEmpty()) { %>
        <div class="alert alert-success" style="display:flex; justify-content:space-between; align-items:center; margin-bottom:1.5rem; border-radius:10px;">
            <div>
                <% if ("links_updated".equals(msg)) { %>
                    &#10003; <strong>Success:</strong> Official club social handles and web links updated successfully.
                <% } else if ("created".equals(msg)) { %>
                    &#10003; <strong>Success:</strong> Event has been published and is now live across student dashboards!
                <% } else if ("updated".equals(msg)) { %>
                    &#10003; <strong>Success:</strong> Event details were updated successfully.
                <% } else if ("deleted".equals(msg)) { %>
                    &#10003; <strong>Notice:</strong> Event has been removed from the directory.
                <% } else if ("profile_claimed".equals(msg)) { %>
                    &#10003; <strong>Profile Verified:</strong> Official credentials updated!
                <% } else if ("handover_submitted".equals(msg)) { %>
                    &#10003; <strong>Succession Submitted:</strong> Your leadership handover nomination has been submitted for Faculty review.
                <% } else if ("handover_approved".equals(msg)) { %>
                    &#10003; <strong>Transition Authorized:</strong> Club leadership transferred successfully.
                <% } else if ("handover_rejected".equals(msg)) { %>
                    <strong>Notice:</strong> Handover nomination was rejected.
                <% } else if ("direct_appoint_success".equals(msg)) { %>
                    &#10003; <strong>Direct Appointment Confirmed:</strong> New club leadership credentials issued via Faculty Override.
                <% } else if ("faculty_added".equals(msg)) { %>
                    &#10003; <strong>Faculty Coordinator Added:</strong> New Faculty Coordinator credentials registered with governance rights.
                <% } else if ("faculty_removed".equals(msg)) { %>
                    <strong>Notice:</strong> Faculty Coordinator administrative privileges have been revoked.
                <% } else if ("certificate_updated".equals(msg)) { %>
                    &#10003; <strong>Certificate Link Updated:</strong> Google Drive certificates link has been saved for attended students.
                <% } else { %>
                    <%= util.SecurityUtil.escapeHtml(msg) %>
                <% } %>
            </div>
            <button type="button" onclick="this.parentElement.style.display='none'" style="background:none; border:none; font-size:1.3rem; color:inherit; cursor:pointer; line-height:1; opacity:0.7;" title="Dismiss">&times;</button>
        </div>
    <% } %>

    <% if (error != null && !error.trim().isEmpty()) { %>
        <div class="alert alert-danger" style="display:flex; justify-content:space-between; align-items:center; margin-bottom:1.5rem; border-radius:10px;">
            <div>
                <% if ("invalid_faculty_data".equals(error)) { %>
                    <strong>Error:</strong> Please provide a valid faculty legal name and valid college email address.
                <% } else if ("faculty_create_failed".equals(error)) { %>
                    <strong>Error:</strong> Failed to save faculty coordinator credentials to the database.
                <% } else if ("faculty_remove_failed".equals(error)) { %>
                    <strong>Notice:</strong> Cannot remove the primary system Super Admin or yourself.
                <% } else if ("delete_failed".equals(error)) { %>
                    <strong>Error:</strong> Could not delete the selected event from the database. Please try again.
                <% } else if ("unauthorized".equals(error)) { %>
                    <strong>Error:</strong> You do not have permission to modify or delete this event.
                <% } else if ("notfound".equals(error)) { %>
                    <strong>Notice:</strong> The requested event was not found or has already been deleted.
                <% } else if ("invalid_drive_url".equals(error)) { %>
                    <strong>Error:</strong> Please enter a valid HTTPS Google Drive link (drive.google.com or docs.google.com).
                <% } else if ("certificate_update_failed".equals(error)) { %>
                    <strong>Error:</strong> Failed to update the certificate link. Please try again.
                <% } else { %>
                    <strong>Notice:</strong> <%= util.SecurityUtil.escapeHtml(error) %>
                <% } %>
            </div>
            <button type="button" onclick="this.parentElement.style.display='none'" style="background:none; border:none; font-size:1.3rem; color:inherit; cursor:pointer; line-height:1; opacity:0.7;" title="Dismiss">&times;</button>
        </div>
    <% } %>

    <style>
        .admin-metrics-grid .metric-card {
            transition: transform 0.2s cubic-bezier(0.16, 1, 0.3, 1), box-shadow 0.2s cubic-bezier(0.16, 1, 0.3, 1), border-color 0.2s ease;
            cursor: pointer;
            position: relative;
            overflow: hidden;
            border-radius: 12px;
        }
        .admin-metrics-grid .metric-card:hover {
            transform: translateY(-3px);
            box-shadow: 0 8px 20px rgba(0, 0, 0, 0.07);
            border-color: #cbd5e1;
        }
        .admin-metrics-grid .metric-card:hover .metric-icon-box {
            transform: scale(1.08);
        }
        .metric-icon-box {
            transition: transform 0.2s cubic-bezier(0.16, 1, 0.3, 1);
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

        /* Modular Console Tab Navigation Bar */
        .console-nav-bar {
            display: flex;
            align-items: center;
            flex-wrap: wrap;
            gap: 8px;
            background: #ffffff;
            padding: 7px 10px;
            border-radius: 14px;
            border: 1px solid #e2e8f0;
            margin-bottom: 1.75rem;
            box-shadow: 0 4px 16px rgba(8, 44, 80, 0.04);
        }
        @media (max-width: 1024px) {
            .admin-metrics-grid {
                grid-template-columns: repeat(2, 1fr) !important;
            }
        }
        @media (max-width: 560px) {
            .admin-metrics-grid {
                grid-template-columns: 1fr !important;
            }
        }
        .console-nav-bar::-webkit-scrollbar {
            display: none;
        }
        .tab-btn {
            display: inline-flex;
            align-items: center;
            gap: 8px;
            padding: 9px 16px;
            border-radius: 8px;
            font-size: 0.875rem;
            font-weight: 600;
            color: #475569;
            background: transparent;
            border: none;
            cursor: pointer;
            transition: all 0.18s cubic-bezier(0.16, 1, 0.3, 1);
            white-space: nowrap;
        }
        .tab-btn:hover {
            color: #0f172a;
            background: #ffffff;
            box-shadow: 0 1px 3px rgba(0, 0, 0, 0.05);
        }
        .tab-btn.active {
            color: #ffffff;
            background: #1e3a8a;
            box-shadow: 0 3px 10px rgba(30, 58, 138, 0.25);
            font-weight: 700;
        }
        .tab-btn .tab-badge {
            display: none !important;
        }
        .tab-btn:hover .tab-badge {
            background: #cbd5e1;
        }
        .tab-btn.active .tab-badge {
            background: rgba(255, 255, 255, 0.22);
            color: #ffffff;
        }
        .tab-btn .tab-badge.badge-pending {
            background: #fef3c7;
            color: #b45309;
        }
        .tab-btn.active .tab-badge.badge-pending {
            background: #f59e0b;
            color: #ffffff;
        }

        /* Modular Pane Transitions */
        .console-pane {
            display: none;
            animation: fadeInConsolePane 0.22s cubic-bezier(0.16, 1, 0.3, 1) forwards;
        }
        .console-pane.active {
            display: block;
        }
        @keyframes fadeInConsolePane {
            from {
                opacity: 0;
                transform: translateY(6px);
            }
            to {
                opacity: 1;
                transform: translateY(0);
            }
        }
        .admin-table tbody tr {
            transition: background-color 0.15s ease;
        }
        .admin-table tbody tr:hover {
            background-color: #f8fafc;
        }
    
        .event-roster-card {
            transition: transform 0.18s cubic-bezier(0.16, 1, 0.3, 1), box-shadow 0.18s cubic-bezier(0.16, 1, 0.3, 1), border-color 0.18s ease;
            position: relative;
        }
        .event-roster-card:hover {
            transform: translateY(-2px);
            box-shadow: 0 8px 18px rgba(8, 44, 80, 0.08) !important;
            border-color: #94a3b8 !important;
        }
        .event-roster-card.active-card {
            border-color: #082c50 !important;
            box-shadow: 0 0 0 2px #082c50, 0 8px 20px rgba(8, 44, 80, 0.14) !important;
            background: #f8fafc !important;
        }

        /* Institutional Filter Tab Pills (Year, Division, Status) */
        .filter-tab-pill {
            padding: 4px 11px;
            font-size: 0.75rem;
            font-weight: 700;
            border-radius: 6px;
            border: 1px solid #cbd5e1;
            background: #ffffff;
            color: #334155;
            cursor: pointer;
            transition: all 0.15s ease;
            display: inline-flex;
            align-items: center;
            gap: 5px;
            line-height: 1.25;
            text-decoration: none;
            user-select: none;
        }
        .filter-tab-pill:hover:not(.active) {
            border-color: #94a3b8;
            background: #f8fafc;
            color: #082c50;
        }
        .filter-tab-pill.active {
            background: #082c50 !important;
            border-color: #082c50 !important;
            color: #ffffff !important;
            box-shadow: 0 1px 2px rgba(8, 44, 80, 0.15);
        }
        .filter-tab-pill.active:hover {
            background: #0a3765 !important;
            border-color: #0a3765 !important;
            color: #ffffff !important;
        }
        .filter-tab-pill .pill-count {
            font-size: 0.7rem;
            font-weight: 700;
            opacity: 0.85;
            display: inline-block;
        }
        .filter-tab-pill.active .pill-count {
            color: #ffffff !important;
            opacity: 0.95;
        }

        /* Status Pill Variations */
        .status-pill-present {
            color: #15803d;
        }
        .status-pill-present:hover:not(.active) {
            border-color: #86efac;
            background: #f0fdf4;
            color: #15803d;
        }
        .status-pill-present.active {
            background: #15803d !important;
            border-color: #15803d !important;
            color: #ffffff !important;
        }
        .status-pill-present.active:hover {
            background: #166534 !important;
            border-color: #166534 !important;
            color: #ffffff !important;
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
        /* Event Directory Filter Pills & Pagination */
        .event-filter-pill {
            font-size: 0.78rem;
            font-weight: 700;
            padding: 5px 12px;
            border-radius: 20px;
            border: 1px solid #cbd5e1;
            background: #ffffff;
            color: #475569;
            cursor: pointer;
            transition: all 0.15s ease;
            display: inline-flex;
            align-items: center;
            gap: 5px;
        }
        .event-filter-pill:hover {
            background: #f1f5f9;
            color: #082c50;
            border-color: #94a3b8;
        }
        .event-filter-pill.active {
            background: #082c50 !important;
            color: #ffffff !important;
            border-color: #082c50 !important;
            box-shadow: 0 2px 6px rgba(8, 44, 80, 0.25);
        }
        .event-page-btn {
            min-width: 28px;
            height: 28px;
            padding: 0 6px;
            border-radius: 6px;
            border: 1px solid #cbd5e1;
            background: #ffffff;
            color: #082c50;
            font-size: 0.75rem;
            font-weight: 700;
            cursor: pointer;
            display: inline-flex;
            align-items: center;
            justify-content: center;
            transition: all 0.15s ease;
        }
        .event-page-btn:hover:not(:disabled) {
            background: #f1f5f9;
            border-color: #082c50;
        }
        .event-page-btn.active {
            background: #082c50;
            color: #ffffff;
            border-color: #082c50;
        }
        .event-page-btn:disabled {
            opacity: 0.45;
            cursor: not-allowed;
            background: #f8fafc;
        }
        /* Mobile and Tablet Responsiveness */
        @media (max-width: 768px) {
            body, html {
                overflow-x: hidden !important;
                max-width: 100vw !important;
            }
            .console-nav-bar {
                padding: 4px !important;
                gap: 4px !important;
                overflow-x: auto !important;
                white-space: nowrap !important;
                flex-wrap: nowrap !important;
                -webkit-overflow-scrolling: touch !important;
            }
            .tab-btn {
                padding: 7px 12px !important;
                font-size: 0.8rem !important;
                flex-shrink: 0 !important;
            }
            .admin-metrics-grid {
                grid-template-columns: repeat(2, 1fr) !important;
                gap: 8px !important;
            }
            .table-responsive {
                width: 100% !important;
                overflow-x: auto !important;
                -webkit-overflow-scrolling: touch !important;
            }
            .admin-table {
                min-width: 680px !important;
            }
        }
        @media (max-width: 480px) {
            .admin-metrics-grid {
                grid-template-columns: 1fr !important;
            }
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
    </style>

    <!-- 4 Overview Metric Cards (Interactive Clickable Shortcuts) -->
    <div class="admin-metrics-grid" style="display:grid; grid-template-columns:repeat(4, 1fr); gap:16px; margin-bottom:1.75rem;">
        <div class="metric-card" onclick="switchConsoleTab('events')" title="Click to view Events Management" style="background:#ffffff; border:1px solid #e2e8f0; border-top:3.5px solid #2563eb !important; border-radius:14px; padding:1.25rem 1.4rem; box-shadow:0 4px 16px rgba(8,44,80,0.04); cursor:pointer;">
            <div style="display:flex; justify-content:space-between; align-items:center;">
                <span class="metric-label" style="font-size:0.72rem; font-weight:800; letter-spacing:0.06em; text-transform:uppercase; color:#64748b;">Total Events</span>
                <div class="metric-icon-box blue" style="width:36px; height:36px; border-radius:8px; background:#eff6ff; color:#2563eb; display:flex; align-items:center; justify-content:center;">
                    <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2">
                        <rect x="3" y="4" width="18" height="18" rx="2" ry="2"></rect>
                        <line x1="16" y1="2" x2="16" y2="6"></line>
                        <line x1="8" y1="2" x2="8" y2="6"></line>
                        <line x1="3" y1="10" x2="21" y2="10"></line>
                    </svg>
                </div>
            </div>
            <div class="metric-number" style="font-size:2.25rem; font-weight:800; color:#082c50; line-height:1; margin:8px 0 4px;"><%= (stats != null && stats.get("totalEvents") != null) ? stats.get("totalEvents") : 0 %></div>
            <div style="font-size:0.75rem; color:#475569; font-weight:700; display:flex; align-items:center; gap:5px;"><span style="display:inline-block; width:6px; height:6px; border-radius:50%; background:#2563eb;"></span> Campus Wide Events</div>
        </div>

        <div class="metric-card" onclick="switchConsoleTab('events')" title="Click to view Active Opportunities" style="background:#ffffff; border:1px solid #e2e8f0; border-top:3.5px solid #16a34a !important; border-radius:14px; padding:1.25rem 1.4rem; box-shadow:0 4px 16px rgba(8,44,80,0.04); cursor:pointer;">
            <div style="display:flex; justify-content:space-between; align-items:center;">
                <span class="metric-label" style="font-size:0.72rem; font-weight:800; letter-spacing:0.06em; text-transform:uppercase; color:#64748b;">Upcoming Events</span>
                <div class="metric-icon-box green" style="width:36px; height:36px; border-radius:8px; background:#f0fdf4; color:#16a34a; display:flex; align-items:center; justify-content:center;">
                    <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2">
                        <circle cx="12" cy="12" r="10"></circle>
                        <polyline points="12 6 12 12 16 14"></polyline>
                    </svg>
                </div>
            </div>
            <div class="metric-number" style="font-size:2.25rem; font-weight:800; color:#082c50; line-height:1; margin:8px 0 4px;"><%= (stats != null && stats.get("upcomingEvents") != null) ? stats.get("upcomingEvents") : 0 %></div>
            <div style="font-size:0.75rem; color:#15803d; font-weight:700; display:flex; align-items:center; gap:5px;"><span class="live-pulse-dot"></span> Active &amp; Open</div>
        </div>

        <div class="metric-card" onclick="switchConsoleTab('attendees')" title="Click to view Attendee Rosters" style="background:#ffffff; border:1px solid #e2e8f0; border-top:3.5px solid #d97706 !important; border-radius:14px; padding:1.25rem 1.4rem; box-shadow:0 4px 16px rgba(8,44,80,0.04); cursor:pointer;">
            <div style="display:flex; justify-content:space-between; align-items:center;">
                <span class="metric-label" style="font-size:0.72rem; font-weight:800; letter-spacing:0.06em; text-transform:uppercase; color:#64748b;">Total Registrations</span>
                <div class="metric-icon-box amber" style="width:36px; height:36px; border-radius:8px; background:#fffbeb; color:#d97706; display:flex; align-items:center; justify-content:center;">
                    <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2">
                        <path d="M17 21v-2a4 4 0 0 0-4-4H5a4 4 0 0 0-4 4v2"></path>
                        <circle cx="9" cy="7" r="4"></circle>
                        <path d="M23 21v-2a4 4 0 0 0-3-3.87"></path>
                        <path d="M16 3.13a4 4 0 0 1 0 7.75"></path>
                    </svg>
                </div>
            </div>
            <div class="metric-number" style="font-size:2.25rem; font-weight:800; color:#082c50; line-height:1; margin:8px 0 4px;"><%= (stats != null && stats.get("totalRegistrations") != null) ? stats.get("totalRegistrations") : 0 %></div>
            <div style="font-size:0.75rem; color:#b45309; font-weight:700; display:flex; align-items:center; gap:5px;"><span style="display:inline-block; width:6px; height:6px; border-radius:50%; background:#d97706;"></span> Enrolled Students</div>
        </div>

        <div class="metric-card" onclick="switchConsoleTab('events')" title="Click to view Completed Sessions" style="background:#ffffff; border:1px solid #e2e8f0; border-top:3.5px solid #64748b !important; border-radius:14px; padding:1.25rem 1.4rem; box-shadow:0 4px 16px rgba(8,44,80,0.04); cursor:pointer;">
            <div style="display:flex; justify-content:space-between; align-items:center;">
                <span class="metric-label" style="font-size:0.72rem; font-weight:800; letter-spacing:0.06em; text-transform:uppercase; color:#64748b;">Completed Events</span>
                <div class="metric-icon-box red" style="width:36px; height:36px; border-radius:8px; background:#f1f5f9; color:#475569; display:flex; align-items:center; justify-content:center;">
                    <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2">
                        <path d="M22 11.08V12a10 10 0 1 1-5.93-9.14"></path>
                        <polyline points="22 4 12 14.01 9 11.01"></polyline>
                    </svg>
                </div>
            </div>
            <div class="metric-number" style="font-size:2.25rem; font-weight:800; color:#082c50; line-height:1; margin:8px 0 4px;"><%= (stats != null && stats.get("pastEvents") != null) ? stats.get("pastEvents") : 0 %></div>
            <div style="font-size:0.75rem; color:#475569; font-weight:700; display:flex; align-items:center; gap:5px;"><span style="display:inline-block; width:6px; height:6px; border-radius:50%; background:#64748b;"></span> Concluded Events</div>
        </div>
    </div>

    <!-- ========================================================================================= -->
    <!-- MODULAR SYSTEMATIC CONSOLE NAVIGATION: FOCUS ON ONE TASK AT A TIME -->
    <!-- ========================================================================================= -->
    <div class="console-nav-bar">
        <button type="button" class="tab-btn active" id="tabBtn-events" onclick="switchConsoleTab('events')">
            <svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2"><rect x="3" y="4" width="18" height="18" rx="2" ry="2"></rect><line x1="16" y1="2" x2="16" y2="6"></line><line x1="8" y1="2" x2="8" y2="6"></line><line x1="3" y1="10" x2="21" y2="10"></line></svg>
            <span>Events Management</span>
        </button>

        <button type="button" class="tab-btn" id="tabBtn-attendees" onclick="switchConsoleTab('attendees')">
            <svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2"><path d="M16 4h2a2 2 0 0 1 2 2v14a2 2 0 0 1-2 2H6a2 2 0 0 1-2-2V6a2 2 0 0 1 2-2h2"></path><rect x="8" y="2" width="8" height="4" rx="1" ry="1"></rect></svg>
            <span>Attendee Rosters</span>
        </button>

        <% if (adminUser.isAdmin()) { %>
            <button type="button" class="tab-btn" id="tabBtn-faculty" onclick="switchConsoleTab('faculty')">
                <svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2"><path d="M17 21v-2a4 4 0 0 0-4-4H5a4 4 0 0 0-4 4v2"></path><circle cx="9" cy="7" r="4"></circle><path d="M23 21v-2a4 4 0 0 0-3-3.87"></path><path d="M16 3.13a4 4 0 0 1 0 7.75"></path></svg>
                <span>Faculty Council</span>
            </button>

            <button type="button" class="tab-btn" id="tabBtn-leadership" onclick="switchConsoleTab('leadership')">
                <svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2"><path d="M3 21h18M3 10h18M5 10v11M19 10v11M9 10v11M15 10v11M12 2l10 5H2l10-5z"></path></svg>
                <span>Council Leadership</span>
            </button>

            <button type="button" class="tab-btn" id="tabBtn-audit" onclick="switchConsoleTab('audit')">
                <svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2"><rect x="3" y="11" width="18" height="11" rx="2" ry="2"></rect><path d="M7 11V7a5 5 0 0 1 10 0v4"></path></svg>
                <span>Audit &amp; Compliance Logs</span>
            </button>
        <% } %>

        <% if (adminUser.isClubPresident()) { %>
            <button type="button" class="tab-btn" id="tabBtn-handover" onclick="switchConsoleTab('handover')">
                <svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2"><path d="M17 21v-2a4 4 0 0 0-4-4H5a4 4 0 0 0-4 4v2"></path><circle cx="9" cy="7" r="4"></circle><path d="M23 21v-2a4 4 0 0 0-3-3.87"></path><path d="M16 3.13a4 4 0 0 1 0 7.75"></path></svg>
                <span>Tenure Succession</span>
            </button>
        <% } %>
    </div>


    <!-- ========================================================================================= -->
    <!-- 1. EVENTS MANAGEMENT PANE (DEFAULT FOCUSED VIEW) -->
    <!-- ========================================================================================= -->
    <div id="pane-events" class="console-pane active">
        <div class="card" style="margin-bottom: 2rem; overflow:hidden;">
            <div style="padding: 1.35rem 1.75rem; border-bottom: 1px solid #e2e8f0; display:flex; justify-content:space-between; align-items:center; flex-wrap:wrap; gap:12px; background:#ffffff;">
                <div>
                    <h3 style="font-size: 1.25rem; font-weight: 800; color: #082c50; margin:0; line-height:1.2;">
                        <%= adminUser.isAdmin() ? "All Platform Events Directory" : ("Events Managed by " + adminUser.getClubName()) %>
                    </h3>
                    <p style="font-size:0.825rem; color:#64748b; margin:3px 0 0;">
                        Manage active event listings, broadcast official WhatsApp flyers to students, or update schedules.
                    </p>
                </div>
                <div style="display:flex; align-items:center; gap:10px; flex-wrap:wrap;">
                    <div style="position:relative;">
                        <input type="text" id="eventsSearchInput" onkeyup="filterEventsTable()" placeholder="Search events, venue, dept..." style="padding: 8px 14px 8px 36px; font-size: 0.85rem; font-weight:500; border: 1px solid #cbd5e1; border-radius: 8px; width: 250px; background:#f8fafc; transition:all 0.2s;">
                        <svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="#64748b" stroke-width="2.2" style="position:absolute; left:11px; top:50%; transform:translateY(-50%); pointer-events:none;"><circle cx="11" cy="11" r="8"></circle><line x1="21" y1="21" x2="16.65" y2="16.65"></line></svg>
                    </div>
                </div>
            </div>

            <% 
                int pendingEventCount = 0;
                if (events != null) {
                    for (Event evItem : events) {
                        if ("Pending Approval".equalsIgnoreCase(evItem.getStatus())) pendingEventCount++;
                    }
                }
                if (adminUser.isAdmin() && pendingEventCount > 0) {
            %>
                <div style="background:#fffbeb; border:1px solid #fef3c7; border-left:4px solid #f59e0b; border-radius:8px; padding:0.85rem 1.25rem; margin:1rem 1.5rem 0.5rem; display:flex; align-items:center; justify-content:space-between; gap:12px;">
                    <div style="display:flex; align-items:center; gap:10px;">
                        <span style="display:inline-flex; align-items:center; justify-content:center; width:28px; height:28px; border-radius:50%; background:#fef3c7; color:#d97706;"><svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5"><circle cx="12" cy="12" r="10"/><polyline points="12 6 12 12 16 14"/></svg></span>
                        <div>
                            <strong style="color:#92400e; font-size:0.9rem;">Event Publication Approvals Required:</strong>
                            <span style="color:#78350f; font-size:0.85rem;"> <%= pendingEventCount %> event(s) submitted by student club presidents are pending review. They are hidden from students until you confirm &amp; publish them.</span>
                        </div>
                    </div>
                </div>
            <% } %>

            <!-- Event Directory Sub-Filter & Page Size Bar (Scalability for 100-150+ Events) -->
            <div style="padding: 0.75rem 1.5rem; background:#f8fafc; border-bottom: 1px solid var(--border-color); display:flex; justify-content:space-between; align-items:center; flex-wrap:wrap; gap:10px;">
                <div style="display:inline-flex; gap:6px; flex-wrap:wrap;" id="eventStatusFilterGroup">
                    <button type="button" class="event-filter-pill active" onclick="setEventStatusFilter('', this)">
                        All Events (<span id="evCount_all"><%= events != null ? events.size() : 0 %></span>)
                    </button>
                    <button type="button" class="event-filter-pill" onclick="setEventStatusFilter('Published', this)">
                        Published (<span id="evCount_pub">0</span>)
                    </button>
                    <button type="button" class="event-filter-pill" onclick="setEventStatusFilter('Completed', this)">
                        Completed (<span id="evCount_comp">0</span>)
                    </button>
                    <% if (adminUser.isAdmin()) { %>
                        <button type="button" class="event-filter-pill" onclick="setEventStatusFilter('Pending Approval', this)">
                            Pending Review (<span id="evCount_pend"><%= pendingEventCount %></span>)
                        </button>
                    <% } %>
                </div>

                <div style="display:flex; align-items:center; gap:8px;">
                    <span style="font-size:0.75rem; color:#64748b; font-weight:600;">Show:</span>
                    <select id="eventPageSizeSelect" onchange="changeEventPageSize(this.value)" style="font-size:0.78rem; font-weight:700; color:#082c50; background:#fff; border:1px solid #cbd5e1; border-radius:6px; padding:3px 8px; cursor:pointer;">
                        <option value="10" selected>10 per page</option>
                        <option value="25">25 per page</option>
                        <option value="50">50 per page</option>
                        <option value="all">All events</option>
                    </select>
                </div>
            </div>

            <div class="table-responsive">
                <table class="admin-table" id="eventsAdminTable">
                    <thead>
                        <tr>
                            <th style="min-width: 200px;">Event Title</th>
                            <th>Category</th>
                            <th>Department</th>
                            <th style="min-width: 110px;">Date &amp; Time</th>
                            <th style="min-width: 150px;">Registrations &amp; Attendance</th>
                            <th>Venue</th>
                            <th>Status</th>
                            <th style="min-width: 120px; text-align:right;">Actions</th>
                        </tr>
                    </thead>
                    <tbody>
                        <% if (events != null && !events.isEmpty()) { 
                            for (Event e : events) { 
                        %>
                            <tr class="event-table-row"
                                data-status="<%= (e.isPastEvent() || "Completed".equalsIgnoreCase(e.getStatus())) ? "Completed" : e.getStatus() %>"
                                data-title="<%= util.SecurityUtil.escapeHtml(e.getTitle()).toLowerCase() %>"
                                data-organizer="<%= util.SecurityUtil.escapeHtml(e.getOrganizerName()).toLowerCase() %>"
                                data-category="<%= util.SecurityUtil.escapeHtml(e.getCategory()).toLowerCase() %>"
                                data-dept="<%= util.SecurityUtil.escapeHtml(e.getDepartment()).toLowerCase() %>"
                                data-venue="<%= util.SecurityUtil.escapeHtml(e.getVenue()).toLowerCase() %>">
                                <td>
                                    <a href="<%= request.getContextPath() %>/event-details?id=<%= e.getId() %>" style="font-weight: 700; color: var(--ltce-blue-dark); text-decoration:none;"><%= util.SecurityUtil.escapeHtml(e.getTitle()) %></a>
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
                                <td style="white-space:nowrap;">
                                    <div style="display:flex; flex-direction:column; gap:5px; min-width:145px;">
                                        <div style="display:flex; align-items:center; justify-content:space-between; font-size:0.75rem;">
                                            <span style="color:#475569; font-weight:600;">
                                                Enrolled: <strong style="color:#1e3a8a;"><%= e.getRegisteredCount() %></strong>
                                            </span>
                                            <span style="color:#15803d; font-weight:700;">
                                                <%= e.getAttendedCount() %> (<%= e.getRegisteredCount() > 0 ? (int)Math.round((e.getAttendedCount() * 100.0) / e.getRegisteredCount()) : 0 %>%)
                                            </span>
                                        </div>
                                        <div style="height:4px; width:100%; background:#e2e8f0; border-radius:2px; overflow:hidden;">
                                            <div style="height:100%; width:<%= e.getRegisteredCount() > 0 ? Math.min(100, (int)Math.round((e.getAttendedCount() * 100.0) / e.getRegisteredCount())) : 0 %>%; background:#16a34a; border-radius:2px;"></div>
                                        </div>
                                        <div>
                                            <a href="<%= request.getContextPath() %>/admin/registrations?eventId=<%= e.getId() %>" style="display:inline-flex; align-items:center; justify-content:center; gap:5px; font-size:0.72rem; font-weight:700; padding:3px 8px; border-radius:5px; background:#f8fafc; border:1px solid #cbd5e1; color:#082c50; text-decoration:none; width:100%; box-sizing:border-box; transition:all 0.15s ease;" onmouseover="this.style.background='#082c50'; this.style.color='#ffffff'; this.style.borderColor='#082c50';" onmouseout="this.style.background='#f8fafc'; this.style.color='#082c50'; this.style.borderColor='#cbd5e1';" title="Manage attendee checklist">
                                                <svg width="11" height="11" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5"><polyline points="20 6 9 17 4 12"/></svg>
                                                <span><%= adminUser.isAdmin() ? "View Attendance" : "Checklist" %> &rarr;</span>
                                            </a>
                                        </div>
                                    </div>
                                </td>
                                <td style="font-size:0.825rem; color:#475569;"><%= util.SecurityUtil.escapeHtml(e.getVenue()) %></td>
                                <td>
                                    <% if (e.isPastEvent() || "Completed".equalsIgnoreCase(e.getStatus())) { %>
                                        <span class="seat-status-pill closed" style="font-size:0.725rem; background:#f1f5f9; color:#475569; border:1px solid #cbd5e1; font-weight:700;">Completed</span>
                                    <% } else if ("Published".equalsIgnoreCase(e.getStatus())) { %>
                                        <span class="seat-status-pill open" style="font-size:0.725rem;">Published</span>
                                    <% } else if ("Draft".equalsIgnoreCase(e.getStatus())) { %>
                                        <span class="seat-status-pill closed" style="font-size:0.725rem; background:#f1f5f9; color:#475569;">Draft</span>
                                    <% } else if ("Pending Approval".equalsIgnoreCase(e.getStatus())) { %>
                                        <span class="seat-status-pill" style="font-size:0.725rem; background:#fef3c7; color:#b45309; border:1px solid #fde68a; font-weight:700; display:inline-flex; align-items:center; gap:4px;"><svg width="12" height="12" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><circle cx="12" cy="12" r="10"/><polyline points="12 6 12 12 16 14"/></svg><span>Pending Approval</span></span>
                                    <% } else if ("Rejected".equalsIgnoreCase(e.getStatus())) { %>
                                        <span class="seat-status-pill closed" style="font-size:0.725rem; background:#fee2e2; color:#b91c1c;">Rejected</span>
                                    <% } else { %>
                                        <span class="seat-status-pill closed" style="font-size:0.725rem;"><%= util.SecurityUtil.escapeHtml(e.getStatus()) %></span>
                                    <% } %>
                                </td>
                                <td style="text-align:right;">
                                    <div style="display:inline-flex; gap:6px; align-items:center;">
                                        <% if (adminUser.isAdmin() && "Pending Approval".equalsIgnoreCase(e.getStatus())) { %>
                                            <form action="<%= request.getContextPath() %>/admin/update-event-status" method="POST" style="display:inline; margin:0;">
                                                <input type="hidden" name="csrfToken" value="<%= util.SecurityUtil.getOrCreateCsrfToken(session) %>">
                                                <input type="hidden" name="eventId" value="<%= e.getId() %>">
                                                <input type="hidden" name="newStatus" value="Published">
                                                <button type="submit" class="btn btn-xs" style="background:#15803d; color:#fff; padding:4px 9px; font-size:0.72rem; font-weight:700; border-radius:6px; border:none; cursor:pointer;" title="Confirm and Publish Event for all students">
                                                    &#10003; Confirm &amp; Publish
                                                </button>
                                            </form>
                                            <form action="<%= request.getContextPath() %>/admin/update-event-status" method="POST" style="display:inline; margin:0;">
                                                <input type="hidden" name="csrfToken" value="<%= util.SecurityUtil.getOrCreateCsrfToken(session) %>">
                                                <input type="hidden" name="eventId" value="<%= e.getId() %>">
                                                <input type="hidden" name="newStatus" value="Rejected">
                                                <button type="submit" class="btn btn-xs" style="background:#fee2e2; color:#b91c1c; padding:4px 9px; font-size:0.72rem; font-weight:700; border-radius:6px; border:1px solid #fecaca; cursor:pointer;" title="Reject Event">
                                                    &#10005; Reject
                                                </button>
                                            </form>
                                        <% } else if (adminUser.isClubPresident() && !adminUser.isAdmin() && "Pending Approval".equalsIgnoreCase(e.getStatus())) { %>
                                            <span style="font-size:0.72rem; color:#b45309; background:#fffbeb; padding:3px 7px; border-radius:4px; border:1px solid #fef3c7; font-weight:600; display:inline-flex; align-items:center; gap:4px;" title="Awaiting central faculty confirmation before becoming visible to all students"><svg width="12" height="12" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><circle cx="12" cy="12" r="10"/><polyline points="12 6 12 12 16 14"/></svg><span>Under Faculty Review</span></span>
                                        <% } %>
                                        <button type="button" class="btn btn-outline btn-xs" 
                                                data-id="<%= e.getId() %>"
                                                data-title="<%= util.SecurityUtil.escapeHtml(e.getTitle()) %>"
                                                data-org="<%= util.SecurityUtil.escapeHtml(e.getOrganizerName()) %>"
                                                data-date="<%= e.getEventDate() != null ? e.getEventDate().toString() : "" %>"
                                                data-time="<%= e.getStartTime() != null ? util.SecurityUtil.escapeHtml(e.getStartTime()) : "" %>"
                                                data-venue="<%= e.getVenue() != null ? util.SecurityUtil.escapeHtml(e.getVenue()) : "" %>"
                                                data-attendance="<%= e.getAttendance() != null ? util.SecurityUtil.escapeHtml(e.getAttendance()) : "" %>"
                                                data-link="<%= request.getContextPath() %>/event-details?id=<%= e.getId() %>"
                                                onclick="triggerWhatsAppModal(this)"
                                                style="padding: 4px 9px; border-color:#86efac; color:#15803d; background:#f0fdf4; font-weight:700; display:inline-flex; align-items:center; gap:5px; vertical-align:middle; cursor:pointer; white-space:nowrap;" 
                                                title="Official WhatsApp Broadcast Circular">
                                            <svg width="13" height="13" viewBox="0 0 24 24" fill="#25d366" style="flex-shrink:0;">
                                                <path d="M12.031 6.172c-3.181 0-5.767 2.586-5.768 5.766-.001 1.298.38 2.27 1.019 3.287l-.582 2.128 2.182-.573c.978.58 1.911.928 3.145.929 3.178 0 5.767-2.587 5.768-5.766.001-3.187-2.575-5.77-5.764-5.771zm3.392 8.244c-.144.405-.837.774-1.17.824-.312.045-.698.077-2.036-.477-1.713-.709-2.825-2.457-2.91-2.57-.086-.114-.689-.917-.689-1.748 0-.832.433-1.242.588-1.401.155-.16.339-.199.452-.199.113 0 .226.001.325.006.103.005.241-.039.377.288.144.348.491 1.202.535 1.29.043.088.072.19.014.305-.058.114-.087.185-.174.286-.087.102-.183.228-.261.306-.088.088-.18.183-.077.36.103.177.458.756.983 1.224.676.602 1.246.789 1.423.876.177.088.281.077.386-.044.105-.121.452-.527.573-.708.12-.18.241-.151.405-.091.164.061 1.042.491 1.221.58.179.088.298.133.342.207.044.075.044.433-.1 1.008z"/>
                                                <path fill-rule="evenodd" clip-rule="evenodd" d="M12 2C6.477 2 2 6.477 2 12c0 1.89.525 3.66 1.438 5.168L2 22l4.975-1.396A9.956 9.956 0 0 0 12 22c5.523 0 10-4.477 10-10S17.523 2 12 2zm0 18.2c-1.637 0-3.153-.497-4.42-1.353l-.317-.215-3.048.855.856-2.973-.232-.338C3.896 14.86 3.4 13.483 3.4 12 3.4 7.258 7.258 3.4 12 3.4c4.742 0 8.6 3.858 8.6 8.6 0 4.742-3.858 8.6-8.6 8.6z"/>
                                            </svg>
                                            <span>WhatsApp</span>
                                        </button>
                                        <button type="button" class="btn btn-outline btn-xs"
                                                data-event-id="<%= e.getId() %>"
                                                data-title="<%= util.SecurityUtil.escapeHtml(e.getTitle()) %>"
                                                data-drive-url="<%= util.SecurityUtil.escapeHtml(e.getCertificateDriveUrl()) %>"
                                                onclick="openCertLinkModal(this)"
                                                style="padding: 4px 8px; border-color:#fcd34d; color:#92400e; background:#fffbeb; font-weight:700;"
                                                title="Manage Certificate Google Drive Link">
                                            <%= e.hasCertificateDriveUrl() ? "Cert Link" : "Add Cert" %>
                                        </button>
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

            <!-- Systematic Pagination Bar for High Event Volumes (100-150+ Events) -->
            <div id="eventsPaginationBar" style="padding: 0.85rem 1.5rem; background:#ffffff; border-top: 1px solid var(--border-color); display:flex; justify-content:space-between; align-items:center; flex-wrap:wrap; gap:10px;">
                <div style="font-size:0.8rem; color:#64748b; font-weight:600;" id="eventsPaginationSummary">
                    Showing 1 to <%= Math.min(10, events != null ? events.size() : 0) %> of <%= events != null ? events.size() : 0 %> events
                </div>
                <div id="eventsPaginationControls" style="display:inline-flex; gap:4px; align-items:center;">
                    <!-- Dynamically populated by JS: [«] [‹] (1) 2 [›] [»] -->
                </div>
            </div>
        </div>
    </div>

    <!-- ========================================================================================= -->
    <!-- 2. ATTENDEE ROSTERS PANE -->
    <!-- ========================================================================================= -->
    <div id="pane-attendees" class="console-pane">
        <div class="card" style="overflow:hidden; margin-bottom: 2rem;">
            <!-- Header -->
            <div style="padding: 1.25rem 1.5rem; border-bottom: 1px solid var(--border-color); display:flex; justify-content:space-between; align-items:center; flex-wrap:wrap; gap:12px;">
                <div>
                    <h3 style="font-size: 1.15rem; font-weight: 800; color: var(--ltce-navy); margin:0; display:flex; align-items:center; gap:8px;">
                        <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="#2563eb" stroke-width="2.2"><path d="M17 21v-2a4 4 0 0 0-4-4H5a4 4 0 0 0-4 4v2"></path><circle cx="9" cy="7" r="4"></circle><path d="M23 21v-2a4 4 0 0 0-3-3.87"></path><path d="M16 3.13a4 4 0 0 1 0 7.75"></path></svg>
                        <span>Attendee Rosters &amp; Student Registrations</span>
                    </h3>
                    <p style="font-size:0.8rem; color:var(--text-muted); margin:3px 0 0;">
                        Department attendance records, division-wise segregation, and official print rosters.
                    </p>
                </div>
                <div style="display:flex; align-items:center; gap:8px; flex-wrap:wrap;">
                    <a href="<%= request.getContextPath() %>/admin/registrations" class="btn btn-primary btn-sm" style="font-size:0.8rem; font-weight:700; background:<%= themeColor %>; border-color:<%= themeColor %>;">
                        <%= adminUser.isAdmin() ? "Full Attendance &amp; Roster Portal &rarr;" : "Full Checklist Portal &rarr;" %>
                    </a>
                </div>
            </div>

            <%
    int dTotalRegs = (recentRegs != null) ? recentRegs.size() : 0;
    int dDivACount = 0, dDivBCount = 0, dDivCCount = 0;
    int dFeCount = 0, dSeCount = 0, dTeCount = 0, dBeCount = 0;
    if (recentRegs != null) {
        for (Registration regCheck : recentRegs) {
            String yr = regCheck.getUserYear() != null ? regCheck.getUserYear().toUpperCase() : "";
            if (yr.contains("FE") || yr.contains("1ST") || yr.contains("FIRST")) dFeCount++;
            else if (yr.contains("SE") || yr.contains("2ND") || yr.contains("SECOND")) dSeCount++;
            else if (yr.contains("TE") || yr.contains("3RD") || yr.contains("THIRD")) dTeCount++;
            else if (yr.contains("BE") || yr.contains("4TH") || yr.contains("FINAL")) dBeCount++;

            String div = regCheck.getUserDivision() != null ? regCheck.getUserDivision().trim().toUpperCase() : "A";
            if ("A".equals(div)) dDivACount++;
            else if ("B".equals(div)) dDivBCount++;
            else if ("C".equals(div)) dDivCCount++;
        }
    }
%>
            <!-- Event-wise Attendance Cards Grid (Quick Event Stats) -->
            <% if (events != null && !events.isEmpty()) { %>
                <div style="padding: 1.15rem 1.5rem 1rem; background: #f8fafc; border-bottom: 1px solid var(--border-color);">
                    <div style="font-size: 0.78rem; font-weight: 800; color: #082c50; text-transform: uppercase; letter-spacing: 0.05em; margin-bottom: 0.85rem; display:flex; align-items:center; justify-content:space-between; flex-wrap:wrap; gap:10px;">
                        <div style="display:flex; align-items:center; gap:10px; flex-wrap:wrap;">
                            <span>Event Portfolios (<span id="rosterEventTotalCount"><%= events.size() %></span> Events)</span>
                            <div style="position:relative;">
                                <input type="text" id="rosterEventSearchInput" onkeyup="filterRosterEventPortfolios()" placeholder="Filter event portfolios..." style="padding:4px 8px 4px 26px; font-size:0.75rem; border:1px solid #cbd5e1; border-radius:6px; width:180px;">
                                <svg width="12" height="12" viewBox="0 0 24 24" fill="none" stroke="#94a3b8" stroke-width="2" style="position:absolute; left:8px; top:50%; transform:translateY(-50%); pointer-events:none;"><circle cx="11" cy="11" r="8"></circle><line x1="21" y1="21" x2="16.65" y2="16.65"></line></svg>
                            </div>
                        </div>
                        <div style="display:flex; align-items:center; gap:8px;">
                            <button type="button" id="btnToggleAllPortfolios" onclick="toggleAllPortfolios()" style="font-size:0.72rem; font-weight:700; color:#082c50; background:#f1f5f9; border:1px solid #cbd5e1; padding:3px 10px; border-radius:6px; cursor:pointer; display:<%= events.size() > 6 ? "inline-flex" : "none" %>; align-items:center; gap:4px;">
                                <span id="togglePortfoliosText">View All <%= events.size() %> Events &darr;</span>
                            </button>
                            <button type="button" id="btnResetAllEvents" onclick="selectDashboardEvent('', 'All Campus Events', 'All Organizers', '', <%= dTotalRegs %>, 0, false)" style="font-size:0.75rem; font-weight:700; color:#082c50; background:#fff; border:1px solid #cbd5e1; padding:3px 12px; border-radius:20px; cursor:pointer; display:inline-flex; align-items:center; gap:5px; transition:all 0.15s ease;">
                                <span>Show All Events (<%= dTotalRegs %>)</span>
                            </button>
                        </div>
                    </div>
                    <div style="display: grid; grid-template-columns: repeat(auto-fill, minmax(320px, 1fr)); gap: 14px; margin-bottom: 0.25rem;">
                        <% 
                            int cardIdx = 0;
                            for (Event evCard : events) { 
                                int regC = evCard.getRegisteredCount();
                                int attC = evCard.getAttendedCount();
                                int pct = regC > 0 ? (int) Math.round((attC * 100.0) / regC) : 0;
                                boolean hideInit = (cardIdx >= 6);
                                cardIdx++;
                        %>
                            <div class="event-roster-card" id="evCard_<%= evCard.getId() %>"
                                 data-title="<%= util.SecurityUtil.escapeHtml(evCard.getTitle()).toLowerCase() %>"
                                 data-organizer="<%= util.SecurityUtil.escapeHtml(evCard.getOrganizerName()).toLowerCase() %>"
                                 <%= hideInit ? "data-overflow-card=\"true\" style=\"display:none;\"" : "" %> onclick="selectDashboardEvent('<%= evCard.getId() %>', '<%= util.SecurityUtil.escapeHtml(evCard.getTitle()).replace("'", "\\'") %>', '<%= util.SecurityUtil.escapeHtml(evCard.getOrganizerName()).replace("'", "\\'") %>', '<%= evCard.getFormattedDate() %>', <%= regC %>, <%= attC %>, true)" style="background: #fff; border: 1.5px solid #e2e8f0; border-radius: 12px; padding: 1.1rem 1.25rem; display: flex; flex-direction: column; justify-content: space-between; gap: 12px; box-shadow: 0 1px 3px rgba(0,0,0,0.03); cursor:pointer; transition: all 0.2s cubic-bezier(0.16, 1, 0.3, 1);">
                                <div>
                                    <div style="display: flex; justify-content: space-between; align-items: center; gap: 8px; margin-bottom: 8px;">
                                        <span style="font-size: 0.72rem; font-weight: 800; color: #082c50; background: #e0f2fe; padding: 3px 8px; border-radius: 4px; letter-spacing: 0.02em;">
                                            <%= util.SecurityUtil.escapeHtml(evCard.getOrganizerName()) %>
                                        </span>
                                        <span style="font-size: 0.75rem; color: #64748b; font-weight: 600;">
                                            <%= evCard.getFormattedDate() %>
                                        </span>
                                    </div>
                                    <div style="font-size: 0.95rem; font-weight: 800; color: #082c50; line-height: 1.4;">
                                        <%= util.SecurityUtil.escapeHtml(evCard.getTitle()) %>
                                    </div>
                                </div>

                                <!-- Attendance Progress & Metrics -->
                                <div>
                                    <div style="display: flex; justify-content: space-between; align-items: center; font-size: 0.78rem; margin-bottom: 6px;">
                                        <span style="color: #475569; font-weight: 600;">
                                            Enrolled: <strong style="color: #082c50;"><%= regC %></strong>
                                        </span>
                                        <span style="color: <%= attC > 0 ? "#15803d" : "#64748b" %>; font-weight: 700;">
                                            Attended: <strong><%= attC %></strong> (<%= pct %>%)
                                        </span>
                                    </div>
                                    <div style="height: 5px; background: #f1f5f9; border-radius: 999px; overflow: hidden; margin-bottom: 12px;">
                                        <div style="height: 100%; width: <%= Math.min(100, pct) %>%; background: <%= pct > 0 ? "#16a34a" : "#cbd5e1" %>; border-radius: 999px; transition: width 0.3s ease;"></div>
                                    </div>

                                    <!-- Single Clean Action Row -->
                                    <div style="display: flex; align-items: center; justify-content: space-between; gap: 8px;">
                                        <span id="cardStatus_<%= evCard.getId() %>" class="card-select-hint" style="font-size: 0.75rem; font-weight: 700; color: #082c50; background: #f1f5f9; padding: 3px 8px; border-radius: 6px; display: inline-flex; align-items: center; gap: 4px; transition: all 0.15s ease;">
                                            View Students &rarr;
                                        </span>
                                        <a href="<%= request.getContextPath() %>/admin/registrations?eventId=<%= evCard.getId() %>" class="btn btn-xs" style="font-size: 0.75rem; font-weight: 700; padding: 4px 12px; border-radius: 6px; border: 1px solid #cbd5e1; color: #082c50; background: #ffffff; text-decoration: none; display: inline-flex; align-items: center; gap: 4px;" onclick="event.stopPropagation();" title="Open full attendance checklist">
                                            <span>Mark Attendance &rarr;</span>
                                        </a>
                                    </div>
                                </div>
                            </div>
                        <% } %>
                    </div>
                </div>
            <% } %>

            <!-- Active Event Header Banner & Action Toolbar -->
            <div id="activeEventBanner" style="padding: 0.9rem 1.5rem; background: #eff6ff; border-bottom: 1px solid #bfdbfe; display:flex; justify-content:space-between; align-items:center; flex-wrap:wrap; gap:12px;">
                <div>
                    <div style="font-size: 0.7rem; font-weight: 800; color: #1e40af; text-transform: uppercase; letter-spacing: 0.05em; display:flex; align-items:center; gap:6px;">
                        <span style="display:inline-block; width:8px; height:8px; border-radius:50%; background:#2563eb;"></span>
                        <span id="activeEventBadge">ACTIVE ROSTER: ALL CAMPUS EVENTS</span>
                    </div>
                    <div style="font-size: 1.05rem; font-weight: 800; color: #082c50; margin-top: 2px;" id="activeEventTitle">
                        All Registered Students
                    </div>
                    <div style="font-size: 0.78rem; color: #64748b; margin-top: 2px;" id="activeEventMeta">
                        All verified student registrations across college chapters.
                    </div>
                </div>

                <!-- Action Toolbar: Mark Attendance + Print Official Roster Dropdown + Export CSV -->
                <div style="display:flex; align-items:center; gap:8px; flex-wrap:wrap;">
                    <a id="btnTakeChecklist" href="<%= request.getContextPath() %>/admin/registrations" class="btn btn-sm" style="background:#082c50; color:#fff; font-weight:700; font-size:0.78rem; padding:6px 13px; border-radius:7px; display:inline-flex; align-items:center; gap:6px; text-decoration:none; box-shadow:0 1px 3px rgba(8,44,80,0.15); transition:all 0.15s ease;">
                        <svg width="13" height="13" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5"><polyline points="9 11 12 14 22 4"/><path d="M21 12v7a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2h11"/></svg>
                        <span id="takeChecklistText">Mark Attendance &rarr;</span>
                    </a>

                    <!-- Print Official Roster Split Dropdown -->
                    <div class="dropdown" style="position:relative; display:inline-block;">
                        <div style="display:inline-flex; border-radius:7px; box-shadow:0 1px 3px rgba(8,44,80,0.15); border:1.5px solid #082c50; overflow:hidden;">
                            <button type="button" class="btn btn-sm" onclick="triggerDashboardPrint(null, null)" style="background:#ffffff; color:#082c50; font-weight:800; font-size:0.78rem; padding:6px 13px; border:none; cursor:pointer; display:inline-flex; align-items:center; gap:6px; transition:all 0.15s ease;" title="Print official attendance roster">
                                <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="#082c50" stroke-width="2.2"><polyline points="6 9 6 2 18 2 18 9"></polyline><path d="M6 18H4a2 2 0 0 1-2-2v-5a2 2 0 0 1 2-2h16a2 2 0 0 1 2 2v5a2 2 0 0 1-2 2h-2"></path><rect x="6" y="14" width="12" height="8"></rect></svg>
                                <span>Print Official Roster</span>
                            </button>
                            <button type="button" class="btn btn-sm" onclick="toggleDashboardPrintDropdown(event)" style="background:#f8fafc; border:none; border-left:1.5px solid #082c50; color:#082c50; font-weight:800; font-size:0.78rem; padding:6px 9px; cursor:pointer; display:inline-flex; align-items:center; justify-content:center; transition:all 0.15s ease;" title="Choose specific year or class roster">
                                <svg width="10" height="10" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5"><polyline points="6 9 12 15 18 9"/></svg>
                            </button>
                        </div>
                        <div id="dashboardPrintDropdown" class="print-dropdown-menu" style="display:none; position:absolute; right:0; top:calc(100% + 6px);">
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
                                <div style="display:flex; align-items:center; gap:6px;"><span style="font-size:0.65rem; font-weight:800; background:rgba(255,255,255,0.18); padding:3px 8px; border-radius:999px; letter-spacing:0.04em; color:#fff;">PDF Print</span><button type="button" onclick="closeDashboardPrintDropdown()" style="background:none; border:none; color:#fff; cursor:pointer; font-size:1.15rem; line-height:1; padding:0 4px;" title="Close">&times;</button></div>
                            </div>

                            <!-- Primary Roster Options: Exactly 2 options as requested -->
                            <a href="javascript:void(0)" onclick="triggerDashboardPrint('', '')" class="dropdown-item-premium">
                                <div class="item-icon-box navy">
                                    <svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2"><path d="M17 21v-2a4 4 0 0 0-4-4H5a4 4 0 0 0-4 4v2"/><circle cx="9" cy="7" r="4"/><path d="M23 21v-2a4 4 0 0 0-3-3.87"/><path d="M16 3.13a4 4 0 0 1 0 7.75"/></svg>
                                </div>
                                <div class="item-text-group">
                                    <div class="item-title">All Registered Students</div>
                                    <div class="item-sub">Complete event roster &bull; All enrolled students</div>
                                </div>
                                <span class="item-pill-badge navy">All Students &rarr;</span>
                            </a>
                            <a href="javascript:void(0)" onclick="triggerDashboardPrint('', 'ATTENDED')" class="dropdown-item-premium highlight-green">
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
                            <a href="javascript:void(0)" onclick="triggerDashboardPrint('FE', '')" class="dropdown-item-premium">
                                <div class="item-year-chip">FE</div>
                                <div class="item-text-group">
                                    <div class="item-title">First Year (FE) Official Roster</div>
                                    <div class="item-sub">First Year Engineering Class Cohort</div>
                                </div>
                                <span class="item-pill-action">Print FE &rarr;</span>
                            </a>
                            <a href="javascript:void(0)" onclick="triggerDashboardPrint('SE', '')" class="dropdown-item-premium">
                                <div class="item-year-chip">SE</div>
                                <div class="item-text-group">
                                    <div class="item-title">Second Year (SE) Official Roster</div>
                                    <div class="item-sub">Second Year Engineering Class Cohort</div>
                                </div>
                                <span class="item-pill-action">Print SE &rarr;</span>
                            </a>
                            <a href="javascript:void(0)" onclick="triggerDashboardPrint('TE', '')" class="dropdown-item-premium">
                                <div class="item-year-chip">TE</div>
                                <div class="item-text-group">
                                    <div class="item-title">Third Year (TE) Official Roster</div>
                                    <div class="item-sub">Third Year Engineering Class Cohort</div>
                                </div>
                                <span class="item-pill-action">Print TE &rarr;</span>
                            </a>
                            <a href="javascript:void(0)" onclick="triggerDashboardPrint('BE', '')" class="dropdown-item-premium">
                                <div class="item-year-chip">BE</div>
                                <div class="item-text-group">
                                    <div class="item-title">Final Year (BE) Official Roster</div>
                                    <div class="item-sub">Graduating Class Cohort Record</div>
                                </div>
                                <span class="item-pill-action">Print BE &rarr;</span>
                            </a>
                        </div>
                    </div>

                    <!-- Clean Secondary CSV Export Link -->
                    <a id="btnExportCsv" href="<%= request.getContextPath() %>/admin/export-registrations?format=detailed" class="btn btn-sm" style="background:#fff; border:1px solid #cbd5e1; color:#475569; font-weight:600; font-size:0.78rem; padding:6px 12px; border-radius:7px; display:inline-flex; align-items:center; gap:6px; text-decoration:none;" title="Export CSV spreadsheet for backup and Excel">
                        <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M21 15v4a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2v-4"></path><polyline points="7 10 12 15 17 10"></polyline><line x1="12" y1="15" x2="12" y2="3"></line></svg>
                        <span>Download CSV</span>
                    </a>
                </div>
            </div>

            <!-- Secondary Interactive Filter Bar: Year Tabs, Division Tabs, Status Filter, Search, and Live Count -->
            <div style="padding: 0.75rem 1.5rem; background:#ffffff; border-bottom: 1px solid var(--border-color); display:flex; justify-content:space-between; align-items:center; flex-wrap:wrap; gap:10px;">
                <!-- Year Segregation Tabs -->
                <div style="display:flex; align-items:center; gap:6px; flex-wrap:wrap;">
                    <span style="font-size:0.75rem; font-weight:800; color:#64748b; text-transform:uppercase; letter-spacing:0.04em; margin-right:4px;">Year:</span>
                    <button type="button" class="filter-tab-pill active" id="btnYr_all" onclick="setDashboardYear('', this)">
                        All Years <span class="pill-count" id="countYr_all">(<%= dTotalRegs %>)</span>
                    </button>
                    <button type="button" class="filter-tab-pill" id="btnYr_FE" onclick="setDashboardYear('FE', this)">
                        FE <span class="pill-count" id="countYr_FE">(<%= dFeCount %>)</span>
                    </button>
                    <button type="button" class="filter-tab-pill" id="btnYr_SE" onclick="setDashboardYear('SE', this)">
                        SE <span class="pill-count" id="countYr_SE">(<%= dSeCount %>)</span>
                    </button>
                    <button type="button" class="filter-tab-pill" id="btnYr_TE" onclick="setDashboardYear('TE', this)">
                        TE <span class="pill-count" id="countYr_TE">(<%= dTeCount %>)</span>
                    </button>
                    <button type="button" class="filter-tab-pill" id="btnYr_BE" onclick="setDashboardYear('BE', this)">
                        BE <span class="pill-count" id="countYr_BE">(<%= dBeCount %>)</span>
                    </button>
                </div>

                <!-- Division Segregation Tabs -->
                <div style="display:flex; align-items:center; gap:6px; flex-wrap:wrap;">
                    <span style="font-size:0.75rem; font-weight:800; color:#64748b; text-transform:uppercase; letter-spacing:0.04em; margin-right:4px;">Division:</span>
                    <button type="button" class="filter-tab-pill active" id="btnDiv_all" onclick="setDashboardDiv('', this)">
                        All Divs <span class="pill-count" id="countDiv_all">(<%= dTotalRegs %>)</span>
                    </button>
                    <button type="button" class="filter-tab-pill" id="btnDiv_A" onclick="setDashboardDiv('A', this)">
                        Div A <span class="pill-count" id="countDiv_A">(<%= dDivACount %>)</span>
                    </button>
                    <button type="button" class="filter-tab-pill" id="btnDiv_B" onclick="setDashboardDiv('B', this)">
                        Div B <span class="pill-count" id="countDiv_B">(<%= dDivBCount %>)</span>
                    </button>
                    <button type="button" class="filter-tab-pill" id="btnDiv_C" onclick="setDashboardDiv('C', this)" style="<%= dDivCCount > 0 ? "" : "display:none;" %>">
                        Div C <span class="pill-count" id="countDiv_C">(<%= dDivCCount %>)</span>
                    </button>
                </div>

                <!-- Status Tabs & Instant Search -->
                <div style="display:flex; align-items:center; gap:8px; flex-wrap:wrap;">
                    <div style="display:flex; align-items:center; gap:4px;">
                        <button type="button" class="filter-tab-pill active" id="btnSt_all" onclick="setDashboardStatus('', this)">
                            All <span class="pill-count" id="countSt_all">(<%= dTotalRegs %>)</span>
                        </button>
                        <button type="button" class="filter-tab-pill status-pill-present" id="btnSt_att" onclick="setDashboardStatus('ATTENDED', this)">
                            &check; Present <span class="pill-count" id="countSt_att">(0)</span>
                        </button>
                        <button type="button" class="filter-tab-pill" id="btnSt_pend" onclick="setDashboardStatus('CONFIRMED', this)">
                            Registered <span class="pill-count" id="countSt_pend">(<%= dTotalRegs %>)</span>
                        </button>
                    </div>
                    <div style="position:relative;">
                        <input type="text" id="rosterSearchInput" onkeyup="applyDashboardFilters()" placeholder="Search name, PRN, email..." style="padding: 5px 10px 5px 28px; font-size: 0.8rem; border: 1px solid #cbd5e1; border-radius: 6px; width: 180px;">
                        <svg width="12" height="12" viewBox="0 0 24 24" fill="none" stroke="#94a3b8" stroke-width="2" style="position:absolute; left:9px; top:50%; transform:translateY(-50%); pointer-events:none;"><circle cx="11" cy="11" r="8"></circle><line x1="21" y1="21" x2="16.65" y2="16.65"></line></svg>
                    </div>
                    <span id="rosterCountBadge" style="font-size:0.75rem; font-weight:800; color:#082c50; background:#f1f5f9; padding:3px 8px; border-radius:4px; border:1px solid #cbd5e1;">
                        Showing <%= dTotalRegs %>
                    </span>
                </div>
            </div>

            <!-- Table -->
            <div class="table-responsive">
                <table class="admin-table" id="attendeesAdminTable">
                    <thead>
                        <tr>
                            <th style="min-width: 150px;">Student Name</th>
                            <th style="min-width: 180px;">College Email</th>
                            <th style="min-width: 180px;">Department &amp; Year</th>
                            <th class="th-event-col" style="min-width: 200px;">Event</th>
                            <th style="min-width: 140px;">Registered At</th>
                            <th>Status &amp; Attendance</th>
                            <th style="text-align:right; min-width: 120px;">Actions</th>
                        </tr>
                    </thead>
                    <tbody id="attendeesTableBody">
                        <% if (recentRegs != null && !recentRegs.isEmpty()) { 
                            for (Registration reg : recentRegs) { 
                                boolean isAttended = "ATTENDED".equalsIgnoreCase(reg.getStatus());
                                String yrRaw = reg.getUserYear() != null ? reg.getUserYear().toUpperCase() : "";
                                String yrCat = "";
                                if (yrRaw.contains("FE") || yrRaw.contains("1ST") || yrRaw.contains("FIRST")) yrCat = "FE";
                                else if (yrRaw.contains("SE") || yrRaw.contains("2ND") || yrRaw.contains("SECOND")) yrCat = "SE";
                                else if (yrRaw.contains("TE") || yrRaw.contains("3RD") || yrRaw.contains("THIRD")) yrCat = "TE";
                                else if (yrRaw.contains("BE") || yrRaw.contains("4TH") || yrRaw.contains("FINAL")) yrCat = "BE";
                        %>
                            <tr class="dashboard-roster-row" data-event-id="<%= reg.getEventId() %>" data-year="<%= yrCat %>" data-division="<%= util.SecurityUtil.escapeHtml(reg.getUserDivision() != null ? reg.getUserDivision() : "A").toUpperCase() %>" data-status="<%= isAttended ? "ATTENDED" : "CONFIRMED" %>" data-search="<%= (reg.getUserName() + " " + (reg.getUserPrn() != null ? reg.getUserPrn() : "") + " " + reg.getUserEmail() + " " + reg.getUserDepartment() + " " + (reg.getUserDivision() != null ? reg.getUserDivision() : "") + " " + reg.getEventTitle()).toLowerCase() %>">
                                <td>
                                    <strong style="color:var(--ltce-navy);"><%= util.SecurityUtil.escapeHtml(reg.getUserName()) %></strong>
                                    <% if (reg.getUserPrn() != null && !reg.getUserPrn().trim().isEmpty()) { %>
                                        <div style="margin-top:2px;">
                                            <span class="badge" style="background:#f8fafc; color:#0f172a; font-size:0.75rem; font-family:monospace; font-weight:800; padding:2px 7px; border-radius:4px; border:1px solid #cbd5e1; white-space:nowrap; letter-spacing:0.04em;"><%= util.SecurityUtil.escapeHtml(reg.getUserPrn()) %></span>
                                        </div>
                                    <% } %>
                                </td>
                                <td style="color:#64748b; font-size:0.825rem;"><%= util.SecurityUtil.escapeHtml(reg.getUserEmail()) %></td>
                                <td style="color:#475569; font-size:0.825rem;">
                                    <%= util.SecurityUtil.escapeHtml(reg.getUserDepartment()) %> (<%= util.SecurityUtil.escapeHtml(reg.getUserYear()) %>)
                                    <span class="badge" style="background:#fef3c7; color:#92400e; font-size:0.7rem; font-weight:700; padding:1px 6px; border-radius:4px; border:1px solid #fde68a; margin-left:4px;">Div <%= util.SecurityUtil.escapeHtml(reg.getUserDivision() != null ? reg.getUserDivision() : "A") %></span>
                                </td>
                                <td class="td-event-col">
                                    <a href="<%= request.getContextPath() %>/event-details?id=<%= reg.getEventId() %>" style="font-weight:600; color:var(--primary); font-size:0.875rem;">
                                        <%= util.SecurityUtil.escapeHtml(reg.getEventTitle()) %>
                                    </a>
                                </td>
                                <td style="font-size:0.8rem; color:#64748b;"><%= reg.getFormattedRegisteredAt() %></td>
                                <td>
                                    <% if (isAttended) { %>
                                        <span class="attendance-badge-present" style="display:inline-flex; align-items:center; gap:5px; font-weight:700; font-size:0.75rem; padding:3px 9px; border-radius:999px; background:#f0fdf4; color:#15803d; border:1px solid #bbf7d0;">
                                            <span style="display:inline-block; width:6px; height:6px; border-radius:50%; background:#16a34a;"></span>
                                            &check; Present
                                        </span>
                                    <% } else { %>
                                        <span class="attendance-badge-pending" style="display:inline-flex; align-items:center; gap:5px; font-weight:600; font-size:0.75rem; padding:3px 9px; border-radius:999px; background:#f8fafc; color:#475569; border:1px solid #cbd5e1;">
                                            <span style="display:inline-block; width:6px; height:6px; border-radius:50%; background:#94a3b8;"></span>
                                            Registered
                                        </span>
                                    <% } %>
                                </td>
                                <td style="text-align:right;">
                                    <% if (isAttended) { %>
                                        <button type="button" class="btn btn-outline btn-xs" style="font-size:0.75rem; padding:3px 10px; border-color:#cbd5e1; color:#64748b;" onclick="toggleAttendance(<%= reg.getId() %>, 'CONFIRMED', this)" title="Undo attendance check-in">
                                            Undo
                                        </button>
                                    <% } else { %>
                                        <button type="button" class="btn btn-primary btn-xs" style="font-size:0.75rem; padding:3px 10px; background:#059669; border-color:#059669; color:#fff;" onclick="toggleAttendance(<%= reg.getId() %>, 'ATTENDED', this)" title="Mark student as present">
                                            &#10003; Mark Present
                                        </button>
                                    <% } %>
                                </td>
                            </tr>
                        <%  } 
                           } else { %>
                            <tr>
                                <td colspan="7" style="text-align: center; padding: 2.75rem 1.5rem;">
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
                                        <p style="margin:0; font-size:0.825rem; color:#94a3b8;">When students register for campus events, their passes and roll details will populate here in real time.</p>
                                    </div>
                                </td>
                            </tr>
                        <% } %>
                        <tr id="noMatchRow" style="display:none;">
                            <td colspan="7" style="text-align:center; padding:2.5rem 1.5rem; color:#64748b;">
                                <div style="font-weight:700; font-size:0.95rem; color:#475569;">No matching student registrations found</div>
                                <div style="font-size:0.8rem; color:#94a3b8; margin-top:2px;">Try adjusting the event, academic year, or search query.</div>
                            </td>
                        </tr>
                    </tbody>
                </table>
            </div>
        </div>
    </div>
    
    <!-- ========================================================================================= -->
    <!-- 2. FACULTY COUNCIL PANE (SUPER ADMIN ONLY) -->
    <!-- ========================================================================================= -->
    <% if (adminUser.isAdmin()) { %>
        <div id="pane-faculty" class="console-pane">
            <div class="card" style="margin-bottom: 2rem; border-top: 4px solid #16a34a; overflow:hidden;">
                <div style="padding: 1.25rem 1.5rem; border-bottom: 1px solid var(--border-color); display:flex; justify-content:space-between; align-items:center; flex-wrap:wrap; gap:12px;">
                    <div>
                        <h3 style="font-size: 1.15rem; font-weight: 800; color: var(--ltce-navy); margin:0; display:flex; align-items:center; gap:8px;">
                            <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="#16a34a" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M17 21v-2a4 4 0 0 0-4-4H5a4 4 0 0 0-4 4v2"></path><circle cx="9" cy="7" r="4"></circle><path d="M23 21v-2a4 4 0 0 0-3-3.87"></path><path d="M16 3.13a4 4 0 0 1 0 7.75"></path></svg>
                            <span>Faculty Coordinators &amp; Academic Mentors Council</span>
                        </h3>
                        <p style="font-size:0.8rem; color:var(--text-muted); margin:2px 0 0;">
                            Authorized professors and departmental mentors holding central administrative governance and event moderation rights.
                        </p>
                    </div>
                    <div style="display:flex; align-items:center; gap:10px; flex-wrap:wrap;">
                        <div style="position:relative;">
                            <input type="text" id="facultySearchInput" onkeyup="filterFacultyTable()" placeholder="Filter faculty..." style="padding: 6px 12px 6px 32px; font-size: 0.85rem; border: 1px solid #cbd5e1; border-radius: 6px; width: 200px;">
                            <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="#94a3b8" stroke-width="2" style="position:absolute; left:10px; top:50%; transform:translateY(-50%); pointer-events:none;"><circle cx="11" cy="11" r="8"></circle><line x1="21" y1="21" x2="16.65" y2="16.65"></line></svg>
                        </div>
                        <button type="button" class="btn btn-outline btn-sm" onclick="toggleAddFacultyModal()" style="font-size:0.8rem; font-weight:700; border-color:#16a34a; color:#15803d; background:#f0fdf4; display:inline-flex; align-items:center; gap:5px;">
                            <svg width="13" height="13" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5"><line x1="12" y1="5" x2="12" y2="19"></line><line x1="5" y1="12" x2="19" y2="12"></line></svg>
                            <span>Appoint Faculty Coordinator</span>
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

                <div class="table-responsive">
                    <table class="admin-table" id="facultyAdminTable">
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
                                    boolean isRootAdmin = ("admin.ltce@gmail.com".equalsIgnoreCase(fc.getEmail()) || "admin@campusconnect.com".equalsIgnoreCase(fc.getEmail()));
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
                                        No additional faculty coordinators registered yet. Click &quot;Appoint Faculty Coordinator&quot; above to add.
                                    </td>
                                </tr>
                            <% } %>
                        </tbody>
                    </table>
                </div>
            </div>
        </div>

        <!-- ========================================================================================= -->
        <!-- 3. LEADERSHIP SUCCESSION PANE (SUPER ADMIN ONLY) -->
        <!-- ========================================================================================= -->
        <div id="pane-leadership" class="console-pane">
            <div class="card" style="margin-bottom: 2rem; border-top: 4px solid #2563eb; overflow:hidden;">
                <div style="padding: 1.25rem 1.5rem; border-bottom: 1px solid var(--border-color); display:flex; justify-content:space-between; align-items:center; flex-wrap:wrap; gap:12px;">
                    <div>
                        <h3 style="font-size: 1.15rem; font-weight: 800; color: var(--ltce-navy); margin:0; display:flex; align-items:center; gap:8px;">
                            <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="#2563eb" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M3 21h18M3 10h18M5 10v11M19 10v11M9 10v11M15 10v11M12 2l10 5H2l10-5z"></path></svg>
                            <span>Leadership Succession &amp; Faculty Approvals</span>
                        </h3>
                        <p style="font-size:0.8rem; color:var(--text-muted); margin:2px 0 0;">
                            Review outgoing student nominations for club presidencies, authorize tenures, or exercise direct faculty appointment.
                        </p>
                    </div>
                    <div style="display:flex; align-items:center; gap:10px; flex-wrap:wrap;">
                        <div style="position:relative;">
                            <input type="text" id="leadershipSearchInput" onkeyup="filterLeadershipTable()" placeholder="Filter nominations..." style="padding: 6px 12px 6px 32px; font-size: 0.85rem; border: 1px solid #cbd5e1; border-radius: 6px; width: 200px;">
                            <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="#94a3b8" stroke-width="2" style="position:absolute; left:10px; top:50%; transform:translateY(-50%); pointer-events:none;"><circle cx="11" cy="11" r="8"></circle><line x1="21" y1="21" x2="16.65" y2="16.65"></line></svg>
                        </div>
                        <button type="button" class="btn btn-outline btn-sm" onclick="toggleDirectAppointModal()" style="font-size:0.8rem; font-weight:700;">
                            + Direct Appoint Lead (Faculty Override)
                        </button>
                    </div>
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

                <div class="table-responsive">
                    <table class="admin-table" id="leadershipAdminTable">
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
        </div>
    <% } %>

    <!-- ========================================================================================= -->
    <!-- 5. SECURITY AUDIT TRAIL PANE (SUPER ADMIN ONLY) -->
    <!-- ========================================================================================= -->
    <% if (adminUser.isAdmin()) { %>
        <div id="pane-audit" class="console-pane">
            <div class="card" style="margin-bottom: 2rem; overflow:hidden;">
                <div style="padding: 1.15rem 1.5rem; border-bottom: 1px solid var(--border-color); display:flex; justify-content:space-between; align-items:center; flex-wrap:wrap; gap:12px;">
                    <div>
                        <h3 style="font-size: 1.1rem; font-weight: 700; color: var(--ltce-navy); margin:0; display:flex; align-items:center; gap:8px;">
                            <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="#2563eb" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><rect x="3" y="11" width="18" height="11" rx="2" ry="2"></rect><path d="M7 11V7a5 5 0 0 1 10 0v4"></path></svg>
                            <span>Institutional Compliance &amp; Audit Trail</span>
                        </h3>
                        <p style="font-size:0.775rem; color:var(--text-muted); margin:2px 0 0;">
                            Official audit records for administrative actions, credential verifications, and event changes.
                        </p>
                    </div>
                    <div style="display:flex; align-items:center; gap:10px; flex-wrap:wrap;">
                        <div style="position:relative;">
                            <input type="text" id="auditSearchInput" onkeyup="filterAuditTable()" placeholder="Filter audit trail..." style="padding: 6px 12px 6px 32px; font-size: 0.85rem; border: 1px solid #cbd5e1; border-radius: 6px; width: 220px;">
                            <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="#94a3b8" stroke-width="2" style="position:absolute; left:10px; top:50%; transform:translateY(-50%); pointer-events:none;"><circle cx="11" cy="11" r="8"></circle><line x1="21" y1="21" x2="16.65" y2="16.65"></line></svg>
                        </div>
                        <span class="role-tag" style="background:#f1f5f9; color:#475569; font-size:0.7rem;">Live Logging</span>
                    </div>
                </div>

                <div class="table-responsive">
                    <table class="admin-table" id="auditAdminTable">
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
        </div>
    <% } %>

    <!-- ========================================================================================= -->
    <!-- 6. TENURE SUCCESSION PANE (CLUB PRESIDENT ONLY) -->
    <!-- ========================================================================================= -->
    <% if (adminUser.isClubPresident()) { %>
        <div id="pane-handover" class="console-pane">
            <div class="card" style="margin-bottom: 2rem; border: 1px solid #e2e8f0; background: #f8fafc; border-radius: 10px; padding: 1.25rem 1.5rem;">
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
        </div>
    <% } %>

</div>

<!-- In-Dashboard Club Handles Management Modal -->
<div id="clubLinksModal" style="display:none; position:fixed; top:0; left:0; width:100%; height:100%; background:rgba(15, 23, 42, 0.65); backdrop-filter:blur(4px); z-index:9999; align-items:center; justify-content:center; padding:1rem;">
    <div class="card" style="position:relative; overflow:hidden; width:100%; max-width:540px; max-height:92vh; overflow-y:auto; padding:1.75rem; border-radius:12px; box-shadow:0 20px 40px rgba(0,0,0,0.25); background:#fff;">
        <div style="position: absolute; top:0; left:0; right:0; height: 4px; background: <%= adminUser.getClubThemeGradientBar() %>;"></div>
        <div style="display:flex; justify-content:space-between; align-items:center; margin-bottom:1.25rem; border-bottom:1px solid #e2e8f0; padding-bottom:0.75rem;">
            <div style="display:flex; align-items:center; gap:10px;">
                <img src="<%= request.getContextPath() %>/images/clubs/<%= clubLogo %>" alt="Club Logo" onerror="this.onerror=null; this.src='<%= request.getContextPath() %>/images/ltce_official_logo.png';" style="width:36px; height:36px; border-radius:50%; object-fit:contain; border:2px solid <%= themeColor %>; padding:2px; flex-shrink:0;">
                <div>
                    <h3 id="modalClubTitle" style="margin:0; font-size:1.15rem; font-weight:800; color:var(--ltce-blue-dark);">Edit Club Profile &amp; Handles</h3>
                    <span id="modalClubSubtitle" style="font-size:0.75rem; color:#64748b;">Configure official description, key tags, web portals and social handles</span>
                </div>
            </div>
            <button type="button" onclick="closeClubLinksModal()" style="background:none; border:none; font-size:1.5rem; cursor:pointer; color:#94a3b8; line-height:1;">&times;</button>
        </div>

        <form id="modalClubForm" onsubmit="submitClubLinksForm(event)">
            <input type="hidden" id="modalClubName" name="clubName" value="<%= adminUser.isClubPresident() ? util.SecurityUtil.escapeHtml(adminUser.getClubName()) : "" %>">
            <input type="hidden" id="modalDisplayName" name="displayName" value="<%= adminUser.isClubPresident() ? util.SecurityUtil.escapeHtml(adminUser.getClubName()) : "" %>">
            <input type="hidden" name="csrfToken" value="<%= csrfToken %>">
            <input type="hidden" name="redirectUrl" value="<%= request.getContextPath() %>/admin/dashboard">

            <div class="form-group" style="margin-bottom:1rem;">
                <label class="form-label" style="font-weight:700; font-size:0.82rem; color:var(--ltce-navy); display:flex; align-items:center; gap:6px;">
                    <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M14 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8z"></path><polyline points="14 2 14 8 20 8"></polyline><line x1="16" y1="13" x2="8" y2="13"></line><line x1="16" y1="17" x2="8" y2="17"></line></svg>
                    <span>Official Club Description (Publicly visible on Clubs Directory)</span>
                </label>
                <textarea id="modalClubDescription" name="description" rows="3" class="form-control" placeholder="Describe the club's core focus, research labs, workshops, and opportunities..." style="font-size:0.85rem; line-height:1.45;"><%= (clubProfile != null && clubProfile.getDescription() != null) ? util.SecurityUtil.escapeHtml(clubProfile.getDescription()) : "" %></textarea>
            </div>

            <div class="form-group" style="margin-bottom:1rem;">
                <label class="form-label" style="font-weight:700; font-size:0.82rem; color:var(--ltce-navy); display:flex; align-items:center; gap:6px;">
                    <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M20.59 13.41l-7.17 7.17a2 2 0 0 1-2.83 0L2 12V2h10l8.59 8.59a2 2 0 0 1 0 2.82z"></path><line x1="7" y1="7" x2="7.01" y2="7"></line></svg>
                    <span>Focus Tags / Key Areas (Comma-separated)</span>
                </label>
                <input type="text" id="modalClubTags" name="tags" class="form-control" placeholder="e.g. AI Hackathons, Model Training, Computer Vision" style="font-size:0.85rem;" value="<%= (clubProfile != null && clubProfile.getTags() != null) ? util.SecurityUtil.escapeHtml(clubProfile.getTags()) : "" %>">
            </div>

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
// Modular Console Tab View Controller
function switchConsoleTab(tabKey) {
    if (!tabKey) tabKey = 'events';

    // 1. Hide all console panes
    var panes = document.querySelectorAll('.console-pane');
    panes.forEach(function(p) {
        p.classList.remove('active');
    });

    // 2. Remove active highlight from all segmented tab buttons
    var btns = document.querySelectorAll('.console-nav-bar .tab-btn');
    btns.forEach(function(b) {
        b.classList.remove('active');
    });

    // 3. Activate target pane (with fallback)
    var targetPane = document.getElementById('pane-' + tabKey);
    if (targetPane) {
        targetPane.classList.add('active');
    } else {
        var defaultPane = document.getElementById('pane-events');
        if (defaultPane) defaultPane.classList.add('active');
        tabKey = 'events';
    }

    // 4. Activate target tab button
    var targetBtn = document.getElementById('tabBtn-' + tabKey);
    if (targetBtn) {
        targetBtn.classList.add('active');
    }

    // 5. Update URL hash cleanly without jumping
    if (history.replaceState) {
        history.replaceState(null, null, '#' + tabKey);
    }
}

// Live Table Search Filter
function filterTableRows(inputId, tableId) {
    var input = document.getElementById(inputId);
    var filter = input ? input.value.toLowerCase().trim() : '';
    var table = document.getElementById(tableId);
    if (!table) return;
    var tbody = table.getElementsByTagName('tbody')[0];
    if (!tbody) return;
    var rows = tbody.getElementsByTagName('tr');
    for (var i = 0; i < rows.length; i++) {
        // Skip placeholder rows (such as empty list colspan rows)
        if (rows[i].cells.length === 1 && rows[i].cells[0].colSpan > 1) continue;
        var text = rows[i].textContent.toLowerCase();
        rows[i].style.display = (filter === '' || text.indexOf(filter) > -1) ? '' : 'none';
    }
}

function filterEventsTable() { filterTableRows('eventsSearchInput', 'eventsAdminTable'); }
function filterFacultyTable() { filterTableRows('facultySearchInput', 'facultyAdminTable'); }
function filterLeadershipTable() { filterTableRows('leadershipSearchInput', 'leadershipAdminTable'); }
// =========================================================================
// INTERACTIVE DASHBOARD ATTENDEE ROSTER CONTROLLER
// =========================================================================
var currentEventId = '';
var currentYear = '';
var currentDivision = '';
var currentStatus = '';

function closeDashboardPrintDropdown() {
    var dd = document.getElementById('dashboardPrintDropdown');
    var backdrop = document.getElementById('dashboardDropdownBackdrop');
    if (dd) dd.style.display = 'none';
    if (backdrop) backdrop.style.display = 'none';
}

function positionDashboardDropdownSafely(menu) {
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

function toggleDashboardPrintDropdown(e) {
    if (e) {
        e.stopPropagation();
        e.preventDefault();
    }
    var dd = document.getElementById('dashboardPrintDropdown');
    var backdrop = document.getElementById('dashboardDropdownBackdrop');
    if (!dd) return;
    var isOpen = dd.style.display === 'block';
    if (isOpen) {
        closeDashboardPrintDropdown();
    } else {
        dd.style.display = 'block';
        positionDashboardDropdownSafely(dd);
        if (backdrop && window.innerWidth <= 640) backdrop.style.display = 'block';
    }
}

document.addEventListener('click', function(e) {
    var dd = document.getElementById('dashboardPrintDropdown');
    if (dd && dd.style.display === 'block') {
        if (!dd.contains(e.target)) {
            closeDashboardPrintDropdown();
        }
    }
});

// =========================================================================
// SYSTEMATIC EVENT TABLE PAGINATION & FILTER CONTROLLER (100-150+ EVENTS)
// =========================================================================
var eventCurrentPage = 1;
var eventPageSize = 10;
var eventStatusFilter = '';

function setEventStatusFilter(status, btn) {
    eventStatusFilter = status;
    document.querySelectorAll('#eventStatusFilterGroup .event-filter-pill').forEach(function(b) {
        b.classList.remove('active');
    });
    if (btn) btn.classList.add('active');
    eventCurrentPage = 1;
    renderEventsTable();
}

function changeEventPageSize(val) {
    eventPageSize = (val === 'all') ? 999999 : parseInt(val, 10);
    eventCurrentPage = 1;
    renderEventsTable();
}

function goToEventPage(p) {
    eventCurrentPage = p;
    renderEventsTable();
    var tableEl = document.getElementById('eventsAdminTable');
    if (tableEl && window.innerWidth <= 768) {
        tableEl.scrollIntoView({ behavior: 'smooth', block: 'nearest' });
    }
}

function filterEventsTable() {
    eventCurrentPage = 1;
    renderEventsTable();
}

function renderEventsTable() {
    var search = (document.getElementById('eventsSearchInput') ? document.getElementById('eventsSearchInput').value : '').toLowerCase().trim();
    var rows = Array.prototype.slice.call(document.querySelectorAll('#eventsAdminTable tbody tr.event-table-row'));
    if (!rows || rows.length === 0) return;

    var counts = { all: 0, Published: 0, Completed: 0, 'Pending Approval': 0 };
    var matchedRows = [];

    rows.forEach(function(r) {
        var status = r.getAttribute('data-status') || '';
        var title = r.getAttribute('data-title') || '';
        var org = r.getAttribute('data-organizer') || '';
        var cat = r.getAttribute('data-category') || '';
        var dept = r.getAttribute('data-dept') || '';
        var venue = r.getAttribute('data-venue') || '';

        var matchesSearch = !search || (title.indexOf(search) !== -1 || org.indexOf(search) !== -1 || cat.indexOf(search) !== -1 || dept.indexOf(search) !== -1 || venue.indexOf(search) !== -1);

        if (matchesSearch) {
            counts.all++;
            if (counts.hasOwnProperty(status)) counts[status]++;
            if (!eventStatusFilter || status === eventStatusFilter) {
                matchedRows.push(r);
            }
        }
    });

    var cAll = document.getElementById('evCount_all'); if (cAll) cAll.innerText = counts.all;
    var cPub = document.getElementById('evCount_pub'); if (cPub) cPub.innerText = counts.Published;
    var cComp = document.getElementById('evCount_comp'); if (cComp) cComp.innerText = counts.Completed;
    var cPend = document.getElementById('evCount_pend'); if (cPend) cPend.innerText = counts['Pending Approval'];

    var totalMatched = matchedRows.length;
    var totalPages = Math.max(1, Math.ceil(totalMatched / eventPageSize));
    if (eventCurrentPage > totalPages) eventCurrentPage = totalPages;
    if (eventCurrentPage < 1) eventCurrentPage = 1;

    var startIdx = (eventCurrentPage - 1) * eventPageSize;
    var endIdx = Math.min(startIdx + eventPageSize, totalMatched);

    rows.forEach(function(r) { r.style.display = 'none'; });
    for (var i = startIdx; i < endIdx; i++) {
        matchedRows[i].style.display = '';
    }

    var summary = document.getElementById('eventsPaginationSummary');
    if (summary) {
        if (totalMatched === 0) {
            summary.innerText = 'No matching events found';
        } else {
            summary.innerText = 'Showing ' + (startIdx + 1) + ' to ' + endIdx + ' of ' + totalMatched + ' events' + (counts.all !== totalMatched ? ' (filtered from ' + counts.all + ')' : '');
        }
    }

    // Render pagination buttons
    var ctrl = document.getElementById('eventsPaginationControls');
    if (ctrl) {
        if (totalPages <= 1) {
            ctrl.innerHTML = '';
        } else {
            var html = '';
            html += '<button type="button" class="event-page-btn" ' + (eventCurrentPage === 1 ? 'disabled' : '') + ' onclick="goToEventPage(1)" title="First Page">&laquo;</button>';
            html += '<button type="button" class="event-page-btn" ' + (eventCurrentPage === 1 ? 'disabled' : '') + ' onclick="goToEventPage(' + (eventCurrentPage - 1) + ')" title="Previous Page">&lsaquo;</button>';

            var startP = Math.max(1, eventCurrentPage - 2);
            var endP = Math.min(totalPages, eventCurrentPage + 2);
            for (var p = startP; p <= endP; p++) {
                html += '<button type="button" class="event-page-btn ' + (p === eventCurrentPage ? 'active' : '') + '" onclick="goToEventPage(' + p + ')">' + p + '</button>';
            }

            html += '<button type="button" class="event-page-btn" ' + (eventCurrentPage === totalPages ? 'disabled' : '') + ' onclick="goToEventPage(' + (eventCurrentPage + 1) + ')" title="Next Page">&rsaquo;</button>';
            html += '<button type="button" class="event-page-btn" ' + (eventCurrentPage === totalPages ? 'disabled' : '') + ' onclick="goToEventPage(' + totalPages + ')" title="Last Page">&raquo;</button>';
            ctrl.innerHTML = html;
        }
    }
}

// =========================================================================
// EVENT ROSTER PORTFOLIO SEARCH & COLLAPSE CONTROLLER
// =========================================================================
var isAllPortfoliosExpanded = false;

function filterRosterEventPortfolios() {
    var search = (document.getElementById('rosterEventSearchInput') ? document.getElementById('rosterEventSearchInput').value : '').toLowerCase().trim();
    var cards = document.querySelectorAll('.event-roster-card');
    var matchCount = 0;

    cards.forEach(function(card, idx) {
        var title = (card.getAttribute('data-title') || '').toLowerCase();
        var org = (card.getAttribute('data-organizer') || '').toLowerCase();
        var matches = !search || (title.indexOf(search) !== -1 || org.indexOf(search) !== -1);

        if (matches) {
            matchCount++;
            if (search || isAllPortfoliosExpanded || idx < 6) {
                card.style.display = 'flex';
            } else {
                card.style.display = 'none';
            }
        } else {
            card.style.display = 'none';
        }
    });

    var countEl = document.getElementById('rosterEventTotalCount');
    if (countEl) countEl.innerText = matchCount;

    var toggleBtn = document.getElementById('btnToggleAllPortfolios');
    if (toggleBtn) {
        if (search) {
            toggleBtn.style.display = 'none';
        } else {
            toggleBtn.style.display = (cards.length > 6) ? 'inline-flex' : 'none';
        }
    }
}

function toggleAllPortfolios() {
    isAllPortfoliosExpanded = !isAllPortfoliosExpanded;
    var cards = document.querySelectorAll('.event-roster-card');
    cards.forEach(function(card, idx) {
        if (isAllPortfoliosExpanded || idx < 6) {
            card.style.display = 'flex';
        } else {
            card.style.display = 'none';
        }
    });
    var txt = document.getElementById('togglePortfoliosText');
    if (txt) {
        txt.innerHTML = isAllPortfoliosExpanded ? 'Show Less &uarr;' : 'View All ' + cards.length + ' Events &darr;';
    }
}

// Initialize on page load
document.addEventListener('DOMContentLoaded', function() {
    renderEventsTable();
});

function triggerDashboardPrint(year, status) {
    var dd = document.getElementById('dashboardPrintDropdown');
    if (dd) dd.style.display = 'none';
    var url = '<%= request.getContextPath() %>/admin/registrations?autoPrint=true';
    if (currentEventId) url += '&eventId=' + currentEventId;
    if (year === null) {
        if (currentYear) url += '&year=' + currentYear;
        if (currentDivision) url += '&division=' + currentDivision;
        if (currentStatus) url += '&status=' + currentStatus;
    } else {
        if (year) url += '&year=' + year;
        if (status) url += '&status=' + status;
    }
    window.location.href = url;
}

function selectDashboardEvent(eventId, title, organizer, date, regCount, attCount, scrollToTable) {
    currentEventId = eventId ? String(eventId) : '';

    // Highlight active card
    var cards = document.querySelectorAll('.event-roster-card');
    cards.forEach(function(c) {
        c.classList.remove('active-card');
        var hint = c.querySelector('.card-select-hint');
        if (hint) {
            hint.innerHTML = 'View Students &rarr;';
            hint.style.color = '#082c50';
            hint.style.background = '#f1f5f9';
        }
    });
    if (currentEventId) {
        var activeCard = document.getElementById('evCard_' + currentEventId);
        if (activeCard) {
            activeCard.classList.add('active-card');
            var hint = activeCard.querySelector('.card-select-hint');
            if (hint) {
                hint.innerHTML = '&#10003; Active Roster';
                hint.style.color = '#15803d';
                hint.style.background = '#dcfce7';
            }
        }
    }

    // Update Reset button appearance
    var btnReset = document.getElementById('btnResetAllEvents');
    if (btnReset) {
        if (!currentEventId) {
            btnReset.style.background = '#082c50';
            btnReset.style.color = '#fff';
            btnReset.style.borderColor = '#082c50';
        } else {
            btnReset.style.background = '#fff';
            btnReset.style.color = '#082c50';
            btnReset.style.borderColor = '#cbd5e1';
        }
    }

    // Update Active Banner text
    var bBadge = document.getElementById('activeEventBadge');
    var bTitle = document.getElementById('activeEventTitle');
    var bMeta = document.getElementById('activeEventMeta');
    var btnChk = document.getElementById('btnTakeChecklist');
    var chkText = document.getElementById('takeChecklistText');
    var btnExp = document.getElementById('btnExportCsv');

    if (currentEventId) {
        if (bBadge) bBadge.innerText = 'ACTIVE ROSTER: ' + title.toUpperCase();
        if (bTitle) bTitle.innerText = title;
        if (bMeta) bMeta.innerHTML = 'Organizer: <strong>' + organizer + '</strong> &bull; Date: <strong>' + (date || 'Upcoming') + '</strong> &bull; Enrolled: <strong>' + regCount + '</strong> &bull; Attended: <strong>' + attCount + '</strong>';
        if (btnChk) btnChk.href = '<%= request.getContextPath() %>/admin/registrations?eventId=' + currentEventId;
        if (chkText) chkText.innerHTML = 'Mark Attendance &rarr;';
        if (btnExp) btnExp.href = '<%= request.getContextPath() %>/admin/export-registrations?eventId=' + currentEventId + '&format=detailed';
    } else {
        if (bBadge) bBadge.innerText = 'ACTIVE ROSTER: ALL CAMPUS EVENTS';
        if (bTitle) bTitle.innerText = 'All Registered Students';
        if (bMeta) bMeta.innerText = 'All verified student registrations across college chapters.';
        if (btnChk) btnChk.href = '<%= request.getContextPath() %>/admin/registrations';
        if (chkText) chkText.innerHTML = 'Full Attendance &amp; Roster Portal &rarr;';
        if (btnExp) btnExp.href = '<%= request.getContextPath() %>/admin/export-registrations?format=detailed';
    }

    // Show/hide Event column: hide when a specific event is selected!
    var thEventCols = document.querySelectorAll('.th-event-col');
    var tdEventCols = document.querySelectorAll('.td-event-col');
    var showEventCol = !currentEventId;
    thEventCols.forEach(function(th) { th.style.display = showEventCol ? '' : 'none'; });
    tdEventCols.forEach(function(td) { td.style.display = showEventCol ? '' : 'none'; });

    applyDashboardFilters();

    if (scrollToTable) {
        var banner = document.getElementById('activeEventBanner');
        if (banner) banner.scrollIntoView({ behavior: 'smooth', block: 'start' });
    }
}

function setDashboardYear(year, btn) {
    currentYear = year || '';
    document.querySelectorAll('.filter-tab-pill[id^="btnYr_"]').forEach(function(b) {
        b.classList.remove('active');
    });
    if (btn) btn.classList.add('active');
    applyDashboardFilters();
}

function setDashboardDiv(div, btn) {
    currentDivision = div || '';
    document.querySelectorAll('.filter-tab-pill[id^="btnDiv_"]').forEach(function(b) {
        b.classList.remove('active');
    });
    if (btn) btn.classList.add('active');
    applyDashboardFilters();
}

function setDashboardStatus(status, btn) {
    currentStatus = status || '';
    document.querySelectorAll('.filter-tab-pill[id^="btnSt_"]').forEach(function(b) {
        b.classList.remove('active');
    });
    if (btn) btn.classList.add('active');
    applyDashboardFilters();
}

function applyDashboardFilters() {
    var query = (document.getElementById('rosterSearchInput') ? document.getElementById('rosterSearchInput').value : '').trim().toLowerCase();
    var rows = document.querySelectorAll('.dashboard-roster-row');

    // Dynamic Live Counters:
    // 1. Year counts for current event scope
    var yrCounts = { all: 0, FE: 0, SE: 0, TE: 0, BE: 0 };
    // 2. Division counts for current event scope + current year scope
    var divCounts = { all: 0, A: 0, B: 0, C: 0 };
    // 3. Status counts for current event scope + current year scope + current division scope
    var statusCounts = { all: 0, ATTENDED: 0, CONFIRMED: 0 };

    // Pass 1: Tally Year counts and Division counts
    rows.forEach(function(r) {
        var rowEv = r.getAttribute('data-event-id') || '';
        var rowYr = r.getAttribute('data-year') || '';
        var rowDiv = r.getAttribute('data-division') || 'A';
        var rowSt = r.getAttribute('data-status') || '';

        var evMatch = (!currentEventId || rowEv === currentEventId);
        if (evMatch) {
            yrCounts.all++;
            if (yrCounts.hasOwnProperty(rowYr)) {
                yrCounts[rowYr]++;
            }

            var yrMatch = (!currentYear || rowYr === currentYear);
            if (yrMatch) {
                divCounts.all++;
                if (divCounts.hasOwnProperty(rowDiv)) {
                    divCounts[rowDiv]++;
                }

                var divMatch = (!currentDivision || rowDiv === currentDivision);
                if (divMatch) {
                    statusCounts.all++;
                    if (rowSt === 'ATTENDED') statusCounts.ATTENDED++;
                    else statusCounts.CONFIRMED++;
                }
            }
        }
    });

    // Gracefully handle resetting division if selected division has 0 students in the newly selected year
    if (currentDivision && divCounts[currentDivision] === 0) {
        currentDivision = '';
        document.querySelectorAll('.filter-tab-pill[id^="btnDiv_"]').forEach(function(b) {
            b.classList.remove('active');
        });
        var btnDivAll = document.getElementById('btnDiv_all');
        if (btnDivAll) btnDivAll.classList.add('active');
    }

    // Update Year Pill Counter Labels
    var elYrAll = document.getElementById('countYr_all'); if (elYrAll) elYrAll.innerText = '(' + yrCounts.all + ')';
    var elYrFE = document.getElementById('countYr_FE'); if (elYrFE) elYrFE.innerText = '(' + yrCounts.FE + ')';
    var elYrSE = document.getElementById('countYr_SE'); if (elYrSE) elYrSE.innerText = '(' + yrCounts.SE + ')';
    var elYrTE = document.getElementById('countYr_TE'); if (elYrTE) elYrTE.innerText = '(' + yrCounts.TE + ')';
    var elYrBE = document.getElementById('countYr_BE'); if (elYrBE) elYrBE.innerText = '(' + yrCounts.BE + ')';

    // Update Division Pill Counter Labels
    var elDivAll = document.getElementById('countDiv_all'); if (elDivAll) elDivAll.innerText = '(' + divCounts.all + ')';
    var elDivA = document.getElementById('countDiv_A'); if (elDivA) elDivA.innerText = '(' + divCounts.A + ')';
    var elDivB = document.getElementById('countDiv_B'); if (elDivB) elDivB.innerText = '(' + divCounts.B + ')';
    var elDivC = document.getElementById('countDiv_C'); if (elDivC) elDivC.innerText = '(' + divCounts.C + ')';
    var btnDivC = document.getElementById('btnDiv_C');
    if (btnDivC) {
        btnDivC.style.display = (divCounts.C > 0) ? 'inline-flex' : 'none';
    }

    // Update Status Pill Counter Labels
    var elStAll = document.getElementById('countSt_all'); if (elStAll) elStAll.innerText = '(' + statusCounts.all + ')';
    var elStAtt = document.getElementById('countSt_att'); if (elStAtt) elStAtt.innerText = '(' + statusCounts.ATTENDED + ')';
    var elStPend = document.getElementById('countSt_pend'); if (elStPend) elStPend.innerText = '(' + statusCounts.CONFIRMED + ')';

    // Pass 2: Apply table row visibility
    var visibleCount = 0;
    rows.forEach(function(r) {
        var rowEv = r.getAttribute('data-event-id') || '';
        var rowYr = r.getAttribute('data-year') || '';
        var rowDiv = r.getAttribute('data-division') || 'A';
        var rowSt = r.getAttribute('data-status') || '';
        var rowSrch = r.getAttribute('data-search') || '';

        var evMatch = (!currentEventId || rowEv === currentEventId);
        var yrMatch = (!currentYear || rowYr === currentYear);
        var divMatch = (!currentDivision || rowDiv === currentDivision);
        var stMatch = (!currentStatus || rowSt === currentStatus);
        var srchMatch = (!query || rowSrch.indexOf(query) !== -1);

        if (evMatch && yrMatch && divMatch && stMatch && srchMatch) {
            r.style.display = '';
            visibleCount++;
        } else {
            r.style.display = 'none';
        }
    });

    var badge = document.getElementById('rosterCountBadge');
    if (badge) badge.innerText = 'Showing ' + visibleCount;

    var noMatch = document.getElementById('noMatchRow');
    if (noMatch) {
        noMatch.style.display = (visibleCount === 0 && rows.length > 0) ? '' : 'none';
    }
}
function filterAuditTable() { filterTableRows('auditSearchInput', 'auditAdminTable'); }

// Route on Page Load based on Feedback Msg or URL Hash
document.addEventListener('DOMContentLoaded', function() {
    var msg = '<%= (msg != null) ? msg : "" %>';
    var hash = window.location.hash ? window.location.hash.substring(1) : '';

    if (msg.indexOf('faculty') !== -1) {
        switchConsoleTab('faculty');
    } else if (msg.indexOf('handover') !== -1 || msg.indexOf('direct_appoint') !== -1) {
        switchConsoleTab('leadership');
    } else if (hash && document.getElementById('pane-' + hash)) {
        switchConsoleTab(hash);
    } else {
        switchConsoleTab('events');
    }
});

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
    document.getElementById('modalClubDescription').value = '';
    document.getElementById('modalClubTags').value = '';
    document.getElementById('modalWebsiteUrl').value = '';
    document.getElementById('modalInstagramUrl').value = '';
    document.getElementById('modalLinkedinUrl').value = '';
    document.getElementById('modalTwitterUrl').value = '';
    document.getElementById('modalGithubUrl').value = '';
    document.getElementById('modalDiscordUrl').value = '';

    // Fetch existing details via AJAX to ensure latest DB values
    fetch('<%= request.getContextPath() %>/admin/club-links?format=json&club=' + encodeURIComponent(clubKey || '<%= adminUser.isClubPresident() ? adminUser.getClubName() : "" %>'))
        .then(res => res.json())
        .then(data => {
            if (data && data.clubName) {
                document.getElementById('modalClubDescription').value = data.description || '';
                document.getElementById('modalClubTags').value = data.tags || '';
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
        btn.innerText = 'Save Club Profile & Details';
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
        btn.innerText = 'Save Club Profile & Details';
        form.submit();
    });
}
// 1-Click Interactive Attendance Check-In Controller
function toggleAttendance(regId, newStatus, btn) {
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

// 1-Click Quick Event Status Controller
function quickUpdateStatus(eventId, newStatus) {
    if (!confirm('Change event status to ' + newStatus + '?')) return;
    var params = new URLSearchParams();
    params.append('eventId', eventId);
    params.append('newStatus', newStatus);
    params.append('csrfToken', '<%= csrfToken %>');

    fetch('<%= request.getContextPath() %>/admin/update-event-status', {
        method: 'POST',
        headers: {
            'Content-Type': 'application/x-www-form-urlencoded',
            'X-Requested-With': 'XMLHttpRequest'
        },
        body: params.toString()
    })
    .then(function(res) { return res.json(); })
    .then(function(data) {
        window.location.reload();
    })
    .catch(function() {
        window.location.reload();
    });
}

// WhatsApp Broadcast Modal Controllers
var currentWaText = '';
function triggerWhatsAppModal(btn) {
    var id = btn.getAttribute('data-id');
    var title = btn.getAttribute('data-title');
    var organizer = btn.getAttribute('data-org');
    var date = btn.getAttribute('data-date');
    var time = btn.getAttribute('data-time');
    var venue = btn.getAttribute('data-venue');
    var attendance = btn.getAttribute('data-attendance');
    var link = btn.getAttribute('data-link');
    openWhatsAppModal(id, title, organizer, date, time, venue, attendance, link);
}

function openWhatsAppModal(id, title, organizer, date, time, venue, attendance, link) {
    var fullLink = window.location.origin + link;
    var text = "*\uD83D\uDCE2 " + title.toUpperCase() + "*\n"
             + "Organized by *" + organizer + "* \u2022 Lokmanya Tilak College of Engineering\n\n"
             + "\uD83D\uDCC5 *Date:* " + (date || 'TBA') + "\n"
             + "\u23F0 *Time:* " + (time || 'TBA') + "\n"
             + "\uD83D\uDCCD *Venue:* " + (venue || 'LTCE Campus') + "\n\n"
             + "\uD83C\uDF93 *Attendance Policy:* " + (attendance || 'Official attendance verified by organizing club') + "\n\n"
             + "\uD83D\uDD17 *Register directly via CampusConnect:*\n" + fullLink + "\n\n"
             + "See you all there! \uD83D\uDE80";

    currentWaText = text;
    document.getElementById('waModalTitle').innerText = title;
    document.getElementById('waModalPreview').value = text;
    document.getElementById('waModalShareBtn').href = "https://api.whatsapp.com/send?text=" + encodeURIComponent(text);
    document.getElementById('waCopyFeedback').style.display = 'none';

    var m = document.getElementById('whatsappBroadcastModal');
    if (m) m.style.display = 'flex';
}

function closeWhatsAppModal() {
    var m = document.getElementById('whatsappBroadcastModal');
    if (m) m.style.display = 'none';
}

function copyWhatsAppText() {
    var area = document.getElementById('waModalPreview');
    area.select();
    area.setSelectionRange(0, 99999);
    try {
        navigator.clipboard.writeText(currentWaText).then(function() {
            var fb = document.getElementById('waCopyFeedback');
            fb.style.display = 'inline-block';
            setTimeout(function() { fb.style.display = 'none'; }, 2500);
        });
    } catch(e) {
        document.execCommand('copy');
        var fb = document.getElementById('waCopyFeedback');
        fb.style.display = 'inline-block';
        setTimeout(function() { fb.style.display = 'none'; }, 2500);
    }
}
</script>

<!-- WhatsApp Broadcast Modal Markup -->
<div id="whatsappBroadcastModal" style="display:none; position:fixed; top:0; left:0; width:100%; height:100%; background:rgba(15, 23, 42, 0.65); backdrop-filter:blur(4px); z-index:9999; align-items:center; justify-content:center; padding:1rem;">
    <div class="card" style="width:100%; max-width:560px; padding:1.75rem; border-radius:14px; box-shadow:0 25px 50px rgba(0,0,0,0.25); background:#fff; position:relative;">
        <div style="display:flex; justify-content:space-between; align-items:center; margin-bottom:1rem; border-bottom:1px solid #e2e8f0; padding-bottom:0.75rem;">
            <div>
                <h3 style="margin:0; font-size:1.15rem; font-weight:800; color:#15803d; display:flex; align-items:center; gap:8px;">
                    <svg width="20" height="20" viewBox="0 0 24 24" fill="#25d366">
                        <path d="M12.031 6.172c-3.181 0-5.767 2.586-5.768 5.766-.001 1.298.38 2.27 1.019 3.287l-.582 2.128 2.182-.573c.978.58 1.911.928 3.145.929 3.178 0 5.767-2.587 5.768-5.766.001-3.187-2.575-5.77-5.764-5.771zm3.392 8.244c-.144.405-.837.774-1.17.824-.312.045-.698.077-2.036-.477-1.713-.709-2.825-2.457-2.91-2.57-.086-.114-.689-.917-.689-1.748 0-.832.433-1.242.588-1.401.155-.16.339-.199.452-.199.113 0 .226.001.325.006.103.005.241-.039.377.288.144.348.491 1.202.535 1.29.043.088.072.19.014.305-.058.114-.087.185-.174.286-.087.102-.183.228-.261.306-.088.088-.18.183-.077.36.103.177.458.756.983 1.224.676.602 1.246.789 1.423.876.177.088.281.077.386-.044.105-.121.452-.527.573-.708.12-.18.241-.151.405-.091.164.061 1.042.491 1.221.58.179.088.298.133.342.207.044.075.044.433-.1 1.008z"/>
                        <path fill-rule="evenodd" clip-rule="evenodd" d="M12 2C6.477 2 2 6.477 2 12c0 1.89.525 3.66 1.438 5.168L2 22l4.975-1.396A9.956 9.956 0 0 0 12 22c5.523 0 10-4.477 10-10S17.523 2 12 2zm0 18.2c-1.637 0-3.153-.497-4.42-1.353l-.317-.215-3.048.855.856-2.973-.232-.338C3.896 14.86 3.4 13.483 3.4 12 3.4 7.258 7.258 3.4 12 3.4c4.742 0 8.6 3.858 8.6 8.6 0 4.742-3.858 8.6-8.6 8.6z"/>
                    </svg>
                    <span>WhatsApp Flyer &amp; Circular Broadcast</span>
                </h3>
                <span id="waModalTitle" style="font-size:0.8rem; color:#64748b; font-weight:600;">Event Title</span>
            </div>
            <button type="button" onclick="closeWhatsAppModal()" style="background:none; border:none; font-size:1.5rem; cursor:pointer; color:#94a3b8;">&times;</button>
        </div>

        <p style="font-size:0.825rem; color:#475569; margin-bottom:0.75rem;">
            This circular is pre-formatted for direct broadcast to LTCE class and department WhatsApp groups.
        </p>

        <textarea id="waModalPreview" rows="8" readonly class="form-control" style="font-family:monospace; font-size:0.825rem; line-height:1.45; background:#f8fafc; border:1px solid #cbd5e1; margin-bottom:1rem; resize:none;"></textarea>

        <div style="display:flex; justify-content:space-between; align-items:center; flex-wrap:wrap; gap:8px;">
            <span id="waCopyFeedback" style="display:none; font-size:0.8rem; font-weight:700; color:#15803d;">
                &#10003; Circular copied to clipboard!
            </span>
            <div style="display:flex; gap:8px; margin-left:auto;">
                <button type="button" class="btn btn-outline btn-sm" onclick="copyWhatsAppText()" style="display:inline-flex; align-items:center; gap:6px;">
                    <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><rect x="9" y="9" width="13" height="13" rx="2" ry="2"></rect><path d="M5 15H4a2 2 0 0 1-2-2V4a2 2 0 0 1 2-2h9a2 2 0 0 1 2 2v1"></path></svg>
                    <span>Copy Text</span>
                </button>
                <a id="waModalShareBtn" href="#" target="_blank" rel="noopener noreferrer" class="btn btn-sm" style="background:#25d366; color:#fff; font-weight:700; border:none; display:inline-flex; align-items:center; gap:6px;">
                    <svg width="14" height="14" viewBox="0 0 24 24" fill="#ffffff">
                        <path d="M12.031 6.172c-3.181 0-5.767 2.586-5.768 5.766-.001 1.298.38 2.27 1.019 3.287l-.582 2.128 2.182-.573c.978.58 1.911.928 3.145.929 3.178 0 5.767-2.587 5.768-5.766.001-3.187-2.575-5.77-5.764-5.771zm3.392 8.244c-.144.405-.837.774-1.17.824-.312.045-.698.077-2.036-.477-1.713-.709-2.825-2.457-2.91-2.57-.086-.114-.689-.917-.689-1.748 0-.832.433-1.242.588-1.401.155-.16.339-.199.452-.199.113 0 .226.001.325.006.103.005.241-.039.377.288.144.348.491 1.202.535 1.29.043.088.072.19.014.305-.058.114-.087.185-.174.286-.087.102-.183.228-.261.306-.088.088-.18.183-.077.36.103.177.458.756.983 1.224.676.602 1.246.789 1.423.876.177.088.281.077.386-.044.105-.121.452-.527.573-.708.12-.18.241-.151.405-.091.164.061 1.042.491 1.221.58.179.088.298.133.342.207.044.075.044.433-.1 1.008z"/>
                        <path fill-rule="evenodd" clip-rule="evenodd" d="M12 2C6.477 2 2 6.477 2 12c0 1.89.525 3.66 1.438 5.168L2 22l4.975-1.396A9.956 9.956 0 0 0 12 22c5.523 0 10-4.477 10-10S17.523 2 12 2zm0 18.2c-1.637 0-3.153-.497-4.42-1.353l-.317-.215-3.048.855.856-2.973-.232-.338C3.896 14.86 3.4 13.483 3.4 12 3.4 7.258 7.258 3.4 12 3.4c4.742 0 8.6 3.858 8.6 8.6 0 4.742-3.858 8.6-8.6 8.6z"/>
                    </svg>
                    <span>Share on WhatsApp</span>
                </a>
            </div>
        </div>
    </div>
</div>

<!-- Certificate Google Drive Link Modal -->
<div id="certLinkModal" style="display:none; position:fixed; inset:0; background:rgba(15,23,42,0.65); z-index:9999; align-items:center; justify-content:center; padding:1rem; backdrop-filter:blur(4px);">
    <div style="background:#fff; border-radius:12px; max-width:520px; width:100%; padding:1.5rem; box-shadow:0 20px 25px -5px rgba(0,0,0,0.2);">
        <div style="display:flex; justify-content:space-between; align-items:center; margin-bottom:1rem; border-bottom:1px solid #e2e8f0; padding-bottom:0.75rem;">
            <div>
                <h3 style="margin:0; font-size:1.1rem; font-weight:700; color:#92400e;">Certificate Google Drive Link</h3>
                <span id="certModalEventTitle" style="font-size:0.8rem; color:#64748b; font-weight:600;">Event Title</span>
            </div>
            <button type="button" onclick="closeCertLinkModal()" style="background:none; border:none; font-size:1.5rem; cursor:pointer; color:#94a3b8;">&times;</button>
        </div>
        <form action="<%= request.getContextPath() %>/admin/update-certificate-link" method="POST">
            <input type="hidden" name="csrfToken" value="<%= util.SecurityUtil.getOrCreateCsrfToken(session) %>">
            <input type="hidden" name="eventId" id="certModalEventId" value="">
            <div class="form-group" style="margin-bottom:1rem;">
                <label class="form-label" for="certModalDriveUrl" style="font-weight:700; color:#1e293b;">Google Drive Folder / File Link</label>
                <input type="url" id="certModalDriveUrl" name="certificateDriveUrl" class="form-control"
                       placeholder="https://drive.google.com/drive/folders/...">
                <div style="font-size:0.75rem; color:#64748b; margin-top:6px;">
                    Only <strong>Attended</strong> students who complete mandatory event feedback can access this link. Leave blank to clear.
                </div>
            </div>
            <div style="display:flex; justify-content:flex-end; gap:8px;">
                <button type="button" class="btn btn-secondary btn-sm" onclick="closeCertLinkModal()">Cancel</button>
                <button type="submit" class="btn btn-primary btn-sm">Save Certificate Link</button>
            </div>
        </form>
    </div>
</div>
<script>
function openCertLinkModal(btn) {
    document.getElementById('certModalEventId').value = btn.getAttribute('data-event-id') || '';
    document.getElementById('certModalEventTitle').innerText = btn.getAttribute('data-title') || '';
    document.getElementById('certModalDriveUrl').value = btn.getAttribute('data-drive-url') || '';
    document.getElementById('certLinkModal').style.display = 'flex';
}
function closeCertLinkModal() {
    document.getElementById('certLinkModal').style.display = 'none';
}
</script>

<jsp:include page="../includes/footer.jsp" />
