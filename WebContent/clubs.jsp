<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="model.User" %>
<%@ page import="model.ClubProfile" %>
<%@ page import="java.util.Map" %>
<%
    request.setAttribute("pageTitle", "Campus Clubs & Student Bodies Directory");
    String cp = request.getContextPath();
    User currentUser = (session != null) ? (User) session.getAttribute("currentUser") : null;
    Map<String, ClubProfile> clubProfiles = (Map<String, ClubProfile>) request.getAttribute("clubProfiles");
    if (clubProfiles == null) {
        clubProfiles = new dao.ClubDAO().getAllClubProfilesMap();
    }
    String csrfToken = util.SecurityUtil.getOrCreateCsrfToken(session);
%>
<%!
    private String getClubDescription(ClubProfile cp, String fallback) {
        if (cp != null && cp.getDescription() != null && !cp.getDescription().trim().isEmpty()) {
            return util.SecurityUtil.escapeHtml(cp.getDescription());
        }
        return fallback;
    }

    private String renderClubTags(ClubProfile cp, String[] fallbackTags) {
        StringBuilder sb = new StringBuilder();
        if (cp != null && cp.getTags() != null && !cp.getTags().trim().isEmpty()) {
            String[] tags = cp.getTags().split("[,|]");
            for (String t : tags) {
                if (!t.trim().isEmpty()) {
                    sb.append("<span class=\"club-micro-tag\">").append(util.SecurityUtil.escapeHtml(t.trim())).append("</span> ");
                }
            }
        } else if (fallbackTags != null) {
            for (String t : fallbackTags) {
                sb.append("<span class=\"club-micro-tag\">").append(t).append("</span> ");
            }
        }
        return sb.toString();
    }

    private String renderClubSocialStrip(ClubProfile cp, boolean canManage, String clubKey, String displayName) {
        StringBuilder sb = new StringBuilder();
        boolean hasLinks = cp != null && cp.hasAnyLinks();

        if (hasLinks) {
            sb.append("<div class=\"club-social-strip\">");
            if (cp.hasWebsite()) {
                sb.append("<a href=\"").append(util.SecurityUtil.escapeHtml(cp.getWebsiteUrl()))
                  .append("\" target=\"_blank\" rel=\"noopener noreferrer\" class=\"club-social-icon-btn website\" title=\"Official Web Portal\" aria-label=\"Website\">")
                  .append("<svg viewBox=\"0 0 24 24\" fill=\"none\" stroke=\"currentColor\" stroke-width=\"2.2\" stroke-linecap=\"round\" stroke-linejoin=\"round\"><circle cx=\"12\" cy=\"12\" r=\"10\"/><line x1=\"2\" y1=\"12\" x2=\"22\" y2=\"12\"/><path d=\"M12 2a15.3 15.3 0 0 1 4 10 15.3 15.3 0 0 1-4 10 15.3 15.3 0 0 1-4-10 15.3 15.3 0 0 1 4-10z\"/></svg>")
                  .append("</a>");
            }
            if (cp.hasInstagram()) {
                sb.append("<a href=\"").append(util.SecurityUtil.escapeHtml(cp.getInstagramUrl()))
                  .append("\" target=\"_blank\" rel=\"noopener noreferrer\" class=\"club-social-icon-btn instagram\" title=\"Instagram Profile\" aria-label=\"Instagram\">")
                  .append("<svg viewBox=\"0 0 24 24\" fill=\"none\" stroke=\"currentColor\" stroke-width=\"2.2\" stroke-linecap=\"round\" stroke-linejoin=\"round\"><rect x=\"2.5\" y=\"2.5\" width=\"19\" height=\"19\" rx=\"5\" ry=\"5\"/><circle cx=\"12\" cy=\"12\" r=\"4.2\"/><circle cx=\"17.2\" cy=\"6.8\" r=\"1.1\" fill=\"currentColor\" stroke=\"none\"/></svg>")
                  .append("</a>");
            }
            if (cp.hasLinkedin()) {
                sb.append("<a href=\"").append(util.SecurityUtil.escapeHtml(cp.getLinkedinUrl()))
                  .append("\" target=\"_blank\" rel=\"noopener noreferrer\" class=\"club-social-icon-btn linkedin\" title=\"LinkedIn Organization Page\" aria-label=\"LinkedIn\">")
                  .append("<svg viewBox=\"0 0 24 24\" fill=\"currentColor\"><path d=\"M20.447 20.452h-3.554v-5.569c0-1.328-.027-3.037-1.852-3.037-1.853 0-2.136 1.445-2.136 2.939v5.667H9.351V9h3.414v1.561h.046c.477-.9 1.637-1.85 3.37-1.85 3.601 0 4.267 2.37 4.267 5.455v6.286zM5.337 7.433c-1.144 0-2.063-.926-2.063-2.065 0-1.138.92-2.063 2.063-2.063 1.14 0 2.064.925 2.064 2.063 0 1.139-.925 2.065-2.064 2.065zm1.782 13.019H3.555V9h3.564v11.452z\"/></svg>")
                  .append("</a>");
            }
            if (cp.hasTwitter()) {
                sb.append("<a href=\"").append(util.SecurityUtil.escapeHtml(cp.getTwitterUrl()))
                  .append("\" target=\"_blank\" rel=\"noopener noreferrer\" class=\"club-social-icon-btn twitter\" title=\"𝕏 / Twitter\" aria-label=\"𝕏\">")
                  .append("<svg viewBox=\"0 0 24 24\" fill=\"currentColor\"><path d=\"M18.244 2.25h3.308l-7.227 8.26 8.502 11.24H16.17l-5.214-6.817L4.99 21.75H1.68l7.73-8.835L1.254 2.25H8.08l4.713 6.231zm-1.161 17.52h1.833L7.084 4.126H5.117z\"/></svg>")
                  .append("</a>");
            }
            if (cp.hasGithub()) {
                sb.append("<a href=\"").append(util.SecurityUtil.escapeHtml(cp.getGithubUrl()))
                  .append("\" target=\"_blank\" rel=\"noopener noreferrer\" class=\"club-social-icon-btn github\" title=\"GitHub Organization\" aria-label=\"GitHub\">")
                  .append("<svg viewBox=\"0 0 24 24\" fill=\"currentColor\"><path d=\"M12 0C5.37 0 0 5.37 0 12c0 5.31 3.435 9.795 8.205 11.385.6.105.825-.255.825-.57 0-.285-.015-1.23-.015-2.235-3.015.555-3.795-.735-4.035-1.41-.135-.345-.72-1.41-1.23-1.695-.42-.225-1.02-.78-.015-.795.945-.015 1.62.87 1.845 1.23 1.08 1.815 2.805 1.305 3.495.99.105-.78.42-1.305.765-1.605-2.67-.3-5.46-1.335-5.46-5.925 0-1.305.465-2.385 1.23-3.225-.12-.3-.54-1.53.12-3.18 0 0 1.005-.315 3.3 1.23.96-.27 1.98-.405 3-.405s2.04.135 3 .405c2.295-1.56 3.3-1.23 3.3-1.23.66 1.65.24 2.88.12 3.18.765.84 1.23 1.905 1.23 3.225 0 4.605-2.805 5.625-5.475 5.925.435.375.81 1.095.81 2.22 0 1.605-.015 2.895-.015 3.3 0 .315.225.69.825.57A12.02 12.02 0 0 0 24 12c0-6.63-5.37-12-12-12z\"/></svg>")
                  .append("</a>");
            }
            if (cp.hasDiscord()) {
                sb.append("<a href=\"").append(util.SecurityUtil.escapeHtml(cp.getDiscordUrl()))
                  .append("\" target=\"_blank\" rel=\"noopener noreferrer\" class=\"club-social-icon-btn discord\" title=\"Discord Server\" aria-label=\"Discord\">")
                  .append("<svg viewBox=\"0 0 24 24\" fill=\"currentColor\"><path d=\"M20.317 4.37a19.791 19.791 0 0 0-4.885-1.515.074.074 0 0 0-.079.037c-.21.375-.444.864-.608 1.25a18.27 18.27 0 0 0-5.487 0 12.64 12.64 0 0 0-.617-1.25.077.077 0 0 0-.079-.037A19.736 19.736 0 0 0 3.677 4.37a.07.07 0 0 0-.032.027C.533 9.046-.32 13.58.099 18.057a.082.082 0 0 0 .031.057 19.9 19.9 0 0 0 5.993 3.03.078.078 0 0 0 .084-.028 14.09 14.09 0 0 0 1.226-1.994.076.076 0 0 0-.041-.106 13.107 13.107 0 0 1-1.872-.892.077.077 0 0 1-.008-.128 10.2 10.2 0 0 0 .372-.292.074.074 0 0 1 .077-.01c3.929 1.793 8.18 1.793 12.061 0a.074.074 0 0 1 .078.01c.12.098.246.198.373.292a.077.077 0 0 1-.006.127 12.299 12.299 0 0 1-1.873.894.077.077 0 0 0-.041.107c.36.698.772 1.362 1.225 1.993a.076.076 0 0 0 .084.028 19.839 19.839 0 0 0 6.002-3.03.077.077 0 0 0 .032-.054c.5-5.177-.838-9.674-3.549-13.66a.061.061 0 0 0-.031-.028zM8.02 15.33c-1.183 0-2.157-1.085-2.157-2.419 0-1.333.956-2.419 2.157-2.419 1.21 0 2.176 1.096 2.157 2.42 0 1.333-.956 2.418-2.157 2.418zm7.975 0c-1.183 0-2.157-1.085-2.157-2.419 0-1.333.955-2.419 2.157-2.419 1.21 0 2.176 1.096 2.157 2.42 0 1.333-.946 2.418-2.157 2.418z\"/></svg>")
                  .append("</a>");
            }
            if (canManage) {
                sb.append("<button type=\"button\" class=\"club-social-icon-btn edit\" onclick=\"openClubLinksModal('")
                  .append(util.SecurityUtil.escapeHtml(clubKey)).append("', '")
                  .append(util.SecurityUtil.escapeHtml(displayName)).append("')\" title=\"Edit Official Handles\" aria-label=\"Edit Handles\">")
                  .append("<svg viewBox=\"0 0 24 24\" fill=\"none\" stroke=\"currentColor\" stroke-width=\"2.2\" stroke-linecap=\"round\" stroke-linejoin=\"round\"><path d=\"M11 4H4a2 2 0 0 0-2 2v14a2 2 0 0 0 2 2h14a2 2 0 0 0 2-2v-7\"></path><path d=\"M18.5 2.5a2.121 2.121 0 0 1 3 3L12 15l-4 1 1-4 9.5-9.5z\"></path></svg>")
                  .append("</button>");
            }
            sb.append("</div>");
        } else {
            if (canManage) {
                sb.append("<button type=\"button\" class=\"club-add-links-btn\" onclick=\"openClubLinksModal('")
                  .append(util.SecurityUtil.escapeHtml(clubKey)).append("', '")
                  .append(util.SecurityUtil.escapeHtml(displayName)).append("')\" title=\"Add Official Social Handles\">")
                  .append("<svg viewBox=\"0 0 24 24\" width=\"13\" height=\"13\" fill=\"none\" stroke=\"currentColor\" stroke-width=\"2.5\"><line x1=\"12\" y1=\"5\" x2=\"12\" y2=\"19\"></line><line x1=\"5\" y1=\"12\" x2=\"19\" y2=\"12\"></line></svg> ")
                  .append("<span>Add Official Handles</span></button>");
            } else {
                sb.append("<div class=\"club-social-pending\">Official handles launching soon</div>");
            }
        }
        return sb.toString();
    }
