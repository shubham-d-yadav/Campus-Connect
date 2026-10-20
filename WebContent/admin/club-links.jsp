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
                <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" style="margin-right:4px; vertical-align:middle;"><circle cx="12" cy="12" r="10"></circle><line x1="2" y1="12" x2="22" y2="12"></line><path d="M12 2a15.3 15.3 0 0 1 4 10 15.3 15.3 0 0 1-4 10 15.3 15.3 0 0 1-4-10 15.3 15.3 0 0 1 4-10z"></path></svg>View Public Directory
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
                        <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" style="margin-right:4px; vertical-align:middle;"><path d="M3 21h18M3 10h18M5 10v11M9 10v11M15 10v11M19 10v11M12 3l9 7H3l9-7z"/></svg>Select Club / Chapter to Manage:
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
                <span style="display:inline-flex; align-items:center; justify-content:center; width:36px; height:36px; border-radius:8px; background:#dbeafe; color:#1e40af;"><svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M3 21h18M3 10h18M5 10v11M9 10v11M15 10v11M19 10v11M12 3l9 7H3l9-7z"/></svg></span>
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
                            <span style="display:inline-flex; align-items:center; gap:6px;">
                                <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><circle cx="12" cy="12" r="10"></circle><line x1="2" y1="12" x2="22" y2="12"></line><path d="M12 2a15.3 15.3 0 0 1 4 10 15.3 15.3 0 0 1-4 10 15.3 15.3 0 0 1-4-10 15.3 15.3 0 0 1 4-10z"></path></svg>
                                <span>Official Web Portal / Site</span>
                            </span>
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
                            <span style="display:inline-flex; align-items:center; gap:6px;">
                                <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="#e1306c" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><rect x="2" y="2" width="20" height="20" rx="5" ry="5"></rect><path d="M16 11.37A4 4 0 1 1 12.63 8 4 4 0 0 1 16 11.37z"></path><line x1="17.5" y1="6.5" x2="17.51" y2="6.5"></line></svg>
                                <span>Instagram Official Handle</span>
                            </span>
                            <% if (current.hasInstagram()) { %>
                                <a href="<%= SecurityUtil.escapeHtml(current.getInstagramUrl()) %>" target="_blank" rel="noopener noreferrer" style="font-size:0.75rem; color:#e1306c; text-decoration:none; display:inline-flex; align-items:center; gap:4px;">
                                    <svg width="12" height="12" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M18 13v6a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2V8a2 2 0 0 1 2-2h6"></path><polyline points="15 3 21 3 21 9"></polyline><line x1="10" y1="14" x2="21" y2="3"></line></svg>
                                    <span>Test Link</span>
                                </a>
                            <% } %>
                        </label>
                        <input type="url" name="instagramUrl" class="form-control" placeholder="https://www.instagram.com/club_handle" value="<%= current.getInstagramUrl() != null ? SecurityUtil.escapeHtml(current.getInstagramUrl()) : "" %>">
                        <span style="font-size:0.75rem; color:#64748b;">Full Instagram URL (e.g. https://www.instagram.com/aimsa_ltce)</span>
                    </div>

                    <!-- LinkedIn URL -->
                    <div class="form-group">
                        <label class="form-label" style="font-weight:700; display:flex; justify-content:space-between; align-items:center;">
                            <span style="display:inline-flex; align-items:center; gap:6px;">
                                <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="#0a66c2" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M16 8a6 6 0 0 1 6 6v7h-4v-7a2 2 0 0 0-2-2 2 2 0 0 0-2 2v7h-4v-7a6 6 0 0 1 6-6z"></path><rect x="2" y="9" width="4" height="12"></rect><circle cx="4" cy="4" r="2"></circle></svg>
                                <span>LinkedIn Organization Page</span>
                            </span>
                            <% if (current.hasLinkedin()) { %>
                                <a href="<%= SecurityUtil.escapeHtml(current.getLinkedinUrl()) %>" target="_blank" rel="noopener noreferrer" style="font-size:0.75rem; color:#0a66c2; text-decoration:none; display:inline-flex; align-items:center; gap:4px;">
                                    <svg width="12" height="12" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M18 13v6a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2V8a2 2 0 0 1 2-2h6"></path><polyline points="15 3 21 3 21 9"></polyline><line x1="10" y1="14" x2="21" y2="3"></line></svg>
                                    <span>Test Link</span>
                                </a>
                            <% } %>
                        </label>
                        <input type="url" name="linkedinUrl" class="form-control" placeholder="https://www.linkedin.com/company/club-name/" value="<%= current.getLinkedinUrl() != null ? SecurityUtil.escapeHtml(current.getLinkedinUrl()) : "" %>">
                        <span style="font-size:0.75rem; color:#64748b;">LinkedIn Company / Student Chapter Page</span>
                    </div>

                    <!-- Twitter / X URL -->
                    <div class="form-group">
                        <label class="form-label" style="font-weight:700; display:flex; justify-content:space-between; align-items:center;">
                            <span style="display:inline-flex; align-items:center; gap:6px;">
                                <svg width="14" height="14" viewBox="0 0 24 24" fill="currentColor"><path d="M18.244 2.25h3.308l-7.227 8.26 8.502 11.24H16.17l-5.214-6.817L4.99 21.75H1.68l7.73-8.835L1.254 2.25H8.08l4.713 6.231zm-1.161 17.52h1.833L7.084 4.126H5.117z"/></svg>
                                <span>X / Twitter Profile</span>
                            </span>
                            <% if (current.hasTwitter()) { %>
                                <a href="<%= SecurityUtil.escapeHtml(current.getTwitterUrl()) %>" target="_blank" rel="noopener noreferrer" style="font-size:0.75rem; color:#000; text-decoration:none; display:inline-flex; align-items:center; gap:4px;">
                                    <svg width="12" height="12" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M18 13v6a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2V8a2 2 0 0 1 2-2h6"></path><polyline points="15 3 21 3 21 9"></polyline><line x1="10" y1="14" x2="21" y2="3"></line></svg>
                                    <span>Test Link</span>
                                </a>
                            <% } %>
                        </label>
                        <input type="url" name="twitterUrl" class="form-control" placeholder="https://x.com/club_handle" value="<%= current.getTwitterUrl() != null ? SecurityUtil.escapeHtml(current.getTwitterUrl()) : "" %>">
                        <span style="font-size:0.75rem; color:#64748b;">Official Twitter or X account</span>
                    </div>

                    <!-- GitHub URL -->
                    <div class="form-group">
                        <label class="form-label" style="font-weight:700; display:flex; justify-content:space-between; align-items:center;">
                            <span style="display:inline-flex; align-items:center; gap:6px;">
                                <svg width="14" height="14" viewBox="0 0 24 24" fill="currentColor"><path d="M12 0C5.37 0 0 5.37 0 12c0 5.31 3.435 9.795 8.205 11.385.6.105.825-.255.825-.57 0-.285-.015-1.23-.015-2.235-3.015.555-3.795-.735-4.035-1.41-.135-.345-.72-1.41-1.23-1.695-.42-.225-1.02-.78-.015-.795.945-.015 1.62.87 1.845 1.23 1.08 1.815 2.805 1.305 3.495.99.105-.78.42-1.305.765-1.605-2.67-.3-5.46-1.335-5.46-5.925 0-1.305.465-2.385 1.23-3.225-.12-.3-.54-1.53.12-3.18 0 0 1.005-.315 3.3 1.23.96-.27 1.98-.405 3-.405s2.04.135 3 .405c2.295-1.56 3.3-1.23 3.3-1.23.66 1.65.24 2.88.12 3.18.765.84 1.23 1.905 1.23 3.225 0 4.605-2.805 5.625-5.475 5.925.435.375.81 1.095.81 2.22 0 1.605-.015 2.895-.015 3.3 0 .315.225.69.825.57A12.02 12.02 0 0 0 24 12c0-6.63-5.37-12-12-12z"/></svg>
                                <span>GitHub Organization (Optional)</span>
                            </span>
                            <% if (current.hasGithub()) { %>
                                <a href="<%= SecurityUtil.escapeHtml(current.getGithubUrl()) %>" target="_blank" rel="noopener noreferrer" style="font-size:0.75rem; color:#24292e; text-decoration:none; display:inline-flex; align-items:center; gap:4px;">
                                    <svg width="12" height="12" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M18 13v6a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2V8a2 2 0 0 1 2-2h6"></path><polyline points="15 3 21 3 21 9"></polyline><line x1="10" y1="14" x2="21" y2="3"></line></svg>
                                    <span>Test Link</span>
                                </a>
                            <% } %>
                        </label>
                        <input type="url" name="githubUrl" class="form-control" placeholder="https://github.com/organization" value="<%= current.getGithubUrl() != null ? SecurityUtil.escapeHtml(current.getGithubUrl()) : "" %>">
                        <span style="font-size:0.75rem; color:#64748b;">Open source repo organization for coding chapters</span>
                    </div>

                    <!-- Discord URL -->
                    <div class="form-group">
                        <label class="form-label" style="font-weight:700; display:flex; justify-content:space-between; align-items:center;">
                            <span style="display:inline-flex; align-items:center; gap:6px;">
                                <svg width="14" height="14" viewBox="0 0 24 24" fill="#5865f2"><path d="M20.317 4.37a19.791 19.791 0 0 0-4.885-1.515.074.074 0 0 0-.079.037c-.21.375-.444.864-.608 1.25a18.27 18.27 0 0 0-5.487 0 12.64 12.64 0 0 0-.617-1.25.077.077 0 0 0-.079-.037A19.736 19.736 0 0 0 3.677 4.37a.07.07 0 0 0-.032.027C.533 9.046-.32 13.58.099 18.057a.082.082 0 0 0 .031.057 19.9 19.9 0 0 0 5.993 3.03.078.078 0 0 0 .084-.028c.462-.63.874-1.295 1.226-1.994.021-.041.001-.09-.041-.106a13.107 13.107 0 0 1-1.872-.892.077.077 0 0 1-.008-.128 10.2 10.2 0 0 0 .372-.292.074.074 0 0 1 .077-.01c3.929 1.793 8.18 1.793 12.061 0a.074.074 0 0 1 .078.01c.12.098.246.198.373.292a.077.077 0 0 1-.006.127 12.299 12.299 0 0 1-1.873.894.077.077 0 0 0-.041.107c.36.698.772 1.362 1.225 1.993a.076.076 0 0 0 .084.028 19.839 19.839 0 0 0 6.002-3.03.077.077 0 0 0 .032-.054c.5-5.177-.838-9.674-3.549-13.66a.061.061 0 0 0-.031-.028zM8.02 15.33c-1.183 0-2.157-1.085-2.157-2.419 0-1.333.956-2.419 2.157-2.419 1.21 0 2.176 1.096 2.157 2.42 0 1.333-.956 2.418-2.157 2.418zm7.975 0c-1.183 0-2.157-1.085-2.157-2.419 0-1.333.955-2.419 2.157-2.419 1.21 0 2.176 1.096 2.157 2.42 0 1.333-.946 2.418-2.157 2.418z"/></svg>
                                <span>Discord Server Invite (Optional)</span>
                            </span>
                            <% if (current.hasDiscord()) { %>
                                <a href="<%= SecurityUtil.escapeHtml(current.getDiscordUrl()) %>" target="_blank" rel="noopener noreferrer" style="font-size:0.75rem; color:#5865f2; text-decoration:none; display:inline-flex; align-items:center; gap:4px;">
                                    <svg width="12" height="12" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M18 13v6a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2V8a2 2 0 0 1 2-2h6"></path><polyline points="15 3 21 3 21 9"></polyline><line x1="10" y1="14" x2="21" y2="3"></line></svg>
                                    <span>Test Link</span>
                                </a>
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
                            Save Official Handles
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
