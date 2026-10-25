<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="model.User" %>
<%@ page import="model.ClubProfile" %>
<%@ page import="util.SecurityUtil" %>
<%
    request.setAttribute("pageTitle", "My Profile & Account Settings");
    User authUser = (session != null) ? (User) session.getAttribute("currentUser") : null;
    if (authUser == null) {
        response.sendRedirect(request.getContextPath() + "/login?redirect=" + request.getContextPath() + "/profile");
        return;
    }

    User pUser = (User) request.getAttribute("profileUser");
    if (pUser == null) pUser = authUser;

    ClubProfile clubProf = (ClubProfile) request.getAttribute("clubProfile");
    Integer myRegCount = (Integer) request.getAttribute("myRegCount");
    Integer myAttendedCount = (Integer) request.getAttribute("myAttendedCount");
    Integer clubEventsCount = (Integer) request.getAttribute("clubEventsCount");
    Integer totalEventsCount = (Integer) request.getAttribute("totalEventsCount");

    String msg = request.getParameter("msg");
    String err = request.getParameter("error");
    String csrfToken = (session != null) ? (String) session.getAttribute("csrfToken") : "";
    String cp = request.getContextPath();
%>
<jsp:include page="includes/header.jsp" />

<style>
.profile-wrapper {
    max-width: 1040px;
    margin: 2rem auto 4rem;
    padding: 0 1rem;
}
.profile-header-card {
    background: #ffffff;
    border: 1px solid #e2e8f0;
    border-radius: 16px;
    padding: 2rem 2.25rem;
    box-shadow: 0 4px 20px rgba(8, 44, 80, 0.05);
    margin-bottom: 2rem;
    position: relative;
    overflow: hidden;
}
.profile-header-card::before {
    content: '';
    position: absolute;
    top: 0; left: 0; right: 0;
    height: 6px;
    background: <%= pUser.getClubThemeGradientBar() %>;
}
.profile-header-flex {
    display: flex;
    align-items: center;
    justify-content: space-between;
    gap: 1.75rem;
    flex-wrap: wrap;
}
.profile-avatar-container {
    position: relative;
    width: 96px;
    height: 96px;
    border-radius: 50%;
    border: 3px solid #ffffff;
    box-shadow: 0 4px 16px rgba(8, 44, 80, 0.14);
    background: <%= pUser.getClubThemeColor() %>;
    flex-shrink: 0;
    display: flex;
    align-items: center;
    justify-content: center;
    overflow: hidden;
}
.profile-avatar-img {
    width: 100%;
    height: 100%;
    object-fit: cover;
    display: block;
}
.profile-avatar-initial {
    font-size: 2.5rem;
    font-weight: 800;
    color: #ffffff;
    text-transform: uppercase;
    user-select: none;
}
.avatar-camera-btn {
    position: absolute;
    bottom: -2px;
    right: -2px;
    background: #082c50;
    color: #ffffff;
    border: 2px solid #ffffff;
    border-radius: 50%;
    width: 32px;
    height: 32px;
    display: flex;
    align-items: center;
    justify-content: center;
    cursor: pointer;
    box-shadow: 0 2px 8px rgba(0,0,0,0.25);
    transition: transform 0.15s ease, background 0.15s ease;
}
.avatar-camera-btn:hover {
    transform: scale(1.1);
    background: #2563eb;
}
.profile-nav-tabs {
    display: flex;
    gap: 8px;
    border-bottom: 2px solid #e2e8f0;
    margin-bottom: 2rem;
    overflow-x: auto;
    -webkit-overflow-scrolling: touch;
}
.profile-tab-btn {
    display: inline-flex;
    align-items: center;
    gap: 8px;
    padding: 10px 18px;
    border: none;
    background: none;
    font-size: 0.92rem;
    font-weight: 700;
    color: #64748b;
    cursor: pointer;
    border-bottom: 3px solid transparent;
    margin-bottom: -2px;
    white-space: nowrap;
    transition: color 0.18s ease, border-color 0.18s ease;
}
.profile-tab-btn:hover {
    color: #082c50;
}
.profile-tab-btn.active {
    color: #082c50;
    border-bottom-color: <%= pUser.getClubThemeColor() %>;
}
.profile-pane {
    display: none;
    animation: fadeInPane 0.2s cubic-bezier(0.16, 1, 0.3, 1) forwards;
}
.profile-pane.active {
    display: block;
}
@keyframes fadeInPane {
    from { opacity: 0; transform: translateY(6px); }
    to { opacity: 1; transform: translateY(0); }
}
.settings-card {
    background: #ffffff;
    border: 1px solid #e2e8f0;
    border-radius: 14px;
    padding: 2rem;
    box-shadow: 0 4px 16px rgba(0, 0, 0, 0.03);
    margin-bottom: 2rem;
}
.settings-card-header {
    margin-bottom: 1.5rem;
    padding-bottom: 1rem;
    border-bottom: 1px solid #f1f5f9;
}
.settings-card-title {
    font-size: 1.2rem;
    font-weight: 800;
    color: var(--ltce-navy);
    margin: 0 0 4px;
    display: flex;
    align-items: center;
    gap: 8px;
}
.settings-card-sub {
    font-size: 0.825rem;
    color: #64748b;
    margin: 0;
}
.form-grid-2 {
    display: grid;
    grid-template-columns: repeat(2, 1fr);
    gap: 1.25rem;
}
@media (max-width: 768px) {
    .form-grid-2 { grid-template-columns: 1fr; }
    .profile-header-card { padding: 1.5rem; }
}
.role-avatar-section-card {
    background: #f8fafc;
    border: 1px solid #e2e8f0;
    border-radius: 14px;
    padding: 1.5rem;
    margin-top: 1rem;
}
.role-avatar-section-header {
    margin-bottom: 1.25rem;
    padding-bottom: 0.85rem;
    border-bottom: 1px solid #e2e8f0;
}
.role-avatar-title {
    font-size: 1.15rem;
    font-weight: 800;
    color: var(--ltce-navy);
    margin: 0 0 4px;
    display: flex;
    align-items: center;
    gap: 8px;
}
.role-avatar-sub {
    font-size: 0.825rem;
    color: #64748b;
    font-weight: 600;
    letter-spacing: 0.02em;
    margin: 0;
}
.role-avatar-grid {
    display: grid;
    grid-template-columns: repeat(auto-fill, minmax(160px, 1fr));
    gap: 14px;
}
@media (max-width: 576px) {
    .role-avatar-grid {
        grid-template-columns: repeat(2, 1fr);
        gap: 10px;
    }
}
.preset-avatar-card {
    border: 2px solid #e2e8f0;
    border-radius: 14px;
    padding: 16px 12px 14px;
    text-align: center;
    cursor: pointer;
    background: #ffffff;
    transition: all 0.22s cubic-bezier(0.16, 1, 0.3, 1);
    position: relative;
    overflow: hidden;
    display: flex;
    flex-direction: column;
    align-items: center;
    justify-content: space-between;
    min-height: 165px;
    width: 100%;
}
.preset-avatar-card:hover {
    border-color: #2563eb;
    transform: translateY(-3px);
    box-shadow: 0 10px 25px rgba(37, 99, 235, 0.12);
}
.preset-avatar-card.selected {
    border-color: #2563eb;
    background: #f0f7ff;
    box-shadow: 0 0 0 2px #2563eb, 0 8px 24px rgba(37, 99, 235, 0.16);
}
.preset-avatar-card img {
    width: 68px;
    height: 68px;
    border-radius: 50%;
    margin-bottom: 10px;
    transition: transform 0.2s ease;
    object-fit: cover;
}
.preset-avatar-card:hover img {
    transform: scale(1.06);
}
.preset-avatar-card .avatar-title {
    font-size: 0.875rem;
    font-weight: 800;
    color: #0f172a;
    line-height: 1.25;
    margin-bottom: 3px;
}
.preset-avatar-card .avatar-sub {
    font-size: 0.725rem;
    color: #64748b;
    font-weight: 500;
}
.preset-avatar-card .avatar-active-badge {
    font-size: 0.7rem;
    color: #2563eb;
    font-weight: 800;
    text-transform: uppercase;
    margin-top: 8px;
    background: #eff6ff;
    padding: 3px 10px;
    border-radius: 12px;
    border: 1px solid #bfdbfe;
    display: inline-flex;
    align-items: center;
    gap: 4px;
}
</style>

