<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="model.Event" %>
<%@ page import="model.User" %>
<%@ page import="java.util.List" %>
<%
    request.setAttribute("pageTitle", "Campus Events Discovery");
    User authUser = (session != null) ? (User) session.getAttribute("currentUser") : null;
    List<Event> events = (List<Event>) request.getAttribute("events");
    Event featured = (Event) request.getAttribute("featuredEvent");

    String curSearch = (String) request.getAttribute("paramSearch");
    String curCat = (String) request.getAttribute("paramCategory");
    String curDept = (String) request.getAttribute("paramDepartment");
    String curYear = (String) request.getAttribute("paramYear");
    String curSort = (String) request.getAttribute("paramSort");

    Integer regCount = (Integer) request.getAttribute("myRegistrationsCount");
    Integer saveCount = (Integer) request.getAttribute("savedEventsCount");

    Integer currentPage = (Integer) request.getAttribute("currentPage");
    Integer totalPages = (Integer) request.getAttribute("totalPages");
    Integer totalFound = (Integer) request.getAttribute("totalFound");
    if (currentPage == null) currentPage = 1;
    if (totalPages == null) totalPages = 1;
    if (totalFound == null) totalFound = (events != null ? events.size() : 0);
%>
<jsp:include page="includes/header.jsp" />

