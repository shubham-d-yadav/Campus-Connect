<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="model.Event" %>
<%@ page import="model.User" %>
<%
    User adminUser = (session != null) ? (User) session.getAttribute("currentUser") : null;
    if (adminUser == null || !adminUser.canManageEvents()) {
        response.sendRedirect(request.getContextPath() + "/login");
        return;
    }
    Event event = (Event) request.getAttribute("event");
    if (event == null) {
        response.sendRedirect(request.getContextPath() + "/admin/dashboard");
        return;
    }
    if (!adminUser.canManageClub(event.getOrganizerName())) {
        response.sendRedirect(request.getContextPath() + "/admin/dashboard?error=unauthorized");
        return;
    }
    request.setAttribute("pageTitle", "Edit Campus Event");
    String error = (String) request.getAttribute("errorMessage");
%>
<jsp:include page="../includes/header.jsp" />

<div class="container" style="max-width: 840px;">

    <div style="margin-bottom: 1.5rem; display: flex; align-items: center; justify-content: space-between;">
        <a href="<%= request.getContextPath() %>/admin/dashboard" style="display:inline-flex; align-items:center; gap:6px; font-weight:600; font-size:0.9rem;">
            &larr; Back to Dashboard
        </a>
        <span class="role-tag <%= adminUser.isAdmin() ? "admin" : "president" %>">
            <%= adminUser.isAdmin() ? "Super Admin Portal" : (adminUser.getClubName() + " President") %> &bull; Event #<%= event.getId() %>
        </span>
    </div>

    <div class="card" style="padding: 2.25rem;">
        <div style="margin-bottom: 1.75rem; border-bottom: 1px solid var(--border-color); padding-bottom: 1.25rem;">
            <h1 class="page-title" style="font-size: 1.6rem; margin-bottom: 4px;">Modify Campus Event</h1>
            <p class="page-subtitle" style="font-size: 0.95rem;">Update flyer, circular description, attendance status, venue, or perks.</p>
        </div>

        <% if (error != null) { %>
            <div class="alert alert-danger" style="margin-bottom: 1.5rem;"><%= util.SecurityUtil.escapeHtml(error) %></div>
        <% } %>

        <form action="<%= request.getContextPath() %>/admin/edit-event" method="POST" enctype="multipart/form-data">
            <input type="hidden" name="csrfToken" value="<%= util.SecurityUtil.getOrCreateCsrfToken(session) %>">
            <input type="hidden" name="id" value="<%= event.getId() %>">

            <!-- SECTION 1: ESSENTIAL DETAILS -->
            <div style="margin-bottom: 1.75rem;">
                <h3 style="font-size: 1.05rem; font-weight: 700; color: var(--ltce-navy); margin-bottom: 1rem; display: flex; align-items: center; gap: 8px;">
                    <span>📌</span> Event Essentials
                </h3>

                <div class="form-group">
                    <label class="form-label" for="eventTitle">Event Title *</label>
                    <input type="text" id="eventTitle" name="title" class="form-control" value="<%= util.SecurityUtil.escapeHtml(event.getTitle()) %>" required>
                </div>

                <div class="form-row">
                    <div class="form-group">
                        <label class="form-label" for="organizerName">Organizing Club / Committee *</label>
                        <% if (adminUser.isClubPresident()) { %>
                            <input type="text" class="form-control" value="<%= util.SecurityUtil.escapeHtml(event.getOrganizerName()) %>" readonly style="background:#f8fafc; font-weight:700; color:var(--primary);">
                            <input type="hidden" name="organizerName" value="<%= util.SecurityUtil.escapeHtml(event.getOrganizerName()) %>">
                        <% } else { %>
                            <input type="text" id="organizerName" name="organizerName" class="form-control" value="<%= util.SecurityUtil.escapeHtml(event.getOrganizerName()) %>" required>
                        <% } %>
                    </div>

                    <div class="form-group">
                        <label class="form-label" for="eventDept">Department *</label>
                        <select id="eventDept" name="department" class="form-select" required>
                            <option value="CSE (AI & ML)" <%= "CSE (AI & ML)".equalsIgnoreCase(event.getDepartment()) ? "selected" : "" %>>CSE (AI &amp; ML)</option>
                            <option value="Computer Engineering" <%= "Computer Engineering".equalsIgnoreCase(event.getDepartment()) ? "selected" : "" %>>Computer Engineering</option>
                            <option value="All Departments" <%= "All Departments".equalsIgnoreCase(event.getDepartment()) ? "selected" : "" %>>All Departments (College-Wide)</option>
                            <option value="Information Technology" <%= "Information Technology".equalsIgnoreCase(event.getDepartment()) ? "selected" : "" %>>Information Technology</option>
                            <option value="Mechanical Engineering" <%= "Mechanical Engineering".equalsIgnoreCase(event.getDepartment()) ? "selected" : "" %>>Mechanical Engineering</option>
                            <option value="Electronics & Telecom" <%= "Electronics & Telecom".equalsIgnoreCase(event.getDepartment()) ? "selected" : "" %>>Electronics &amp; Telecom</option>
                        </select>
                    </div>
                </div>

                <div class="form-row">
                    <div class="form-group">
                        <label class="form-label" for="eventDate">Event Date *</label>
                        <input type="date" id="eventDate" name="eventDate" class="form-control" value="<%= event.getEventDate() != null ? event.getEventDate().toString() : "" %>" required>
                    </div>

                    <div class="form-group">
                        <label class="form-label" for="startTime">Timings *</label>
                        <input type="text" id="startTime" name="startTime" class="form-control" value="<%= util.SecurityUtil.escapeHtml(event.getStartTime()) %>" required>
                    </div>

                    <div class="form-group">
                        <label class="form-label" for="eventVenue">Campus Venue *</label>
                        <input type="text" id="eventVenue" name="venue" class="form-control" value="<%= util.SecurityUtil.escapeHtml(event.getVenue()) %>" required>
                    </div>
                </div>
            </div>

            <!-- SECTION 2: OFFICIAL POSTER / FLYER -->
            <div style="margin-bottom: 1.75rem; padding: 1.25rem; background: var(--bg-alt); border: 1px solid var(--border-color); border-radius: var(--radius-sm);">
                <h3 style="font-size: 1.05rem; font-weight: 700; color: var(--ltce-navy); margin-bottom: 0.5rem; display: flex; align-items: center; gap: 8px;">
                    <span>🖼️</span> Official Event Poster / Flyer
                </h3>

                <div style="display:flex; flex-direction:column; gap:12px;">
                    <div style="display:flex; gap:16px; align-items:center; flex-wrap:wrap;">
                        <div style="text-align:center;">
                            <div style="font-size:0.75rem; color:var(--text-muted); margin-bottom:4px;">Current Poster:</div>
                            <img id="currentPosterThumb" src="<%= request.getContextPath() %>/images/<%= event.getImage() %>" alt="Current Poster" style="height:90px; border-radius:4px; border:1px solid var(--border-color);">
                        </div>

                        <div style="flex:1; min-width:240px; border: 2px dashed #94a3b8; border-radius: var(--radius-sm); padding: 1rem; text-align: center; cursor: pointer; background: #ffffff;"
                             onclick="document.getElementById('posterFileInput').click()">
                            <div style="font-size: 1.5rem; margin-bottom: 4px;">📤</div>
                            <strong style="color: var(--primary); font-size: 0.9rem;">Upload New Replacement Flyer</strong>
                            <div style="font-size: 0.775rem; color: var(--text-muted); margin-top: 2px;">
                                PNG, JPG, WebP supported
                            </div>
                            <input type="file" id="posterFileInput" name="posterFile" accept="image/*" style="display:none;" onchange="handlePosterSelect(this)">
                        </div>
                    </div>

                    <div id="posterPreviewContainer" style="display:none; text-align:center; padding:10px; background:#fff; border:1px solid var(--border-color); border-radius:var(--radius-sm);">
                        <img id="posterPreviewImg" src="" alt="New Poster Preview" style="max-height: 180px; border-radius: 4px;">
                        <div style="font-size:0.8rem; color:var(--success); font-weight:700; margin-top:4px;">&#10003; New flyer ready to replace current image</div>
                    </div>

                    <div style="display:flex; align-items:center; gap:10px;">
                        <span style="font-size:0.825rem; color:var(--text-muted); white-space:nowrap;">Or select preset poster:</span>
                        <select id="eventImage" name="image" class="form-select" style="font-size:0.85rem;">
                            <option value="<%= event.getImage() %>">Current: <%= event.getImage() %></option>
                            <option value="navratri_carnival.jpg">Navratri Carnival Poster</option>
                            <option value="gdg_hacktoberfest.jpg">GDG x Hacktoberfest Poster</option>
                            <option value="iic_aimsa_poster.jpg">IIC x AIMSA Emerging Tech Poster</option>
                            <option value="rookery_hackathon.jpg">Rookery Hackathon Poster</option>
                            <option value="gd_workshop.jpg">T&amp;P Placement GD Practice Poster</option>
                            <option value="project_deep_blue.jpg">Project Deep Blue Orientation Poster</option>
                            <option value="default_event.jpg">CampusConnect Emblem Banner</option>
                        </select>
                    </div>
                </div>
            </div>

            <!-- SECTION 3: WHATSAPP BROADCAST CIRCULAR DESCRIPTION -->
            <div style="margin-bottom: 1.75rem;">
                <div style="display:flex; justify-content:space-between; align-items:center; flex-wrap:wrap; gap:8px; margin-bottom:0.5rem;">
                    <h3 style="font-size: 1.05rem; font-weight: 700; color: var(--ltce-navy); margin: 0; display: flex; align-items: center; gap: 8px;">
                        <span>💬</span> WhatsApp Broadcast Circular / Full Details *
                    </h3>
                    <button type="button" class="btn btn-outline btn-xs" onclick="insertStandardTemplate()" style="font-size:0.775rem; font-weight:700; color:var(--primary); border-color:#cbd5e1; background:#f8fafc; padding:3px 10px;">
                        ✨ Insert Standard LTCE Format
                    </button>
                </div>
                <textarea id="fullDescription" name="description" class="form-control" rows="8" required><%= util.SecurityUtil.escapeHtml(event.getDescription()) %></textarea>
            </div>

            <!-- SECTION 4: STUDENT VALUE & ATTENDANCE POLICY -->
            <div style="margin-bottom: 1.75rem; padding: 1.25rem; background: #f0fdf4; border: 1px solid #bbf7d0; border-radius: var(--radius-sm);">
                <h3 style="font-size: 1.05rem; font-weight: 700; color: #166534; margin-bottom: 0.5rem; display: flex; align-items: center; gap: 8px;">
                    <span>🎓</span> Attendance &amp; Student Perks
                </h3>
                <p style="font-size: 0.85rem; color: #15803d; margin-bottom: 1rem;">
                    Specify student attendance policy and optional gifts or swags.
                </p>

                <div class="form-group" style="margin-bottom: 1.25rem;">
                    <label class="form-label" for="eventAttendance" style="color: #166534; font-weight:700;">College Attendance Policy *</label>
                    <select id="eventAttendance" name="attendance" class="form-select" style="background:#fff; border-color:#86efac; font-weight:600;">
                        <option value="Attendance Provided" <%= event.isDutyLeaveProvided() ? "selected" : "" %>>&#10003; Students Get Attendance</option>
                        <option value="Attendance Not Provided" <%= !event.isDutyLeaveProvided() ? "selected" : "" %>>&#10007; Attendance Not Provided</option>
                    </select>
                </div>

                <div class="form-group" style="margin-bottom: 0;">
                    <label class="form-label" for="eventBenefits" style="color: #166534; font-weight:700;">Gifts, Swags &amp; Perks (Optional)</label>
                    <input type="text" id="eventBenefits" name="benefits" class="form-control" style="background:#fff;"
                           value="<%= util.SecurityUtil.escapeHtml(event.getBenefits() != null ? event.getBenefits() : "") %>"
                           placeholder="Type gifts, swags, goodies, or perks here...">
                </div>
            </div>

            <!-- SECTION 5: ADVANCED SETTINGS -->
            <details style="background:var(--bg-alt); border:1px solid var(--border-color); border-radius:var(--radius-sm); padding:1rem; margin-bottom:1.5rem;">
                <summary style="font-weight:700; cursor:pointer; color:var(--text-secondary); font-size:0.9rem;">
                    ⚙️ Advanced Settings (Category, Eligible Years, Max Capacity, Status)
                </summary>

                <div style="margin-top: 1rem; display: flex; flex-direction: column; gap: 1rem;">
                    <div class="form-row">
                        <div class="form-group">
                            <label class="form-label" for="eventCategory">Category</label>
                            <select id="eventCategory" name="category" class="form-select">
                                <option value="Technical" <%= "Technical".equalsIgnoreCase(event.getCategory()) ? "selected" : "" %>>Technical Session</option>
                                <option value="Competition" <%= "Competition".equalsIgnoreCase(event.getCategory()) ? "selected" : "" %>>Competition</option>
                                <option value="Hackathon" <%= "Hackathon".equalsIgnoreCase(event.getCategory()) ? "selected" : "" %>>Hackathon</option>
                                <option value="Workshop" <%= "Workshop".equalsIgnoreCase(event.getCategory()) ? "selected" : "" %>>Hands-on Workshop</option>
                                <option value="Seminar" <%= "Seminar".equalsIgnoreCase(event.getCategory()) ? "selected" : "" %>>Seminar &amp; Guest Lecture</option>
                                <option value="Cultural" <%= "Cultural".equalsIgnoreCase(event.getCategory()) ? "selected" : "" %>>Cultural &amp; Extracurricular</option>
                            </select>
                        </div>

                        <div class="form-group">
                            <label class="form-label" for="eligibleYear">Eligible Years</label>
                            <input type="text" id="eligibleYear" name="eligibleYear" class="form-control" value="<%= util.SecurityUtil.escapeHtml(event.getEligibleYear()) %>">
                        </div>
                    </div>

                    <div class="form-row">
                        <div class="form-group">
                            <label class="form-label" for="maxSeats">Maximum Capacity (Seats)</label>
                            <input type="number" id="maxSeats" name="maxParticipants" class="form-control" value="<%= event.getMaxParticipants() %>" min="1" max="2000">
                        </div>

                        <div class="form-group">
                            <label class="form-label" for="eventStatus">Publication Status</label>
                            <select id="eventStatus" name="status" class="form-select">
                                <option value="Published" <%= "Published".equalsIgnoreCase(event.getStatus()) ? "selected" : "" %>>Published (Live)</option>
                                <option value="Draft" <%= "Draft".equalsIgnoreCase(event.getStatus()) ? "selected" : "" %>>Draft (Internal)</option>
                                <option value="Completed" <%= "Completed".equalsIgnoreCase(event.getStatus()) ? "selected" : "" %>>Completed</option>
                                <option value="Cancelled" <%= "Cancelled".equalsIgnoreCase(event.getStatus()) ? "selected" : "" %>>Cancelled</option>
                            </select>
                        </div>
                    </div>

                    <div class="form-group">
                        <label class="form-label" for="shortDescription">Card Short Summary</label>
                        <input type="text" id="shortDescription" name="shortDescription" class="form-control" value="<%= util.SecurityUtil.escapeHtml(event.getShortDescription()) %>">
                    </div>
                </div>
            </details>

            <!-- SECTION 6: REGISTRATION MODE & GOOGLE FORM SETTINGS -->
            <div style="margin-top: 1.5rem; margin-bottom: 1.75rem; padding: 1.25rem; background: #f8fafc; border: 1px solid #cbd5e1; border-radius: var(--radius-sm);">
                <h3 style="font-size: 1.05rem; font-weight: 700; color: var(--ltce-navy); margin-bottom: 0.5rem; display: flex; align-items: center; gap: 8px;">
                    <span>⚙️</span> Registration Mode &amp; Student Enrollment
                </h3>
                <p style="font-size: 0.85rem; color: var(--text-muted); margin-bottom: 1rem;">
                    Configure how students register for this event: CampusConnect 1-Click vs External Google Form.
                </p>

                <div style="display:flex; flex-direction:column; gap:12px; margin-bottom:1rem;">
                    <label style="display:flex; align-items:flex-start; gap:10px; cursor:pointer; padding:12px; border:1px solid #cbd5e1; border-radius:6px; background:#fff;">
                        <input type="radio" name="registrationMode" value="INTERNAL" id="modeInternal" <%= !event.isExternalForm() ? "checked" : "" %> onchange="toggleRegMode(this.value)" style="margin-top:4px;">
                        <div>
                            <strong style="color:var(--text-primary); font-size:0.95rem;">⚡ CampusConnect 1-Click Registration (Default)</strong>
                            <p style="margin:2px 0 0; font-size:0.8rem; color:var(--text-muted); line-height:1.4;">
                                Students click "Register Now" and their details are saved automatically in your club dashboard.
                            </p>
                        </div>
                    </label>

                    <label style="display:flex; align-items:flex-start; gap:10px; cursor:pointer; padding:12px; border:1px solid #cbd5e1; border-radius:6px; background:#fff;">
                        <input type="radio" name="registrationMode" value="EXTERNAL_FORM" id="modeExternal" <%= event.isExternalForm() ? "checked" : "" %> onchange="toggleRegMode(this.value)" style="margin-top:4px;">
                        <div>
                            <strong style="color:var(--text-primary); font-size:0.95rem;">📋 External Google Form</strong>
                            <p style="margin:2px 0 0; font-size:0.8rem; color:var(--text-muted); line-height:1.4;">
                                Redirect students to an official Google Form for custom questionnaires, project abstracts, or team rosters.
                            </p>
                        </div>
                    </label>
                </div>

                <!-- Dynamic Google Form URL Container -->
                <div id="googleFormUrlGroup" style="display:<%= event.isExternalForm() ? "block" : "none" %>; padding:12px; background:#eff6ff; border:1px solid #bfdbfe; border-radius:6px;">
                    <label class="form-label" for="externalFormUrl" style="color:#1e40af; font-weight:700;">Google Form URL *</label>
                    <input type="url" id="externalFormUrl" name="externalFormUrl" class="form-control" 
                           value="<%= event.getExternalFormUrl() != null ? util.SecurityUtil.escapeHtml(event.getExternalFormUrl()) : "" %>"
                           placeholder="https://forms.gle/xyz123 or https://docs.google.com/forms/d/e/.../viewform" style="background:#fff;">
                    <div style="font-size:0.775rem; color:#3b82f6; margin-top:4px;">
                        🔒 Only official HTTPS Google Forms links are allowed (forms.gle or docs.google.com/forms).
                    </div>
                </div>
            </div>

            <div style="display: flex; gap: 1rem; margin-top: 1.5rem;">
                <button type="submit" class="btn btn-primary btn-lg" style="flex:1;">
                    Save Changes &rarr;
                </button>
                <a href="<%= request.getContextPath() %>/admin/dashboard" class="btn btn-secondary btn-lg">
                    Cancel
                </a>
            </div>

        </form>
    </div>

