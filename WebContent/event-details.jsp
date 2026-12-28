<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="model.Event" %>
<%@ page import="model.User" %>
<%
    Event event = (Event) request.getAttribute("event");
    User authUser = (session != null) ? (User) session.getAttribute("currentUser") : null;
    request.setAttribute("pageTitle", event != null ? event.getTitle() : "Event Details");

    String status = request.getParameter("status");
%>
<jsp:include page="includes/header.jsp" />

<div class="container" style="padding-top: 1.5rem; padding-bottom: 3.5rem;">

    <!-- Breadcrumb & Back Link -->
    <div style="margin-bottom: 1.5rem; display: flex; align-items: center; justify-content: space-between;">
        <a href="<%= request.getContextPath() %>/dashboard" style="display:inline-flex; align-items:center; gap:6px; font-weight:600; font-size:0.9rem;">
            &larr; Back to Events Discovery
        </a>
        <div style="font-size:0.85rem; color:var(--text-muted);">
            CampusConnect &bull; <%= util.SecurityUtil.escapeHtml(event.getDepartment()) %>
        </div>
    </div>

    <!-- Notification Feedback Alerts -->
    <% if ("registered_success".equals(status)) { %>
        <div class="alert alert-success">
            <span>&#10003;</span>
            <div>
                <strong>Registration Confirmed!</strong> You have successfully registered for <%= util.SecurityUtil.escapeHtml(event.getTitle()) %>. You can view your confirmation under <a href="<%= request.getContextPath() %>/my-registrations" style="text-decoration:underline; font-weight:700;">My Registrations</a>.
            </div>
        </div>
    <% } else if ("already_registered".equals(status)) { %>
        <div class="alert alert-info">
            <span>&#8505;</span>
            <div>You are already registered for this event. Your registration is confirmed!</div>
        </div>
    <% } else if ("event_full".equals(status)) { %>
        <div class="alert alert-warning">
            <span>&#9888;</span>
            <div>Registration is currently full or closed for this opportunity.</div>
        </div>
    <% } else if ("cancelled".equals(status)) { %>
        <div class="alert alert-info">
            <span>&#8505;</span>
            <div>Your registration has been cancelled.</div>
        </div>
    <% } %>

    <!-- Main Two-Column Layout -->
    <div class="details-layout">

        <!-- Left Column: Content, Banner, Agenda -->
        <div class="details-main">
            <!-- Event Banner with Clickable Full Poster Trigger -->
            <div class="details-banner-wrapper" onclick="openPosterModal()" title="Click to view full uncropped event poster">
                <img class="details-banner" src="<%= request.getContextPath() %>/images/<%= util.SecurityUtil.escapeHtml(event.getImage()) %>" alt="<%= util.SecurityUtil.escapeHtml(event.getTitle()) %>" onerror="this.src='<%= request.getContextPath() %>/images/default_event.jpg'">
                <% if (event.isPastEvent()) { %>
                    <span class="card-concluded-badge" style="font-size:0.75rem; padding:4px 10px; top:14px; left:14px;">Past Event</span>
                <% } %>
                <div class="banner-expand-overlay">
                    <span class="banner-expand-badge">
                        <span>&#128269;</span> Click to View Full Poster
                    </span>
                </div>
            </div>

            <!-- Action Strip for Quick Poster Access -->
            <div class="details-poster-action-bar">
                <button type="button" class="btn-view-full-poster" onclick="openPosterModal()">
                    <span>&#128269;</span> View Complete Official Poster (Full Size)
                </button>
                <a href="<%= request.getContextPath() %>/images/<%= util.SecurityUtil.escapeHtml(event.getImage()) %>" target="_blank" class="link-open-original" download title="Download full poster image">
                    &#128190; Download Poster
                </a>
            </div>

            <div style="display: flex; gap: 8px; flex-wrap: wrap; margin-bottom: 1rem;">
                <span class="cat-pill active"><%= util.SecurityUtil.escapeHtml(event.getCategory()) %></span>
                <span class="cat-pill" style="cursor:default;"><%= util.SecurityUtil.escapeHtml(event.getDepartment()) %></span>
                <span class="cat-pill" style="cursor:default;">Eligible: <%= util.SecurityUtil.escapeHtml(event.getEligibleYear()) %></span>
            </div>

            <% if (event.isPastEvent()) { %>
                <div style="background:#f8fafc; border:1px solid #e2e8f0; border-radius:var(--radius-sm); padding:0.85rem 1.15rem; margin-bottom:1.25rem; display:flex; align-items:center; gap:12px;">
                    <span style="font-size:1.35rem;">&#128197;</span>
                    <div>
                        <strong style="color:#334155; font-size:0.9rem;">This event has ended.</strong>
                        <p style="margin:2px 0 0; font-size:0.825rem; color:#64748b;">Event was completed on <%= event.getFormattedDate() %>. Registrations are closed.</p>
                    </div>
                </div>
            <% } %>

            <h1 class="details-title"><%= util.SecurityUtil.escapeHtml(event.getTitle()) %></h1>

            <!-- Quick Info Strip -->
            <div class="details-quick-strip">
                <div class="strip-item">
                    <div class="strip-label">&#128197; Date</div>
                    <div class="strip-val"><%= event.getFormattedDate() %></div>
                </div>
                <div class="strip-item">
                    <div class="strip-label">&#9200; Time</div>
                    <div class="strip-val"><%= event.getStartTime() %> - <%= event.getEndTime() %></div>
                </div>
                <div class="strip-item">
                    <div class="strip-label">&#128205; Venue</div>
                    <div class="strip-val"><%= util.SecurityUtil.escapeHtml(event.getVenue()) %></div>
                </div>
                <div class="strip-item">
                    <div class="strip-label">&#127979; Organized By</div>
                    <div class="strip-val" style="color:var(--primary); font-weight:700;"><%= util.SecurityUtil.escapeHtml(event.getOrganizerName()) %></div>
                </div>
            </div>

            <!-- Attendance Policy Banner -->
            <% if (event.hasAttendance()) { %>
                <div class="attendance-notice-box" style="background:<%= event.isDutyLeaveProvided() ? "#f0fdf4" : "#f8fafc" %>; border:1px solid <%= event.isDutyLeaveProvided() ? "#bbf7d0" : "#e2e8f0" %>; border-radius:var(--radius-sm); padding:1rem 1.25rem; margin-bottom:1.5rem; display:flex; align-items:flex-start; gap:12px;">
                    <span style="font-size:1.4rem; line-height:1;"><%= event.isDutyLeaveProvided() ? "&#127891;" : "&#8505;" %></span>
                    <div>
                        <div style="font-weight:700; color:<%= event.isDutyLeaveProvided() ? "#166534" : "#475569" %>; font-size:0.95rem;">
                            Attendance Status: <%= event.isDutyLeaveProvided() ? "Official College Attendance Eligible" : "Attendance Not Applicable" %>
                        </div>
                        <p style="margin:3px 0 0; font-size:0.825rem; color:<%= event.isDutyLeaveProvided() ? "#15803d" : "#64748b" %>; line-height:1.4;">
                            <% if (event.isDutyLeaveProvided()) { %>
                                Official event attendance records are compiled and submitted to respective departments directly by the organizing club's documentation team.
                            <% } else { %>
                                College attendance is not applicable for this activity (held outside academic hours or optional participation).
                            <% } %>
                        </p>
                    </div>
                </div>
            <% } %>

            <!-- About Event Section -->
            <div class="details-section">
                <h3>About This Opportunity</h3>
                <div style="white-space: pre-line; line-height: 1.7; color: var(--text-secondary); font-size: 0.95rem;">
                    <%
                        String rawDesc = (event.getDescription() != null) ? event.getDescription() : "";
                        rawDesc = rawDesc.replace("\\r\\n", "\n").replace("\\n", "\n").replace("\\r", "");
                        String safeDesc = util.SecurityUtil.escapeHtml(rawDesc);
                        String linkedDesc = safeDesc.replaceAll("(?i)(https?://[^\\s&<\\\\\r\n]+)", "<a href=\"$1\" target=\"_blank\" rel=\"noopener noreferrer\" style=\"color:var(--ltce-blue-light); font-weight:700; text-decoration:underline;\">$1 &nearr;</a>");
                    %>
                    <%= linkedDesc %>
                </div>
            </div>

            <!-- Perks & Rewards (GDG Passes, T-Shirts, Prizes, Certs) -->
            <% if (event.hasBenefits()) { %>
                <div class="details-section perks-rewards-card" style="background:#f8fafc; border:1px solid #e2e8f0; border-radius:var(--radius-sm); padding:1.25rem; margin-bottom:1.5rem;">
                    <div style="display:flex; align-items:center; gap:8px; margin-bottom:0.75rem;">
                        <span style="font-size:1.25rem;">&#127873;</span>
                        <h3 style="margin:0; font-size:1.05rem; color:var(--ltce-navy); font-weight:800;">Perks, Goodies &amp; Rewards</h3>
                    </div>
                    <div style="display:flex; flex-wrap:wrap; gap:8px; margin-top:8px;">
                        <% 
                            String[] perkList = event.getBenefits().split("[,;•|\\n]+");
                            for (String perk : perkList) {
                                String pTrim = perk.trim();
                                if (!pTrim.isEmpty()) {
                        %>
                            <span class="perk-tag-item" style="background:#ffffff; border:1px solid #cbd5e1; color:var(--primary); font-weight:700; font-size:0.835rem; padding:6px 12px; border-radius:6px; display:inline-flex; align-items:center; gap:6px; box-shadow:0 1px 2px rgba(0,0,0,0.03);">
                                <span style="color:#f59e0b;">&#9733;</span> <%= util.SecurityUtil.escapeHtml(pTrim) %>
                            </span>
                        <% 
                                }
                            } 
                        %>
                    </div>
                </div>
            <% } %>

            <!-- Eligibility & Rules -->
            <div class="details-section">
                <h3>Eligibility & Guidelines</h3>
                <p>
                    <strong>Who can participate:</strong> <%= event.getEligibility() != null ? util.SecurityUtil.escapeHtml(event.getEligibility()) : "Open to all students" %><br>
                    <strong>Eligible Branches:</strong> <%= util.SecurityUtil.escapeHtml(event.getDepartment()) %><br>
                    <strong>Eligible Academic Years:</strong> <%= util.SecurityUtil.escapeHtml(event.getEligibleYear()) %><br>
                    <strong>Last Date to Register:</strong> <%= event.getFormattedDeadline() %>
                </p>
            </div>

            <!-- Share with Classmates & WhatsApp Broadcast -->
            <div style="background:var(--bg-alt); border:1px solid var(--border-color); border-radius:var(--radius-sm); padding:1.25rem; display:flex; justify-content:space-between; align-items:center; flex-wrap:wrap; gap:1rem;">
                <div>
                    <h4 style="font-size:0.95rem; font-weight:700; display:flex; align-items:center; gap:6px;">
                        <svg width="18" height="18" viewBox="0 0 24 24" fill="#25D366"><path d="M17.472 14.382c-.297-.149-1.758-.867-2.03-.967-.273-.099-.471-.148-.67.15-.197.297-.767.966-.94 1.164-.173.199-.347.223-.644.075-.297-.15-1.255-.463-2.39-1.475-.883-.788-1.48-1.761-1.653-2.059-.173-.297-.018-.458.13-.606.134-.133.298-.347.446-.52.149-.174.198-.298.298-.497.099-.198.05-.371-.025-.52-.075-.149-.669-1.612-.916-2.207-.242-.579-.487-.5-.669-.51-.173-.008-.371-.01-.57-.01-.198 0-.52.074-.792.372-.272.297-1.04 1.016-1.04 2.479 0 1.462 1.065 2.875 1.213 3.074.149.198 2.096 3.2 5.077 4.487.709.306 1.262.489 1.694.625.712.227 1.36.195 1.871.118.571-.085 1.758-.719 2.006-1.413.248-.694.248-1.289.173-1.413-.074-.124-.272-.198-.57-.347m-5.421 7.403h-.004a9.87 9.87 0 01-5.031-1.378l-.361-.214-3.741.982.998-3.648-.235-.374a9.86 9.86 0 01-1.51-5.26c.001-5.45 4.436-9.884 9.888-9.884 2.64 0 5.122 1.03 6.988 2.898a9.825 9.825 0 012.893 6.994c-.003 5.45-4.437 9.884-9.885 9.884m8.413-18.297A11.815 11.815 0 0012.05 0C5.495 0 .16 5.335.157 11.892c0 2.096.547 4.142 1.588 5.945L.057 24l6.305-1.654a11.882 11.882 0 005.683 1.448h.005c6.554 0 11.89-5.335 11.893-11.893a11.821 11.821 0 00-3.48-8.413z"/></svg>
                        <span>WhatsApp Event Broadcast Circular</span>
                    </h4>
                    <p style="font-size:0.8125rem; color:var(--text-muted); margin-top:2px;">
                        Forward official circular formatted with complete details, timings, and flyer attachment prompt.
                    </p>
                </div>
                <div style="display:flex; gap:8px; flex-wrap:wrap;">
                    <button type="button" class="btn btn-sm" onclick="openWhatsAppBroadcastModal()" style="background:#25D366; color:#fff; font-weight:700; display:inline-flex; align-items:center; gap:6px; box-shadow:0 2px 6px rgba(37,211,102,0.25);">
                        <svg width="15" height="15" viewBox="0 0 24 24" fill="#ffffff" style="flex-shrink:0;"><path d="M12.031 6.172c-3.181 0-5.767 2.586-5.768 5.766-.001 1.298.38 2.27 1.019 3.287l-.582 2.128 2.182-.573c.978.58 1.911.928 3.145.929 3.178 0 5.767-2.587 5.768-5.766.001-3.187-2.575-5.77-5.764-5.771zm3.392 8.244c-.144.405-.837.774-1.17.824-.312.045-.698.077-2.036-.477-1.713-.709-2.825-2.457-2.91-2.57-.086-.114-.689-.917-.689-1.748 0-.832.433-1.242.588-1.401.155-.16.339-.199.452-.199.113 0 .226.001.325.006.103.005.241-.039.377.288.144.348.491 1.202.535 1.29.043.088.072.19.014.305-.058.114-.087.185-.174.286-.087.102-.183.228-.261.306-.088.088-.18.183-.077.36.103.177.458.756.983 1.224.676.602 1.246.789 1.423.876.177.088.281.077.386-.044.105-.121.452-.527.573-.708.12-.18.241-.151.405-.091.164.061 1.042.491 1.221.58.179.088.298.133.342.207.044.075.044.433-.1 1.008z"/><path fill-rule="evenodd" clip-rule="evenodd" d="M12 2C6.477 2 2 6.477 2 12c0 1.89.525 3.66 1.438 5.168L2 22l4.975-1.396A9.956 9.956 0 0 0 12 22c5.523 0 10-4.477 10-10S17.523 2 12 2zm0 18.2c-1.637 0-3.153-.497-4.42-1.353l-.317-.215-3.048.855.856-2.973-.232-.338C3.896 14.86 3.4 13.483 3.4 12 3.4 7.258 7.258 3.4 12 3.4c4.742 0 8.6 3.858 8.6 8.6 0 4.742-3.858 8.6-8.6 8.6z"/></svg> <span>WhatsApp Broadcast</span>
                    </button>
                    <button type="button" id="btnCopyLink" class="btn btn-secondary btn-sm" style="font-weight:600;">Copy Link</button>
                </div>
            </div>
        </div>

        <!-- Right Column: Registration Card & Organizer Details -->
        <div class="registration-sidebar-card">
            <h3 style="font-size:1.2rem; font-weight:700; margin-bottom:1rem;">Event Registration</h3>

            <div style="margin-bottom:1.25rem;">
                <div style="font-size:0.8125rem; color:var(--text-muted);">Registration Status</div>
                <div style="margin-top:4px;">
                    <% if (event.isUserRegistered()) { %>
                        <span class="seat-status-pill registered" style="font-size:0.9rem; padding:6px 12px; display:inline-block;">
                            &#10003; You Are Registered
                        </span>
                    <% } else if (event.isPastEvent()) { %>
                        <span class="seat-status-pill concluded" style="font-size:0.9rem; padding:6px 12px; display:inline-block; background:#f1f5f9; color:#64748b; border:1px solid #cbd5e1;">
                            &#9679; Event Concluded
                        </span>
                    <% } else if (event.isRegistrationOpen()) { %>
                        <span class="seat-status-pill open" style="font-size:0.9rem; padding:6px 12px; display:inline-block;">
                            &#10004; Open for Registration
                        </span>
                    <% } else { %>
                        <span class="seat-status-pill full" style="font-size:0.9rem; padding:6px 12px; display:inline-block;">
                            Registration Closed
                        </span>
                    <% } %>
                </div>
            </div>

            <div style="font-size:0.85rem; color:var(--text-muted); margin-bottom:1.5rem; line-height:1.5;">
                <div><strong>Deadline:</strong> <%= event.getFormattedDeadline() %></div>
                <div><strong>Registration Fee:</strong> <span style="color:var(--success); font-weight:700;">FREE (Sponsored)</span></div>
                <% if (event.hasAttendance()) { %>
                    <div><strong>Attendance:</strong> <span style="color:<%= event.isDutyLeaveProvided() ? "var(--success)" : "var(--text-muted)" %>; font-weight:700;"><%= event.isDutyLeaveProvided() ? "Provided" : "Not Provided" %></span></div>
                <% } %>
                <% if (event.hasBenefits()) { %>
                    <div><strong>Awards &amp; Benefits:</strong> <span style="color:var(--primary); font-weight:700;"><%= util.SecurityUtil.escapeHtml(event.getBenefits()) %></span></div>
                <% } %>
            </div>

            <!-- Action Buttons -->
            <% if (event.isExternalForm()) { %>
                <!-- OPTION B: External Google Form Registration Mode -->
                <div style="background:#f0f9ff; border:1px solid #bae6fd; border-radius:var(--radius-sm); padding:1.25rem; margin-bottom:1rem; text-align:center;">
                    <div style="display:inline-flex; align-items:center; gap:6px; background:#e0f2fe; color:#0369a1; font-size:0.75rem; font-weight:800; text-transform:uppercase; padding:3px 10px; border-radius:20px; margin-bottom:0.75rem; letter-spacing:0.04em;">
                        <span>&#128221;</span> External Registration Form
                    </div>
                    <h4 style="font-size:0.95rem; font-weight:800; color:#0c4a6e; margin-bottom:0.5rem;">Organizer Google Form</h4>
                    <p style="font-size:0.8rem; color:#0284c7; line-height:1.5; margin-bottom:1rem;">
                        This event requires specialized survey details or project documents submitted directly on Google Forms.
                    </p>
                    <% if (authUser == null) { %>
                        <a href="<%= request.getContextPath() %>/login?redirect=<%= request.getContextPath() %>/event-details?id=<%= event.getId() %>" class="btn btn-primary btn-full btn-lg" style="background:#1a73e8; border-color:#1a73e8; display:inline-flex; align-items:center; justify-content:center; gap:8px; font-weight:800;">
                            <span>&#128221;</span> Login to Register via Google Form &nearr;
                        </a>
                        <div style="font-size:0.725rem; color:var(--text-muted); margin-top:8px;">
                            Login records your attendance entry in CampusConnect for verified college attendance
                        </div>
                    <% } else if (event.isUserRegistered()) { %>
                        <div style="background:#dcfce7; border:1px solid #86efac; border-radius:8px; padding:0.65rem 0.85rem; margin-bottom:0.75rem; color:#166534; font-size:0.825rem; font-weight:700; display:flex; align-items:center; justify-content:center; gap:6px;">
                            <span>&#10003;</span> You are recorded as registered in CampusConnect!
                        </div>
                        <a href="<%= util.SecurityUtil.escapeHtml(event.getExternalFormUrl()) %>" target="_blank" rel="noopener noreferrer" class="btn btn-outline btn-full" style="color:#1a73e8; border-color:#1a73e8; display:inline-flex; align-items:center; justify-content:center; gap:8px; font-weight:700; margin-bottom:0.5rem;">
                            <span>&#128221;</span> Re-open Google Form &nearr;
                        </a>
                        <a href="<%= request.getContextPath() %>/my-registrations" class="btn btn-secondary btn-full btn-sm" style="font-size:0.8rem;">
                            View My Pass &rarr;
                        </a>
                    <% } else { %>
                        <form action="<%= request.getContextPath() %>/register-event" method="POST" target="_blank" style="margin:0;" onsubmit="setTimeout(function(){ window.location.reload(); }, 1200);">
                            <input type="hidden" name="csrfToken" value="<%= util.SecurityUtil.getOrCreateCsrfToken(session) %>">
                            <input type="hidden" name="eventId" value="<%= event.getId() %>">
                            <button type="submit" class="btn btn-primary btn-full btn-lg" style="background:#1a73e8; border-color:#1a73e8; display:inline-flex; align-items:center; justify-content:center; gap:8px; font-weight:800; width:100%; cursor:pointer;">
                                <span>&#128221;</span> Register via Google Form &nearr;
                            </button>
                        </form>
                        <div style="font-size:0.725rem; color:var(--text-muted); margin-top:8px;">
                            &#10003; Saves your student attendance pass in CampusConnect and opens official Google Form
                        </div>
                    <% } %>
                </div>

            <% } else { %>
                <!-- OPTION A: CampusConnect Institutional Event Pass & Ticket Mode -->
                <% if (authUser == null) { %>
                    <% if (event.isPastEvent()) { %>
                        <button type="button" class="btn btn-secondary btn-full btn-lg" disabled style="opacity:0.65; cursor:not-allowed; border-radius:10px;">
                            Registration Closed (Event Concluded)
                        </button>
                    <% } else { %>
                        <div style="background:#f8fafc; border:1px solid #e2e8f0; border-radius:12px; padding:1.25rem; margin-bottom:1rem;">
                            <div style="display:flex; justify-content:space-between; align-items:center; margin-bottom:10px;">
                                <span style="font-size:0.75rem; font-weight:800; text-transform:uppercase; color:#64748b; letter-spacing:0.05em;">Student Enrollment</span>
                                <span style="font-size:0.75rem; font-weight:700; color:#059669; background:#ecfdf5; border:1px solid #a7f3d0; padding:2px 8px; border-radius:999px;">
                                    &#10003; Open for Passes
                                </span>
                            </div>
                            <div style="font-size:0.8rem; color:#475569; margin-bottom:12px; line-height:1.45;">
                                Sign in with your verified student account to claim your entry pass and check attendance eligibility.
                            </div>
                            <a href="<%= request.getContextPath() %>/login?redirect=<%= request.getContextPath() %>/event-details?id=<%= event.getId() %>" class="btn btn-primary btn-full btn-lg" style="display:flex; align-items:center; justify-content:center; gap:8px; font-weight:700; padding:12px 18px; border-radius:10px; box-shadow:0 4px 14px rgba(37,99,235,0.25);">
                                <svg width="17" height="17" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M15 3h4a2 2 0 0 1 2 2v14a2 2 0 0 1-2 2h-4"></path><polyline points="10 17 15 12 10 7"></polyline><line x1="15" y1="12" x2="3" y2="12"></line></svg>
                                <span>Sign In to Claim Student Pass</span>
                            </a>
                        </div>
                    <% } %>
                <% } else if (event.isUserRegistered()) { %>
                    <div style="background:#f0fdf4; border:1.5px solid #86efac; border-radius:12px; padding:1.25rem; text-align:center; margin-bottom:1rem; box-shadow:0 4px 14px rgba(16,185,129,0.08);">
                        <div style="display:inline-flex; align-items:center; justify-content:center; width:36px; height:36px; border-radius:50%; background:#dcfce7; color:#15803d; margin-bottom:8px;">
                            <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5"><polyline points="20 6 9 17 4 12"></polyline></svg>
                        </div>
                        <div style="color:#15803d; font-weight:800; font-size:1.05rem;">
                            Registration Confirmed
                        </div>
                        <div style="font-size:0.8rem; color:#475569; margin-top:4px;">
                            Pass issued to <strong><%= util.SecurityUtil.escapeHtml(authUser.getName()) %></strong> &bull; Attendance Status: Handled by Club Documentation Team
                        </div>
                        <a href="<%= request.getContextPath() %>/my-registrations" class="btn btn-secondary btn-sm" style="margin-top:10px; display:inline-flex; align-items:center; gap:6px; font-weight:700; border-radius:8px; padding:6px 14px; background:#fff; border-color:#86efac; color:#15803d;">
                            <span>View Digital Pass</span>
                            <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><line x1="5" y1="12" x2="19" y2="12"></line><polyline points="12 5 19 12 12 19"></polyline></svg>
                        </a>
                        <%
                            model.Registration userReg = (model.Registration) request.getAttribute("userRegistration");
                            Boolean fbSubmittedObj = (Boolean) request.getAttribute("feedbackSubmitted");
                            boolean fbSubmitted = (fbSubmittedObj != null && fbSubmittedObj);
                            boolean evCompleted = event.isPastEvent() || "Completed".equalsIgnoreCase(event.getStatus());
                            if (evCompleted && userReg != null && userReg.isAttended()) {
                        %>
                            <div style="margin-top:12px; padding-top:12px; border-top:1px dashed #86efac;">
                                <% if (!fbSubmitted) { %>
                                    <div style="font-size:0.78rem; color:#92400e; font-weight:700; margin-bottom:8px;">
                                        Submit mandatory feedback to unlock your certificate
                                    </div>
                                    <a href="<%= request.getContextPath() %>/my-registrations" class="btn btn-primary btn-sm" style="background:#d97706; border-color:#d97706; font-weight:700; border-radius:6px;">
                                        Fill Feedback &amp; Unlock Certificate &rarr;
                                    </a>
                                <% } else if (event.hasCertificateDriveUrl()) { %>
                                    <a href="<%= request.getContextPath() %>/certificate?eventId=<%= event.getId() %>" target="_blank" rel="noopener noreferrer" class="btn btn-primary btn-sm" style="background:#15803d; border-color:#15803d; font-weight:700; border-radius:6px;">
                                        Download Certificate (Google Drive) &nearr;
                                    </a>
                                <% } else { %>
                                    <div style="font-size:0.78rem; color:#15803d; font-weight:700;">
                                        &#10003; Feedback submitted! Certificate Drive link will appear here once published.
                                    </div>
                                <% } %>
                            </div>
                        <% } %>
                    </div>

                    <% if (!event.isPastEvent()) { %>
                        <form action="<%= request.getContextPath() %>/cancel-registration" method="POST" onsubmit="return confirm('Are you sure you want to cancel your event registration?');" style="margin-top:4px;">
                            <input type="hidden" name="csrfToken" value="<%= util.SecurityUtil.getOrCreateCsrfToken(session) %>">
                            <input type="hidden" name="eventId" value="<%= event.getId() %>">
                            <button type="submit" class="btn btn-outline btn-full btn-sm" style="color:#dc2626; border-color:#fecaca; background:#fff; border-radius:8px; font-weight:600; font-size:0.8rem;">
                                Cancel Registration
                            </button>
                        </form>
                    <% } %>
                <% } else if (event.isPastEvent()) { %>
                    <button type="button" class="btn btn-secondary btn-full btn-lg" disabled style="opacity:0.65; cursor:not-allowed; border-radius:10px;">
                        Registration Closed (Event Concluded)
                    </button>
                <% } else if (event.isRegistrationOpen()) { %>
                    <div style="background:#f8fafc; border:1px solid #e2e8f0; border-radius:14px; padding:1.25rem; margin-bottom:1rem;">
                        <!-- Student Identity Badge -->
                        <div style="display:flex; align-items:center; gap:10px; background:#ffffff; border:1px solid #e2e8f0; border-radius:10px; padding:9px 12px; margin-bottom:12px;">
                            <div style="width:34px; height:34px; border-radius:50%; background:#eff6ff; color:#2563eb; font-weight:700; font-size:0.85rem; display:flex; align-items:center; justify-content:center; flex-shrink:0;">
                                <%= (authUser.getName() != null && authUser.getName().length() > 0) ? authUser.getName().substring(0, 1).toUpperCase() : "S" %>
                            </div>
                            <div style="line-height:1.3; overflow:hidden; flex:1;">
                                <div style="font-size:0.85rem; font-weight:700; color:var(--ltce-navy); white-space:nowrap; text-overflow:ellipsis; overflow:hidden;">
                                    <%= util.SecurityUtil.escapeHtml(authUser.getName()) %>
                                </div>
                                <div style="font-size:0.75rem; color:#64748b; white-space:nowrap; text-overflow:ellipsis; overflow:hidden;">
                                    <%= util.SecurityUtil.escapeHtml(authUser.getEmail()) %>
                                </div>
                            </div>
                            <span style="font-size:0.7rem; font-weight:700; color:#059669; background:#ecfdf5; border:1px solid #a7f3d0; padding:2px 7px; border-radius:6px; flex-shrink:0;">
                                Verified
                            </span>
                        </div>

                        <!-- Attendance Eligibility -->
                        <div style="display:flex; align-items:center; gap:6px; font-size:0.75rem; color:#059669; font-weight:700; margin-bottom:12px;">
                            <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5"><polyline points="20 6 9 17 4 12"></polyline></svg>
                            <span><%= event.isDutyLeaveProvided() ? "Official Attendance Provided: Verified by Faculty &amp; Club Team" : "Attendance not provided for this activity" %></span>
                        </div>

                        <form action="<%= request.getContextPath() %>/register-event" method="POST" onsubmit="var b=document.getElementById('btnOneClickReg'); if(b){b.disabled=true; b.innerHTML='<span>Generating Pass...</span>';} return true;">
                            <input type="hidden" name="csrfToken" value="<%= util.SecurityUtil.getOrCreateCsrfToken(session) %>">
                            <input type="hidden" name="eventId" value="<%= event.getId() %>">
                            <button type="submit" id="btnOneClickReg" class="btn btn-primary btn-full btn-lg" style="display:flex; align-items:center; justify-content:center; gap:9px; font-weight:700; padding:12px 20px; font-size:0.975rem; border-radius:10px; box-shadow:0 4px 14px rgba(37,99,235,0.25);">
                                <svg width="17" height="17" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M15 5v2m0 4v2m0 4v2M5 5a2 2 0 00-2 2v3a2 2 0 110 4v3a2 2 0 002 2h14a2 2 0 002-2v-3a2 2 0 110-4V7a2 2 0 00-2-2H5z"></path></svg>
                                <span>Confirm Registration &amp; Claim Pass</span>
                            </button>
                        </form>
                    </div>
                <% } else { %>
                    <button type="button" class="btn btn-secondary btn-full btn-lg" disabled style="opacity:0.6; cursor:not-allowed; border-radius:10px;">
                        Registration Closed
                    </button>
                <% } %>
            <% } %>

            <!-- Save / Bookmark Button -->
            <% if (authUser != null) { %>
                <div style="margin-top: 0.75rem;">
                    <button type="button" class="btn btn-secondary btn-full btn-sm btn-save-toggle <%= event.isUserSaved() ? "saved" : "" %>" data-event-id="<%= event.getId() %>">
                        <span class="save-icon"><%= event.isUserSaved() ? "&#9829;" : "&#9825;" %></span>
                        <span class="save-label"><%= event.isUserSaved() ? "Saved in Bookmarks" : "Save Event for Later" %></span>
                    </button>
                </div>
            <% } %>

            <!-- Organizer Contact Box -->
            <div class="sidebar-organizer-box">
                <div class="organizer-avatar-title" style="display:flex; align-items:center; gap:12px;">
                    <img src="<%= request.getContextPath() %>/images/clubs/<%= util.SecurityUtil.escapeHtml(event.getClubLogo()) %>?v=3.0" alt="<%= util.SecurityUtil.escapeHtml(event.getOrganizerName()) %> logo" style="width:42px; height:42px; border-radius:8px; object-fit:contain; background:#ffffff; box-shadow:0 1px 3px rgba(0,0,0,0.1); padding:2px;" onerror="this.src='<%= request.getContextPath() %>/images/clubs/ltce.svg'">
                    <div>
                        <div style="font-size:0.75rem; text-transform:uppercase; color:var(--text-muted); font-weight:600;">Organized By</div>
                        <div style="font-size:0.95rem; font-weight:700; color:var(--secondary);"><%= util.SecurityUtil.escapeHtml(event.getOrganizerName()) %></div>
                    </div>
                </div>
                <div style="font-size:0.825rem; color:var(--text-muted); margin-top:8px; line-height:1.4;">
                    <div><strong>Department:</strong> <%= util.SecurityUtil.escapeHtml(event.getDepartment()) %></div>
                    <div><strong>Contact:</strong> <%= util.SecurityUtil.escapeHtml(event.getOrganizerContact()) %></div>
                </div>
            </div>

            <!-- College Trust Badge -->
            <div style="margin-top: 1.5rem; padding-top: 1rem; border-top: 1px dashed var(--border-color); font-size: 0.75rem; color: var(--text-muted); display:flex; align-items:center; gap:6px;">
                <span>&#128737;</span>
                <span>Verified academic event at Lokmanya Tilak College of Engineering</span>
            </div>
        </div>

    </div>

    <!-- ==============================================
         Mobile Sticky Registration CTA Bar (App-like thumb action for Android & iOS)
         ============================================== -->
    <div class="mobile-sticky-action-bar" id="mobileStickyActionBar">
        <div class="mobile-sticky-inner">
            <div class="mobile-sticky-info">
                <span class="mobile-sticky-price"><%= event.isPastEvent() ? "Event Ended" : "FREE ENTRY" %></span>
                <span class="mobile-sticky-deadline">&#128197; <%= event.getFormattedDate() %></span>
            </div>
            <div class="mobile-sticky-cta">
                <% if (event.isExternalForm()) { %>
                    <% if (authUser == null) { %>
                        <a href="<%= request.getContextPath() %>/login?redirect=<%= request.getContextPath() %>/event-details?id=<%= event.getId() %>" class="btn btn-primary btn-sm" style="background:#1a73e8; border-color:#1a73e8; font-weight:800; padding:9px 16px;">
                            Login &nearr;
                        </a>
                    <% } else if (event.isUserRegistered()) { %>
                        <a href="<%= request.getContextPath() %>/my-registrations" class="btn btn-secondary btn-sm" style="background:#dcfce7; color:#166534; border-color:#bbf7d0; font-weight:700;">
                            &#10003; Pass &rarr;
                        </a>
                    <% } else { %>
                        <form action="<%= request.getContextPath() %>/register-event" method="POST" target="_blank" style="margin:0; display:inline;" onsubmit="setTimeout(function(){ window.location.reload(); }, 1200);">
                            <input type="hidden" name="csrfToken" value="<%= util.SecurityUtil.getOrCreateCsrfToken(session) %>">
                            <input type="hidden" name="eventId" value="<%= event.getId() %>">
                            <button type="submit" class="btn btn-primary btn-sm" style="background:#1a73e8; border-color:#1a73e8; font-weight:800; padding:9px 16px; border:none; cursor:pointer;">
                                Google Form &nearr;
                            </button>
                        </form>
                    <% } %>
                <% } else if (authUser == null) { %>
                    <% if (event.isPastEvent()) { %>
                        <button type="button" class="btn btn-secondary btn-sm" disabled style="opacity:0.65;">Concluded</button>
                    <% } else { %>
                        <a href="<%= request.getContextPath() %>/login?redirect=<%= request.getContextPath() %>/event-details?id=<%= event.getId() %>" class="btn btn-primary btn-sm" style="font-weight:700;">
                            Login to Register &rarr;
                        </a>
                    <% } %>
                <% } else if (event.isUserRegistered()) { %>
                    <a href="<%= request.getContextPath() %>/my-registrations" class="btn btn-secondary btn-sm" style="background:#dcfce7; color:#166534; border-color:#bbf7d0; font-weight:700;">
                        &#10003; View Pass &rarr;
                    </a>
                <% } else if (event.isPastEvent()) { %>
                    <button type="button" class="btn btn-secondary btn-sm" disabled style="opacity:0.65;">Concluded</button>
                <% } else if (event.isRegistrationOpen()) { %>
                    <form action="<%= request.getContextPath() %>/register-event" method="POST" style="margin:0;" onsubmit="var b=document.getElementById('btnMobileReg'); if(b){b.disabled=true; b.innerText='Registering...';} return true;">
                        <input type="hidden" name="csrfToken" value="<%= util.SecurityUtil.getOrCreateCsrfToken(session) %>">
                        <input type="hidden" name="eventId" value="<%= event.getId() %>">
                        <button type="submit" id="btnMobileReg" class="btn btn-primary btn-sm" style="font-weight:700; padding:9px 16px; border-radius:8px; display:inline-flex; align-items:center; gap:6px;">
                            <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M15 5v2m0 4v2m0 4v2M5 5a2 2 0 00-2 2v3a2 2 0 110 4v3a2 2 0 002 2h14a2 2 0 002-2v-3a2 2 0 110-4V7a2 2 0 00-2-2H5z"></path></svg>
                            <span>Claim Pass</span>
                        </button>
                    </form>
                <% } else { %>
                    <button type="button" class="btn btn-secondary btn-sm" disabled style="opacity:0.65;">Full / Closed</button>
                <% } %>
            </div>
        </div>
    </div>