<div class="container">

    <!-- Welcome & Quick Stat Section -->
    <div class="dashboard-header-row">
        <div>
            <h1 class="page-title">
                <% if (authUser != null) { %>
                    <% if (authUser.isAdmin()) { %>
                        Welcome, Respected Administrator <%= util.SecurityUtil.escapeHtml(authUser.getName()) %>
                    <% } else if (authUser.isClubPresident()) { %>
                        Welcome, President <%= util.SecurityUtil.escapeHtml(authUser.getName()) %>
                    <% } else { %>
                        Welcome back, <%= util.SecurityUtil.escapeHtml(authUser.getName()) %>
                    <% } %>
                <% } else { %>
                    Discover Campus Events
                <% } %>
            </h1>
            <p class="page-subtitle">
                <% if (authUser != null) { %>
                    <% if (authUser.isAdmin()) { %>
                        Browsing student event discovery portal with apex institutional authority &bull; LTCE Administration
                    <% } else if (authUser.isClubPresident()) { %>
                        Official Leadership Session &bull; <%= util.SecurityUtil.escapeHtml(authUser.getClubName()) %>
                    <% } else { %>
                        Verified Student Access &bull; <%= util.SecurityUtil.escapeHtml(authUser.getDepartment() != null ? authUser.getDepartment() : "Student") %> (<%= util.SecurityUtil.escapeHtml(authUser.getYear() != null ? authUser.getYear() : "LTCE") %>)
                    <% } %>
                <% } else { %>
                    Browse workshops, hackathons, and student activities across LTCE.
                <% } %>
            </p>
        </div>

        <% if (authUser != null) { %>
            <div class="dashboard-quick-stats">
                <a href="<%= request.getContextPath() %>/my-registrations" class="btn btn-secondary btn-sm" style="background:#fff; display:inline-flex; align-items:center; gap:6px;">
                    <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><rect x="3" y="4" width="18" height="18" rx="2" ry="2"></rect><line x1="16" y1="2" x2="16" y2="6"></line><line x1="8" y1="2" x2="8" y2="6"></line><line x1="3" y1="10" x2="21" y2="10"></line></svg>
                    My Passes: <strong style="color:var(--primary); margin-left:2px;"><%= regCount != null ? regCount : 0 %></strong>
                </a>
                <a href="<%= request.getContextPath() %>/saved-events" class="btn btn-secondary btn-sm" style="background:#fff; display:inline-flex; align-items:center; gap:6px;">
                    <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M20.84 4.61a5.5 5.5 0 0 0-7.78 0L12 5.67l-1.06-1.06a5.5 5.5 0 0 0-7.78 7.78l1.06 1.06L12 21.23l7.78-7.78 1.06-1.06a5.5 5.5 0 0 0 0-7.78z"></path></svg>
                    Saved: <strong style="color:var(--danger); margin-left:2px;"><%= saveCount != null ? saveCount : 0 %></strong>
                </a>
            </div>
        <% } %>
    </div>

    <!-- Featured Event Hero (Only show when not heavily filtered) -->
    <% if (featured != null && (curSearch == null || curSearch.isEmpty())) { %>
        <div class="featured-card">
            <div class="featured-content">
                <div class="featured-badge <%= featured.isPastEvent() ? "concluded" : "" %>">
                    <%= featured.isPastEvent() ? "Concluded Event" : "Featured Event" %>
                </div>
                <h2 class="featured-title"><%= featured.getTitle() %></h2>
                
                <div class="featured-meta">
                    <span style="display:inline-flex; align-items:center; gap:5px;">
                        <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><rect x="3" y="4" width="18" height="18" rx="2" ry="2"></rect><line x1="16" y1="2" x2="16" y2="6"></line><line x1="8" y1="2" x2="8" y2="6"></line><line x1="3" y1="10" x2="21" y2="10"></line></svg>
                        <%= featured.getFormattedDate() %> &bull; <%= featured.getStartTime() %>
                    </span>
                    <span style="display:inline-flex; align-items:center; gap:5px;">
                        <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M21 10c0 7-9 13-9 13s-9-6-9-13a9 9 0 0 1 18 0z"></path><circle cx="12" cy="10" r="3"></circle></svg>
                        <%= featured.getVenue() %>
                    </span>
                    <span style="display:inline-flex; align-items:center; gap:5px;">
                        <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M22 10v6M2 10l10-5 10 5-10 5z"></path><path d="M6 12v5c3 3 9 3 12 0v-5"></path></svg>
                        <%= featured.getOrganizerName() %>
                    </span>
                </div>

                <p class="featured-desc">
                    <%= featured.getShortDescription() %>
                </p>

                <div class="featured-actions">
                    <a href="<%= request.getContextPath() %>/event-details?id=<%= featured.getId() %>" class="btn <%= featured.isPastEvent() ? "btn-secondary" : "btn-primary" %>">
                        <%= featured.isPastEvent() ? "View Details (Ended) &rarr;" : "View &amp; Register &rarr;" %>
                    </a>
                    <% if (authUser != null) { %>
                        <button type="button" class="btn btn-secondary btn-save-toggle <%= featured.isUserSaved() ? "saved" : "" %>" data-event-id="<%= featured.getId() %>">
                            <span class="save-icon"><%= featured.isUserSaved() ? "&#9829;" : "&#9825;" %></span>
                            <span class="save-label"><%= featured.isUserSaved() ? "Saved" : "Save" %></span>
                        </button>
                    <% } %>
                </div>
            </div>
            <div class="featured-image-wrapper">
                <img src="<%= request.getContextPath() %>/images/<%= featured.getImage() %>" alt="<%= featured.getTitle() %>" onerror="this.src='<%= request.getContextPath() %>/images/gdg_hacktoberfest.jpg'">
            </div>
        </div>
    <% } %>

    <!-- Search & Filter Controls -->
    <div class="filter-panel">
        <form action="<%= request.getContextPath() %>/dashboard" method="GET" id="searchFilterForm">
            <div class="search-box-row">
                <div class="search-input-wrapper">
                    <span class="search-icon">
                        <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><circle cx="11" cy="11" r="8"></circle><line x1="21" y1="21" x2="16.65" y2="16.65"></line></svg>
                    </span>
                    <input type="text" id="clientSearchInput" name="search" class="form-control search-input" 
                           placeholder="Search events, guest speakers, GDG, AIMSA, hackathons..." 
                           value="<%= curSearch != null ? util.SecurityUtil.escapeHtml(curSearch) : "" %>">
                </div>
                <button type="submit" class="btn btn-primary">Search</button>
                <% if ((curSearch != null && !curSearch.isEmpty()) || (curCat != null && !curCat.isEmpty() && !"All".equals(curCat)) || (curDept != null && !curDept.isEmpty() && !"All".equals(curDept))) { %>
                    <a href="<%= request.getContextPath() %>/dashboard" class="btn btn-secondary">Clear</a>
                <% } %>
            </div>

            <div class="filter-controls-row">
                <div>
                    <select id="clientDeptSelect" name="department" class="form-select" onchange="document.getElementById('searchFilterForm').submit()">
                        <option value="All" <%= (curDept == null || "All".equalsIgnoreCase(curDept)) ? "selected" : "" %>>All Departments</option>
                        <option value="Computer Engineering" <%= "Computer Engineering".equalsIgnoreCase(curDept) ? "selected" : "" %>>Computer Engineering</option>
                        <option value="CSE (AI & ML)" <%= "CSE (AI & ML)".equalsIgnoreCase(curDept) ? "selected" : "" %>>CSE (Artificial Intelligence &amp; Machine Learning)</option>
                        <option value="CSE (Data Science)" <%= "CSE (Data Science)".equalsIgnoreCase(curDept) ? "selected" : "" %>>CSE (Data Science)</option>
                        <option value="CSE (IoT & Cyber Security)" <%= "CSE (IoT & Cyber Security)".equalsIgnoreCase(curDept) ? "selected" : "" %>>CSE (IoT &amp; Cyber Security)</option>
                        <option value="Electronics & Telecom" <%= "Electronics & Telecom".equalsIgnoreCase(curDept) ? "selected" : "" %>>Electronics &amp; Telecommunication (EXTC)</option>
                        <option value="Mechanical Engineering" <%= "Mechanical Engineering".equalsIgnoreCase(curDept) ? "selected" : "" %>>Mechanical Engineering</option>
                        <option value="Electrical Engineering" <%= "Electrical Engineering".equalsIgnoreCase(curDept) ? "selected" : "" %>>Electrical Engineering</option>
                    </select>
                </div>

                <div>
                    <select id="clientYearSelect" name="year" class="form-select" onchange="document.getElementById('searchFilterForm').submit()">
                        <option value="All" <%= (curYear == null || "All".equalsIgnoreCase(curYear)) ? "selected" : "" %>>All Academic Years</option>
                        <option value="FE" <%= "FE".equalsIgnoreCase(curYear) ? "selected" : "" %>>FE (First Year)</option>
                        <option value="SE" <%= "SE".equalsIgnoreCase(curYear) ? "selected" : "" %>>SE (Second Year)</option>
                        <option value="TE" <%= "TE".equalsIgnoreCase(curYear) ? "selected" : "" %>>TE (Third Year)</option>
                        <option value="BE" <%= "BE".equalsIgnoreCase(curYear) ? "selected" : "" %>>BE (Final Year)</option>
                    </select>
                </div>

                <div>
                    <select name="sort" class="form-select" onchange="document.getElementById('searchFilterForm').submit()">
                        <option value="upcoming" <%= ("upcoming".equalsIgnoreCase(curSort) || curSort == null) ? "selected" : "" %>>Sort: Upcoming First</option>
                        <option value="latest" <%= "latest".equalsIgnoreCase(curSort) ? "selected" : "" %>>Sort: Recently Added</option>
                        <option value="deadline" <%= "deadline".equalsIgnoreCase(curSort) ? "selected" : "" %>>Sort: Deadline Approaching</option>
                    </select>
                </div>

                <div style="text-align: right; font-size: 0.85rem; color: var(--text-muted); font-weight: 500;" id="resultsCountBadge">
                    <%= (events != null ? events.size() : 0) %> events found
                </div>
            </div>

            <!-- Category Pills Bar -->
            <div class="category-pill-row">
                <input type="hidden" name="category" id="hiddenCategory" value="<%= curCat != null ? curCat : "All" %>">
                <% 
                    String[] cats = {"All", "Technical", "Competition", "Hackathon", "Workshop", "Seminar", "Cultural"};
                    for (String c : cats) {
                        boolean isActive = (curCat == null && "All".equals(c)) || (curCat != null && curCat.equalsIgnoreCase(c));
                %>
                    <button type="button" class="cat-pill <%= isActive ? "active" : "" %>" 
                            onclick="document.getElementById('hiddenCategory').value='<%= c %>'; document.getElementById('searchFilterForm').submit();">
                        <%= c %>
                    </button>
                <% } %>
            </div>
        </form>
    </div>

    <!-- Event Cards Grid -->
    <div class="events-grid">
        <% if (events != null && !events.isEmpty()) { 
            for (Event e : events) { 
        %>
            <div class="event-card event-card-item" 
                 data-title="<%= util.SecurityUtil.escapeHtml(e.getTitle().toLowerCase()) %>" 
                 data-organizer="<%= util.SecurityUtil.escapeHtml(e.getOrganizerName().toLowerCase()) %>" 
                 data-category="<%= util.SecurityUtil.escapeHtml(e.getCategory().toLowerCase()) %>"
                 data-dept="<%= util.SecurityUtil.escapeHtml(e.getDepartment().toLowerCase()) %>"
                 data-year="<%= util.SecurityUtil.escapeHtml(e.getEligibleYear().toLowerCase()) %>">

                <a href="<%= request.getContextPath() %>/event-details?id=<%= e.getId() %>" class="event-card-media" style="display:block;">
                    <img src="<%= request.getContextPath() %>/images/<%= util.SecurityUtil.escapeHtml(e.getImage()) %>" alt="<%= util.SecurityUtil.escapeHtml(e.getTitle()) %>" onerror="this.src='<%= request.getContextPath() %>/images/default_event.jpg'">
                    <span class="event-type-badge"><%= util.SecurityUtil.escapeHtml(e.getCategory()) %></span>
                    <% if (e.isExternalForm()) { %>
                        <span style="position:absolute; bottom:10px; left:10px; background:rgba(15,23,42,0.85); color:#60a5fa; font-size:0.68rem; font-weight:800; padding:3px 8px; border-radius:6px; backdrop-filter:blur(4px); border:1px solid rgba(96,165,250,0.3); z-index:2;">
                            📋 Google Form
                        </span>
                    <% } else { %>
                        <span style="position:absolute; bottom:10px; left:10px; background:rgba(15,23,42,0.85); color:#4ade80; font-size:0.68rem; font-weight:800; padding:3px 8px; border-radius:6px; backdrop-filter:blur(4px); border:1px solid rgba(74,222,128,0.3); z-index:2;">
                            ⚡ 1-Click Pass
                        </span>
                    <% } %>
                    <% if (e.isPastEvent()) { %>
                        <span class="card-concluded-badge">Past Event</span>
                    <% } %>

                    <div class="card-date-stamp <%= e.isPastEvent() ? "is-concluded" : (e.isToday() ? "is-today" : "") %>">
                        <span class="date-month"><%= e.getShortMonth() %></span>
                        <span class="date-day"><%= e.getDayString() %></span>
                        <% if (e.isPastEvent()) { %>
                            <span class="date-tag-status ended">PAST</span>
                        <% } else if (e.isToday()) { %>
                            <span class="date-tag-status today">TODAY</span>
                        <% } %>
                    </div>

                    <% if (authUser != null) { %>
                        <button type="button" class="save-btn-floating btn-save-toggle <%= e.isUserSaved() ? "saved" : "" %>" 
                                data-event-id="<%= e.getId() %>" title="<%= e.isUserSaved() ? "Remove Bookmark" : "Save Event" %>"
                                onclick="event.preventDefault(); event.stopPropagation();">
                            <span class="save-icon"><%= e.isUserSaved() ? "&#9829;" : "&#9825;" %></span>
                        </button>
                    <% } %>
                </a>

                <div class="event-card-body">
                    <div style="display:flex; justify-content:space-between; align-items:center; gap:6px; margin-bottom:6px;">
                        <span class="event-dept-tag" style="margin-bottom:0;"><%= e.getDepartment() %> &bull; <%= e.getEligibleYear() %></span>
                        <% if (e.isDutyLeaveProvided()) { %>
                            <span style="font-size:0.675rem; font-weight:700; color:#166534; background:#dcfce7; border:1px solid #bbf7d0; padding:1px 6px; border-radius:4px; flex-shrink:0;" title="Attendance Provided">
                                &#127891; Attendance
                            </span>
                        <% } %>
                    </div>
                    <h3 class="event-card-title"><%= e.getTitle() %></h3>
                    <p class="event-card-desc"><%= e.getShortDescription() %></p>

                    <div class="event-meta-list">
                        <div class="event-meta-item">
                            <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" style="flex-shrink:0;"><rect x="3" y="4" width="18" height="18" rx="2" ry="2"></rect><line x1="16" y1="2" x2="16" y2="6"></line><line x1="8" y1="2" x2="8" y2="6"></line><line x1="3" y1="10" x2="21" y2="10"></line></svg>
                            <span><%= e.getFormattedDate() %> &bull; <%= e.getStartTime() %></span>
                        </div>
                        <div class="event-meta-item">
                            <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" style="flex-shrink:0;"><path d="M21 10c0 7-9 13-9 13s-9-6-9-13a9 9 0 0 1 18 0z"></path><circle cx="12" cy="10" r="3"></circle></svg>
                            <span><%= e.getVenue() %></span>
                        </div>
                        <div class="event-meta-item event-organizer-row">
                            <img src="<%= request.getContextPath() %>/images/clubs/<%= e.getClubLogo() %>?v=3.0" alt="<%= e.getOrganizerName() %>" class="club-logo-mini" onerror="this.src='<%= request.getContextPath() %>/images/clubs/ltce.svg'">
                            <span><%= e.getOrganizerName() %></span>
                        </div>
                    </div>

                    <div class="event-card-footer">
                        <% if (e.isUserRegistered()) { %>
                            <span class="seat-status-pill registered">&#10003; Registered</span>
                        <% } else if (e.isPastEvent()) { %>
                            <span class="seat-status-pill concluded">Event Ended</span>
                        <% } else if (e.isRegistrationOpen()) { %>
                            <span class="seat-status-pill open">&#9679; Open</span>
                        <% } else { %>
                            <span class="seat-status-pill full">Closed</span>
                        <% } %>

                        <a href="<%= request.getContextPath() %>/event-details?id=<%= e.getId() %>" class="btn <%= e.isPastEvent() ? "btn-secondary" : "btn-primary" %> btn-sm">
                            <%= e.isPastEvent() ? "Event Details &bull; Ended" : "View Details" %>
                        </a>
                    </div>
                </div>
            </div>
        <%  } 
           } %>
    </div>

    <!-- Server-Side Bounded Pagination Controls -->
    <% if (totalPages > 1) { 
        StringBuilder baseQuery = new StringBuilder();
        if (curSearch != null && !curSearch.isEmpty()) baseQuery.append("&search=").append(java.net.URLEncoder.encode(curSearch, "UTF-8"));
        if (curCat != null && !curCat.isEmpty()) baseQuery.append("&category=").append(java.net.URLEncoder.encode(curCat, "UTF-8"));
        if (curDept != null && !curDept.isEmpty()) baseQuery.append("&department=").append(java.net.URLEncoder.encode(curDept, "UTF-8"));
        if (curYear != null && !curYear.isEmpty()) baseQuery.append("&year=").append(java.net.URLEncoder.encode(curYear, "UTF-8"));
        if (curSort != null && !curSort.isEmpty()) baseQuery.append("&sort=").append(java.net.URLEncoder.encode(curSort, "UTF-8"));
        String pageUrlBase = request.getContextPath() + "/events?" + (baseQuery.length() > 0 ? baseQuery.substring(1) + "&" : "");
    %>
        <div class="pagination-container" style="display:flex; flex-direction:column; align-items:center; gap:8px; margin:2.5rem 0 1.5rem;">
            <div style="display:flex; justify-content:center; align-items:center; gap:6px; flex-wrap:wrap;">
                <% if (currentPage > 1) { %>
                    <a href="<%= pageUrlBase %>page=<%= currentPage - 1 %>" class="btn btn-secondary btn-sm" style="display:inline-flex; align-items:center; gap:4px; font-weight:700;">
                        &larr; Prev
                    </a>
                <% } else { %>
                    <span class="btn btn-secondary btn-sm" style="opacity:0.4; cursor:not-allowed;">&larr; Prev</span>
                <% } %>

                <div style="display:inline-flex; align-items:center; gap:4px;">
                    <% for (int p = 1; p <= totalPages; p++) {
                        if (totalPages <= 7 || p == 1 || p == totalPages || (p >= currentPage - 2 && p <= currentPage + 2)) { %>
                            <a href="<%= pageUrlBase %>page=<%= p %>" 
                               class="btn btn-sm <%= (p == currentPage) ? "btn-primary" : "btn-secondary" %>"
                               style="min-width:36px; padding:6px 10px; font-weight:<%= (p == currentPage ? "800" : "600") %>;">
                                <%= p %>
                            </a>
                        <% } else if (p == 2 || p == totalPages - 1) { %>
                            <span style="color:var(--text-muted); padding:0 3px;">&hellip;</span>
                        <% } 
                    } %>
                </div>

                <% if (currentPage < totalPages) { %>
                    <a href="<%= pageUrlBase %>page=<%= currentPage + 1 %>" class="btn btn-secondary btn-sm" style="display:inline-flex; align-items:center; gap:4px; font-weight:700;">
                        Next &rarr;
                    </a>
                <% } else { %>
                    <span class="btn btn-secondary btn-sm" style="opacity:0.4; cursor:not-allowed;">Next &rarr;</span>
                <% } %>
            </div>
            <div style="font-size:0.8rem; color:var(--text-muted);">
                Showing Page <strong><%= currentPage %></strong> of <strong><%= totalPages %></strong> (<%= totalFound %> total campus opportunities)
            </div>
        </div>
    <% } %>

    <!-- Empty State -->
    <div id="noResultsMsg" style="display: <%= (events == null || events.isEmpty()) ? "block" : "none" %>; text-align: center; padding: 4rem 1rem; background: var(--bg-surface); border: 1px dashed var(--border-color); border-radius: var(--radius-md); margin-top: 1.5rem;">
        <div style="font-size: 2.5rem; margin-bottom: 0.5rem;">&#128269;</div>
        <h3 style="font-size: 1.25rem; font-weight: 700;">No matching events found</h3>
        <p style="color: var(--text-muted); font-size: 0.9rem; margin-top: 4px;">
            Try clearing filters or checking other departments or categories.
        </p>
        <a href="<%= request.getContextPath() %>/dashboard" class="btn btn-outline btn-sm" style="margin-top: 1rem;">View All Events</a>
    </div>

</div>

<jsp:include page="includes/footer.jsp" />