<div class="container profile-wrapper">

    <!-- Feedback Alerts -->
    <% if ("profile_updated".equals(msg)) { %>
        <div class="alert alert-success" style="display:flex; justify-content:space-between; align-items:center; border-radius:10px; margin-bottom:1.5rem;">
            <div>&#10003; <strong>Success:</strong> Your profile details and picture have been updated successfully!</div>
            <button type="button" onclick="this.parentElement.style.display='none'" style="background:none; border:none; font-size:1.25rem; cursor:pointer;">&times;</button>
        </div>
    <% } else if ("password_changed".equals(msg)) { %>
        <div class="alert alert-success" style="display:flex; justify-content:space-between; align-items:center; border-radius:10px; margin-bottom:1.5rem;">
            <div>&#10003; <strong>Security Updated:</strong> Your password has been changed securely.</div>
            <button type="button" onclick="this.parentElement.style.display='none'" style="background:none; border:none; font-size:1.25rem; cursor:pointer;">&times;</button>
        </div>
    <% } else if ("club_updated".equals(msg)) { %>
        <div class="alert alert-success" style="display:flex; justify-content:space-between; align-items:center; border-radius:10px; margin-bottom:1.5rem;">
            <div>&#10003; <strong>Club Profile:</strong> Official club portals and social handles saved.</div>
            <button type="button" onclick="this.parentElement.style.display='none'" style="background:none; border:none; font-size:1.25rem; cursor:pointer;">&times;</button>
        </div>
    <% } %>

    <% if (err != null && !err.trim().isEmpty()) { %>
        <div class="alert alert-danger" style="display:flex; justify-content:space-between; align-items:center; border-radius:10px; margin-bottom:1.5rem;">
            <div>
                <strong>Notice:</strong> 
                <% if ("invalid_current_password".equals(err)) { %>
                    The current password you provided is incorrect. Please verify and try again.
                <% } else if ("weak_password".equals(err)) { %>
                    New password must be at least 6 characters in length.
                <% } else if ("password_mismatch".equals(err)) { %>
                    The new password and confirm password fields do not match.
                <% } else if ("name_required".equals(err)) { %>
                    Legal name cannot be left blank.
                <% } else { %>
                    <%= SecurityUtil.escapeHtml(err) %>
                <% } %>
            </div>
            <button type="button" onclick="this.parentElement.style.display='none'" style="background:none; border:none; font-size:1.25rem; cursor:pointer;">&times;</button>
        </div>
    <% } %>

    <!-- Profile Hero Card -->
    <div class="profile-header-card">
        <div class="profile-header-flex">
            <div style="display:flex; align-items:center; gap:1.5rem; flex-wrap:wrap;">
                
                <!-- Avatar with camera icon -->
                <div style="position:relative;">
                    <div class="profile-avatar-container" id="heroAvatarBox">
                        <% if (pUser.hasCustomAvatar()) { %>
                            <img src="<%= pUser.getAvatarUrl(cp) %>" alt="<%= SecurityUtil.escapeHtml(pUser.getName()) %>" class="profile-avatar-img" id="heroAvatarImg" onerror="this.onerror=null; this.src='<%= cp %>/images/ltce_official_logo.png';">
                        <% } else if (pUser.isClubPresident()) { %>
                            <img src="<%= cp %>/images/clubs/<%= pUser.getClubLogo() %>" alt="<%= SecurityUtil.escapeHtml(pUser.getClubName()) %>" class="profile-avatar-img" id="heroAvatarImg" onerror="this.onerror=null; this.src='<%= cp %>/images/ltce_official_logo.png';">
                        <% } else if (pUser.isAdmin()) { %>
                            <img src="<%= cp %>/images/ltce_official_logo.png" alt="Faculty Administration" class="profile-avatar-img" id="heroAvatarImg">
                        <% } else { %>
                            <span class="profile-avatar-initial" id="heroAvatarInitial"><%= pUser.getName() != null && !pUser.getName().isEmpty() ? pUser.getName().substring(0, 1).toUpperCase() : "U" %></span>
                        <% } %>
                    </div>
                    <label for="directAvatarInput" class="avatar-camera-btn" title="Upload or Change Photo">
                        <svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5"><path d="M23 19a2 2 0 0 1-2 2H3a2 2 0 0 1-2-2V8a2 2 0 0 1 2-2h4l2-3h6l2 3h4a2 2 0 0 1 2 2z"></path><circle cx="12" cy="13" r="4"></circle></svg>
                    </label>
                </div>

                <div>
                    <div style="display:flex; align-items:center; gap:8px; flex-wrap:wrap; margin-bottom:6px;">
                        <% if (pUser.isAdmin()) { %>
                            <span class="role-tag" style="background:#082c50; color:#fff; font-size:0.75rem; font-weight:700;">
                                <svg width="12" height="12" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5" style="display:inline-block; vertical-align:middle; margin-right:3px;"><path d="M12 22s8-4 8-10V5l-8-3-8 3v7c0 6 8 10 8 10z"></path></svg>
                                Faculty Coordinator
                            </span>
                        <% } else if (pUser.isClubPresident()) { %>
                            <span class="role-tag president" style="background:<%= pUser.getClubThemeColor() %>; color:#fff; font-size:0.75rem; font-weight:700;">
                                <%= SecurityUtil.escapeHtml(pUser.getClubName()) %> &bull; <%= "ORGANIZER".equalsIgnoreCase(pUser.getSlotType()) ? "Organizer" : (pUser.isCoLead() ? "Co-Lead" : "President") %>
                            </span>
                        <% } else { %>
                            <span class="role-tag student" style="background:#eff6ff; color:#1e40af; border:1px solid #bfdbfe; font-size:0.75rem; font-weight:700;">
                                Verified Student Member
                            </span>
                        <% } %>

                        <span style="font-size:0.8rem; color:#64748b; font-weight:600;">
                            &bull; Lokmanya Tilak College of Engineering (Autonomous)
                        </span>
                    </div>

                    <h1 style="margin:0; font-size:1.75rem; font-weight:800; color:var(--ltce-navy); line-height:1.2;">
                        <%= SecurityUtil.escapeHtml(pUser.getName()) %>
                    </h1>

                    <div style="display:flex; align-items:center; gap:12px; margin-top:6px; flex-wrap:wrap; font-size:0.85rem; color:#64748b;">
                        <span style="display:inline-flex; align-items:center; gap:5px;">
                            <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M4 4h16c1.1 0 2 .9 2 2v12c0 1.1-.9 2-2 2H4c-1.1 0-2-.9-2-2V6c0-1.1.9-2 2-2z"></path><polyline points="22,6 12,13 2,6"></polyline></svg>
                            <%= SecurityUtil.escapeHtml(pUser.getEmail()) %>
                        </span>
                        <span>&bull;</span>
                        <span style="display:inline-flex; align-items:center; gap:5px;">
                            <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><rect x="2" y="7" width="20" height="14" rx="2" ry="2"></rect><path d="M16 21V5a2 2 0 0 0-2-2h-4a2 2 0 0 0-2 2v16"></path></svg>
                            <%= SecurityUtil.escapeHtml(pUser.getDepartment() != null ? pUser.getDepartment() : "LTCE") %>
                        </span>
                        <% if (pUser.isAdmin()) { %>
                            <span>&bull;</span>
                            <span style="display:inline-flex; align-items:center; gap:4px; font-weight:700; color:#082c50; background:#fef3c7; border:1px solid #fde68a; padding:2px 8px; border-radius:6px; font-size:0.75rem;">
                                <svg width="11" height="11" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5"><path d="M12 22s8-4 8-10V5l-8-3-8 3v7c0 6 8 10 8 10z"></path></svg>
                                Institutional Coordinator
                            </span>
                        <% } else if (pUser.isClubPresident()) { %>
                            <% if (pUser.getYear() != null && !pUser.getYear().isEmpty()) { %>
                                <span>&bull;</span>
                                <span style="font-weight:700; color:#334155;">Cohort <%= SecurityUtil.escapeHtml(pUser.getYear()) %> (Div <%= SecurityUtil.escapeHtml(pUser.getDivision()) %>)</span>
                            <% } %>
                        <% } else { %>
                            <% if (pUser.getYear() != null && !pUser.getYear().isEmpty()) { %>
                                <span>&bull;</span>
                                <span style="font-weight:700; color:#334155;">Class <%= SecurityUtil.escapeHtml(pUser.getYear()) %> (Div <%= SecurityUtil.escapeHtml(pUser.getDivision()) %>)</span>
                            <% } %>
                        <% } %>
                    </div>
                </div>
            </div>

            <!-- Quick Telemetry Badges -->
            <div style="display:flex; gap:12px; flex-wrap:wrap;">
                <% if (pUser.isStudent()) { %>
                    <div style="background:#f8fafc; border:1px solid #e2e8f0; border-radius:10px; padding:10px 16px; text-align:center;">
                        <div style="font-size:1.35rem; font-weight:800; color:#082c50;"><%= myRegCount != null ? myRegCount : 0 %></div>
                        <div style="font-size:0.72rem; color:#64748b; font-weight:700; text-transform:uppercase;">Enrolled Events</div>
                    </div>
                    <div style="background:#f0fdf4; border:1px solid #bbf7d0; border-radius:10px; padding:10px 16px; text-align:center;">
                        <div style="font-size:1.35rem; font-weight:800; color:#16a34a;"><%= myAttendedCount != null ? myAttendedCount : 0 %></div>
                        <div style="font-size:0.72rem; color:#15803d; font-weight:700; text-transform:uppercase;">Attended</div>
                    </div>
                <% } else if (pUser.isClubPresident()) { %>
                    <div style="background:#f8fafc; border:1px solid #e2e8f0; border-radius:10px; padding:10px 16px; text-align:center;">
                        <div style="font-size:1.35rem; font-weight:800; color:#082c50;"><%= clubEventsCount != null ? clubEventsCount : 0 %></div>
                        <div style="font-size:0.72rem; color:#64748b; font-weight:700; text-transform:uppercase;">Club Events</div>
                    </div>
                <% } else if (pUser.isAdmin()) { %>
                    <div style="background:#f8fafc; border:1px solid #e2e8f0; border-radius:10px; padding:10px 16px; text-align:center;">
                        <div style="font-size:1.35rem; font-weight:800; color:#082c50;"><%= totalEventsCount != null ? totalEventsCount : 0 %></div>
                        <div style="font-size:0.72rem; color:#64748b; font-weight:700; text-transform:uppercase;">Campus Events</div>
                    </div>
                <% } %>
            </div>
        </div>
    </div>

    <!-- Navigation Tabs -->
    <div class="profile-nav-tabs">
        <button type="button" class="profile-tab-btn active" id="tabBtn-personal" onclick="switchProfileTab('personal')">
            <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M20 21v-2a4 4 0 0 0-4-4H8a4 4 0 0 0-4 4v2"></path><circle cx="12" cy="7" r="4"></circle></svg>
            <span><%= pUser.isAdmin() ? "Faculty Profile" : (pUser.isClubPresident() ? "Leadership Profile" : "Personal Information") %></span>
        </button>

        <button type="button" class="profile-tab-btn" id="tabBtn-avatar" onclick="switchProfileTab('avatar')">
            <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><rect x="3" y="3" width="18" height="18" rx="2" ry="2"></rect><circle cx="8.5" cy="8.5" r="1.5"></circle><polyline points="21 15 16 10 5 21"></polyline></svg>
            <span>Avatar &amp; Photo Studio</span>
        </button>

        <button type="button" class="profile-tab-btn" id="tabBtn-security" onclick="switchProfileTab('security')">
            <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><rect x="3" y="11" width="18" height="11" rx="2" ry="2"></rect><path d="M7 11V7a5 5 0 0 1 10 0v4"></path></svg>
            <span>Password &amp; Security</span>
        </button>

        <% if (pUser.isClubPresident()) { %>
            <button type="button" class="profile-tab-btn" id="tabBtn-club" onclick="switchProfileTab('club')">
                <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M10 13a5 5 0 0 0 7.54.54l3-3a5 5 0 0 0-7.07-7.07l-1.72 1.71"></path><path d="M14 11a5 5 0 0 0-7.54-.54l-3 3a5 5 0 0 0 7.07 7.07l1.71-1.71"></path></svg>
                <span>Club Social Handles</span>
            </button>
        <% } %>
    </div>

    <!-- ========================================================================================= -->
    <!-- TAB 1: PERSONAL INFORMATION -->
    <!-- ========================================================================================= -->
    <div id="pane-personal" class="profile-pane active">
        <div class="settings-card">
            <div class="settings-card-header">
                <h3 class="settings-card-title">
                    <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="#2563eb" stroke-width="2"><path d="M11 4H4a2 2 0 0 0-2 2v14a2 2 0 0 0 2 2h14a2 2 0 0 0 2-2v-7"></path><path d="M18.5 2.5a2.121 2.121 0 0 1 3 3L12 15l-4 1 1-4 9.5-9.5z"></path></svg>
                    <% if (pUser.isAdmin()) { %>
                        <span>Institutional Faculty Profile</span>
                    <% } else if (pUser.isClubPresident()) { %>
                        <span>Club Leadership &amp; Student Credentials</span>
                    <% } else { %>
                        <span>General Student Profile Details</span>
                    <% } %>
                </h3>
                <p class="settings-card-sub">
                    <% if (pUser.isAdmin()) { %>
                        Manage your institutional faculty profile, academic department, official contact, and college designation.
                    <% } else if (pUser.isClubPresident()) { %>
                        Manage your student leadership profile, academic cohort, division, and official contact.
                    <% } else { %>
                        Update your legal name, contact number, academic cohort, and official college roll number.
                    <% } %>
                </p>
            </div>

            <form action="<%= cp %>/profile" method="post" enctype="multipart/form-data" id="profileForm">
                <input type="hidden" name="action" value="update_profile">
                <input type="hidden" name="csrfToken" value="<%= csrfToken %>">
                <input type="hidden" name="presetAvatar" id="formPresetAvatar" value="">
                <input type="hidden" name="removeAvatar" id="formRemoveAvatar" value="false">

                <!-- Hidden file input triggered by hero camera icon or direct pick -->
                <input type="file" id="directAvatarInput" name="avatarFile" accept="image/png, image/jpeg, image/webp, image/svg+xml" style="display:none;" onchange="onDirectAvatarSelected(this)">

                <% if (pUser.isAdmin()) { %>
                    <!-- ================= FACULTY COORDINATOR / ADMIN FORM ================= -->
                    <div class="form-grid-2">
                        <div class="form-group">
                            <label class="form-label" for="inputName">Faculty Full Name <span style="color:#ef4444;">*</span></label>
                            <input type="text" id="inputName" name="name" class="form-control" value="<%= SecurityUtil.escapeHtml(pUser.getName()) %>" required placeholder="e.g. Dr. Chaitrali Chaudhari">
                        </div>

                        <div class="form-group">
                            <label class="form-label" for="inputEmail">Official Institutional Email</label>
                            <div style="position:relative;">
                                <input type="email" id="inputEmail" class="form-control" value="<%= SecurityUtil.escapeHtml(pUser.getEmail()) %>" readonly style="background:#f8fafc; cursor:not-allowed; padding-right:140px;">
                                <span style="position:absolute; right:8px; top:50%; transform:translateY(-50%); font-size:0.72rem; font-weight:800; background:#dcfce7; color:#15803d; border:1px solid #bbf7d0; padding:2px 8px; border-radius:4px; display:inline-flex; align-items:center; gap:3px;">
                                    &#10003; Verified Faculty
                                </span>
                            </div>
                            <span style="font-size:0.72rem; color:#94a3b8; margin-top:2px; display:block;">Email is tied to your institutional LTCE administration account.</span>
                        </div>

                        <div class="form-group">
                            <label class="form-label" for="inputPhone">Official Contact / Mobile Number</label>
                            <input type="tel" id="inputPhone" name="phone" class="form-control" placeholder="10-digit Mobile (e.g. 9820145812)" value="<%= SecurityUtil.escapeHtml(pUser.getPhone() != null ? pUser.getPhone() : "") %>" pattern="[0-9]{10}">
                        </div>

                        <div class="form-group">
                            <label class="form-label" for="inputDept">Academic Department</label>
                            <select id="inputDept" name="department" class="form-control">
                                <%
                                    String curDept = pUser.getDepartment() != null ? pUser.getDepartment() : "";
                                    String[] facultyDepts = {
                                        "CSE (AI & ML)",
                                        "Computer Engineering",
                                        "CSE (Data Science)",
                                        "Mechanical Engineering",
                                        "Civil Engineering",
                                        "Electrical Engineering",
                                        "Electronics & Telecommunication",
                                        "IoT & Cyber Security",
                                        "Applied Sciences & Humanities",
                                        "LTCE Central Administration"
                                    };
                                    for (String d : facultyDepts) {
                                        boolean sel = curDept.equalsIgnoreCase(d) || (curDept.contains("AI") && d.contains("AI")) || (curDept.contains("Data") && d.contains("Data"));
                                %>
                                    <option value="<%= d %>" <%= sel ? "selected" : "" %>><%= d %></option>
                                <% } %>
                            </select>
                        </div>

                        <div class="form-group">
                            <label class="form-label" for="inputDesignation">Faculty Academic Designation</label>
                            <select id="inputDesignation" name="academicYear" class="form-control">
                                <%
                                    String curDesig = pUser.getYear() != null ? pUser.getYear() : "Faculty Coordinator";
                                    String[] desigs = {
                                        "Faculty Coordinator & HOD",
                                        "Professor & Faculty Coordinator",
                                        "Associate Professor & Coordinator",
                                        "Assistant Professor",
                                        "Senior Faculty Coordinator",
                                        "Dean & Institutional Head"
                                    };
                                    for (String ds : desigs) {
                                        boolean sel = curDesig.equalsIgnoreCase(ds) || (curDesig.contains("Coordinator") && ds.contains("Coordinator"));
                                %>
                                    <option value="<%= ds %>" <%= sel ? "selected" : "" %>><%= ds %></option>
                                <% } %>
                            </select>
                        </div>

                        <div class="form-group">
                            <label class="form-label" for="inputFacultyId">Faculty Staff ID / Office Location</label>
                            <input type="text" id="inputFacultyId" name="prn" class="form-control" placeholder="e.g. LTCE-FAC-042 or Room 302, Academic Block" value="<%= SecurityUtil.escapeHtml(pUser.getPrn() != null ? pUser.getPrn() : "") %>">
                        </div>
                    </div>
                    <input type="hidden" name="division" value="">
                <% } else { %>
                    <!-- ================= STUDENT & CLUB PRESIDENT FORM ================= -->
                    <div class="form-grid-2">
                        <div class="form-group">
                            <label class="form-label" for="inputName">Full Legal Name <span style="color:#ef4444;">*</span></label>
                            <input type="text" id="inputName" name="name" class="form-control" value="<%= SecurityUtil.escapeHtml(pUser.getName()) %>" required>
                        </div>

                        <div class="form-group">
                            <label class="form-label" for="inputEmail">Official College Email</label>
                            <div style="position:relative;">
                                <input type="email" id="inputEmail" class="form-control" value="<%= SecurityUtil.escapeHtml(pUser.getEmail()) %>" readonly style="background:#f8fafc; cursor:not-allowed; padding-right:90px;">
                                <span style="position:absolute; right:8px; top:50%; transform:translateY(-50%); font-size:0.72rem; font-weight:800; background:#dcfce7; color:#15803d; border:1px solid #bbf7d0; padding:2px 8px; border-radius:4px; display:inline-flex; align-items:center; gap:3px;">
                                    &#10003; Verified
                                </span>
                            </div>
                            <span style="font-size:0.72rem; color:#94a3b8; margin-top:2px; display:block;">Email is tied to your institutional records and cannot be modified directly.</span>
                        </div>

                        <div class="form-group">
                            <label class="form-label" for="inputPhone">Contact Phone Number</label>
                            <input type="tel" id="inputPhone" name="phone" class="form-control" placeholder="10-digit Mobile (e.g. 9820145812)" value="<%= SecurityUtil.escapeHtml(pUser.getPhone() != null ? pUser.getPhone() : "") %>" pattern="[0-9]{10}">
                        </div>

                        <div class="form-group">
                            <label class="form-label" for="inputPrn"><%= pUser.isClubPresident() ? "Student Roll No / PRN" : "College PRN / Roll No" %></label>
                            <input type="text" id="inputPrn" name="prn" class="form-control" placeholder="e.g. CSEA173 or PRN Number" value="<%= SecurityUtil.escapeHtml(pUser.getPrn() != null ? pUser.getPrn() : "") %>">
                        </div>

                        <div class="form-group">
                            <label class="form-label" for="inputDept">Academic Department</label>
                            <select id="inputDept" name="department" class="form-control">
                                <%
                                    String curDept = pUser.getDepartment() != null ? pUser.getDepartment() : "";
                                    String[] depts = {
                                        "Computer Engineering",
                                        "CSE (AI & ML)",
                                        "CSE (Data Science)",
                                        "Mechanical Engineering",
                                        "Civil Engineering",
                                        "Electrical Engineering",
                                        "Electronics & Telecommunication",
                                        "IoT & Cyber Security"
                                    };
                                    for (String d : depts) {
                                        boolean sel = curDept.equalsIgnoreCase(d) || (curDept.contains("AI") && d.contains("AI")) || (curDept.contains("Data") && d.contains("Data"));
                                %>
                                    <option value="<%= d %>" <%= sel ? "selected" : "" %>><%= d %></option>
                                <% } %>
                            </select>
                        </div>

                        <div class="form-group" style="display:flex; gap:12px;">
                            <div style="flex:1;">
                                <label class="form-label" for="inputYear">Year of Study</label>
                                <select id="inputYear" name="academicYear" class="form-control">
                                    <%
                                        String curYr = pUser.getYear() != null ? pUser.getYear().toUpperCase() : "FE";
                                        String[] yrs = {"FE", "SE", "TE", "BE"};
                                        for (String y : yrs) {
                                            boolean sel = curYr.contains(y);
                                    %>
                                        <option value="<%= y %>" <%= sel ? "selected" : "" %>><%= y %> (<%= "FE".equals(y) ? "First Year" : ("SE".equals(y) ? "Second Year" : ("TE".equals(y) ? "Third Year" : "Final Year")) %>)</option>
                                    <% } %>
                                </select>
                            </div>
                            <div style="width:110px;">
                                <label class="form-label" for="inputDiv">Division</label>
                                <select id="inputDiv" name="division" class="form-control">
                                    <%
                                        String curDiv = pUser.getDivision() != null ? pUser.getDivision().trim().toUpperCase() : "A";
                                        String[] divs = {"A", "B", "C", "D"};
                                        for (String dv : divs) {
                                    %>
                                        <option value="<%= dv %>" <%= curDiv.equals(dv) ? "selected" : "" %>>Div <%= dv %></option>
                                    <% } %>
                                </select>
                            </div>
                        </div>
                    </div>
                <% } %>

                <!-- Preview notice if user picked a new file via camera -->
                <div id="avatarSelectedNotice" style="display:none; background:#eff6ff; border:1px solid #bfdbfe; color:#1e40af; border-radius:8px; padding:10px 14px; margin-top:1.25rem; font-size:0.85rem; align-items:center; gap:8px;">
                    <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5"><polyline points="20 6 9 17 4 12"></polyline></svg>
                    <span>New profile photo staged! Click <strong>Save Profile Changes</strong> below to apply.</span>
                </div>

                <div style="display:flex; justify-content:flex-end; gap:10px; margin-top:1.75rem; border-top:1px solid #f1f5f9; padding-top:1.25rem;">
                    <button type="submit" class="btn btn-primary" style="padding:10px 24px; font-weight:700;">
                        Save Profile Changes
                    </button>
                </div>
            </form>
        </div>
    </div>

    <!-- ========================================================================================= -->
    <!-- TAB 2: AVATAR & PHOTO STUDIO -->
    <!-- ========================================================================================= -->
    <div id="pane-avatar" class="profile-pane">
        <div class="settings-card">
            <div class="settings-card-header">
                <h3 class="settings-card-title">
                    <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="#2563eb" stroke-width="2"><path d="M23 19a2 2 0 0 1-2 2H3a2 2 0 0 1-2-2V8a2 2 0 0 1 2-2h4l2-3h6l2 3h4a2 2 0 0 1 2 2z"></path><circle cx="12" cy="13" r="4"></circle></svg>
                    <span>Avatar &amp; Photo Studio</span>
                </h3>
                <p class="settings-card-sub">Upload your personal profile photo or select an official campus vector avatar.</p>
            </div>

            <!-- Upload Custom Photo -->
            <div style="background:#f8fafc; border:1.5px dashed #cbd5e1; border-radius:12px; padding:1.75rem; text-align:center; margin-bottom:2rem;">
                <div style="width:72px; height:72px; border-radius:50%; background:#e2e8f0; display:inline-flex; align-items:center; justify-content:center; margin-bottom:12px; color:#475569;">
                    <svg width="32" height="32" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M21 15v4a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2v-4"></path><polyline points="17 8 12 3 7 8"></polyline><line x1="12" y1="3" x2="12" y2="15"></line></svg>
                </div>
                <h4 style="margin:0 0 6px; font-size:1.05rem; font-weight:700; color:var(--ltce-navy);">Upload Custom Profile Photo</h4>
                <p style="font-size:0.8rem; color:#64748b; margin:0 0 14px;">Supports JPG, PNG, WEBP or SVG up to 5MB. Photo is automatically framed circular.</p>
                
                <form action="<%= cp %>/profile" method="post" enctype="multipart/form-data" style="display:inline-block;">
                    <input type="hidden" name="action" value="update_profile">
                    <input type="hidden" name="csrfToken" value="<%= csrfToken %>">
                    <input type="hidden" name="name" value="<%= SecurityUtil.escapeHtml(pUser.getName()) %>">
                    <input type="hidden" name="department" value="<%= SecurityUtil.escapeHtml(pUser.getDepartment()) %>">
                    <input type="hidden" name="academicYear" value="<%= SecurityUtil.escapeHtml(pUser.getYear()) %>">
                    <input type="hidden" name="division" value="<%= SecurityUtil.escapeHtml(pUser.getDivision()) %>">
                    <input type="hidden" name="phone" value="<%= SecurityUtil.escapeHtml(pUser.getPhone()) %>">
                    <input type="hidden" name="prn" value="<%= SecurityUtil.escapeHtml(pUser.getPrn()) %>">
                    
                    <div style="display:flex; align-items:center; gap:10px; justify-content:center; flex-wrap:wrap;">
                        <input type="file" id="studioAvatarInput" name="avatarFile" accept="image/*" class="form-control" style="max-width:280px;" required>
                        <button type="submit" class="btn btn-primary" style="font-weight:700;">Upload &amp; Set Photo</button>
                    </div>
                </form>
            </div>

            <!-- Preset Campus Avatars -->
            <div style="margin-bottom:2.25rem;">
                <div style="margin-bottom:1.25rem;">
                    <h4 style="font-size:1.25rem; font-weight:800; color:var(--ltce-navy); margin:0 0 4px; display:flex; align-items:center; gap:8px;">
                        CampusConnect Avatars
                    </h4>
                    <p style="font-size:0.85rem; color:#64748b; margin:0;">Choose your avatar and represent your journey at LTCE</p>
                </div>

                <%
                    boolean isFaculty = pUser.isAdmin();
                    boolean isPresident = pUser.isClubPresident();

                    String roleTitle = "";
                    String roleSub = "";
                    String[][] roleAvatars;

                    if (isFaculty) {
                        roleTitle = "Faculty Avatars • 6 Avatars";
                        roleSub = "Guide • Support • Build Better";
                        roleAvatars = new String[][] {
                            {"avatar-fac-scholar.svg", "Research Scholar", "Knowledge & Discovery"},
                            {"avatar-fac-mentor.svg", "Mentor Mind", "Guide & Support"},
                            {"avatar-fac-lab.svg", "Lab Supervisor", "Research & Labs"},
                            {"avatar-fac-project.svg", "Project Mentor", "Build & Support"},
                            {"avatar-fac-compliance.svg", "Compliance Officer", "Policy & Ethics"},
                            {"avatar-fac-reviewer.svg", "Technical Reviewer", "Quality & Standards"}
                        };
                    } else if (isPresident) {
                        roleTitle = "President Avatars • 8 Avatars";
                        roleSub = "Lead • Organize • Create Impact";
                        roleAvatars = new String[][] {
                            {"avatar-pres-leader.svg", "Campus Leader", "Vision & Strategy"},
                            {"avatar-pres-event.svg", "Event Architect", "Plan & Execute"},
                            {"avatar-pres-catalyst.svg", "Team Catalyst", "Together We Build"},
                            {"avatar-pres-comm.svg", "Communication Lead", "Connect & Support"},
                            {"avatar-pres-academic.svg", "Academic Leader", "Guide & Support"},
                            {"avatar-pres-innovation.svg", "Innovation Guide", "Ideas & Impact"},
                            {"avatar-pres-mentor.svg", "Project Mentor", "Build & Support"},
                            {"avatar-pres-dept.svg", "Department Head", "Administration"}
                        };
                    } else {
                        roleTitle = "Student Avatars • 12 Avatars";
                        roleSub = "Learn • Explore • Grow";
                        roleAvatars = new String[][] {
                            {"avatar-student-code.svg", "Code Champion", "Build & Solve"},
                            {"avatar-student-ai.svg", "AI Explorer", "Think Beyond"},
                            {"avatar-student-data.svg", "Data Analyst", "Find Patterns"},
                            {"avatar-student-innovation.svg", "Innovation Seeker", "Ideas to Impact"},
                            {"avatar-student-leader.svg", "Campus Leader", "Lead & Inspire"},
                            {"avatar-student-hackathon.svg", "Hackathon Enthusiast", "Code. Compete. Win."},
                            {"avatar-student-creative.svg", "Creative Mind", "Design & Express"},
                            {"avatar-student-knowledge.svg", "Knowledge Seeker", "Learn Always"},
                            {"avatar-student-guardian.svg", "Tech Guardian", "Secure & Build"},
                            {"avatar-student-startup.svg", "Startup Dreamer", "Build the Future"},
                            {"avatar-student-social.svg", "Social Connector", "Connect & Collaborate"},
                            {"avatar-student-eco.svg", "Eco Warrior", "Greener Tomorrow"}
                        };
                    }

                    String curPic = pUser.getProfilePicture() != null ? pUser.getProfilePicture() : "";
                %>

                <div class="role-avatar-section-card">
                    <div class="role-avatar-section-header">
                        <div class="role-avatar-title"><%= roleTitle %></div>
                        <div class="role-avatar-sub"><%= roleSub %></div>
                    </div>

                    <div class="role-avatar-grid" id="roleAvatarGrid">
                        <%
                            for (int i = 0; i < roleAvatars.length; i++) {
                                String pFile = roleAvatars[i][0];
                                String pLbl = roleAvatars[i][1];
                                String pSub = roleAvatars[i][2];
                                boolean isSel = curPic.equals(pFile) || (pFile.equals("avatar-student-code.svg") && curPic.equals("avatar-2.svg"));
                        %>
                            <div class="avatar-grid-item">
                                <form action="<%= cp %>/profile" method="post" style="margin:0; height:100%;">
                                    <input type="hidden" name="action" value="update_profile">
                                    <input type="hidden" name="csrfToken" value="<%= csrfToken %>">
                                    <input type="hidden" name="name" value="<%= SecurityUtil.escapeHtml(pUser.getName()) %>">
                                    <input type="hidden" name="department" value="<%= SecurityUtil.escapeHtml(pUser.getDepartment()) %>">
                                    <input type="hidden" name="academicYear" value="<%= SecurityUtil.escapeHtml(pUser.getYear()) %>">
                                    <input type="hidden" name="division" value="<%= SecurityUtil.escapeHtml(pUser.getDivision()) %>">
                                    <input type="hidden" name="phone" value="<%= SecurityUtil.escapeHtml(pUser.getPhone()) %>">
                                    <input type="hidden" name="prn" value="<%= SecurityUtil.escapeHtml(pUser.getPrn()) %>">
                                    <input type="hidden" name="presetAvatar" value="<%= pFile %>">

                                    <button type="submit" class="preset-avatar-card <%= isSel ? "selected" : "" %>" title="Select <%= pLbl %> Persona">
                                        <img src="<%= cp %>/images/avatars/<%= pFile %>" alt="<%= pLbl %>" loading="lazy">
                                        <div>
                                            <div class="avatar-title"><%= pLbl %></div>
                                            <div class="avatar-sub"><%= pSub %></div>
                                        </div>
                                        <% if (isSel) { %>
                                            <div class="avatar-active-badge">
                                                &#10003; Active
                                            </div>
                                        <% } %>
                                    </button>
                                </form>
                            </div>
                        <% } %>
                    </div>
                </div>
            </div>

            <!-- Remove Custom Photo / Reset -->
            <% if (pUser.hasCustomAvatar()) { %>
                <div style="border-top:1px solid #f1f5f9; padding-top:1.25rem; display:flex; justify-content:space-between; align-items:center; flex-wrap:wrap; gap:10px;">
                    <div>
                        <div style="font-size:0.875rem; font-weight:700; color:#0f172a;">Revert to Default Avatar</div>
                        <div style="font-size:0.78rem; color:#64748b;">Remove your custom photo and return to your initial crest.</div>
                    </div>
                    <form action="<%= cp %>/profile" method="post" style="margin:0;">
                        <input type="hidden" name="action" value="update_profile">
                        <input type="hidden" name="csrfToken" value="<%= csrfToken %>">
                        <input type="hidden" name="name" value="<%= SecurityUtil.escapeHtml(pUser.getName()) %>">
                        <input type="hidden" name="department" value="<%= SecurityUtil.escapeHtml(pUser.getDepartment()) %>">
                        <input type="hidden" name="academicYear" value="<%= SecurityUtil.escapeHtml(pUser.getYear()) %>">
                        <input type="hidden" name="division" value="<%= SecurityUtil.escapeHtml(pUser.getDivision()) %>">
                        <input type="hidden" name="phone" value="<%= SecurityUtil.escapeHtml(pUser.getPhone()) %>">
                        <input type="hidden" name="prn" value="<%= SecurityUtil.escapeHtml(pUser.getPrn()) %>">
                        <input type="hidden" name="removeAvatar" value="true">
                        <button type="submit" class="btn btn-outline" style="color:#dc2626; border-color:#fecaca; font-weight:700;">
                            Remove Custom Photo
                        </button>
                    </form>
                </div>
            <% } %>
        </div>
    </div>

    <!-- ========================================================================================= -->
    <!-- TAB 3: PASSWORD & SECURITY -->
    <!-- ========================================================================================= -->
    <div id="pane-security" class="profile-pane">
        <div class="settings-card">
            <div class="settings-card-header">
                <h3 class="settings-card-title">
                    <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="#2563eb" stroke-width="2"><rect x="3" y="11" width="18" height="11" rx="2" ry="2"></rect><path d="M7 11V7a5 5 0 0 1 10 0v4"></path></svg>
                    <span>Change Account Password</span>
                </h3>
                <p class="settings-card-sub">Secure your account credentials using PBKDF2 high-entropy cryptographic encryption.</p>
            </div>

            <form action="<%= cp %>/profile" method="post" id="passwordForm" onsubmit="return validatePasswordForm()">
                <input type="hidden" name="action" value="change_password">
                <input type="hidden" name="csrfToken" value="<%= csrfToken %>">

                <div style="max-width:540px;">
                    <div class="form-group">
                        <label class="form-label" for="currentPassword">Current Password <span style="color:#ef4444;">*</span></label>
                        <input type="password" id="currentPassword" name="currentPassword" class="form-control" placeholder="Enter your existing password" required>
                    </div>

                    <div class="form-group">
                        <label class="form-label" for="newPassword">New Password <span style="color:#ef4444;">*</span></label>
                        <input type="password" id="newPassword" name="newPassword" class="form-control" placeholder="Minimum 6 characters" minlength="6" required onkeyup="checkPasswordStrength(this.value)">
                        <div id="pwdStrengthBar" style="height:4px; border-radius:2px; background:#e2e8f0; margin-top:6px; transition:all 0.2s ease;"></div>
                        <span id="pwdStrengthText" style="font-size:0.72rem; color:#94a3b8; margin-top:3px; display:block;">Enter at least 6 characters</span>
                    </div>

                    <div class="form-group">
                        <label class="form-label" for="confirmPassword">Confirm New Password <span style="color:#ef4444;">*</span></label>
                        <input type="password" id="confirmPassword" name="confirmPassword" class="form-control" placeholder="Re-type new password" minlength="6" required>
                        <span id="pwdMatchError" style="font-size:0.75rem; color:#dc2626; display:none; margin-top:3px;">Passwords do not match</span>
                    </div>

                    <div style="margin-top:1.5rem;">
                        <button type="submit" class="btn btn-primary" style="padding:10px 24px; font-weight:700;">
                            Update Password
                        </button>
                    </div>
                </div>
            </form>
        </div>
    </div>

    <!-- ========================================================================================= -->
    <!-- TAB 4: CLUB SOCIAL HANDLES (FOR PRESIDENTS / ADMINS) -->
    <!-- ========================================================================================= -->
    <% if (pUser.isClubPresident()) { %>
        <div id="pane-club" class="profile-pane">
            <div class="settings-card">
                <div class="settings-card-header">
                    <h3 class="settings-card-title">
                        <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="#2563eb" stroke-width="2"><path d="M10 13a5 5 0 0 0 7.54.54l3-3a5 5 0 0 0-7.07-7.07l-1.72 1.71"></path><path d="M14 11a5 5 0 0 0-7.54-.54l-3 3a5 5 0 0 0 7.07 7.07l1.71-1.71"></path></svg>
                        <span>Club Profiles &amp; Web Presence</span>
                    </h3>
                    <p class="settings-card-sub">Configure official web portal, verified Instagram, LinkedIn, and Twitter/X social handles for <strong><%= SecurityUtil.escapeHtml(pUser.getClubName() != null ? pUser.getClubName() : "Central Governance") %></strong>.</p>
                </div>

                <form action="<%= cp %>/profile" method="post">
                    <input type="hidden" name="action" value="update_club_links">
                    <input type="hidden" name="csrfToken" value="<%= csrfToken %>">
                    <input type="hidden" name="clubName" value="<%= SecurityUtil.escapeHtml(pUser.getClubName() != null ? pUser.getClubName() : "") %>">

                    <div class="form-grid-2">
                        <div class="form-group">
                            <label class="form-label" for="displayName">Chapter / Club Title</label>
                            <input type="text" id="displayName" name="displayName" class="form-control" value="<%= clubProf != null && clubProf.getDisplayName() != null ? SecurityUtil.escapeHtml(clubProf.getDisplayName()) : (pUser.getClubName() != null ? SecurityUtil.escapeHtml(pUser.getClubName()) : "") %>">
                        </div>

                        <div class="form-group">
                            <label class="form-label" for="websiteUrl">Official Website / Web Portal</label>
                            <input type="url" id="websiteUrl" name="websiteUrl" class="form-control" placeholder="https://..." value="<%= clubProf != null && clubProf.getWebsiteUrl() != null ? SecurityUtil.escapeHtml(clubProf.getWebsiteUrl()) : "" %>">
                        </div>

                        <div class="form-group">
                            <label class="form-label" for="instagramUrl">Instagram Profile URL</label>
                            <input type="url" id="instagramUrl" name="instagramUrl" class="form-control" placeholder="https://instagram.com/..." value="<%= clubProf != null && clubProf.getInstagramUrl() != null ? SecurityUtil.escapeHtml(clubProf.getInstagramUrl()) : "" %>">
                        </div>

                        <div class="form-group">
                            <label class="form-label" for="linkedinUrl">LinkedIn Page URL</label>
                            <input type="url" id="linkedinUrl" name="linkedinUrl" class="form-control" placeholder="https://linkedin.com/company/..." value="<%= clubProf != null && clubProf.getLinkedinUrl() != null ? SecurityUtil.escapeHtml(clubProf.getLinkedinUrl()) : "" %>">
                        </div>

                        <div class="form-group">
                            <label class="form-label" for="twitterUrl">Twitter / X Profile URL</label>
                            <input type="url" id="twitterUrl" name="twitterUrl" class="form-control" placeholder="https://x.com/..." value="<%= clubProf != null && clubProf.getTwitterUrl() != null ? SecurityUtil.escapeHtml(clubProf.getTwitterUrl()) : "" %>">
                        </div>

                        <div class="form-group">
                            <label class="form-label" for="clubDesc">Club Bio / Description</label>
                            <textarea id="clubDesc" name="clubDescription" class="form-control" rows="3" placeholder="Brief introduction to your student chapter..."><%= clubProf != null && clubProf.getDescription() != null ? SecurityUtil.escapeHtml(clubProf.getDescription()) : "" %></textarea>
                        </div>
                    </div>

                    <div style="display:flex; justify-content:flex-end; margin-top:1.5rem; border-top:1px solid #f1f5f9; padding-top:1.25rem;">
                        <button type="submit" class="btn btn-primary" style="padding:10px 24px; font-weight:700;">
                            Save Club Handles
                        </button>
                    </div>
                </form>
            </div>
        </div>
    <% } %>

