<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="model.User" %>
<%
    User adminUser = (session != null) ? (User) session.getAttribute("currentUser") : null;
    if (adminUser == null || !adminUser.canManageEvents()) {
        response.sendRedirect(request.getContextPath() + "/login");
        return;
    }
    request.setAttribute("pageTitle", "Create New Campus Event");
    String error = (String) request.getAttribute("errorMessage");
%>
<jsp:include page="../includes/header.jsp" />

<div class="container" style="max-width: 840px;">

    <div style="margin-bottom: 1.5rem; display: flex; align-items: center; justify-content: space-between;">
        <a href="<%= request.getContextPath() %>/admin/dashboard" style="display:inline-flex; align-items:center; gap:6px; font-weight:600; font-size:0.9rem;">
            &larr; Back to Dashboard
        </a>
        <span class="role-tag <%= adminUser.isAdmin() ? "admin" : "president" %>">
            <%= adminUser.isAdmin() ? "Super Admin Portal" : (adminUser.getClubName() + " President") %>
        </span>
    </div>

    <div class="card" style="padding: 2.25rem;">
        <div style="margin-bottom: 1.75rem; border-bottom: 1px solid var(--border-color); padding-bottom: 1.25rem;">
            <h1 class="page-title" style="font-size: 1.6rem; margin-bottom: 4px;">Publish Campus Event</h1>
            <p class="page-subtitle" style="font-size: 0.95rem;">
                Post official flyers, WhatsApp broadcast details, duty leave status, and student perks across LTCE.
            </p>
        </div>

        <% if (error != null) { %>
            <div class="alert alert-danger" style="margin-bottom: 1.5rem;"><%= util.SecurityUtil.escapeHtml(error) %></div>
        <% } %>

        <form id="createEventForm" action="<%= request.getContextPath() %>/admin/create-event" method="POST" enctype="multipart/form-data">
            <input type="hidden" name="csrfToken" value="<%= util.SecurityUtil.getOrCreateCsrfToken(session) %>">
            
            <!-- SECTION 1: ESSENTIAL DETAILS -->
            <div style="margin-bottom: 1.75rem;">
                <h3 style="font-size: 1.05rem; font-weight: 700; color: var(--ltce-navy); margin-bottom: 1rem; display: flex; align-items: center; gap: 8px;">
                    <span>📌</span> Event Essentials
                </h3>

                <div class="form-group">
                    <label class="form-label" for="eventTitle">Event Title *</label>
                    <input type="text" id="eventTitle" name="title" class="form-control" 
                           placeholder="e.g. Navratri Carnival 2026 - Garba, Fun & Festive Vibes" required>
                </div>

                <div class="form-row">
                    <div class="form-group">
                        <label class="form-label" for="organizerName">Organizing Club / Committee *</label>
                        <% if (adminUser.isClubPresident()) { %>
                            <input type="text" class="form-control" value="<%= util.SecurityUtil.escapeHtml(adminUser.getClubName()) %>" readonly style="background:#f8fafc; font-weight:700; color:var(--primary);">
                            <input type="hidden" name="organizerName" value="<%= util.SecurityUtil.escapeHtml(adminUser.getClubName()) %>">
                        <% } else { %>
                            <select id="organizerName" name="organizerName" class="form-select" required>
                                <option value="GDG on Campus LTCE">GDG on Campus LTCE</option>
                                <option value="AIMSA">AIMSA (CSE AI &amp; ML)</option>
                                <option value="CESA">CESA (Computer Engineering)</option>
                                <option value="DSSA">DSSA (CSE Data Science)</option>
                                <option value="GFG Chapter">GFG Student Chapter</option>
                                <option value="CSI">CSI (Computer Society of India)</option>
                                <option value="AWS SBG LTCE">AWS SBG LTCE (AWS Student Builder Group)</option>
                                <option value="E-CELL">E-CELL LTCE (Entrepreneurship Cell)</option>
                                <option value="Technical Vidya">Technical Vidya (Robotics &amp; Hardware)</option>
                                <option value="The English Club">The English Club (Literary &amp; Debate)</option>
                                <option value="IIC">IIC LTCE (Institution Innovation Council)</option>
                                <option value="T&amp;P Cell">Training &amp; Placement Cell (TPO)</option>
                                <option value="Cultural Club of AIML Dept">Cultural Club of AIML Dept</option>
                                <option value="College Organizing Committee">College Organizing Committee</option>
                            </select>
                        <% } %>
                    </div>

                    <div class="form-group">
                        <label class="form-label" for="eventDept">Department *</label>
                        <select id="eventDept" name="department" class="form-select" required>
                            <option value="CSE (AI & ML)">CSE (AI &amp; ML)</option>
                            <option value="Computer Engineering">Computer Engineering</option>
                            <option value="All Departments">All Departments (College-Wide)</option>
                            <option value="Information Technology">Information Technology</option>
                            <option value="Mechanical Engineering">Mechanical Engineering</option>
                            <option value="Electronics &amp; Telecom">Electronics &amp; Telecom</option>
                        </select>
                    </div>
                </div>

                <div class="form-row">
                    <div class="form-group">
                        <label class="form-label" for="eventDate">Event Date *</label>
                        <input type="date" id="eventDate" name="eventDate" class="form-control" required>
                    </div>

                    <div class="form-group">
                        <label class="form-label" for="startTime">Timings *</label>
                        <input type="text" id="startTime" name="startTime" class="form-control" placeholder="e.g. 2:00 PM - 5:00 PM" required>
                    </div>

                    <div class="form-group">
                        <label class="form-label" for="eventVenue">Campus Venue *</label>
                        <input type="text" id="eventVenue" name="venue" class="form-control" placeholder="e.g. QUADRANGLE, 4th floor, C Wing" required>
                    </div>
                </div>
            </div>

            <!-- SECTION 2: OFFICIAL POSTER / FLYER UPLOAD -->
            <div style="margin-bottom: 1.75rem; padding: 1.25rem; background: var(--bg-alt); border: 1px solid var(--border-color); border-radius: var(--radius-sm);">
                <h3 style="font-size: 1.05rem; font-weight: 700; color: var(--ltce-navy); margin-bottom: 0.5rem; display: flex; align-items: center; gap: 8px;">
                    <span>🖼️</span> Official Event Poster / Flyer
                </h3>
                <p style="font-size: 0.85rem; color: var(--text-muted); margin-bottom: 1rem;">
                    Upload the poster/flyer image created by your design team. Students can preview and download the high-resolution original directly.
                </p>

                <div style="display:flex; flex-direction:column; gap:12px;">
                    <div style="border: 2px dashed #94a3b8; border-radius: var(--radius-sm); padding: 1.5rem; text-align: center; cursor: pointer; background: #ffffff;"
                         onclick="document.getElementById('posterFileInput').click()">
                        <div style="font-size: 2rem; margin-bottom: 6px;">📤</div>
                        <strong style="color: var(--primary); font-size: 0.95rem;">Click to Upload Official Poster / Flyer</strong>
                        <div style="font-size: 0.8rem; color: var(--text-muted); margin-top: 4px;">
                            PNG, JPG, JPEG, WebP supported (Max 10MB)
                        </div>
                        <input type="file" id="posterFileInput" name="posterFile" accept="image/*" style="display:none;" onchange="handlePosterSelect(this)">
                    </div>

                    <!-- Live Image Preview Area -->
                    <div id="posterPreviewContainer" style="display:none; text-align:center; padding:10px; background:#fff; border:1px solid var(--border-color); border-radius:var(--radius-sm);">
                        <img id="posterPreviewImg" src="" alt="Poster Preview" style="max-height: 220px; border-radius: 4px; box-shadow: 0 2px 6px rgba(0,0,0,0.1);">
                        <div style="font-size:0.8rem; color:var(--success); font-weight:700; margin-top:6px;">&#10003; Flyer selected and ready to upload</div>
                    </div>

                    <!-- Fallback / Preset Select Option -->
                    <div style="display:flex; align-items:center; gap:10px; margin-top:4px;">
                        <span style="font-size:0.825rem; color:var(--text-muted); white-space:nowrap;">Or select template poster:</span>
                        <select id="eventImage" name="image" class="form-select" style="font-size:0.85rem;">
                            <option value="navratri_carnival.jpg">Navratri Carnival Official Poster</option>
                            <option value="gdg_hacktoberfest.jpg">GDG x Hacktoberfest Orientation Poster</option>
                            <option value="iic_aimsa_poster.jpg">IIC x AIMSA Emerging Tech Poster</option>
                            <option value="rookery_hackathon.jpg">Rookery Hackathon Poster</option>
                            <option value="gd_workshop.jpg">T&amp;P Placement GD Practice Poster</option>
                            <option value="project_deep_blue.jpg">Project Deep Blue Orientation Poster</option>
                            <option value="default_event.jpg">CampusConnect General Emblem Banner</option>
                        </select>
                    </div>
                </div>
            </div>

            <!-- SECTION 3: WHATSAPP BROADCAST CIRCULAR DESCRIPTION -->
            <div style="margin-bottom: 1.75rem;">
                <div style="display:flex; justify-content:space-between; align-items:flex-end; margin-bottom:0.5rem;">
                    <h3 style="font-size: 1.05rem; font-weight: 700; color: var(--ltce-navy); margin: 0; display: flex; align-items: center; gap: 8px;">
                        <span>💬</span> WhatsApp Broadcast Circular / Full Details *
                    </h3>
                    <span style="font-size:0.775rem; color:var(--ltce-blue-light); font-weight:600;">Direct Copy-Paste</span>
                </div>
                <p style="font-size: 0.85rem; color: var(--text-muted); margin-bottom: 0.75rem;">
                    Paste the entire WhatsApp message sent across college &amp; batch groups. Any links (Google Forms, Devfolio, Unstop) will automatically turn into clickable student buttons!
                </p>

                <textarea id="fullDescription" name="description" class="form-control" rows="8" 
                          placeholder="Paste WhatsApp message here...&#10;&#10;Example:&#10;✨ NAVRATRI CARNIVAL 2026 ✨&#10;The Cultural Club of AIML Department invites you all to an evening full of Garba, fun, and festive vibes! 🪔❤️&#10;&#10;📅 Date: 13th October 2026&#10;⏰ Time: 3:00 PM onwards&#10;📍 Venue: QUADRANGLE, 4th floor, C Wing, LTCE Campus&#10;&#10;Official Registration Form: https://forms.gle/..." required></textarea>
            </div>

            <!-- SECTION 4: STUDENT VALUE & ATTENDANCE POLICY (THE 2 KEY FACTORS) -->
            <div style="margin-bottom: 1.75rem; padding: 1.25rem; background: #f0fdf4; border: 1px solid #bbf7d0; border-radius: var(--radius-sm);">
                <h3 style="font-size: 1.05rem; font-weight: 700; color: #166534; margin-bottom: 0.5rem; display: flex; align-items: center; gap: 8px;">
                    <span>🎓</span> Attendance &amp; Student Value
                </h3>
                <p style="font-size: 0.85rem; color: #15803d; margin-bottom: 1rem;">
                    Specify college duty leave status and event perks so students know the exact benefits of attending.
                </p>

                <div class="form-group" style="margin-bottom: 1.25rem;">
                    <label class="form-label" for="eventAttendance" style="color: #166534; font-weight:700;">College Attendance / Duty Leave (DL) Policy *</label>
                    <select id="eventAttendance" name="attendance" class="form-select" style="background:#fff; border-color:#86efac; font-weight:600;">
                        <option value="Official Duty Leave (Attendance) Provided" selected>&#10003; Official Duty Leave (Attendance) Provided for All Participants</option>
                        <option value="Attendance Provided for Scheduled Session Duration">&#10003; Attendance Provided for Session Timings Only</option>
                        <option value="Academic Activity - Attendance Subject to Faculty / HOD Approval">&#9888; Attendance Subject to Class HOD / Faculty Approval</option>
                        <option value="No Duty Leave (After College Hours / Weekend Activity)">&#8505; No Duty Leave (After College Hours / Weekend)</option>
                        <option value="Optional / Open Participation">Optional / Open Participation</option>
                    </select>
                </div>

                <div class="form-group" style="margin-bottom: 0;">
                    <label class="form-label" for="eventBenefits" style="color: #166534; font-weight:700;">Key Perks, Rewards &amp; Goodies (Optional)</label>
                    <input type="text" id="eventBenefits" name="benefits" class="form-control" style="background:#fff;"
                           placeholder="e.g. Free Devcon passes ($99) for top 5, Official MLH T-shirts & stickers, $500 AI credits, Cash prizes">
                    
                    <!-- Quick Add Helper Chips -->
                    <div style="display:flex; flex-wrap:wrap; gap:6px; margin-top:8px;">
                        <button type="button" class="btn btn-outline btn-xs" style="background:#fff; font-size:0.75rem;" onclick="appendPerk('Free Devcon Passes ($99)')">+ Devcon Passes</button>
                        <button type="button" class="btn btn-outline btn-xs" style="background:#fff; font-size:0.75rem;" onclick="appendPerk('Official T-Shirts & Stickers')">+ T-Shirts &amp; Stickers</button>
                        <button type="button" class="btn btn-outline btn-xs" style="background:#fff; font-size:0.75rem;" onclick="appendPerk('Cash Prizes for Top 3')">+ Cash Prizes</button>
                        <button type="button" class="btn btn-outline btn-xs" style="background:#fff; font-size:0.75rem;" onclick="appendPerk('Certificates of Merit')">+ Merit Certificates</button>
                        <button type="button" class="btn btn-outline btn-xs" style="background:#fff; font-size:0.75rem;" onclick="appendPerk('Seed Funding ($20-$30)')">+ Seed Funding</button>
                        <button type="button" class="btn btn-outline btn-xs" style="background:#fff; font-size:0.75rem;" onclick="appendPerk('Festive Refreshments')">+ Refreshments</button>
                    </div>
                </div>
            </div>

            <!-- SECTION 5: OPTIONAL ADVANCED SETTINGS (COLLAPSED) -->
            <details style="background:var(--bg-alt); border:1px solid var(--border-color); border-radius:var(--radius-sm); padding:1rem; margin-bottom:1.5rem;">
                <summary style="font-weight:700; cursor:pointer; color:var(--text-secondary); font-size:0.9rem;">
                    ⚙️ Advanced Settings (Category, Eligible Years, Max Capacity, Status)
                </summary>

                <div style="margin-top: 1rem; display: flex; flex-direction: column; gap: 1rem;">
                    <div class="form-row">
                        <div class="form-group">
                            <label class="form-label" for="eventCategory">Category</label>
                            <select id="eventCategory" name="category" class="form-select">
                                <option value="Technical">Technical Session</option>
                                <option value="Competition">Competition</option>
                                <option value="Hackathon">Hackathon</option>
                                <option value="Workshop">Hands-on Workshop</option>
                                <option value="Seminar">Seminar &amp; Guest Lecture</option>
                                <option value="Cultural" selected>Cultural &amp; Extracurricular</option>
                            </select>
                        </div>

                        <div class="form-group">
                            <label class="form-label" for="eligibleYear">Eligible Years</label>
                            <select id="eligibleYear" name="eligibleYear" class="form-select">
                                <option value="All Years (FE, SE, TE, BE)" selected>All Years (FE, SE, TE, BE)</option>
                                <option value="SE, TE, BE">SE, TE, BE (2nd, 3rd, 4th Year)</option>
                                <option value="TE, BE">TE, BE (3rd &amp; Final Year)</option>
                                <option value="FE, SE">FE, SE (1st &amp; 2nd Year)</option>
                            </select>
                        </div>
                    </div>

                    <div class="form-row">
                        <div class="form-group">
                            <label class="form-label" for="maxSeats">Maximum Capacity (Seats)</label>
                            <input type="number" id="maxSeats" name="maxParticipants" class="form-control" value="150" min="1" max="2000">
                        </div>

                        <div class="form-group">
                            <label class="form-label" for="eventStatus">Publication Status</label>
                            <select id="eventStatus" name="status" class="form-select">
                                <option value="Published" selected>Published (Visible to all students)</option>
                                <option value="Draft">Draft (Save privately)</option>
                            </select>
                        </div>
                    </div>

                    <div class="form-group">
                        <label class="form-label" for="shortDescription">Card Short Summary (Optional - auto-derived if blank)</label>
                        <input type="text" id="shortDescription" name="shortDescription" class="form-control" 
                               placeholder="Brief 1-line overview for event cards" maxlength="280">
                    </div>
                </div>
            </details>

            <!-- SECTION 6: REGISTRATION MODE & GOOGLE FORM SETTINGS -->
            <div style="margin-top: 1.5rem; margin-bottom: 1.75rem; padding: 1.25rem; background: #f8fafc; border: 1px solid #cbd5e1; border-radius: var(--radius-sm);">
                <h3 style="font-size: 1.05rem; font-weight: 700; color: var(--ltce-navy); margin-bottom: 0.5rem; display: flex; align-items: center; gap: 8px;">
                    <span>⚙️</span> Registration Mode &amp; Student Enrollment
                </h3>
                <p style="font-size: 0.85rem; color: var(--text-muted); margin-bottom: 1rem;">
                    Choose whether students enroll directly with 1-click using their verified CampusConnect account, or redirect to an external Google Form for questionnaires/team registrations.
                </p>

                <div style="display:flex; flex-direction:column; gap:12px; margin-bottom:1rem;">
                    <label style="display:flex; align-items:flex-start; gap:10px; cursor:pointer; padding:12px; border:1px solid #cbd5e1; border-radius:6px; background:#fff;">
                        <input type="radio" name="registrationMode" value="INTERNAL" id="modeInternal" checked onchange="toggleRegMode(this.value)" style="margin-top:4px;">
                        <div>
                            <strong style="color:var(--text-primary); font-size:0.95rem;">⚡ CampusConnect 1-Click Registration (Default)</strong>
                            <p style="margin:2px 0 0; font-size:0.8rem; color:var(--text-muted); line-height:1.4;">
                                Logged-in students click "Register Now" and their details (Name, Email, Dept, Year) are saved automatically in your club dashboard. No re-typing required.
                            </p>
                        </div>
                    </label>

                    <label style="display:flex; align-items:flex-start; gap:10px; cursor:pointer; padding:12px; border:1px solid #cbd5e1; border-radius:6px; background:#fff;">
                        <input type="radio" name="registrationMode" value="EXTERNAL_FORM" id="modeExternal" onchange="toggleRegMode(this.value)" style="margin-top:4px;">
                        <div>
                            <strong style="color:var(--text-primary); font-size:0.95rem;">📋 External Google Form</strong>
                            <p style="margin:2px 0 0; font-size:0.8rem; color:var(--text-muted); line-height:1.4;">
                                Select if your event requires extra survey questions (e.g. project abstract, hackathon team members, dietary preferences). Students will be redirected directly to Google Forms.
                            </p>
                        </div>
                    </label>
                </div>

                <!-- Dynamic Google Form URL Container -->
                <div id="googleFormUrlGroup" style="display:none; padding:12px; background:#eff6ff; border:1px solid #bfdbfe; border-radius:6px;">
                    <label class="form-label" for="externalFormUrl" style="color:#1e40af; font-weight:700;">Google Form URL *</label>
                    <input type="url" id="externalFormUrl" name="externalFormUrl" class="form-control" placeholder="https://forms.gle/xyz123 or https://docs.google.com/forms/d/e/.../viewform" style="background:#fff;">
                    <div style="font-size:0.775rem; color:#3b82f6; margin-top:4px;">
                        🔒 Only official HTTPS Google Forms links are allowed (forms.gle or docs.google.com/forms).
                    </div>
                </div>
            </div>

            <div style="display: flex; gap: 1rem; margin-top: 1rem;">
                <button type="submit" class="btn btn-primary btn-lg" style="flex:1;">
                    Publish Event to CampusConnect &rarr;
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
        input.value = '';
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

function appendPerk(perkText) {
    var input = document.getElementById('eventBenefits');
    if (!input) return;
    if (input.value.trim().length === 0) {
        input.value = perkText;
    } else if (!input.value.includes(perkText)) {
        input.value += ', ' + perkText;
    }
}
</script>

<jsp:include page="../includes/footer.jsp" />
