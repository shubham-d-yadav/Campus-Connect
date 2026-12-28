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

<div class="container" style="max-width: 840px; padding-top: 1.75rem; padding-bottom: 3.5rem;">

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
                            <option value="All Departments">All Departments (College-Wide)</option>
                            <option value="Computer Engineering">Computer Engineering</option>
                            <option value="CSE (AI & ML)">CSE (Artificial Intelligence &amp; Machine Learning)</option>
                            <option value="CSE (Data Science)">CSE (Data Science)</option>
                            <option value="CSE (IoT & Cyber Security)">CSE (IoT &amp; Cyber Security)</option>
                            <option value="Electronics & Telecom">Electronics &amp; Telecommunication (EXTC)</option>
                            <option value="Mechanical Engineering">Mechanical Engineering</option>
                            <option value="Electrical Engineering">Electrical Engineering</option>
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
                            <img id="currentPosterThumb" src="<%= request.getContextPath() %>/images/<%= util.SecurityUtil.escapeHtml(event.getImage()) %>" alt="Current Poster" style="height:90px; border-radius:4px; border:1px solid var(--border-color);">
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
                            <option value="<%= util.SecurityUtil.escapeHtml(event.getImage()) %>">Current: <%= util.SecurityUtil.escapeHtml(event.getImage()) %></option>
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
                        <svg width="18" height="18" viewBox="0 0 24 24" fill="#25d366" style="flex-shrink:0;"><path d="M12.031 6.172c-3.181 0-5.767 2.586-5.768 5.766-.001 1.298.38 2.27 1.019 3.287l-.582 2.128 2.182-.573c.978.58 1.911.928 3.145.929 3.178 0 5.767-2.587 5.768-5.766.001-3.187-2.575-5.77-5.764-5.771zm3.392 8.244c-.144.405-.837.774-1.17.824-.312.045-.698.077-2.036-.477-1.713-.709-2.825-2.457-2.91-2.57-.086-.114-.689-.917-.689-1.748 0-.832.433-1.242.588-1.401.155-.16.339-.199.452-.199.113 0 .226.001.325.006.103.005.241-.039.377.288.144.348.491 1.202.535 1.29.043.088.072.19.014.305-.058.114-.087.185-.174.286-.087.102-.183.228-.261.306-.088.088-.18.183-.077.36.103.177.458.756.983 1.224.676.602 1.246.789 1.423.876.177.088.281.077.386-.044.105-.121.452-.527.573-.708.12-.18.241-.151.405-.091.164.061 1.042.491 1.221.58.179.088.298.133.342.207.044.075.044.433-.1 1.008z"/><path fill-rule="evenodd" clip-rule="evenodd" d="M12 2C6.477 2 2 6.477 2 12c0 1.89.525 3.66 1.438 5.168L2 22l4.975-1.396A9.956 9.956 0 0 0 12 22c5.523 0 10-4.477 10-10S17.523 2 12 2zm0 18.2c-1.637 0-3.153-.497-4.42-1.353l-.317-.215-3.048.855.856-2.973-.232-.338C3.896 14.86 3.4 13.483 3.4 12 3.4 7.258 7.258 3.4 12 3.4c4.742 0 8.6 3.858 8.6 8.6 0 4.742-3.858 8.6-8.6 8.6z"/></svg> WhatsApp Broadcast Circular / Full Details *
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
                    Specify student attendance policy and optional certificates or awards.
                </p>

                <div class="form-group" style="margin-bottom: 1.25rem;">
                    <label class="form-label" for="eventAttendance" style="color: #166534; font-weight:700;">College Attendance Policy *</label>
                    <select id="eventAttendance" name="attendance" class="form-select" style="background:#fff; border-color:#86efac; font-weight:600;">
                        <option value="Attendance Provided" <%= event.isDutyLeaveProvided() ? "selected" : "" %>>&#10003; Students Get Attendance</option>
                        <option value="Attendance Not Provided" <%= !event.isDutyLeaveProvided() ? "selected" : "" %>>&#10007; Attendance Not Provided</option>
                    </select>
                </div>

                <div class="form-group" style="margin-bottom: 0;">
                    <label class="form-label" for="eventBenefits" style="color: #166534; font-weight:700;">Certificates, Awards &amp; Benefits (Optional)</label>
                    <input type="text" id="eventBenefits" name="benefits" class="form-control" style="background:#fff;"
                           value="<%= util.SecurityUtil.escapeHtml(event.getBenefits() != null ? event.getBenefits() : "") %>"
                           placeholder="e.g. Certificates of Merit, Cash Prizes, Project Mentorship...">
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

            <!-- SECTION 7: CERTIFICATES GOOGLE DRIVE LINK -->
            <div style="margin-bottom: 1.75rem; padding: 1.25rem; background: #fffbeb; border: 1px solid #fde68a; border-radius: var(--radius-sm);">
                <h3 style="font-size: 1.05rem; font-weight: 700; color: #92400e; margin-bottom: 0.4rem;">
                    Event Certificates (Google Drive Link)
                </h3>
                <p style="font-size: 0.825rem; color: #b45309; margin-bottom: 0.85rem;">
                    Add the official Google Drive folder or file link containing event certificates after completion. Only verified <strong>Attended</strong> students who complete mandatory event feedback will be able to access it.
                </p>
                <div class="form-group" style="margin-bottom: 0;">
                    <label class="form-label" for="certificateDriveUrl" style="color: #92400e; font-weight:700;">Google Drive Certificates Link (Optional)</label>
                    <input type="url" id="certificateDriveUrl" name="certificateDriveUrl" class="form-control"
                           value="<%= event.getCertificateDriveUrl() != null ? util.SecurityUtil.escapeHtml(event.getCertificateDriveUrl()) : "" %>"
                           placeholder="https://drive.google.com/drive/folders/..." style="background:#fff;">
                    <div style="font-size:0.75rem; color:#b45309; margin-top:4px;">
                        Must be an official HTTPS Google Drive link (drive.google.com or docs.google.com).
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
        '• Official College Attendance provided\n' +
        '• Participation Certificates & goodies for attendees\n\n' +
        'See you all at the event! Let\'s make this session memorable! ✨';

    document.getElementById('fullDescription').value = template;
}
</script>

<jsp:include page="../includes/footer.jsp" />