</div>

<!-- ==============================================
     Official Event Poster Lightbox Modal (Uncropped, Full-Screen)
     ============================================== -->
<div id="posterLightboxModal" class="poster-lightbox-modal" role="dialog" aria-modal="true" aria-label="Official Event Poster">
    <div class="poster-lightbox-backdrop" onclick="closePosterModal()"></div>
    <div class="poster-lightbox-content">
        <div class="poster-lightbox-header">
            <div class="poster-lightbox-title-box">
                <span class="poster-lightbox-kicker"><%= util.SecurityUtil.escapeHtml(event.getOrganizerName()) %> &bull; Official Event Poster</span>
                <h3 class="poster-lightbox-title"><%= util.SecurityUtil.escapeHtml(event.getTitle()) %></h3>
            </div>
            <div class="poster-lightbox-actions">
                <a href="<%= request.getContextPath() %>/images/<%= util.SecurityUtil.escapeHtml(event.getImage()) %>" target="_blank" download class="btn-lightbox-action" title="Open original image or download">
                    <span>&#128190;</span> Download Original
                </a>
                <button type="button" class="btn-lightbox-close" onclick="closePosterModal()" aria-label="Close poster viewer" title="Close (Esc)">
                    &times;
                </button>
            </div>
        </div>
        <div class="poster-lightbox-body" onclick="closePosterModal()">
            <img id="lightboxPosterImg" 
                 src="<%= request.getContextPath() %>/images/<%= util.SecurityUtil.escapeHtml(event.getImage()) %>" 
                 alt="<%= util.SecurityUtil.escapeHtml(event.getTitle()) %> Full Poster" 
                 class="poster-lightbox-img"
                 onclick="event.stopPropagation()">
        </div>
        <div class="poster-lightbox-footer">
            <span>&#128269; Uncropped full-resolution preview &bull; Click outside or press <strong>Esc</strong> to close</span>
        </div>
    </div>
