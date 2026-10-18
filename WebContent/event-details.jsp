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

<div class="container">

    <!-- Breadcrumb & Back Link -->
    <div style="margin-bottom: 1.5rem; display: flex; align-items: center; justify-content: space-between;">
        <a href="<%= request.getContextPath() %>/dashboard" style="display:inline-flex; align-items:center; gap:6px; font-weight:600; font-size:0.9rem;">
            &larr; Back to Events Discovery
        </a>
        <div style="font-size:0.85rem; color:var(--text-muted);">
            CampusConnect &bull; <%= event.getDepartment() %>
        </div>
    </div>

    <!-- Notification Feedback Alerts -->
    <% if ("registered_success".equals(status)) { %>
        <div class="alert alert-success">
            <span>&#10003;</span>
            <div>
                <strong>Registration Confirmed!</strong> You have successfully registered for <%= event.getTitle() %>. You can view your confirmation under <a href="<%= request.getContextPath() %>/my-registrations" style="text-decoration:underline; font-weight:700;">My Registrations</a>.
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
                <img class="details-banner" src="<%= request.getContextPath() %>/images/<%= event.getImage() %>" alt="<%= event.getTitle() %>" onerror="this.src='<%= request.getContextPath() %>/images/default_event.jpg'">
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
                <a href="<%= request.getContextPath() %>/images/<%= event.getImage() %>" target="_blank" class="link-open-original" download title="Download full poster image">
                    &#128190; Download Poster
                </a>
            </div>

            <div style="display: flex; gap: 8px; flex-wrap: wrap; margin-bottom: 1rem;">
                <span class="cat-pill active"><%= event.getCategory() %></span>
                <span class="cat-pill" style="cursor:default;"><%= event.getDepartment() %></span>
                <span class="cat-pill" style="cursor:default;">Eligible: <%= event.getEligibleYear() %></span>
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

            <h1 class="details-title"><%= event.getTitle() %></h1>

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
                    <div class="strip-val"><%= event.getVenue() %></div>
                </div>
                <div class="strip-item">
                    <div class="strip-label">&#127979; Organized By</div>
                    <div class="strip-val" style="color:var(--primary); font-weight:700;"><%= event.getOrganizerName() %></div>
                </div>
            </div>

            <!-- Attendance / Duty Leave Banner -->
            <% if (event.hasAttendance()) { %>
                <div class="attendance-notice-box" style="background:<%= event.isDutyLeaveProvided() ? "#f0fdf4" : "#f8fafc" %>; border:1px solid <%= event.isDutyLeaveProvided() ? "#bbf7d0" : "#e2e8f0" %>; border-radius:var(--radius-sm); padding:1rem 1.25rem; margin-bottom:1.5rem; display:flex; align-items:flex-start; gap:12px;">
                    <span style="font-size:1.4rem; line-height:1;"><%= event.isDutyLeaveProvided() ? "&#127891;" : "&#8505;" %></span>
                    <div>
                        <div style="font-weight:700; color:<%= event.isDutyLeaveProvided() ? "#166534" : "#475569" %>; font-size:0.95rem;">
                            Attendance Policy: <%= util.SecurityUtil.escapeHtml(event.getAttendance()) %>
                        </div>
                        <p style="margin:3px 0 0; font-size:0.825rem; color:<%= event.isDutyLeaveProvided() ? "#15803d" : "#64748b" %>; line-height:1.4;">
                            <% if (event.isDutyLeaveProvided()) { %>
                                Official Duty Leave (DL) / College attendance will be officially recorded by the department for all participating students.
                            <% } else { %>
                                Official Duty Leave / College attendance is not provided for this activity (session held outside academic hours or optional participation).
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

            <!-- Share with Classmates -->
            <div style="background:var(--bg-alt); border:1px solid var(--border-color); border-radius:var(--radius-sm); padding:1.25rem; display:flex; justify-content:space-between; align-items:center; flex-wrap:wrap; gap:1rem;">
                <div>
                    <h4 style="font-size:0.95rem; font-weight:700;">Share with Classmates</h4>
                    <p style="font-size:0.8125rem; color:var(--text-muted); margin-top:2px;">
                        Forward verified event details directly into your branch or batch WhatsApp groups.
                    </p>
                </div>
                <div style="display:flex; gap:8px;">
                    <button type="button" id="btnShareWhatsApp" class="btn btn-sm" style="background:#25D366; color:#fff;"
                            data-title="<%= util.SecurityUtil.escapeHtml(event.getTitle()) %>" 
                            data-date="<%= util.SecurityUtil.escapeHtml(event.getFormattedDate()) %>" 
                            data-venue="<%= util.SecurityUtil.escapeHtml(event.getVenue()) %>"
                            data-benefits="<%= event.hasBenefits() ? util.SecurityUtil.escapeHtml(event.getBenefits()) : "" %>"
                            data-attendance="<%= event.hasAttendance() ? util.SecurityUtil.escapeHtml(event.getAttendance()) : "" %>">
                        Share on WhatsApp
                    </button>
                    <button type="button" id="btnCopyLink" class="btn btn-secondary btn-sm">Copy Link</button>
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
                    <div><strong>Attendance:</strong> <span style="color:<%= event.isDutyLeaveProvided() ? "var(--success)" : "var(--text-primary)" %>; font-weight:700;"><%= util.SecurityUtil.escapeHtml(event.getAttendance()) %></span></div>
                <% } %>
                <% if (event.hasBenefits()) { %>
                    <div><strong>Perks:</strong> <span style="color:var(--primary); font-weight:700;"><%= util.SecurityUtil.escapeHtml(event.getBenefits()) %></span></div>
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
                    <a href="<%= util.SecurityUtil.escapeHtml(event.getExternalFormUrl()) %>" target="_blank" rel="noopener noreferrer" class="btn btn-primary btn-full btn-lg" style="background:#1a73e8; border-color:#1a73e8; display:inline-flex; align-items:center; justify-content:center; gap:8px; font-weight:800;">
                        <span>&#128221;</span> Register via Google Form &nearr;
                    </a>
                    <div style="font-size:0.725rem; color:var(--text-muted); margin-top:8px;">
                        Opens official Google Forms link &bull; Not stored in CampusConnect passes
                    </div>
                </div>

            <% } else { %>
                <!-- OPTION A: CampusConnect 1-Click Internal Registration Mode -->
                <% if (authUser == null) { %>
                    <% if (event.isPastEvent()) { %>
                        <button type="button" class="btn btn-secondary btn-full btn-lg" disabled style="opacity:0.65; cursor:not-allowed;">
                            Registration Closed (Event Ended)
                        </button>
                    <% } else { %>
                        <a href="<%= request.getContextPath() %>/login?redirect=<%= request.getContextPath() %>/event-details?id=<%= event.getId() %>" class="btn btn-primary btn-full btn-lg" style="font-weight:700;">
                            Login to 1-Click Register &rarr;
                        </a>
                        <div style="font-size:0.775rem; color:var(--text-muted); text-align:center; margin-top:8px;">
                            Student account required. Register instantly with zero extra typing!
                        </div>
                    <% } %>
                <% } else if (event.isUserRegistered()) { %>
                    <div style="background:var(--success-bg); border:1px solid var(--success-border); border-radius:var(--radius-sm); padding:1rem; text-align:center; margin-bottom:1rem;">
                        <div style="color:var(--success); font-weight:800; font-size:1rem; display:flex; align-items:center; justify-content:center; gap:6px;">
                            <span>&#10003;</span> Registration Confirmed!
                        </div>
                        <div style="font-size:0.8rem; color:var(--text-muted); margin-top:4px;">Registered as <strong><%= util.SecurityUtil.escapeHtml(authUser.getName()) %></strong></div>
                        <a href="<%= request.getContextPath() %>/my-registrations" class="btn btn-secondary btn-sm" style="margin-top:8px; display:inline-block; font-weight:700;">
                            View My Pass &rarr;
                        </a>
                    </div>

                    <% if (!event.isPastEvent()) { %>
                        <form action="<%= request.getContextPath() %>/cancel-registration" method="POST" onsubmit="return confirm('Are you sure you want to cancel your registration?');">
                            <input type="hidden" name="csrfToken" value="<%= util.SecurityUtil.getOrCreateCsrfToken(session) %>">
                            <input type="hidden" name="eventId" value="<%= event.getId() %>">
                            <button type="submit" class="btn btn-outline btn-full btn-sm" style="color:var(--danger); border-color:var(--danger-border);">
                                Cancel Registration
                            </button>
                        </form>
                    <% } %>
                <% } else if (event.isPastEvent()) { %>
                    <button type="button" class="btn btn-secondary btn-full btn-lg" disabled style="opacity:0.65; cursor:not-allowed;">
                        Registration Closed (Event Concluded)
                    </button>
                <% } else if (event.isRegistrationOpen()) { %>
                    <form action="<%= request.getContextPath() %>/register-event" method="POST" onsubmit="var b=document.getElementById('btnOneClickReg'); if(b){b.disabled=true; b.innerText='Registering...';} return true;">
                        <input type="hidden" name="csrfToken" value="<%= util.SecurityUtil.getOrCreateCsrfToken(session) %>">
                        <input type="hidden" name="eventId" value="<%= event.getId() %>">
                        <button type="submit" id="btnOneClickReg" class="btn btn-primary btn-full btn-lg" style="font-weight:800; padding:12px; font-size:1.05rem; display:flex; align-items:center; justify-content:center; gap:8px;">
                            <span>&#9889;</span> 1-Click Register Now
                        </button>
                    </form>
                    <div style="font-size:0.775rem; color:var(--text-muted); text-align:center; margin-top:8px;">
                        Instant enrollment as <strong><%= util.SecurityUtil.escapeHtml(authUser.getName()) %></strong> (<%= util.SecurityUtil.escapeHtml(authUser.getEmail()) %>).
                    </div>
                <% } else { %>
                    <button type="button" class="btn btn-secondary btn-full btn-lg" disabled style="opacity:0.6; cursor:not-allowed;">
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
                    <img src="<%= request.getContextPath() %>/images/clubs/<%= event.getClubLogo() %>?v=3.0" alt="<%= event.getOrganizerName() %> logo" style="width:42px; height:42px; border-radius:8px; object-fit:contain; background:#ffffff; box-shadow:0 1px 3px rgba(0,0,0,0.1); padding:2px;" onerror="this.src='<%= request.getContextPath() %>/images/clubs/ltce.svg'">
                    <div>
                        <div style="font-size:0.75rem; text-transform:uppercase; color:var(--text-muted); font-weight:600;">Organized By</div>
                        <div style="font-size:0.95rem; font-weight:700; color:var(--secondary);"><%= event.getOrganizerName() %></div>
                    </div>
                </div>
                <div style="font-size:0.825rem; color:var(--text-muted); margin-top:8px; line-height:1.4;">
                    <div><strong>Department:</strong> <%= event.getDepartment() %></div>
                    <div><strong>Contact:</strong> <%= event.getOrganizerContact() %></div>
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
                    <a href="<%= util.SecurityUtil.escapeHtml(event.getExternalFormUrl()) %>" target="_blank" rel="noopener noreferrer" class="btn btn-primary btn-sm" style="background:#1a73e8; border-color:#1a73e8; font-weight:800; padding:9px 16px;">
                        Google Form &nearr;
                    </a>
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
                        <button type="submit" id="btnMobileReg" class="btn btn-primary btn-sm" style="font-weight:800; padding:9px 18px;">
                            &#9889; 1-Click Register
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
                <span class="poster-lightbox-kicker"><%= event.getOrganizerName() %> &bull; Official Event Poster</span>
                <h3 class="poster-lightbox-title"><%= event.getTitle() %></h3>
            </div>
            <div class="poster-lightbox-actions">
                <a href="<%= request.getContextPath() %>/images/<%= event.getImage() %>" target="_blank" download class="btn-lightbox-action" title="Open original image or download">
                    <span>&#128190;</span> Download Original
                </a>
                <button type="button" class="btn-lightbox-close" onclick="closePosterModal()" aria-label="Close poster viewer" title="Close (Esc)">
                    &times;
                </button>
            </div>
        </div>
        <div class="poster-lightbox-body" onclick="closePosterModal()">
            <img id="lightboxPosterImg" 
                 src="<%= request.getContextPath() %>/images/<%= event.getImage() %>" 
                 alt="<%= event.getTitle() %> Full Poster" 
                 class="poster-lightbox-img"
                 onclick="event.stopPropagation()">
        </div>
        <div class="poster-lightbox-footer">
            <span>&#128269; Uncropped full-resolution preview &bull; Click outside or press <strong>Esc</strong> to close</span>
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

document.addEventListener('keydown', function(e) {
    if (e.key === 'Escape') {
        closePosterModal();
    }
});
</script>

<jsp:include page="includes/footer.jsp" />
