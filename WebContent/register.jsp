<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
    request.setAttribute("pageTitle", "Student Registration - CampusConnect");
    String error = (String) request.getAttribute("errorMessage");
    String enteredName = (String) request.getAttribute("enteredName");
    String enteredEmail = (String) request.getAttribute("enteredEmail");
    String enteredDept = (String) request.getAttribute("enteredDepartment");
    String enteredYear = (String) request.getAttribute("enteredYear");
%>
<jsp:include page="includes/header.jsp" />

<div class="auth-split-container">
    <div class="auth-split-card">

        <!-- Left Brand Pane: Student Campus Privileges -->
        <div class="auth-brand-pane">
            <div class="brand-pane-header">
                <div style="display:flex; align-items:center; gap:12px; margin-bottom:14px;">
                    <img src="<%= request.getContextPath() %>/images/ltce_official_logo.png" alt="LTCE Logo" style="width:44px; height:44px; object-fit:contain; background:#ffffff; border-radius:10px; padding:3px; box-shadow:0 4px 12px rgba(0,0,0,0.18);">
                    <div>
                        <div style="font-size:0.75rem; text-transform:uppercase; letter-spacing:0.08em; font-weight:800; color:#93c5fd;">Autonomous Engineering Institute</div>
                        <div style="font-size:0.725rem; color:#cbd5e1;">Affiliated to University of Mumbai &bull; NAAC Accredited</div>
                    </div>
                </div>
                <h1 class="brand-college-title">Lokmanya Tilak College of Engineering</h1>
                <p class="brand-college-sub">Sector 4, Vikas Nagar, Koparkhairane, Navi Mumbai</p>
            </div>

            <div class="brand-feature-list">
                <div class="brand-feature-item">
                    <div class="brand-feature-icon" style="background: rgba(255,255,255,0.12); color:#93c5fd; display:flex; align-items:center; justify-content:center; width:38px; height:38px; border-radius:10px; flex-shrink:0;">
                        <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                            <path d="M22 10v6M2 10l10-5 10 5-10 5z"/>
                            <path d="M6 12v5c3 3 9 3 12 0v-5"/>
                        </svg>
                    </div>
                    <div class="brand-feature-text">
                        <strong>Instant Event Enrollment</strong>
                        <span>1-Click registration for college hackathons, technical symposiums, and branch workshops.</span>
                    </div>
                </div>

                <div class="brand-feature-item">
                    <div class="brand-feature-icon" style="background: rgba(255,255,255,0.12); color:#fbbf24; display:flex; align-items:center; justify-content:center; width:38px; height:38px; border-radius:10px; flex-shrink:0;">
                        <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                            <polygon points="13 2 3 14 12 14 11 22 21 10 12 10 13 2"></polygon>
                        </svg>
                    </div>
                    <div class="brand-feature-text">
                        <strong>Verified Activity Duty Leaves</strong>
                        <span>Official attendance recorded for institute duty leave approvals and semester academic moderation.</span>
                    </div>
                </div>

                <div class="brand-feature-item">
                    <div class="brand-feature-icon" style="background: rgba(37,211,102,0.2); color:#25d366; display:flex; align-items:center; justify-content:center; width:38px; height:38px; border-radius:10px; border:1px solid rgba(37,211,102,0.35); flex-shrink:0;">
                        <svg width="22" height="22" viewBox="0 0 24 24" fill="currentColor">
                            <path d="M12.031 6.172c-3.181 0-5.767 2.586-5.768 5.766-.001 1.298.38 2.27 1.019 3.287l-.582 2.128 2.182-.573c.978.58 1.911.928 3.145.929 3.178 0 5.767-2.587 5.768-5.766.001-3.187-2.575-5.77-5.764-5.771zm3.392 8.244c-.144.405-.837.774-1.17.824-.312.045-.698.077-2.036-.477-1.713-.709-2.825-2.457-2.91-2.57-.086-.114-.689-.917-.689-1.748 0-.832.433-1.242.588-1.401.155-.16.339-.199.452-.199.113 0 .226.001.325.006.103.005.241-.039.377.288.144.348.491 1.202.535 1.29.043.088.072.19.014.305-.058.114-.087.185-.174.286-.087.102-.183.228-.261.306-.088.088-.18.183-.077.36.103.177.458.756.983 1.224.676.602 1.246.789 1.423.876.177.088.281.077.386-.044.105-.121.452-.527.573-.708.12-.18.241-.151.405-.091.164.061 1.042.491 1.221.58.179.088.298.133.342.207.044.075.044.433-.1 1.008z"/>
                            <path fill-rule="evenodd" clip-rule="evenodd" d="M12 2C6.477 2 2 6.477 2 12c0 1.89.525 3.66 1.438 5.168L2 22l4.975-1.396A9.956 9.956 0 0 0 12 22c5.523 0 10-4.477 10-10S17.523 2 12 2zm0 18.2c-1.637 0-3.153-.497-4.42-1.353l-.317-.215-3.048.855.856-2.973-.232-.338C3.896 14.86 3.4 13.483 3.4 12 3.4 7.258 7.258 3.4 12 3.4c4.742 0 8.6 3.858 8.6 8.6 0 4.742-3.858 8.6-8.6 8.6z"/>
                        </svg>
                    </div>
                    <div class="brand-feature-text">
                        <strong>Official WhatsApp Circulars</strong>
                        <span>Real-time event flyers, team formations, and certified passes delivered straight to students.</span>
                    </div>
                </div>
            </div>

            <div class="brand-pane-footer">
                <span>CampusConnect LTCE &bull; Student Ecosystem</span>
                <span style="opacity:0.8;">AY 2026-27</span>
            </div>
        </div>

        <!-- Right Form Pane: Student Onboarding Hub -->
        <div class="auth-form-pane" style="padding: 2.5rem 2.75rem;">
            <div class="auth-form-header">
                <h2 class="auth-form-title">Student Registration</h2>
                <p class="auth-form-subtitle">Create your verified student profile to unlock campus events and duty leave tracking.</p>
            </div>

            <% if (error != null) { %>
                <div class="auth-feedback-banner error" style="margin-bottom: 1.25rem;">
                    <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><circle cx="12" cy="12" r="10"></circle><line x1="12" y1="8" x2="12" y2="12"></line><line x1="12" y1="16" x2="12.01" y2="16"></line></svg>
                    <span><%= util.SecurityUtil.escapeHtml(error) %></span>
                </div>
            <% } %>

            <form id="studentRegisterForm" action="<%= request.getContextPath() %>/register" method="POST" style="margin-top: 1rem;">
                <input type="hidden" name="csrfToken" value="<%= util.SecurityUtil.getOrCreateCsrfToken(session) %>">

                <!-- Full Name -->
                <div class="auth-input-group">
                    <label class="auth-input-label" for="regName">Full Name</label>
                    <div class="auth-input-wrapper">
                        <svg class="auth-input-icon" width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M20 21v-2a4 4 0 0 0-4-4H8a4 4 0 0 0-4 4v2"></path><circle cx="12" cy="7" r="4"></circle></svg>
                        <input type="text" id="regName" name="name" class="auth-input-field" placeholder="e.g. Rahul Sharma" required value="<%= enteredName != null ? util.SecurityUtil.escapeHtml(enteredName) : "" %>">
                    </div>
                </div>

                <!-- College Email Address -->
                <div class="auth-input-group">
                    <div style="display:flex; justify-content:space-between; align-items:center;">
                        <label class="auth-input-label" for="regEmail">College Email Address</label>
                        <button type="button" onclick="appendCollegeDomain()" style="background:none; border:none; color:var(--primary); font-size:0.75rem; font-weight:700; cursor:pointer; padding:0;">
                            + @ltce.in
                        </button>
                    </div>
                    <div class="auth-input-wrapper">
                        <svg class="auth-input-icon" width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M4 4h16c1.1 0 2 .9 2 2v12c0 1.1-.9 2-2 2H4c-1.1 0-2-.9-2-2V6c0-1.1.9-2 2-2z"></path><polyline points="22,6 12,13 2,6"></polyline></svg>
                        <input type="email" id="regEmail" name="email" class="auth-input-field" placeholder="student@ltce.in" required value="<%= enteredEmail != null ? util.SecurityUtil.escapeHtml(enteredEmail) : "" %>">
                    </div>
                </div>

                <!-- Department & Year (2 Columns) -->
                <div class="form-row" style="display:grid; grid-template-columns: repeat(auto-fit, minmax(200px, 1fr)); gap:1rem; margin-bottom: 1.1rem;">
                    <div>
                        <label class="auth-input-label" for="regDepartment">Department</label>
                        <select id="regDepartment" name="department" class="form-select" style="width:100%; padding:10px 14px; border: 1.5px solid #cbd5e1; border-radius: 10px; font-size: 0.875rem; background:#fff;" required>
                            <option value="">Select Department</option>
                            <option value="Computer Engineering" <%= "Computer Engineering".equals(enteredDept) ? "selected" : "" %>>Computer Engineering</option>
                            <option value="CSE (AI & ML)" <%= "CSE (AI & ML)".equals(enteredDept) ? "selected" : "" %>>CSE (AI & ML)</option>
                            <option value="Information Technology" <%= "Information Technology".equals(enteredDept) ? "selected" : "" %>>Information Technology</option>
                            <option value="Mechanical Engineering" <%= "Mechanical Engineering".equals(enteredDept) ? "selected" : "" %>>Mechanical Engineering</option>
                            <option value="Electronics & Telecom" <%= "Electronics & Telecom".equals(enteredDept) ? "selected" : "" %>>Electronics & Telecom</option>
                            <option value="Electrical Engineering" <%= "Electrical Engineering".equals(enteredDept) ? "selected" : "" %>>Electrical Engineering</option>
                        </select>
                    </div>

                    <div>
                        <label class="auth-input-label" for="regYear">Academic Year</label>
                        <select id="regYear" name="year" class="form-select" style="width:100%; padding:10px 14px; border: 1.5px solid #cbd5e1; border-radius: 10px; font-size: 0.875rem; background:#fff;" required>
                            <option value="">Select Year</option>
                            <option value="FE - 1st Year" <%= "FE - 1st Year".equals(enteredYear) ? "selected" : "" %>>FE (First Year)</option>
                            <option value="SE - 2nd Year" <%= "SE - 2nd Year".equals(enteredYear) ? "selected" : "" %>>SE (Second Year)</option>
                            <option value="TE - 3rd Year" <%= "TE - 3rd Year".equals(enteredYear) ? "selected" : "" %>>TE (Third Year)</option>
                            <option value="BE - 4th Year" <%= "BE - 4th Year".equals(enteredYear) ? "selected" : "" %>>BE (Final Year)</option>
                        </select>
                    </div>
                </div>

                <!-- Password & Confirm Password (2 Columns with Eye Toggle) -->
                <div class="form-row" style="display:grid; grid-template-columns: repeat(auto-fit, minmax(200px, 1fr)); gap:1rem; margin-bottom: 0.5rem;">
                    <div class="auth-input-group" style="margin-bottom:0;">
                        <label class="auth-input-label" for="regPassword">Password</label>
                        <div class="auth-input-wrapper">
                            <svg class="auth-input-icon" width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><rect x="3" y="11" width="18" height="11" rx="2" ry="2"></rect><path d="M7 11V7a5 5 0 0 1 10 0v4"></path></svg>
                            <input type="password" id="regPassword" name="password" class="auth-input-field" placeholder="Min 6 chars" required minlength="6" onkeyup="checkPasswordStrength()">
                        </div>
                    </div>

                    <div class="auth-input-group" style="margin-bottom:0;">
                        <label class="auth-input-label" for="regConfirmPassword">Confirm Password</label>
                        <div class="auth-input-wrapper">
                            <svg class="auth-input-icon" width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><rect x="3" y="11" width="18" height="11" rx="2" ry="2"></rect><path d="M7 11V7a5 5 0 0 1 10 0v4"></path></svg>
                            <input type="password" id="regConfirmPassword" name="confirmPassword" class="auth-input-field" placeholder="Re-type password" required minlength="6">
                            <button type="button" class="auth-password-toggle-btn" onclick="togglePasswordFields()" title="Show/Hide passwords">
                                <svg id="regEyeIcon" width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M1 12s4-8 11-8 11 8 11 8-4 8-11 8-11-8-11-8z"></path><circle cx="12" cy="12" r="3"></circle></svg>
                            </button>
                        </div>
                    </div>
                </div>

                <!-- Password Strength Visual Indicator -->
                <div style="margin-bottom: 1.25rem;">
                    <div style="height: 4px; width: 100%; background: #e2e8f0; border-radius: 2px; overflow: hidden; margin-top: 6px;">
                        <div id="pwdStrengthBar" style="height: 100%; width: 0%; transition: width 0.3s ease, background-color 0.3s ease; background: #ef4444;"></div>
                    </div>
                    <div id="pwdStrengthLabel" style="font-size: 0.72rem; color: #94a3b8; margin-top: 4px; text-align: right;">Password strength</div>
                </div>

                <!-- Submit Button -->
                <button type="submit" class="auth-submit-btn" style="margin-top: 0.5rem;">
                    <span>Create Student Account</span>
                    <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><line x1="5" y1="12" x2="19" y2="12"></line><polyline points="12 5 19 12 12 19"></polyline></svg>
                </button>
            </form>

            <div class="auth-form-footer" style="margin-top: 1.5rem;">
                Already have an account? 
                <a href="<%= request.getContextPath() %>/login">Sign in to Account &rarr;</a>
            </div>
        </div>

    </div>