</div>

<script>
function switchProfileTab(tabId) {
    document.querySelectorAll('.profile-tab-btn').forEach(function(b) { b.classList.remove('active'); });
    document.querySelectorAll('.profile-pane').forEach(function(p) { p.classList.remove('active'); });

    var targetBtn = document.getElementById('tabBtn-' + tabId);
    var targetPane = document.getElementById('pane-' + tabId);

    if (targetBtn && targetPane) {
        targetBtn.classList.add('active');
        targetPane.classList.add('active');
        window.location.hash = tabId;
    }
}

// Check URL Hash on load
window.addEventListener('DOMContentLoaded', function() {
    var hash = window.location.hash.replace('#', '');
    if (hash && document.getElementById('pane-' + hash)) {
        switchProfileTab(hash);
    }
});

function onDirectAvatarSelected(input) {
    if (input.files && input.files[0]) {
        var file = input.files[0];
        var reader = new FileReader();
        reader.onload = function(e) {
            var heroBox = document.getElementById('heroAvatarBox');
            heroBox.innerHTML = '<img src="' + e.target.result + '" class="profile-avatar-img" id="heroAvatarImg">';
            var notice = document.getElementById('avatarSelectedNotice');
            if (notice) notice.style.display = 'flex';
        };
        reader.readAsDataURL(file);
    }
}

