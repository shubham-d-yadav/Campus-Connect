<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="model.User" %>
<%@ page import="model.ClubProfile" %>
<%@ page import="util.SecurityUtil" %>
<%@ page import="java.util.List" %>
<%
    User adminUser = (session != null) ? (User) session.getAttribute("currentUser") : null;
    if (adminUser == null || !adminUser.canManageEvents()) {
        response.sendRedirect(request.getContextPath() + "/login");
        return;
    }
    request.setAttribute("pageTitle", "Manage Club Social & Web Handles");
    String cp = request.getContextPath();
    String csrfToken = SecurityUtil.getOrCreateCsrfToken(session);

    List<ClubProfile> allProfiles = (List<ClubProfile>) request.getAttribute("allProfiles");
    ClubProfile current = (ClubProfile) request.getAttribute("currentProfile");
    String selectedClub = (String) request.getAttribute("selectedClub");
    String msg = request.getParameter("msg");
%>
<jsp:include page="../includes/header.jsp" />

<div class="container" style="max-width: 900px; margin: 2rem auto;">

    <!-- Breadcrumb & Top Bar -->
    <div style="display:flex; justify-content:space-between; align-items:center; flex-wrap:wrap; gap:1rem; margin-bottom: 1.5rem;">
        <div>
            <div style="display:flex; align-items:center; gap:8px; margin-bottom: 4px;">
                <a href="<%= cp %>/admin/dashboard" style="font-size:0.85rem; color:var(--text-muted); text-decoration:none;">&larr; Admin Dashboard</a>
                <span style="font-size:0.85rem; color:var(--text-muted);">&bull;</span>
                <a href="<%= cp %>/clubs" style="font-size:0.85rem; color:var(--text-muted); text-decoration:none;">Clubs Directory</a>
            </div>
            <h1 class="page-title" style="font-size: 1.75rem; margin:0;">Official Club Social &amp; Web Handles</h1>
            <p class="page-subtitle" style="font-size: 0.9rem; margin-top: 4px;">
                Configure verified portal links, Instagram handles, LinkedIn, and Twitter/X channels shown to campus students.
            </p>
        </div>
        <div style="display:flex; gap:10px;">
            <a href="<%= cp %>/clubs" class="btn btn-outline btn-sm" style="background:#fff;">
                🌐 View Public Directory
            </a>
            <a href="<%= cp %>/admin/dashboard" class="btn btn-secondary btn-sm">
                Dashboard
            </a>
        </div>
    </div>

    <!-- Feedback Alerts -->
    <% if ("updated".equals(msg)) { %>
        <div class="alert alert-success" style="margin-bottom: 1.5rem;">
            &#10003; <strong>Success!</strong> Social and web handles for <strong><%= current != null ? SecurityUtil.escapeHtml(current.getDisplayName()) : "Club" %></strong> updated successfully.
        </div>
    <% } %>

    <!-- Card Container -->
    <div class="card" style="padding: 2rem; border-radius: var(--radius-md); box-shadow: 0 4px 20px rgba(0,0,0,0.06); border-top: 4px solid var(--ltce-blue);">

        <!-- Club Switcher (Visible to Admins or if multiple profiles) -->
        <% if (adminUser.isAdmin() && allProfiles != null && !allProfiles.isEmpty()) { %>
            <div style="background: #f8fafc; border: 1px solid #e2e8f0; border-radius: 8px; padding: 1rem 1.25rem; margin-bottom: 1.75rem; display:flex; align-items:center; justify-content:space-between; flex-wrap:wrap; gap:1rem;">
                <div>
                    <label for="clubSelector" style="font-size:0.85rem; font-weight:700; color:#334155; display:block; margin-bottom:2px;">
                        🏛️ Select Club / Chapter to Manage:
                    </label>
                    <span style="font-size:0.75rem; color:#64748b;">As Super Admin, you have full governance across all LTCE clubs.</span>
                </div>
                <select id="clubSelector" class="form-select" style="max-width: 300px; font-weight:600;" onchange="window.location.href='<%= cp %>/admin/club-links?club=' + encodeURIComponent(this.value)">
                    <% for (ClubProfile p : allProfiles) { %>
                        <option value="<%= SecurityUtil.escapeHtml(p.getClubName()) %>" <%= (current != null && p.getClubName().equalsIgnoreCase(current.getClubName())) ? "selected" : "" %>>
                            <%= SecurityUtil.escapeHtml(p.getDisplayName()) %>
                        </option>
                    <% } %>
                </select>
            </div>
        <% } else if (adminUser.isClubPresident()) { %>
            <div style="background: #eff6ff; border: 1px solid #bfdbfe; border-radius: 8px; padding: 0.85rem 1.25rem; margin-bottom: 1.75rem; display:flex; align-items:center; gap:12px;">
                <span style="font-size: 1.5rem;">🏛️</span>
                <div>
                    <strong style="color:#1e40af; font-size:1rem;"><%= SecurityUtil.escapeHtml(adminUser.getClubName()) %></strong>
                    <div style="font-size:0.8rem; color:#3b82f6;">Logged in as President. You have authorized management rights for this chapter.</div>
                </div>
            </div>
        <% } %>

        <% if (current != null) { %>
            <form action="<%= cp %>/admin/club-links" method="POST" id="clubLinksForm">
                <input type="hidden" name="csrfToken" value="<%= csrfToken %>">
                <input type="hidden" name="clubName" value="<%= SecurityUtil.escapeHtml(current.getClubName()) %>">

                <div style="display:grid; grid-template-columns: repeat(auto-fit, minmax(320px, 1fr)); gap: 1.25rem; margin-bottom: 1.5rem;">
                    
                    <!-- Display Name -->
                    <div class="form-group" style="grid-column: 1 / -1;">
                        <label class="form-label" style="font-weight:700;">Club Display Title</label>
                        <input type="text" name="displayName" class="form-control" value="<%= SecurityUtil.escapeHtml(current.getDisplayName()) %>" <%= adminUser.isAdmin() ? "" : "readonly" %> style="<%= adminUser.isAdmin() ? "" : "background:#f8fafc;" %>">
                        <span style="font-size:0.75rem; color:#64748b;">Canonical identity: <%= SecurityUtil.escapeHtml(current.getClubName()) %></span>
                    </div>

                    <!-- Website URL -->
                    <div class="form-group">
                        <label class="form-label" style="font-weight:700; display:flex; justify-content:space-between; align-items:center;">
                            <span>🌐 Official Web Portal / Site</span>
                            <% if (current.hasWebsite()) { %>
                                <a href="<%= SecurityUtil.escapeHtml(current.getWebsiteUrl()) %>" target="_blank" rel="noopener noreferrer" style="font-size:0.75rem; color:var(--primary); text-decoration:none;">🔗 Test Link</a>
                            <% } %>
                        </label>
                        <input type="url" name="websiteUrl" class="form-control" placeholder="https://csi-aiml-ltce.ai.studio/" value="<%= current.getWebsiteUrl() != null ? SecurityUtil.escapeHtml(current.getWebsiteUrl()) : "" %>">
                        <span style="font-size:0.75rem; color:#64748b;">Direct club website, portfolio, or landing portal</span>
                    </div>

                    <!-- Instagram URL -->
                    <div class="form-group">
                        <label class="form-label" style="font-weight:700; display:flex; justify-content:space-between; align-items:center;">
                            <span>📸 Instagram Official Handle</span>
                            <% if (current.hasInstagram()) { %>
                                <a href="<%= SecurityUtil.escapeHtml(current.getInstagramUrl()) %>" target="_blank" rel="noopener noreferrer" style="font-size:0.75rem; color:#e1306c; text-decoration:none;">🔗 Test Link</a>
                            <% } %>
                        </label>
                        <input type="url" name="instagramUrl" class="form-control" placeholder="https://www.instagram.com/club_handle" value="<%= current.getInstagramUrl() != null ? SecurityUtil.escapeHtml(current.getInstagramUrl()) : "" %>">
                        <span style="font-size:0.75rem; color:#64748b;">Full Instagram URL (e.g. https://www.instagram.com/aimsa_ltce)</span>
                    </div>

                    <!-- LinkedIn URL -->
                    <div class="form-group">
                        <label class="form-label" style="font-weight:700; display:flex; justify-content:space-between; align-items:center;">
                            <span>💼 LinkedIn Organization Page</span>
                            <% if (current.hasLinkedin()) { %>
                                <a href="<%= SecurityUtil.escapeHtml(current.getLinkedinUrl()) %>" target="_blank" rel="noopener noreferrer" style="font-size:0.75rem; color:#0a66c2; text-decoration:none;">🔗 Test Link</a>
                            <% } %>
                        </label>
                        <input type="url" name="linkedinUrl" class="form-control" placeholder="https://www.linkedin.com/company/club-name/" value="<%= current.getLinkedinUrl() != null ? SecurityUtil.escapeHtml(current.getLinkedinUrl()) : "" %>">
                        <span style="font-size:0.75rem; color:#64748b;">LinkedIn Company / Student Chapter Page</span>
                    </div>

                    <!-- Twitter / X URL -->
                    <div class="form-group">
                        <label class="form-label" style="font-weight:700; display:flex; justify-content:space-between; align-items:center;">
                            <span>𝕏 Twitter / X Profile</span>
                            <% if (current.hasTwitter()) { %>
                                <a href="<%= SecurityUtil.escapeHtml(current.getTwitterUrl()) %>" target="_blank" rel="noopener noreferrer" style="font-size:0.75rem; color:#000; text-decoration:none;">🔗 Test Link</a>
                            <% } %>
                        </label>
                        <input type="url" name="twitterUrl" class="form-control" placeholder="https://x.com/club_handle" value="<%= current.getTwitterUrl() != null ? SecurityUtil.escapeHtml(current.getTwitterUrl()) : "" %>">
                        <span style="font-size:0.75rem; color:#64748b;">Official Twitter or X account</span>
                    </div>

                    <!-- GitHub URL -->
                    <div class="form-group">
                        <label class="form-label" style="font-weight:700; display:flex; justify-content:space-between; align-items:center;">
                            <span>🐙 GitHub Organization (Optional)</span>
                            <% if (current.hasGithub()) { %>
                                <a href="<%= SecurityUtil.escapeHtml(current.getGithubUrl()) %>" target="_blank" rel="noopener noreferrer" style="font-size:0.75rem; color:#24292e; text-decoration:none;">🔗 Test Link</a>
                            <% } %>
                        </label>
                        <input type="url" name="githubUrl" class="form-control" placeholder="https://github.com/organization" value="<%= current.getGithubUrl() != null ? SecurityUtil.escapeHtml(current.getGithubUrl()) : "" %>">
                        <span style="font-size:0.75rem; color:#64748b;">Open source repo organization for coding chapters</span>
                    </div>

                    <!-- Discord URL -->
                    <div class="form-group">
                        <label class="form-label" style="font-weight:700; display:flex; justify-content:space-between; align-items:center;">
                            <span>💬 Discord Server Invite (Optional)</span>
                            <% if (current.hasDiscord()) { %>
                                <a href="<%= SecurityUtil.escapeHtml(current.getDiscordUrl()) %>" target="_blank" rel="noopener noreferrer" style="font-size:0.75rem; color:#5865f2; text-decoration:none;">🔗 Test Link</a>
                            <% } %>
                        </label>
                        <input type="url" name="discordUrl" class="form-control" placeholder="https://discord.gg/invite-code" value="<%= current.getDiscordUrl() != null ? SecurityUtil.escapeHtml(current.getDiscordUrl()) : "" %>">
                        <span style="font-size:0.75rem; color:#64748b;">Community invite link for chapter members</span>
                    </div>

                </div>

                <!-- Action Buttons -->
                <div style="display:flex; justify-content:space-between; align-items:center; flex-wrap:wrap; gap:1rem; border-top:1px solid #e2e8f0; padding-top:1.5rem;">
                    <div style="font-size:0.8rem; color:#64748b;">
                        Last updated: <strong><%= current.getUpdatedAt() != null ? current.getUpdatedAt().toString().substring(0, 16) : "Initial Setup" %></strong>
                    </div>
                    <div style="display:flex; gap:10px;">
                        <a href="<%= cp %>/admin/dashboard" class="btn btn-outline">Cancel</a>
                        <button type="submit" class="btn btn-primary" style="padding: 0.65rem 1.75rem; font-weight:700;">
                            &#128190; Save Official Handles
                        </button>
                    </div>
                </div>

            </form>
        <% } else { %>
            <div style="text-align:center; padding: 3rem 1rem; color:#64748b;">
                <p>No club profile found. Please select a valid club from the directory.</p>
            </div>
        <% } %>

    </div>

</div>

<jsp:include page="../includes/footer.jsp" />