</div>

<!-- ==============================================
     Official WhatsApp Broadcast Circular Modal
     ============================================== -->
<div id="whatsAppBroadcastModal" class="poster-lightbox-modal" role="dialog" aria-modal="true" aria-label="Official WhatsApp Broadcast Circular">
    <div class="poster-lightbox-backdrop" onclick="closeWhatsAppBroadcastModal()"></div>
    <div class="poster-lightbox-content" style="max-width: 620px; background: #fff; border-radius: 12px; overflow: hidden; box-shadow: 0 20px 50px rgba(0,0,0,0.3); text-align: left;">
        <div style="background: #128c7e; color: #fff; padding: 1.25rem 1.5rem; display: flex; justify-content: space-between; align-items: center;">
            <div style="display: flex; align-items: center; gap: 10px;">
                <div style="width: 36px; height: 36px; border-radius: 50%; background: #25d366; display: flex; align-items: center; justify-content: center; color: #fff;">
                    <svg width="20" height="20" viewBox="0 0 24 24" fill="currentColor"><path d="M17.472 14.382c-.297-.149-1.758-.867-2.03-.967-.273-.099-.471-.148-.67.15-.197.297-.767.966-.94 1.164-.173.199-.347.223-.644.075-.297-.15-1.255-.463-2.39-1.475-.883-.788-1.48-1.761-1.653-2.059-.173-.297-.018-.458.13-.606.134-.133.298-.347.446-.52.149-.174.198-.298.298-.497.099-.198.05-.371-.025-.52-.075-.149-.669-1.612-.916-2.207-.242-.579-.487-.5-.669-.51-.173-.008-.371-.01-.57-.01-.198 0-.52.074-.792.372-.272.297-1.04 1.016-1.04 2.479 0 1.462 1.065 2.875 1.213 3.074.149.198 2.096 3.2 5.077 4.487.709.306 1.262.489 1.694.625.712.227 1.36.195 1.871.118.571-.085 1.758-.719 2.006-1.413.248-.694.248-1.289.173-1.413-.074-.124-.272-.198-.57-.347m-5.421 7.403h-.004a9.87 9.87 0 01-5.031-1.378l-.361-.214-3.741.982.998-3.648-.235-.374a9.86 9.86 0 01-1.51-5.26c.001-5.45 4.436-9.884 9.888-9.884 2.64 0 5.122 1.03 6.988 2.898a9.825 9.825 0 012.893 6.994c-.003 5.45-4.437 9.884-9.885 9.884m8.413-18.297A11.815 11.815 0 0012.05 0C5.495 0 .16 5.335.157 11.892c0 2.096.547 4.142 1.588 5.945L.057 24l6.305-1.654a11.882 11.882 0 005.683 1.448h.005c6.554 0 11.89-5.335 11.893-11.893a11.821 11.821 0 00-3.48-8.413z"/></svg>
                </div>
                <div>
                    <h3 style="margin: 0; font-size: 1.1rem; font-weight: 800; color: #fff;">Official WhatsApp Broadcast</h3>
                    <p style="margin: 2px 0 0; font-size: 0.775rem; color: #dcfce7;">Ready-to-send circular formatted for college WhatsApp groups</p>
                </div>
            </div>
            <button type="button" onclick="closeWhatsAppBroadcastModal()" style="background: none; border: none; font-size: 1.5rem; color: #fff; cursor: pointer; line-height: 1;">&times;</button>
        </div>

        <div style="padding: 1.25rem 1.5rem; max-height: 68vh; overflow-y: auto;">
            <!-- Flyer Preview & Download Strip -->
            <div style="display: flex; align-items: center; justify-content: space-between; gap: 12px; background: #f0fdf4; border: 1px solid #bbf7d0; border-radius: 8px; padding: 10px 14px; margin-bottom: 1rem;">
                <div style="display: flex; align-items: center; gap: 10px;">
                    <img src="<%= request.getContextPath() %>/images/<%= util.SecurityUtil.escapeHtml(event.getImage()) %>" alt="Flyer" style="width: 44px; height: 44px; object-fit: cover; border-radius: 6px; border: 1px solid #86efac;" onerror="this.src='<%= request.getContextPath() %>/images/default_event.jpg'">
                    <div>
                        <strong style="color: #166534; font-size: 0.85rem; display: block;">Official Event Flyer Ready</strong>
                        <span style="font-size: 0.75rem; color: #15803d;">Download and attach this flyer alongside circular text</span>
                    </div>
                </div>
                <a href="<%= request.getContextPath() %>/images/<%= util.SecurityUtil.escapeHtml(event.getImage()) %>" download class="btn btn-outline btn-xs" style="background: #fff; color: #15803d; border-color: #86efac; font-weight: 700; display: inline-flex; align-items: center; gap: 4px;">
                    <svg width="13" height="13" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5"><path d="M21 15v4a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2v-4"></path><polyline points="7 10 12 15 17 10"></polyline><line x1="12" y1="15" x2="12" y2="3"></line></svg> <span>Download Flyer</span>
                </a>
            </div>

            <label style="font-size: 0.825rem; font-weight: 700; color: #334155; margin-bottom: 6px; display: block;">
                Formatted WhatsApp Notice Circular:
            </label>
            <textarea id="broadcastMessageText" rows="11" class="form-control" style="font-family: inherit; font-size: 0.85rem; line-height: 1.5; background: #f8fafc; border: 1px solid #cbd5e1; resize: vertical;" readonly><%= util.SecurityUtil.escapeHtml("🚀 *LOKMANYA TILAK COLLEGE OF ENGINEERING*\n🏛 *" + event.getOrganizerName() + "*\n━━━━━━━━━━━━━━━━━━━━━━━━━\n📢 *" + event.getTitle() + "*\n━━━━━━━━━━━━━━━━━━━━━━━━━\n\n✨ *About the Opportunity:*\n" + (event.getShortDescription() != null && !event.getShortDescription().trim().isEmpty() ? event.getShortDescription() : "Join us for an exciting departmental opportunity and upskill with campus peers!") + "\n\n📅 *Date:* " + event.getFormattedDate() + "\n⏰ *Time:* " + event.getStartTime() + " - " + event.getEndTime() + "\n📍 *Venue:* " + event.getVenue() + "\n🎓 *Eligibility:* " + (event.getEligibility() != null ? event.getEligibility() : "Open to all LTCE students") + " (" + event.getDepartment() + ", " + event.getEligibleYear() + ")\n📝 *Attendance:* " + (event.hasAttendance() ? (event.isDutyLeaveProvided() ? "Official College Attendance Provided ✅" : "Attendance Not Provided") : "Attendance Provided") + "\n" + (event.hasBenefits() ? "🏆 *Certificates & Perks:* " + event.getBenefits() + "\n" : "") + "\n🔗 *Official Registration Link (CampusConnect):*\n" + request.getScheme() + "://" + request.getServerName() + ":" + request.getServerPort() + request.getContextPath() + "/event-details?id=" + event.getId() + "\n\n🖼 *ATTACHMENT NOTICE:*\n👆 *Please check the official event flyer attached above for complete schedule & highlights!*\n\n📞 *For Queries & Helpdesk:*\n" + (event.getOrganizerContact() != null && !event.getOrganizerContact().trim().isEmpty() ? event.getOrganizerContact() : "Contact Department Coordinator or Club Council Desk") + "\n━━━━━━━━━━━━━━━━━━━━━━━━━\n_Official Broadcast via LTCE CampusConnect Portal_") %></textarea>

            <div id="copyNoticeAlert" style="display: none; margin-top: 10px; padding: 8px 12px; background: #ecfdf5; border: 1px solid #a7f3d0; border-radius: 6px; color: #065f46; font-size: 0.8rem; font-weight: 600;">
                &#10003; <strong>Copied to clipboard!</strong> Now paste this in your WhatsApp group and attach the downloaded flyer image!
            </div>
        </div>

        <div style="padding: 1rem 1.5rem; background: #f8fafc; border-top: 1px solid #e2e8f0; display: flex; gap: 10px; justify-content: flex-end; flex-wrap: wrap;">
            <button type="button" class="btn btn-secondary btn-sm" onclick="copyBroadcastText()" style="font-weight: 700;">
                <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" style="margin-right:4px; vertical-align:middle;"><rect x="9" y="9" width="13" height="13" rx="2" ry="2"></rect><path d="M5 15H4a2 2 0 0 1-2-2V4a2 2 0 0 1 2-2h9a2 2 0 0 1 2 2v1"></path></svg>Copy Circular Text
            </button>
            <button type="button" class="btn btn-sm" onclick="sendViaWhatsAppDirect()" style="background: #25d366; color: #fff; font-weight: 800; display: inline-flex; align-items: center; gap: 6px; box-shadow: 0 2px 6px rgba(37,211,102,0.3);">
                <svg width="15" height="15" viewBox="0 0 24 24" fill="#ffffff" style="flex-shrink:0;"><path d="M12.031 6.172c-3.181 0-5.767 2.586-5.768 5.766-.001 1.298.38 2.27 1.019 3.287l-.582 2.128 2.182-.573c.978.58 1.911.928 3.145.929 3.178 0 5.767-2.587 5.768-5.766.001-3.187-2.575-5.77-5.764-5.771zm3.392 8.244c-.144.405-.837.774-1.17.824-.312.045-.698.077-2.036-.477-1.713-.709-2.825-2.457-2.91-2.57-.086-.114-.689-.917-.689-1.748 0-.832.433-1.242.588-1.401.155-.16.339-.199.452-.199.113 0 .226.001.325.006.103.005.241-.039.377.288.144.348.491 1.202.535 1.29.043.088.072.19.014.305-.058.114-.087.185-.174.286-.087.102-.183.228-.261.306-.088.088-.18.183-.077.36.103.177.458.756.983 1.224.676.602 1.246.789 1.423.876.177.088.281.077.386-.044.105-.121.452-.527.573-.708.12-.18.241-.151.405-.091.164.061 1.042.491 1.221.58.179.088.298.133.342.207.044.075.044.433-.1 1.008z"/><path fill-rule="evenodd" clip-rule="evenodd" d="M12 2C6.477 2 2 6.477 2 12c0 1.89.525 3.66 1.438 5.168L2 22l4.975-1.396A9.956 9.956 0 0 0 12 22c5.523 0 10-4.477 10-10S17.523 2 12 2zm0 18.2c-1.637 0-3.153-.497-4.42-1.353l-.317-.215-3.048.855.856-2.973-.232-.338C3.896 14.86 3.4 13.483 3.4 12 3.4 7.258 7.258 3.4 12 3.4c4.742 0 8.6 3.858 8.6 8.6 0 4.742-3.858 8.6-8.6 8.6z"/></svg> <span>Send on WhatsApp</span>
            </button>
        </div>
    </div>