</div>

<script>
function toggleRegMode(mode) {
    var group = document.getElementById('googleFormUrlGroup');
    var input = document.getElementById('externalFormUrl');
    if (mode === 'EXTERNAL_FORM') {
        group.style.display = 'block';
        input.required = true;
    } else {
        group.style.display = 'none';
        input.required = false;
    }
}

function handlePosterSelect(input) {
    if (input.files && input.files[0]) {
        var reader = new FileReader();
        reader.onload = function(e) {
            document.getElementById('posterPreviewImg').src = e.target.result;
            document.getElementById('posterPreviewContainer').style.display = 'block';
        };
        reader.readAsDataURL(input.files[0]);
    }
}

function insertStandardTemplate() {
    var title = (document.getElementById('eventTitle').value || '').trim() || 'CAMPUS EVENT TITLE';
    var date = (document.getElementById('eventDate').value || '').trim() || 'DD/MM/YYYY';
    var time = (document.getElementById('startTime').value || '').trim() || '2:00 PM - 5:00 PM';
    var venue = (document.getElementById('eventVenue').value || '').trim() || 'QUADRANGLE / Seminar Hall, LTCE';
    var orgSelect = document.getElementById('organizerName');
    var org = orgSelect ? (orgSelect.value || 'Student Council') : 'Student Council';

    var template = '✨ ' + title.toUpperCase() + ' ✨\n\n' +
        'Get ready! ' + org + ' cordially invites all students to participate in an exciting and informative session! 🚀🔥\n\n' +
        '📅 Date: ' + date + '\n' +
        '⏰ Time: ' + time + '\n' +
        '📍 Venue: ' + venue + '\n\n' +
        '🎯 Activities & Key Highlights:\n' +
        '• Hands-on technical sessions & practical demonstrations\n' +
        '• Industry insights and domain mentorship\n' +
        '• Interactive Q&A and networking opportunities\n\n' +
        '👥 Faculty Leadership & Mentors:\n' +
        '• Faculty Incharge / Departmental Mentor\n' +
        '• Student Coordinators & Council Team\n\n' +
        '🏆 Perks & Recognition:\n' +
        '• Official College Attendance (Duty Leave) provided\n' +
        '• Participation Certificates & goodies for attendees\n\n' +
        'See you all at the event! Let\'s make this session memorable! ✨';

    document.getElementById('fullDescription').value = template;
}
</script>

<jsp:include page="../includes/footer.jsp" />
