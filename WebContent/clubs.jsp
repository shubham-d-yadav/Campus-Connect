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
    private String renderClubSocialStrip(ClubProfile cp, boolean canManage, String clubKey, String displayName) {
        StringBuilder sb = new StringBuilder();
        boolean hasLinks = cp != null && cp.hasAnyLinks();

        if (hasLinks) {
            sb.append("<div class=\"club-social-strip\">");
            if (cp.hasWebsite()) {
                sb.append("<a href=\"").append(util.SecurityUtil.escapeHtml(cp.getWebsiteUrl()))
                  .append("\" target=\"_blank\" rel=\"noopener noreferrer\" class=\"club-social-icon-btn website\" title=\"Official Web Portal\" aria-label=\"Website\">")
                  .append("<svg viewBox=\"0 0 24 24\"><path d=\"M12 2a10 10 0 1 0 10 10A10.011 10.011 0 0 0 12 2Zm7.93 9h-3.18a15.71 15.71 0 0 0-1.39-5.11A8.024 8.024 0 0 1 19.93 11ZM12 4.07a14.07 14.07 0 0 1 1.84 6.93H10.16A14.07 14.07 0 0 1 12 4.07ZM4.07 13h3.18a15.71 15.71 0 0 0 1.39 5.11A8.024 8.024 0 0 1 4.07 13Zm3.18-2H4.07a8.024 8.024 0 0 1 4.57-5.11A15.71 15.71 0 0 0 7.25 11ZM12 19.93a14.07 14.07 0 0 1-1.84-6.93h3.68A14.07 14.07 0 0 1 12 19.93Zm3.36-1.82a15.71 15.71 0 0 0 1.39-5.11h3.18a8.024 8.024 0 0 1-4.57 5.11Z\"/></svg>")
                  .append("</a>");
            }
            if (cp.hasInstagram()) {
                sb.append("<a href=\"").append(util.SecurityUtil.escapeHtml(cp.getInstagramUrl()))
                  .append("\" target=\"_blank\" rel=\"noopener noreferrer\" class=\"club-social-icon-btn instagram\" title=\"Instagram Profile\" aria-label=\"Instagram\">")
                  .append("<svg viewBox=\"0 0 24 24\"><path d=\"M12 2.163c3.204 0 3.584.012 4.85.07 3.252.148 4.771 1.691 4.919 4.919.058 1.265.069 1.645.069 4.849 0 3.205-.012 3.584-.069 4.849-.149 3.225-1.664 4.771-4.919 4.919-1.266.058-1.644.07-4.85.07-3.204 0-3.584-.012-4.849-.07-3.26-.149-4.771-1.699-4.919-4.92-.058-1.265-.07-1.644-.07-4.849 0-3.204.013-3.583.07-4.849.149-3.227 1.664-4.771 4.919-4.919 1.266-.057 1.645-.069 4.849-.069zm0-2.163c-3.259 0-3.667.014-4.947.072-4.358.2-6.78 2.618-6.98 6.98-.059 1.281-.073 1.689-.073 4.948 0 3.259.014 3.668.072 4.948.2 4.358 2.618 6.78 6.98 6.98 1.281.058 1.689.072 4.948.072 3.259 0 3.668-.014 4.948-.072 4.354-.2 6.782-2.618 6.979-6.98.059-1.28.073-1.689.073-4.948 0-3.259-.014-3.667-.072-4.947-.196-4.354-2.617-6.78-6.979-6.98-1.281-.059-1.69-.073-4.949-.073zm0 5.838c-3.403 0-6.162 2.759-6.162 6.162s2.759 6.163 6.162 6.163 6.162-2.759 6.162-6.163c0-3.403-2.759-6.162-6.162-6.162zm0 10.162c-2.209 0-4-1.79-4-4 0-2.209 1.791-4 4-4s4 1.791 4 4c0 2.21-1.791 4-4 4zm6.406-11.845c-.796 0-1.441.645-1.441 1.44s.645 1.44 1.441 1.44c.795 0 1.439-.645 1.439-1.44s-.644-1.44-1.439-1.44z\"/></svg>")
                  .append("</a>");
            }
            if (cp.hasLinkedin()) {
                sb.append("<a href=\"").append(util.SecurityUtil.escapeHtml(cp.getLinkedinUrl()))
                  .append("\" target=\"_blank\" rel=\"noopener noreferrer\" class=\"club-social-icon-btn linkedin\" title=\"LinkedIn Organization Page\" aria-label=\"LinkedIn\">")
                  .append("<svg viewBox=\"0 0 24 24\"><path d=\"M19 0h-14c-2.761 0-5 2.239-5 5v14c0 2.761 2.239 5 5 5h14c2.762 0 5-2.239 5-5v-14c0-2.761-2.238-5-5-5zm-11 19h-3v-11h3v11zm-1.5-12.268c-.966 0-1.75-.79-1.75-1.764s.784-1.764 1.75-1.764 1.75.79 1.75 1.764-.783 1.764-1.75 1.764zm13.5 12.268h-3v-5.604c0-3.368-4-3.113-4 0v5.604h-3v-11h3v1.765c1.396-2.586 7-2.777 7 2.476v6.759z\"/></svg>")
                  .append("</a>");
            }
            if (cp.hasTwitter()) {
                sb.append("<a href=\"").append(util.SecurityUtil.escapeHtml(cp.getTwitterUrl()))
                  .append("\" target=\"_blank\" rel=\"noopener noreferrer\" class=\"club-social-icon-btn twitter\" title=\"𝕏 / Twitter\" aria-label=\"𝕏\">")
                  .append("<svg viewBox=\"0 0 24 24\"><path d=\"M18.244 2.25h3.308l-7.227 8.26 8.502 11.24H16.17l-5.214-6.817L4.99 21.75H1.68l7.73-8.835L1.254 2.25H8.08l4.713 6.231zm-1.161 17.52h1.833L7.084 4.126H5.117z\"/></svg>")
                  .append("</a>");
            }
            if (cp.hasGithub()) {
                sb.append("<a href=\"").append(util.SecurityUtil.escapeHtml(cp.getGithubUrl()))
                  .append("\" target=\"_blank\" rel=\"noopener noreferrer\" class=\"club-social-icon-btn github\" title=\"GitHub Organization\" aria-label=\"GitHub\">")
                  .append("<svg viewBox=\"0 0 24 24\"><path d=\"M12 0c-6.626 0-12 5.373-12 12 0 5.302 3.438 9.8 8.207 11.387.599.111.793-.261.793-.577v-2.234c-3.338.726-4.033-1.416-4.033-1.416-.546-1.387-1.333-1.756-1.333-1.756-1.089-.745.083-.729.083-.729 1.205.084 1.839 1.237 1.839 1.237 1.07 1.834 2.807 1.304 3.492.997.107-.775.418-1.305.762-1.604-2.665-.305-5.467-1.334-5.467-5.931 0-1.311.469-2.381 1.236-3.221-.124-.303-.535-1.524.117-3.176 0 0 1.008-.322 3.301 1.23.957-.266 1.983-.399 3.003-.404 1.02.005 2.047.138 3.006.404 2.291-1.552 3.297-1.23 3.297-1.23.653 1.653.242 2.874.118 3.176.77.84 1.235 1.911 1.235 3.221 0 4.609-2.807 5.624-5.479 5.921.43.372.823 1.102.823 2.222v3.293c0 .319.192.694.801.576 4.765-1.589 8.199-6.086 8.199-11.386 0-6.627-5.373-12-12-12z\"/></svg>")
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

<div class="container">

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
                Departmental student body uniting Computer Engineering undergraduates for systems, dev battles, and tech excellence.
            </p>
            <div style="display: flex; gap: 5px; flex-wrap: wrap; margin-bottom: 0.85rem;">
                <span class="club-micro-tag">CodeSprint</span>
                <span class="club-micro-tag">DSA Battles</span>
                <span class="club-micro-tag">Dev Bootcamps</span>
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
                Departmental home for AI &amp; ML engineers driving machine learning, robotics research, and hackathons.
            </p>
            <div style="display: flex; gap: 5px; flex-wrap: wrap; margin-bottom: 0.85rem;">
                <span class="club-micro-tag">AI Hackathons</span>
                <span class="club-micro-tag">Model Training</span>
                <span class="club-micro-tag">Computer Vision</span>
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
                Departmental student body empowering students in data pipelines, analytics, and Kaggle mentorship.
            </p>
            <div style="display: flex; gap: 5px; flex-wrap: wrap; margin-bottom: 0.85rem;">
                <span class="club-micro-tag">Datathons</span>
                <span class="club-micro-tag">Tableau &amp; BI</span>
                <span class="club-micro-tag">Python Pandas</span>
            </div>
            <%= renderClubSocialStrip(clubProfiles != null ? clubProfiles.get("dssa") : null, currentUser != null && currentUser.canManageClub("DSSA"), "DSSA", "DSSA (CSE Data Science)") %>
            <div style="margin-top: auto;">
                <a href="<%= cp %>/dashboard?search=Data+Science" class="btn btn-outline btn-sm" style="width:100%; text-align:center;">View DSSA Events &rarr;</a>
            </div>
        </div>

        <!-- 4. GDG on Campus LTCE -->
        <div class="card club-card" data-category="tech" style="padding: 1.35rem 1.25rem 1.15rem; border-top: 4px solid #4285F4; display:flex; flex-direction:column;">
            <div style="display: flex; gap: 0.85rem; align-items: center; margin-bottom: 0.75rem;">
                <img src="<%= cp %>/images/clubs/gdg.png?v=3.0" alt="GDG" style="width: 54px; height: 54px; border-radius: 50%; object-fit: contain; padding: 5px; border: 2px solid #4285F4; background: #fff; flex-shrink: 0; box-shadow: 0 2px 6px rgba(0,0,0,0.12);">
                <div>
                    <span class="role-tag" style="background:#e0f2fe; color:#0369a1; font-size:0.65rem;">Open For All Branches</span>
                    <h3 style="font-size: 1.15rem; font-weight: 800; color: var(--ltce-blue-dark); margin: 2px 0 0;">GDG on Campus</h3>
                </div>
            </div>
            <p style="font-size: 0.825rem; color: #475569; line-height: 1.45; margin-bottom: 0.75rem;">
                Google Developers community connecting campus students with global open-source ecosystems &amp; GSoC.
            </p>
            <div style="display: flex; gap: 5px; flex-wrap: wrap; margin-bottom: 0.85rem;">
                <span class="club-micro-tag">Open Source</span>
                <span class="club-micro-tag">Hacktoberfest</span>
                <span class="club-micro-tag">Flutter &amp; Cloud</span>
            </div>
            <%= renderClubSocialStrip(clubProfiles != null ? clubProfiles.get("gdg") : null, currentUser != null && currentUser.canManageClub("GDG on Campus LTCE"), "GDG on Campus LTCE", "GDG on Campus LTCE") %>
            <div style="margin-top: auto;">
                <a href="<%= cp %>/dashboard?search=GDG" class="btn btn-outline btn-sm" style="width:100%; text-align:center;">View GDG Events &rarr;</a>
            </div>
        </div>

        <!-- 5. Technical Vidya -->
        <div class="card club-card" data-category="startup" style="padding: 1.35rem 1.25rem 1.15rem; border-top: 4px solid #475569; display:flex; flex-direction:column;">
            <div style="display: flex; gap: 0.85rem; align-items: center; margin-bottom: 0.75rem;">
                <img src="<%= cp %>/images/clubs/technical_vidya.png?v=5.0" alt="Technical Vidya" style="width: 54px; height: 54px; border-radius: 50%; object-fit: cover; border: 2px solid #475569; background: #fff; flex-shrink: 0; box-shadow: 0 2px 6px rgba(0,0,0,0.12);">
                <div>
                    <span class="role-tag" style="background:#f1f5f9; color:#334155; font-size:0.65rem;">Open For All Branches</span>
                    <h3 style="font-size: 1.15rem; font-weight: 800; color: var(--ltce-blue-dark); margin: 2px 0 0;">Technical Vidya</h3>
                </div>
            </div>
            <p style="font-size: 0.825rem; color: #475569; line-height: 1.45; margin-bottom: 0.75rem;">
                Practical knowledge hub delivering founder masterclasses, hardware/software prototypes, and tech talks.
            </p>
            <div style="display: flex; gap: 5px; flex-wrap: wrap; margin-bottom: 0.85rem;">
                <span class="club-micro-tag">Founder Talks</span>
                <span class="club-micro-tag">Seed Grants</span>
                <span class="club-micro-tag">Prototyping</span>
            </div>
            <%= renderClubSocialStrip(clubProfiles != null ? clubProfiles.get("technical vidya") : null, currentUser != null && currentUser.canManageClub("Technical Vidya"), "Technical Vidya", "Technical Vidya") %>
            <div style="margin-top: auto;">
                <a href="<%= cp %>/dashboard?search=Technical+Vidya" class="btn btn-outline btn-sm" style="width:100%; text-align:center;">View Events &rarr;</a>
            </div>
        </div>

        <!-- 6. CSI LTCE Chapter -->
        <div class="card club-card" data-category="tech" style="padding: 1.35rem 1.25rem 1.15rem; border-top: 4px solid #1e40af; display:flex; flex-direction:column;">
            <div style="display: flex; gap: 0.85rem; align-items: center; margin-bottom: 0.75rem;">
                <img src="<%= cp %>/images/clubs/csi.png?v=4.0" alt="CSI" style="width: 54px; height: 54px; border-radius: 50%; object-fit: cover; border: 2px solid #1e40af; background: #000; flex-shrink: 0; box-shadow: 0 2px 6px rgba(0,0,0,0.12);">
                <div>
                    <span class="role-tag" style="background:#eff6ff; color:#1e40af; font-size:0.65rem;">Open For All Branches</span>
                    <h3 style="font-size: 1.15rem; font-weight: 800; color: var(--ltce-blue-dark); margin: 2px 0 0;">CSI LTCE</h3>
                </div>
            </div>
            <p style="font-size: 0.825rem; color: #475569; line-height: 1.45; margin-bottom: 0.75rem;">
                Computer Society of India institutional chapter fostering computer science research, seminars, and technical symposia.
            </p>
            <div style="display: flex; gap: 5px; flex-wrap: wrap; margin-bottom: 0.85rem;">
                <span class="club-micro-tag">Technical Symposia</span>
                <span class="club-micro-tag">National Conventions</span>
                <span class="club-micro-tag">Code Sprints</span>
            </div>
            <%= renderClubSocialStrip(clubProfiles != null ? clubProfiles.get("csi") : null, currentUser != null && currentUser.canManageClub("CSI"), "CSI", "CSI LTCE Chapter") %>
            <div style="margin-top: auto;">
                <a href="<%= cp %>/dashboard?search=CSI" class="btn btn-outline btn-sm" style="width:100%; text-align:center;">View CSI Events &rarr;</a>
            </div>
        </div>

        <!-- 7. AWS SBG LTCE (AWS Student Builder Group) -->
        <div class="card club-card" data-category="tech" style="padding: 1.35rem 1.25rem 1.15rem; border-top: 4px solid #0284c7; display:flex; flex-direction:column;">
            <div style="display: flex; gap: 0.85rem; align-items: center; margin-bottom: 0.75rem;">
                <img src="<%= cp %>/images/clubs/aws_sbg.png?v=4.0" alt="AWS SBG LTCE" style="width: 54px; height: 54px; border-radius: 50%; object-fit: cover; border: 2px solid #0284c7; background: #000; flex-shrink: 0; box-shadow: 0 2px 6px rgba(0,0,0,0.12);">
                <div>
                    <span class="role-tag" style="background:#f0f9ff; color:#0369a1; font-size:0.65rem;">AWS Cloud Club</span>
                    <h3 style="font-size: 1.15rem; font-weight: 800; color: var(--ltce-blue-dark); margin: 2px 0 0;">AWS SBG LTCE</h3>
                </div>
            </div>
            <p style="font-size: 0.825rem; color: #475569; line-height: 1.45; margin-bottom: 0.75rem;">
                Official AWS Student Builder Group community driving cloud architecture, serverless computing, certifications, and DevOps workshops.
            </p>
            <div style="display: flex; gap: 5px; flex-wrap: wrap; margin-bottom: 0.85rem;">
                <span class="club-micro-tag">AWS Cloud</span>
                <span class="club-micro-tag">DevOps &amp; CI/CD</span>
                <span class="club-micro-tag">Cloud Certifications</span>
            </div>
            <%= renderClubSocialStrip(clubProfiles != null ? clubProfiles.get("aws") : null, currentUser != null && currentUser.canManageClub("AWS SBG LTCE"), "AWS SBG LTCE", "AWS SBG LTCE") %>
            <div style="margin-top: auto;">
                <a href="<%= cp %>/dashboard?search=AWS" class="btn btn-outline btn-sm" style="width:100%; text-align:center;">View AWS Events &rarr;</a>
            </div>
        </div>

        <!-- 8. E-CELL LTCE -->
        <div class="card club-card" data-category="startup" style="padding: 1.35rem 1.25rem 1.15rem; border-top: 4px solid #0284c7; display:flex; flex-direction:column;">
            <div style="display: flex; gap: 0.85rem; align-items: center; margin-bottom: 0.75rem;">
                <img src="<%= cp %>/images/clubs/ecell.png" alt="E-Cell" style="width: 54px; height: 54px; border-radius: 50%; object-fit: contain; border: 2px solid #0284c7; background: #fff; flex-shrink: 0; box-shadow: 0 2px 6px rgba(0,0,0,0.12);">
                <div>
                    <span class="role-tag" style="background:#fef3c7; color:#92400e; font-size:0.65rem;">IIT Bombay Affiliated</span>
                    <h3 style="font-size: 1.15rem; font-weight: 800; color: var(--ltce-blue-dark); margin: 2px 0 0;">E-CELL LTCE</h3>
                </div>
            </div>
            <p style="font-size: 0.825rem; color: #475569; line-height: 1.45; margin-bottom: 0.75rem;">
                Entrepreneurship cell fostering startup culture, venture pitches, and IIT Bombay E-Summit qualifiers.
            </p>
            <div style="display: flex; gap: 5px; flex-wrap: wrap; margin-bottom: 0.85rem;">
                <span class="club-micro-tag">B-Plan Pitch</span>
                <span class="club-micro-tag">IITB E-Summit</span>
                <span class="club-micro-tag">Angel Connect</span>
            </div>
            <%= renderClubSocialStrip(clubProfiles != null ? clubProfiles.get("ecell") : null, currentUser != null && currentUser.canManageClub("E-CELL"), "E-CELL", "E-CELL LTCE") %>
            <div style="margin-top: auto;">
                <a href="<%= cp %>/dashboard?search=E-CELL" class="btn btn-outline btn-sm" style="width:100%; text-align:center;">View E-Cell Events &rarr;</a>
            </div>
        </div>

        <!-- 9. GFG Student Chapter -->
        <div class="card club-card" data-category="tech" style="padding: 1.35rem 1.25rem 1.15rem; border-top: 4px solid #2f8d46; display:flex; flex-direction:column;">
            <div style="display: flex; gap: 0.85rem; align-items: center; margin-bottom: 0.75rem;">
                <img src="<%= cp %>/images/clubs/gfg.png?v=4.0" alt="GFG" style="width: 54px; height: 54px; border-radius: 50%; object-fit: contain; padding: 4px; border: 2px solid #2f8d46; background: #fff; flex-shrink: 0; box-shadow: 0 2px 6px rgba(0,0,0,0.12);">
                <div>
                    <span class="role-tag" style="background:#f0fdf4; color:#166534; font-size:0.65rem;">Open For All Branches</span>
                    <h3 style="font-size: 1.15rem; font-weight: 800; color: var(--ltce-blue-dark); margin: 2px 0 0;">GFG Chapter</h3>
                </div>
            </div>
            <p style="font-size: 0.825rem; color: #475569; line-height: 1.45; margin-bottom: 0.75rem;">
                Premier algorithmic coding chapter dedicated to DSA mastery, competitive programming, and placements.
            </p>
            <div style="display: flex; gap: 5px; flex-wrap: wrap; margin-bottom: 0.85rem;">
                <span class="club-micro-tag">DSA Mastery</span>
                <span class="club-micro-tag">LeetCode Contests</span>
                <span class="club-micro-tag">Placement Prep</span>
            </div>
            <%= renderClubSocialStrip(clubProfiles != null ? clubProfiles.get("gfg") : null, currentUser != null && currentUser.canManageClub("GFG Chapter"), "GFG Chapter", "GFG Student Chapter") %>
            <div style="margin-top: auto;">
                <a href="<%= cp %>/dashboard?search=GFG" class="btn btn-outline btn-sm" style="width:100%; text-align:center;">View GFG Events &rarr;</a>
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
                Literary and communication forum training engineers in stage anchoring, collegiate debates, and GD confidence.
            </p>
            <div style="display: flex; gap: 5px; flex-wrap: wrap; margin-bottom: 0.85rem;">
                <span class="club-micro-tag">Debates &amp; MUN</span>
                <span class="club-micro-tag">GD Practice</span>
                <span class="club-micro-tag">Public Speaking</span>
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
                Institution Innovation Council driving Ministry of Education patent filings, ARIIA metrics, and innovation competitions.
            </p>
            <div style="display: flex; gap: 5px; flex-wrap: wrap; margin-bottom: 0.85rem;">
                <span class="club-micro-tag">Patents &amp; IPR</span>
                <span class="club-micro-tag">Project Deep Blue</span>
                <span class="club-micro-tag">Innovation Rounds</span>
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
                Career and recruitment cell connecting students with corporate recruiters through CRT bootcamps and interview drives.
            </p>
            <div style="display: flex; gap: 5px; flex-wrap: wrap; margin-bottom: 0.85rem;">
                <span class="club-micro-tag">CRT Bootcamps</span>
                <span class="club-micro-tag">GD Clinics</span>
                <span class="club-micro-tag">Campus Drives</span>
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
                <label class="form-label" style="font-weight:700; font-size:0.82rem;">🌐 Official Web Portal / Site</label>
                <input type="url" id="modalWebsiteUrl" name="websiteUrl" class="form-control" placeholder="https://csi-aiml-ltce.ai.studio/">
            </div>

            <div class="form-group" style="margin-bottom:1rem;">
                <label class="form-label" style="font-weight:700; font-size:0.82rem;">📸 Instagram Profile URL</label>
                <input type="url" id="modalInstagramUrl" name="instagramUrl" class="form-control" placeholder="https://www.instagram.com/club_handle">
            </div>

            <div class="form-group" style="margin-bottom:1rem;">
                <label class="form-label" style="font-weight:700; font-size:0.82rem;">💼 LinkedIn Organization URL</label>
                <input type="url" id="modalLinkedinUrl" name="linkedinUrl" class="form-control" placeholder="https://www.linkedin.com/company/club-name/">
            </div>

            <div class="form-group" style="margin-bottom:1rem;">
                <label class="form-label" style="font-weight:700; font-size:0.82rem;">𝕏 Twitter / X Profile URL</label>
                <input type="url" id="modalTwitterUrl" name="twitterUrl" class="form-control" placeholder="https://x.com/club_handle">
            </div>

            <div class="form-group" style="margin-bottom:1.25rem;">
                <label class="form-label" style="font-weight:700; font-size:0.82rem;">🐙 GitHub Organization URL (Optional)</label>
                <input type="url" id="modalGithubUrl" name="githubUrl" class="form-control" placeholder="https://github.com/organization">
            </div>

            <div id="modalAlertMsg" style="display:none; padding:8px 12px; border-radius:6px; font-size:0.8rem; margin-bottom:1rem;"></div>

            <div style="display:flex; justify-content:space-between; align-items:center; border-top:1px solid #e2e8f0; padding-top:1rem;">
                <a href="<%= cp %>/admin/club-links" style="font-size:0.75rem; color:#64748b; text-decoration:none;">Full Settings &rarr;</a>
                <div style="display:flex; gap:8px;">
                    <button type="button" class="btn btn-outline btn-sm" onclick="closeClubLinksModal()">Cancel</button>
                    <button type="submit" id="modalSaveBtn" class="btn btn-primary btn-sm" style="font-weight:700;">&#128190; Save Changes</button>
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