%>
<jsp:include page="includes/header.jsp" />

<div class="container" style="padding-top: 1.75rem; padding-bottom: 3.5rem;">

    <!-- Header Section -->
    <div style="margin-bottom: 1.75rem;">
        <div style="display:flex; align-items:center; gap:8px; margin-bottom: 0.5rem;">
            <span class="role-tag admin" style="background:#e0f2fe; color:#0369a1; font-weight:700;">STUDENT DIRECTORY</span>
            <span style="font-size:0.85rem; color:var(--text-muted);">&bull; Lokmanya Tilak College of Engineering</span>
        </div>
        <h1 class="page-title" style="font-size: 2rem;">Campus Clubs &amp; Student Bodies</h1>
        <p class="page-subtitle" style="font-size: 0.95rem; max-width: 650px;">
            Explore departmental student bodies and technical chapters at LTCE. Connect with official websites and social channels.
        </p>
    </div>

    <!-- Feedback messages -->
    <% if ("links_updated".equals(request.getParameter("msg"))) { %>
        <div class="alert alert-success" style="margin-bottom: 1.5rem;">
            &#10003; <strong>Success:</strong> Club official handles and web links updated successfully.
        </div>
    <% } %>

    <!-- Visual Clubs Constellation Showcase -->
    <div style="background: linear-gradient(135deg, #f8fafc 0%, #eff6ff 100%); border: 1px solid var(--border-color); border-radius: var(--radius-md); padding: 1.5rem 1rem; margin-bottom: 2rem; text-align: center; box-shadow: 0 4px 16px rgba(8, 44, 80, 0.04);">
        <img src="<%= cp %>/images/campusconnect-final-logo-trans.png" alt="CampusConnect Hub Emblem" style="max-width: 380px; width: 100%; height: auto; margin: 0 auto; display: block; filter: drop-shadow(0 8px 24px rgba(8, 44, 80, 0.1));">
    </div>

    <!-- Quick Navigation / Filter Tabs -->
    <div class="clubs-filter-strip">
        <button type="button" class="cat-pill active" onclick="filterClubSection('all', this)">All Clubs</button>
        <button type="button" class="cat-pill" onclick="filterClubSection('dept', this)">Department Bodies</button>
        <button type="button" class="cat-pill" onclick="filterClubSection('tech', this)">Coding &amp; Tech</button>
        <button type="button" class="cat-pill" onclick="filterClubSection('startup', this)">Startups &amp; E-Cell</button>
        <button type="button" class="cat-pill" onclick="filterClubSection('softskills', this)">Literature &amp; Careers</button>
    </div>

    <!-- Clubs Grid -->
    <div class="clubs-grid" id="clubsGrid">

        <!-- 1. CESA (Computer Engineering) -->
        <div class="card club-card" data-category="dept" style="padding: 1.35rem 1.25rem 1.15rem; border-top: 4px solid #16a34a; display:flex; flex-direction:column;">
            <div style="display: flex; gap: 0.85rem; align-items: center; margin-bottom: 0.75rem;">
                <img src="<%= cp %>/images/clubs/cesa.png" alt="CESA" style="width: 54px; height: 54px; border-radius: 50%; object-fit: cover; border: 2px solid #16a34a; background: #000; flex-shrink: 0; box-shadow: 0 2px 6px rgba(0,0,0,0.12);">
                <div>
                    <span class="role-tag" style="background:#f0fdf4; color:#166534; font-size:0.65rem;">Computer Engg Dept</span>
                    <h3 style="font-size: 1.15rem; font-weight: 800; color: var(--ltce-blue-dark); margin: 2px 0 0;">CESA</h3>
                </div>
            </div>
            <p style="font-size: 0.825rem; color: #475569; line-height: 1.45; margin-bottom: 0.75rem;">
                <%= getClubDescription(clubProfiles != null ? clubProfiles.get("cesa") : null, "Departmental student body uniting Computer Engineering undergraduates for systems, dev battles, and tech excellence.") %>
            </p>
            <div style="display: flex; gap: 5px; flex-wrap: wrap; margin-bottom: 0.85rem;">
                <%= renderClubTags(clubProfiles != null ? clubProfiles.get("cesa") : null, new String[]{"CodeSprint", "DSA Battles", "Dev Bootcamps"}) %>
            </div>
            <%= renderClubSocialStrip(clubProfiles != null ? clubProfiles.get("cesa") : null, currentUser != null && currentUser.canManageClub("CESA"), "CESA", "CESA (Computer Engineering)") %>
            <div style="margin-top: auto;">
                <a href="<%= cp %>/dashboard?search=CESA" class="btn btn-outline btn-sm" style="width:100%; text-align:center;">View CESA Events &rarr;</a>
            </div>
        </div>

        <!-- 2. AIMSA (CSE AI & ML) -->
        <div class="card club-card" data-category="dept" style="padding: 1.35rem 1.25rem 1.15rem; border-top: 4px solid #38bdf8; display:flex; flex-direction:column;">
            <div style="display: flex; gap: 0.85rem; align-items: center; margin-bottom: 0.75rem;">
                <img src="<%= cp %>/images/clubs/aimsa.png" alt="AIMSA" style="width: 54px; height: 54px; border-radius: 50%; object-fit: cover; border: 2px solid #38bdf8; background: #000; flex-shrink: 0; box-shadow: 0 2px 6px rgba(0,0,0,0.12);">
                <div>
                    <span class="role-tag" style="background:#eff6ff; color:#1e40af; font-size:0.65rem;">CSE (AI &amp; ML) Dept</span>
                    <h3 style="font-size: 1.15rem; font-weight: 800; color: var(--ltce-blue-dark); margin: 2px 0 0;">AIMSA</h3>
                </div>
            </div>
            <p style="font-size: 0.825rem; color: #475569; line-height: 1.45; margin-bottom: 0.75rem;">
                <%= getClubDescription(clubProfiles != null ? clubProfiles.get("aimsa") : null, "Departmental home for AI & ML engineers driving machine learning, robotics research, and hackathons.") %>
            </p>
            <div style="display: flex; gap: 5px; flex-wrap: wrap; margin-bottom: 0.85rem;">
                <%= renderClubTags(clubProfiles != null ? clubProfiles.get("aimsa") : null, new String[]{"AI Hackathons", "Model Training", "Computer Vision"}) %>
            </div>
            <%= renderClubSocialStrip(clubProfiles != null ? clubProfiles.get("aimsa") : null, currentUser != null && currentUser.canManageClub("AIMSA"), "AIMSA", "AIMSA (CSE AI & ML)") %>
            <div style="margin-top: auto;">
                <a href="<%= cp %>/dashboard?search=AIMSA" class="btn btn-outline btn-sm" style="width:100%; text-align:center;">View AIMSA Events &rarr;</a>
            </div>
        </div>

        <!-- 3. DSSA (CSE Data Science) -->
        <div class="card club-card" data-category="dept" style="padding: 1.35rem 1.25rem 1.15rem; border-top: 4px solid #f59e0b; display:flex; flex-direction:column;">
            <div style="display: flex; gap: 0.85rem; align-items: center; margin-bottom: 0.75rem;">
                <img src="<%= cp %>/images/clubs/dssa.png" alt="DSSA" style="width: 54px; height: 54px; border-radius: 50%; object-fit: cover; border: 2px solid #f59e0b; background: #fff; flex-shrink: 0; box-shadow: 0 2px 6px rgba(0,0,0,0.1);">
                <div>
                    <span class="role-tag" style="background:#fef3c7; color:#92400e; font-size:0.65rem;">CSE (Data Science) Dept</span>
                    <h3 style="font-size: 1.15rem; font-weight: 800; color: var(--ltce-blue-dark); margin: 2px 0 0;">DSSA</h3>
                </div>
            </div>
            <p style="font-size: 0.825rem; color: #475569; line-height: 1.45; margin-bottom: 0.75rem;">
                <%= getClubDescription(clubProfiles != null ? clubProfiles.get("dssa") : null, "Departmental student body empowering students in data pipelines, analytics, and Kaggle mentorship.") %>
            </p>
            <div style="display: flex; gap: 5px; flex-wrap: wrap; margin-bottom: 0.85rem;">
                <%= renderClubTags(clubProfiles != null ? clubProfiles.get("dssa") : null, new String[]{"Datathons", "Tableau & BI", "Python Pandas"}) %>
            </div>
            <%= renderClubSocialStrip(clubProfiles != null ? clubProfiles.get("dssa") : null, currentUser != null && currentUser.canManageClub("DSSA"), "DSSA", "DSSA (CSE Data Science)") %>
            <div style="margin-top: auto;">
                <a href="<%= cp %>/dashboard?search=Data+Science" class="btn btn-outline btn-sm" style="width:100%; text-align:center;">View DSSA Events &rarr;</a>
            </div>
        </div>

        <!-- 4. CSI LTCE Chapter (AIML & CESA) -->
        <div class="card club-card" data-category="dept" style="padding: 1.35rem 1.25rem 1.15rem; border-top: 4px solid #1e40af; display:flex; flex-direction:column;">
            <div style="display: flex; gap: 0.85rem; align-items: center; margin-bottom: 0.75rem;">
                <img src="<%= cp %>/images/clubs/csi.png?v=4.0" alt="CSI" style="width: 54px; height: 54px; border-radius: 50%; object-fit: cover; border: 2px solid #1e40af; background: #000; flex-shrink: 0; box-shadow: 0 2px 6px rgba(0,0,0,0.12);">
                <div>
                    <span class="role-tag" style="background:#eff6ff; color:#1e40af; font-size:0.65rem;">CSI AIML &amp; CESA Wings</span>
                    <h3 style="font-size: 1.15rem; font-weight: 800; color: var(--ltce-blue-dark); margin: 2px 0 0;">CSI LTCE</h3>
                </div>
            </div>
            <p style="font-size: 0.825rem; color: #475569; line-height: 1.45; margin-bottom: 0.75rem;">
                <%= getClubDescription(clubProfiles != null ? clubProfiles.get("csi") : null, "Computer Society of India institutional chapter fostering computer science research, seminars, and technical symposia across branches.") %>
            </p>
            <div style="display: flex; gap: 5px; flex-wrap: wrap; margin-bottom: 0.85rem;">
                <%= renderClubTags(clubProfiles != null ? clubProfiles.get("csi") : null, new String[]{"Technical Symposia", "National Conventions", "Code Sprints"}) %>
            </div>
            <%= renderClubSocialStrip(clubProfiles != null ? clubProfiles.get("csi") : null, currentUser != null && currentUser.canManageClub("CSI"), "CSI", "CSI LTCE Chapter") %>
            <div style="margin-top: auto;">
                <a href="<%= cp %>/dashboard?search=CSI" class="btn btn-outline btn-sm" style="width:100%; text-align:center;">View CSI Events &rarr;</a>
            </div>
        </div>

        <!-- 5. GDG on Campus LTCE -->
        <div class="card club-card" data-category="tech" style="padding: 1.35rem 1.25rem 1.15rem; border-top: 4px solid #4285F4; display:flex; flex-direction:column;">
            <div style="display: flex; gap: 0.85rem; align-items: center; margin-bottom: 0.75rem;">
                <img src="<%= cp %>/images/clubs/gdg.png?v=3.0" alt="GDG" style="width: 54px; height: 54px; border-radius: 50%; object-fit: contain; padding: 5px; border: 2px solid #4285F4; background: #fff; flex-shrink: 0; box-shadow: 0 2px 6px rgba(0,0,0,0.12);">
                <div>
                    <span class="role-tag" style="background:#e0f2fe; color:#0369a1; font-size:0.65rem;">Open For All Branches</span>
                    <h3 style="font-size: 1.15rem; font-weight: 800; color: var(--ltce-blue-dark); margin: 2px 0 0;">GDG on Campus</h3>
                </div>
            </div>
            <p style="font-size: 0.825rem; color: #475569; line-height: 1.45; margin-bottom: 0.75rem;">
                <%= getClubDescription(clubProfiles != null ? clubProfiles.get("gdg") : null, "Google Developers community connecting campus students with global open-source ecosystems & GSoC.") %>
            </p>
            <div style="display: flex; gap: 5px; flex-wrap: wrap; margin-bottom: 0.85rem;">
                <%= renderClubTags(clubProfiles != null ? clubProfiles.get("gdg") : null, new String[]{"Open Source", "Hacktoberfest", "Flutter & Cloud"}) %>
            </div>
            <%= renderClubSocialStrip(clubProfiles != null ? clubProfiles.get("gdg") : null, currentUser != null && currentUser.canManageClub("GDG on Campus LTCE"), "GDG on Campus LTCE", "GDG on Campus LTCE") %>
            <div style="margin-top: auto;">
                <a href="<%= cp %>/dashboard?search=GDG" class="btn btn-outline btn-sm" style="width:100%; text-align:center;">View GDG Events &rarr;</a>
            </div>
        </div>

        <!-- 6. GFG Student Chapter -->
        <div class="card club-card" data-category="tech" style="padding: 1.35rem 1.25rem 1.15rem; border-top: 4px solid #2f8d46; display:flex; flex-direction:column;">
            <div style="display: flex; gap: 0.85rem; align-items: center; margin-bottom: 0.75rem;">
                <img src="<%= cp %>/images/clubs/gfg.png?v=4.0" alt="GFG" style="width: 54px; height: 54px; border-radius: 50%; object-fit: contain; padding: 4px; border: 2px solid #2f8d46; background: #fff; flex-shrink: 0; box-shadow: 0 2px 6px rgba(0,0,0,0.12);">
                <div>
                    <span class="role-tag" style="background:#f0fdf4; color:#166534; font-size:0.65rem;">Open For All Branches</span>
                    <h3 style="font-size: 1.15rem; font-weight: 800; color: var(--ltce-blue-dark); margin: 2px 0 0;">GFG Chapter</h3>
                </div>
            </div>
            <p style="font-size: 0.825rem; color: #475569; line-height: 1.45; margin-bottom: 0.75rem;">
                <%= getClubDescription(clubProfiles != null ? clubProfiles.get("gfg") : null, "Premier algorithmic coding chapter dedicated to DSA mastery, competitive programming, and placements.") %>
            </p>
            <div style="display: flex; gap: 5px; flex-wrap: wrap; margin-bottom: 0.85rem;">
                <%= renderClubTags(clubProfiles != null ? clubProfiles.get("gfg") : null, new String[]{"DSA Mastery", "LeetCode Contests", "Placement Prep"}) %>
            </div>
            <%= renderClubSocialStrip(clubProfiles != null ? clubProfiles.get("gfg") : null, currentUser != null && currentUser.canManageClub("GFG Chapter"), "GFG Chapter", "GFG Student Chapter") %>
            <div style="margin-top: auto;">
                <a href="<%= cp %>/dashboard?search=GFG" class="btn btn-outline btn-sm" style="width:100%; text-align:center;">View GFG Events &rarr;</a>
            </div>
        </div>

        <!-- 7. Technical Vidya -->
        <div class="card club-card" data-category="tech" style="padding: 1.35rem 1.25rem 1.15rem; border-top: 4px solid #475569; display:flex; flex-direction:column;">
            <div style="display: flex; gap: 0.85rem; align-items: center; margin-bottom: 0.75rem;">
                <img src="<%= cp %>/images/clubs/technical_vidya.png?v=5.0" alt="Technical Vidya" style="width: 54px; height: 54px; border-radius: 50%; object-fit: cover; border: 2px solid #475569; background: #fff; flex-shrink: 0; box-shadow: 0 2px 6px rgba(0,0,0,0.12);">
                <div>
                    <span class="role-tag" style="background:#f1f5f9; color:#334155; font-size:0.65rem;">Open For All Branches</span>
                    <h3 style="font-size: 1.15rem; font-weight: 800; color: var(--ltce-blue-dark); margin: 2px 0 0;">Technical Vidya</h3>
                </div>
            </div>
            <p style="font-size: 0.825rem; color: #475569; line-height: 1.45; margin-bottom: 0.75rem;">
                <%= getClubDescription(clubProfiles != null ? clubProfiles.get("technical vidya") : null, "Practical knowledge hub delivering founder masterclasses, hardware/software prototypes, and tech talks.") %>
            </p>
            <div style="display: flex; gap: 5px; flex-wrap: wrap; margin-bottom: 0.85rem;">
                <%= renderClubTags(clubProfiles != null ? clubProfiles.get("technical vidya") : null, new String[]{"Founder Talks", "Seed Grants", "Prototyping"}) %>
            </div>
            <%= renderClubSocialStrip(clubProfiles != null ? clubProfiles.get("technical vidya") : null, currentUser != null && currentUser.canManageClub("Technical Vidya"), "Technical Vidya", "Technical Vidya") %>
            <div style="margin-top: auto;">
                <a href="<%= cp %>/dashboard?search=Technical+Vidya" class="btn btn-outline btn-sm" style="width:100%; text-align:center;">View Events &rarr;</a>
            </div>
        </div>

        <!-- 8. AWS SBG LTCE (AWS Student Builder Group) -->
        <div class="card club-card" data-category="tech" style="padding: 1.35rem 1.25rem 1.15rem; border-top: 4px solid #0284c7; display:flex; flex-direction:column;">
            <div style="display: flex; gap: 0.85rem; align-items: center; margin-bottom: 0.75rem;">
                <img src="<%= cp %>/images/clubs/aws_sbg.png?v=4.0" alt="AWS SBG LTCE" style="width: 54px; height: 54px; border-radius: 50%; object-fit: cover; border: 2px solid #0284c7; background: #000; flex-shrink: 0; box-shadow: 0 2px 6px rgba(0,0,0,0.12);">
                <div>
                    <span class="role-tag" style="background:#f0f9ff; color:#0369a1; font-size:0.65rem;">AWS Cloud Club</span>
                    <h3 style="font-size: 1.15rem; font-weight: 800; color: var(--ltce-blue-dark); margin: 2px 0 0;">AWS SBG LTCE</h3>
                </div>
            </div>
            <p style="font-size: 0.825rem; color: #475569; line-height: 1.45; margin-bottom: 0.75rem;">
                <%= getClubDescription(clubProfiles != null ? clubProfiles.get("aws") : null, "Official AWS Student Builder Group community driving cloud architecture, serverless computing, certifications, and DevOps workshops.") %>
            </p>
            <div style="display: flex; gap: 5px; flex-wrap: wrap; margin-bottom: 0.85rem;">
                <%= renderClubTags(clubProfiles != null ? clubProfiles.get("aws") : null, new String[]{"AWS Cloud", "DevOps & CI/CD", "Cloud Certifications"}) %>
            </div>
            <%= renderClubSocialStrip(clubProfiles != null ? clubProfiles.get("aws") : null, currentUser != null && currentUser.canManageClub("AWS SBG LTCE"), "AWS SBG LTCE", "AWS SBG LTCE") %>
            <div style="margin-top: auto;">
                <a href="<%= cp %>/dashboard?search=AWS" class="btn btn-outline btn-sm" style="width:100%; text-align:center;">View AWS Events &rarr;</a>
            </div>
        </div>

        <!-- 9. E-CELL LTCE -->
        <div class="card club-card" data-category="startup" style="padding: 1.35rem 1.25rem 1.15rem; border-top: 4px solid #0284c7; display:flex; flex-direction:column;">
            <div style="display: flex; gap: 0.85rem; align-items: center; margin-bottom: 0.75rem;">
                <img src="<%= cp %>/images/clubs/ecell.png" alt="E-Cell" style="width: 54px; height: 54px; border-radius: 50%; object-fit: contain; border: 2px solid #0284c7; background: #fff; flex-shrink: 0; box-shadow: 0 2px 6px rgba(0,0,0,0.12);">
                <div>
                    <span class="role-tag" style="background:#fef3c7; color:#92400e; font-size:0.65rem;">IIT Bombay Affiliated</span>
                    <h3 style="font-size: 1.15rem; font-weight: 800; color: var(--ltce-blue-dark); margin: 2px 0 0;">E-CELL LTCE</h3>
                </div>
            </div>
            <p style="font-size: 0.825rem; color: #475569; line-height: 1.45; margin-bottom: 0.75rem;">
                <%= getClubDescription(clubProfiles != null ? clubProfiles.get("ecell") : null, "Entrepreneurship cell fostering startup culture, venture pitches, and IIT Bombay E-Summit qualifiers.") %>
            </p>
            <div style="display: flex; gap: 5px; flex-wrap: wrap; margin-bottom: 0.85rem;">
                <%= renderClubTags(clubProfiles != null ? clubProfiles.get("ecell") : null, new String[]{"B-Plan Pitch", "IITB E-Summit", "Angel Connect"}) %>
            </div>
            <%= renderClubSocialStrip(clubProfiles != null ? clubProfiles.get("ecell") : null, currentUser != null && currentUser.canManageClub("E-CELL"), "E-CELL", "E-CELL LTCE") %>
            <div style="margin-top: auto;">
                <a href="<%= cp %>/dashboard?search=E-CELL" class="btn btn-outline btn-sm" style="width:100%; text-align:center;">View E-Cell Events &rarr;</a>
            </div>
        </div>

        <!-- 10. The English Club -->
        <div class="card club-card" data-category="softskills" style="padding: 1.35rem 1.25rem 1.15rem; border-top: 4px solid #9333ea; display:flex; flex-direction:column;">
            <div style="display: flex; gap: 0.85rem; align-items: center; margin-bottom: 0.75rem;">
                <img src="<%= cp %>/images/clubs/english_club.png" alt="The English Club" style="width: 54px; height: 54px; border-radius: 50%; object-fit: contain; border: 2px solid #9333ea; background: #fff; flex-shrink: 0; box-shadow: 0 2px 6px rgba(0,0,0,0.12);">
                <div>
                    <span class="role-tag" style="background:#faf5ff; color:#7e22ce; font-size:0.65rem;">Open For All Branches</span>
                    <h3 style="font-size: 1.15rem; font-weight: 800; color: var(--ltce-blue-dark); margin: 2px 0 0;">The English Club</h3>
                </div>
            </div>
            <p style="font-size: 0.825rem; color: #475569; line-height: 1.45; margin-bottom: 0.75rem;">
                <%= getClubDescription(clubProfiles != null ? clubProfiles.get("the english club") : null, "Literary and communication forum training engineers in stage anchoring, collegiate debates, and GD confidence.") %>
            </p>
            <div style="display: flex; gap: 5px; flex-wrap: wrap; margin-bottom: 0.85rem;">
                <%= renderClubTags(clubProfiles != null ? clubProfiles.get("the english club") : null, new String[]{"Debates & MUN", "GD Practice", "Public Speaking"}) %>
            </div>
            <%= renderClubSocialStrip(clubProfiles != null ? clubProfiles.get("the english club") : null, currentUser != null && currentUser.canManageClub("The English Club"), "The English Club", "The English Club") %>
            <div style="margin-top: auto;">
                <a href="<%= cp %>/dashboard?search=English" class="btn btn-outline btn-sm" style="width:100%; text-align:center;">View Events &rarr;</a>
            </div>
        </div>

        <!-- 11. IIC LTCE -->
        <div class="card club-card" data-category="startup" style="padding: 1.35rem 1.25rem 1.15rem; border-top: 4px solid #f97316; display:flex; flex-direction:column;">
            <div style="display: flex; gap: 0.85rem; align-items: center; margin-bottom: 0.75rem;">
                <img src="<%= cp %>/images/clubs/iic.png?v=3.0" alt="IIC" style="width: 54px; height: 54px; border-radius: 50%; object-fit: contain; border: 2px solid #f97316; background: #fff; padding: 2px; flex-shrink: 0; box-shadow: 0 2px 6px rgba(0,0,0,0.1);">
                <div>
                    <span class="role-tag" style="background:#fff7ed; color:#c2410c; font-size:0.65rem;">MoE Initiative</span>
                    <h3 style="font-size: 1.15rem; font-weight: 800; color: var(--ltce-blue-dark); margin: 2px 0 0;">IIC LTCE</h3>
                </div>
            </div>
            <p style="font-size: 0.825rem; color: #475569; line-height: 1.45; margin-bottom: 0.75rem;">
                <%= getClubDescription(clubProfiles != null ? clubProfiles.get("iic") : null, "Institution Innovation Council driving Ministry of Education patent filings, ARIIA metrics, and innovation competitions.") %>
            </p>
            <div style="display: flex; gap: 5px; flex-wrap: wrap; margin-bottom: 0.85rem;">
                <%= renderClubTags(clubProfiles != null ? clubProfiles.get("iic") : null, new String[]{"Patents & IPR", "Project Deep Blue", "Innovation Rounds"}) %>
            </div>
            <%= renderClubSocialStrip(clubProfiles != null ? clubProfiles.get("iic") : null, currentUser != null && currentUser.canManageClub("IIC"), "IIC", "IIC LTCE") %>
            <div style="margin-top: auto;">
                <a href="<%= cp %>/dashboard?search=IIC" class="btn btn-outline btn-sm" style="width:100%; text-align:center;">View IIC Events &rarr;</a>
            </div>
        </div>

        <!-- 12. Training & Placement Cell -->
        <div class="card club-card" data-category="softskills" style="padding: 1.35rem 1.25rem 1.15rem; border-top: 4px solid #1e3a8a; display:flex; flex-direction:column;">
            <div style="display: flex; gap: 0.85rem; align-items: center; margin-bottom: 0.75rem;">
                <img src="<%= cp %>/images/clubs/tnp.png?v=3.0" alt="T&P" style="width: 54px; height: 54px; border-radius: 50%; object-fit: contain; border: 2px solid #1e3a8a; background: #fff; padding: 2px; flex-shrink: 0; box-shadow: 0 2px 6px rgba(0,0,0,0.1);">
                <div>
                    <span class="role-tag" style="background:#eff6ff; color:#1e40af; font-size:0.65rem;">Central Placement Wing</span>
                    <h3 style="font-size: 1.15rem; font-weight: 800; color: var(--ltce-blue-dark); margin: 2px 0 0;">T&amp;P Cell</h3>
                </div>
            </div>
            <p style="font-size: 0.825rem; color: #475569; line-height: 1.45; margin-bottom: 0.75rem;">
                <%= getClubDescription(clubProfiles != null ? clubProfiles.get("tnp") : null, "Career and recruitment cell connecting students with corporate recruiters through CRT bootcamps and interview drives.") %>
            </p>
            <div style="display: flex; gap: 5px; flex-wrap: wrap; margin-bottom: 0.85rem;">
                <%= renderClubTags(clubProfiles != null ? clubProfiles.get("tnp") : null, new String[]{"CRT Bootcamps", "GD Clinics", "Campus Drives"}) %>
            </div>
            <%= renderClubSocialStrip(clubProfiles != null ? clubProfiles.get("tnp") : null, currentUser != null && currentUser.canManageClub("T&P Cell"), "T&P Cell", "Training & Placement Cell") %>
            <div style="margin-top: auto;">
                <a href="<%= cp %>/dashboard?search=Placement" class="btn btn-outline btn-sm" style="width:100%; text-align:center;">View T&amp;P Events &rarr;</a>
            </div>
        </div>

    </div>