// Password validation
function validatePasswordForm() {
    var p1 = document.getElementById('newPassword').value;
    var p2 = document.getElementById('confirmPassword').value;
    var err = document.getElementById('pwdMatchError');

    if (p1 !== p2) {
        if (err) err.style.display = 'block';
        return false;
    }
    if (err) err.style.display = 'none';
    return true;
}

function checkPasswordStrength(val) {
    var bar = document.getElementById('pwdStrengthBar');
    var txt = document.getElementById('pwdStrengthText');
    if (!bar || !txt) return;

    if (!val || val.length < 6) {
        bar.style.background = '#ef4444';
        bar.style.width = '25%';
        txt.innerText = 'Too short (min 6 chars)';
        txt.style.color = '#ef4444';
    } else if (val.length < 9 || !/[0-9]/.test(val) || !/[A-Z]/.test(val)) {
        bar.style.background = '#f59e0b';
        bar.style.width = '60%';
        txt.innerText = 'Moderate strength (add capital letter & number)';
        txt.style.color = '#d97706';
    } else {
        bar.style.background = '#10b981';
        bar.style.width = '100%';
        txt.innerText = 'Strong password (verified)';
        txt.style.color = '#10b981';
    }
}
</script>

<jsp:include page="includes/footer.jsp" />