</div>

<script>
function appendCollegeDomain() {
    var emailInput = document.getElementById('regEmail');
    if (emailInput) {
        var val = emailInput.value.trim();
        if (val.indexOf('@') === -1 && val.length > 0) {
            emailInput.value = val + '@ltce.in';
        } else if (val.length === 0) {
            emailInput.value = '@ltce.in';
            emailInput.setSelectionRange(0, 0);
        }
        emailInput.focus();
    }
}

function togglePasswordFields() {
    var p1 = document.getElementById('regPassword');
    var p2 = document.getElementById('regConfirmPassword');
    var icon = document.getElementById('regEyeIcon');
    if (p1 && p2) {
        var isPwd = p1.type === 'password';
        p1.type = isPwd ? 'text' : 'password';
        p2.type = isPwd ? 'text' : 'password';
        if (icon) {
            if (isPwd) {
                icon.innerHTML = '<path d="M17.94 17.94A10.07 10.07 0 0 1 12 20c-7 0-11-8-11-8a18.45 18.45 0 0 1 5.06-5.94M9.9 4.24A9.12 9.12 0 0 1 12 4c7 0 11 8 11 8a18.5 18.5 0 0 1-2.16 3.19m-6.72-1.07a3 3 0 1 1-4.24-4.24"></path><line x1="1" y1="1" x2="23" y2="23"></line>';
            } else {
                icon.innerHTML = '<path d="M1 12s4-8 11-8 11 8 11 8-4 8-11 8-11-8-11-8z"></path><circle cx="12" cy="12" r="3"></circle>';
            }
        }
    }
}

function checkPasswordStrength() {
    var pwd = document.getElementById('regPassword').value;
    var bar = document.getElementById('pwdStrengthBar');
    var label = document.getElementById('pwdStrengthLabel');
    if (!pwd) {
        bar.style.width = '0%';
        label.innerText = 'Password strength';
        return;
    }
    var score = 0;
    if (pwd.length >= 6) score++;
    if (pwd.length >= 8) score++;
    if (/[A-Z]/.test(pwd) && /[a-z]/.test(pwd)) score++;
    if (/[0-9]/.test(pwd)) score++;
    if (/[^A-Za-z0-9]/.test(pwd)) score++;

    if (score <= 2) {
        bar.style.width = '33%';
        bar.style.backgroundColor = '#ef4444';
        label.innerText = 'Weak password';
        label.style.color = '#ef4444';
    } else if (score <= 4) {
        bar.style.width = '66%';
        bar.style.backgroundColor = '#f59e0b';
        label.innerText = 'Good password';
        label.style.color = '#f59e0b';
    } else {
        bar.style.width = '100%';
        bar.style.backgroundColor = '#10b981';
        label.innerText = 'Strong password (Secure)';
        label.style.color = '#10b981';
    }
}
</script>

<jsp:include page="includes/footer.jsp" />