</div>

<!-- In-Page Club Links Management Modal (for Authorized Presidents and Admins) -->
<div id="clubLinksModal" style="display:none; position:fixed; top:0; left:0; width:100%; height:100%; background:rgba(15, 23, 42, 0.65); backdrop-filter:blur(4px); z-index:9999; align-items:center; justify-content:center; padding:1rem;">
    <div class="card" style="width:100%; max-width:540px; max-height:92vh; overflow-y:auto; padding:1.75rem; border-radius:12px; box-shadow:0 20px 40px rgba(0,0,0,0.25); background:#fff;">
        <div style="display:flex; justify-content:space-between; align-items:center; margin-bottom:1.25rem; border-bottom:1px solid #e2e8f0; padding-bottom:0.75rem;">
            <div>
                <h3 id="modalClubTitle" style="margin:0; font-size:1.15rem; font-weight:800; color:var(--ltce-blue-dark);">Edit Official Handles</h3>
                <span id="modalClubSubtitle" style="font-size:0.75rem; color:#64748b;">Configure web portals and social handles for students</span>
            </div>
            <button type="button" onclick="closeClubLinksModal()" style="background:none; border:none; font-size:1.5rem; cursor:pointer; color:#94a3b8; line-height:1;">&times;</button>
        </div>

        <form id="modalClubForm" onsubmit="submitClubLinksForm(event)">
            <input type="hidden" id="modalClubName" name="clubName" value="">
            <input type="hidden" id="modalDisplayName" name="displayName" value="">
            <input type="hidden" name="csrfToken" value="<%= csrfToken %>">

            <div class="form-group" style="margin-bottom:1rem;">
                <label class="form-label" style="font-weight:700; font-size:0.82rem; color:var(--ltce-navy); display:flex; align-items:center; gap:6px;">
                    <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M14 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8z"></path><polyline points="14 2 14 8 20 8"></polyline><line x1="16" y1="13" x2="8" y2="13"></line><line x1="16" y1="17" x2="8" y2="17"></line></svg>
                    <span>Official Club Description (Displayed on Portal &amp; Directory)</span>
                </label>
                <textarea id="modalClubDescription" name="description" rows="3" class="form-control" placeholder="Describe the club's core focus, research labs, workshops, and opportunities..." style="font-size:0.85rem; line-height:1.45;"></textarea>
            </div>

            <div class="form-group" style="margin-bottom:1rem;">
                <label class="form-label" style="font-weight:700; font-size:0.82rem; color:var(--ltce-navy); display:flex; align-items:center; gap:6px;">
                    <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M20.59 13.41l-7.17 7.17a2 2 0 0 1-2.83 0L2 12V2h10l8.59 8.59a2 2 0 0 1 0 2.82z"></path><line x1="7" y1="7" x2="7.01" y2="7"></line></svg>
                    <span>Focus Tags / Key Areas (Comma-separated)</span>
                </label>
                <input type="text" id="modalClubTags" name="tags" class="form-control" placeholder="e.g. AI Hackathons, Model Training, Computer Vision" style="font-size:0.85rem;">
            </div>

            <div class="form-group" style="margin-bottom:1rem;">
                <label class="form-label" style="font-weight:700; font-size:0.82rem; display:inline-flex; align-items:center; gap:6px;">
                    <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><circle cx="12" cy="12" r="10"></circle><line x1="2" y1="12" x2="22" y2="12"></line><path d="M12 2a15.3 15.3 0 0 1 4 10 15.3 15.3 0 0 1-4 10 15.3 15.3 0 0 1-4-10 15.3 15.3 0 0 1 4-10z"></path></svg>
                    <span>Official Web Portal / Site</span>
                </label>
                <input type="url" id="modalWebsiteUrl" name="websiteUrl" class="form-control" placeholder="https://csi-aiml-ltce.ai.studio/">
            </div>

            <div class="form-group" style="margin-bottom:1rem;">
                <label class="form-label" style="font-weight:700; font-size:0.82rem; display:inline-flex; align-items:center; gap:6px;">
                    <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="#e1306c" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><rect x="2" y="2" width="20" height="20" rx="5" ry="5"></rect><path d="M16 11.37A4 4 0 1 1 12.63 8 4 4 0 0 1 16 11.37z"></path><line x1="17.5" y1="6.5" x2="17.51" y2="6.5"></line></svg>
                    <span>Instagram Profile URL</span>
                </label>
                <input type="url" id="modalInstagramUrl" name="instagramUrl" class="form-control" placeholder="https://www.instagram.com/club_handle">
            </div>

            <div class="form-group" style="margin-bottom:1rem;">
                <label class="form-label" style="font-weight:700; font-size:0.82rem; display:inline-flex; align-items:center; gap:6px;">
                    <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="#0a66c2" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M16 8a6 6 0 0 1 6 6v7h-4v-7a2 2 0 0 0-2-2 2 2 0 0 0-2 2v7h-4v-7a6 6 0 0 1 6-6z"></path><rect x="2" y="9" width="4" height="12"></rect><circle cx="4" cy="4" r="2"></circle></svg>
                    <span>LinkedIn Organization URL</span>
                </label>
                <input type="url" id="modalLinkedinUrl" name="linkedinUrl" class="form-control" placeholder="https://www.linkedin.com/company/club-name/">
            </div>

            <div class="form-group" style="margin-bottom:1rem;">
                <label class="form-label" style="font-weight:700; font-size:0.82rem; display:inline-flex; align-items:center; gap:6px;">
                    <svg width="14" height="14" viewBox="0 0 24 24" fill="currentColor"><path d="M18.244 2.25h3.308l-7.227 8.26 8.502 11.24H16.17l-5.214-6.817L4.99 21.75H1.68l7.73-8.835L1.254 2.25H8.08l4.713 6.231zm-1.161 17.52h1.833L7.084 4.126H5.117z"/></svg>
                    <span>Twitter / X Profile URL</span>
                </label>
                <input type="url" id="modalTwitterUrl" name="twitterUrl" class="form-control" placeholder="https://x.com/club_handle">
            </div>

            <div class="form-group" style="margin-bottom:1.25rem;">
                <label class="form-label" style="font-weight:700; font-size:0.82rem; display:inline-flex; align-items:center; gap:6px;">
                    <svg width="14" height="14" viewBox="0 0 24 24" fill="currentColor"><path d="M12 0C5.37 0 0 5.37 0 12c0 5.31 3.435 9.795 8.205 11.385.6.105.825-.255.825-.57 0-.285-.015-1.23-.015-2.235-3.015.555-3.795-.735-4.035-1.41-.135-.345-.72-1.41-1.23-1.695-.42-.225-1.02-.78-.015-.795.945-.015 1.62.87 1.845 1.23 1.08 1.815 2.805 1.305 3.495.99.105-.78.42-1.305.765-1.605-2.67-.3-5.46-1.335-5.46-5.925 0-1.305.465-2.385 1.23-3.225-.12-.3-.54-1.53.12-3.18 0 0 1.005-.315 3.3 1.23.96-.27 1.98-.405 3-.405s2.04.135 3 .405c2.295-1.56 3.3-1.23 3.3-1.23.66 1.65.24 2.88.12 3.18.765.84 1.23 1.905 1.23 3.225 0 4.605-2.805 5.625-5.475 5.925.435.375.81 1.095.81 2.22 0 1.605-.015 2.895-.015 3.3 0 .315.225.69.825.57A12.02 12.02 0 0 0 24 12c0-6.63-5.37-12-12-12z"/></svg>
                    <span>GitHub Organization URL (Optional)</span>
                </label>
                <input type="url" id="modalGithubUrl" name="githubUrl" class="form-control" placeholder="https://github.com/organization">
            </div>

            <div id="modalAlertMsg" style="display:none; padding:8px 12px; border-radius:6px; font-size:0.8rem; margin-bottom:1rem;"></div>

            <div style="display:flex; justify-content:space-between; align-items:center; border-top:1px solid #e2e8f0; padding-top:1rem;">
                <a href="<%= cp %>/admin/club-links" style="font-size:0.75rem; color:#64748b; text-decoration:none;">Full Settings &rarr;</a>
                <div style="display:flex; gap:8px;">
                    <button type="button" class="btn btn-outline btn-sm" onclick="closeClubLinksModal()">Cancel</button>
                    <button type="submit" id="modalSaveBtn" class="btn btn-primary btn-sm" style="font-weight:700;">Save Changes</button>
                </div>
            </div>
        </form>
    </div>