</div>

<script>
function openPosterModal() {
    var modal = document.getElementById('posterLightboxModal');
    if (modal) {
        modal.classList.add('active');
        document.body.style.overflow = 'hidden';
    }
}

function closePosterModal() {
    var modal = document.getElementById('posterLightboxModal');
    if (modal) {
        modal.classList.remove('active');
        document.body.style.overflow = '';
    }
}

function openWhatsAppBroadcastModal() {
    var modal = document.getElementById('whatsAppBroadcastModal');
    if (modal) {
        modal.classList.add('active');
        document.body.style.overflow = 'hidden';
    }
}

function closeWhatsAppBroadcastModal() {
    var modal = document.getElementById('whatsAppBroadcastModal');
    if (modal) {
        modal.classList.remove('active');
        document.body.style.overflow = '';
    }
}

function copyBroadcastText() {
    var textarea = document.getElementById('broadcastMessageText');
    if (textarea) {
        navigator.clipboard.writeText(textarea.value).then(function() {
            var alert = document.getElementById('copyNoticeAlert');
            if (alert) {
                alert.style.display = 'block';
                setTimeout(function() { alert.style.display = 'none'; }, 4000);
            }
        });
    }
}

function sendViaWhatsAppDirect() {
    var textarea = document.getElementById('broadcastMessageText');
    if (textarea) {
        var text = encodeURIComponent(textarea.value);
        window.open('https://api.whatsapp.com/send?text=' + text, '_blank');
    }
}

document.addEventListener('keydown', function(e) {
    if (e.key === 'Escape') {
        closePosterModal();
        closeWhatsAppBroadcastModal();
    }
});
</script>

<jsp:include page="includes/footer.jsp" />