</div>

<script>
function filterClubSection(category, btn) {
    document.querySelectorAll('.cat-pill').forEach(b => b.classList.remove('active'));
    if (btn) btn.classList.add('active');

    const cards = document.querySelectorAll('.club-card');
    cards.forEach(card => {
        if (category === 'all' || card.getAttribute('data-category') === category) {
            card.style.display = 'flex';
        } else {
            card.style.display = 'none';
        }
    });
}

function openClubLinksModal(clubKey, displayName) {
    const modal = document.getElementById('clubLinksModal');
    if (!modal) return;
    document.getElementById('modalClubTitle').innerText = 'Edit ' + displayName;
    document.getElementById('modalClubName').value = clubKey;
    document.getElementById('modalDisplayName').value = displayName;
    document.getElementById('modalWebsiteUrl').value = '';
    document.getElementById('modalInstagramUrl').value = '';
    document.getElementById('modalLinkedinUrl').value = '';
    document.getElementById('modalTwitterUrl').value = '';
    document.getElementById('modalGithubUrl').value = '';
    document.getElementById('modalClubDescription').value = '';
    document.getElementById('modalClubTags').value = '';
    document.getElementById('modalAlertMsg').style.display = 'none';

    // Fetch existing details via AJAX
    fetch('<%= cp %>/admin/club-links?format=json&club=' + encodeURIComponent(clubKey))
        .then(res => res.json())
        .then(data => {
            if (data && data.clubName) {
                if (data.websiteUrl) document.getElementById('modalWebsiteUrl').value = data.websiteUrl;
                if (data.instagramUrl) document.getElementById('modalInstagramUrl').value = data.instagramUrl;
                if (data.linkedinUrl) document.getElementById('modalLinkedinUrl').value = data.linkedinUrl;
                if (data.twitterUrl) document.getElementById('modalTwitterUrl').value = data.twitterUrl;
                if (data.githubUrl) document.getElementById('modalGithubUrl').value = data.githubUrl;
                if (data.description) document.getElementById('modalClubDescription').value = data.description;
                if (data.tags) document.getElementById('modalClubTags').value = data.tags;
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

    fetch('<%= cp %>/admin/update-club-links', {
        method: 'POST',
        headers: { 'Content-Type': 'application/x-www-form-urlencoded', 'X-Requested-With': 'XMLHttpRequest' },
        body: params.toString()
    })
    .then(res => res.json())
    .then(data => {
        btn.disabled = false;
        btn.innerText = 'Save Changes';
        if (data.status === 'success') {
            const alert = document.getElementById('modalAlertMsg');
            alert.style.display = 'block';
            alert.style.background = '#f0fdf4';
            alert.style.color = '#166534';
            alert.innerText = '✓ ' + data.message;
            setTimeout(() => { window.location.reload(); }, 600);
        } else {
            const alert = document.getElementById('modalAlertMsg');
            alert.style.display = 'block';
            alert.style.background = '#fef2f2';
            alert.style.color = '#991b1b';
            alert.innerText = '⚠ ' + data.message;
        }
    })
    .catch(err => {
        btn.disabled = false;
        btn.innerText = 'Save Changes';
        alert('Error saving handles: ' + err);
    });
}
</script>

<jsp:include page="includes/footer.jsp" />
