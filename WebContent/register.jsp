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

<style>
/* Scoped Ultra-Premium Registration Styling */
.auth-split-card {
    box-shadow: 0 20px 45px -10px rgba(15, 23, 42, 0.16), 0 8px 16px -6px rgba(15, 23, 42, 0.08) !important;
    border: 1px solid rgba(226, 232, 240, 0.85) !important;
}
.auth-form-pane .form-control {
    width: 100% !important;
    height: 44px !important;
    padding: 10px 14px 10px 42px !important;
    border: 1.5px solid #cbd5e1 !important;
    border-radius: 10px !important;
    font-size: 0.885rem !important;
    color: #1e293b !important;
    background-color: #ffffff !important;
    transition: all 0.2s ease-in-out !important;
    box-sizing: border-box !important;
}
.auth-form-pane .form-control:focus {
    border-color: #2563eb !important;
    box-shadow: 0 0 0 3px rgba(37, 99, 235, 0.12) !important;
    outline: none !important;
    background-color: #ffffff !important;
}
.auth-form-pane select.form-control {
    padding-right: 36px !important;
    cursor: pointer !important;
}
.auth-form-pane .input-with-icon {
    position: relative !important;
    width: 100% !important;
}
.auth-form-pane .input-with-icon .input-icon {
    position: absolute !important;
    left: 14px !important;
    top: 50% !important;
    transform: translateY(-50%) !important;
    color: #94a3b8 !important;
    pointer-events: none !important;
    z-index: 2 !important;
}
.auth-form-pane .password-toggle-btn {
    position: absolute !important;
    right: 10px !important;
    top: 50% !important;
    transform: translateY(-50%) !important;
    background: none !important;
    border: none !important;
    color: #94a3b8 !important;
    cursor: pointer !important;
    padding: 6px !important;
    display: flex !important;
    align-items: center !important;
    justify-content: center !important;
    z-index: 3 !important;
    border-radius: 6px !important;
    transition: color 0.15s ease, background-color 0.15s ease !important;
}
.auth-form-pane .password-toggle-btn:hover {
    color: #334155 !important;
    background: #f1f5f9 !important;
}
.auth-form-pane .btn-primary {
    background: linear-gradient(135deg, #0d4379 0%, #1a5695 100%) !important;
    border: none !important;
    transition: all 0.2s ease !important;
}
.auth-form-pane .btn-primary:hover {
    transform: translateY(-1px) !important;
    box-shadow: 0 6px 20px rgba(13, 67, 121, 0.32) !important;
}
</style>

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
                            <path d="M12 2l3.09 6.26L22 9.27l-5 4.87 1.18 6.88L12 17.77l-6.18 3.25L7 14.14 2 9.27l6.91-1.01L12 2z"></path>
                        </svg>
                    </div>
                    <div class="brand-feature-text">
                        <strong>Centralized Campus Hackathons &amp; Events</strong>
                        <span>Direct registration for institute hackathons, department symposiums, technical seminars, and skill workshops across LTCE.</span>
                    </div>
                </div>

                <div class="brand-feature-item">
                    <div class="brand-feature-icon" style="background: rgba(255,255,255,0.12); color:#fbbf24; display:flex; align-items:center; justify-content:center; width:38px; height:38px; border-radius:10px; flex-shrink:0;">
                        <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                            <path d="M14 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8z"></path>
                            <polyline points="14 2 14 8 20 8"></polyline>
                            <line x1="16" y1="13" x2="8" y2="13"></line>
                            <line x1="16" y1="17" x2="8" y2="17"></line>
                            <polyline points="10 9 9 9 8 9"></polyline>
                        </svg>
                    </div>
                    <div class="brand-feature-text">
                        <strong>Official Attendance &amp; Certification</strong>
                        <span>Digital check-in and attendance verification recorded for every event. Verified participation credentials authorized by faculty coordinators.</span>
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
                        <strong>Direct Club Circulars &amp; Inter-Branch Networking</strong>
                        <span>Receive authentic announcements directly from verified student chapters (CESA, AIMSA, DSSA, CSI, GDG). Form teams across departments.</span>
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
            <div class="auth-form-header" style="margin-bottom: 1.35rem;">
                <h2 class="auth-form-title">Student Registration</h2>
                <p class="auth-form-subtitle">Create your verified student profile to unlock exclusive campus opportunities, check attendance policies, and claim entry passes.</p>
            </div>

            <%
                String successMsg = (String) request.getAttribute("successMessage");
                if (successMsg != null) {
            %>
                <div class="alert alert-success" style="margin-bottom: 1.25rem; background:#dcfce7; color:#166534; border:1px solid #86efac; padding:0.9rem 1rem; border-radius:8px;">
                    <span><%= util.SecurityUtil.escapeHtml(successMsg) %></span>
                </div>
            <% } %>
            <% if (error != null) { %>
                <div class="auth-feedback-banner error" style="margin-bottom: 1.25rem;">
                    <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><circle cx="12" cy="12" r="10"></circle><line x1="12" y1="8" x2="12" y2="12"></line><line x1="12" y1="16" x2="12.01" y2="16"></line></svg>
                    <span><%= util.SecurityUtil.escapeHtml(error) %></span>
                </div>
            <% } %>

            <form id="studentRegisterForm" action="<%= request.getContextPath() %>/register" method="POST">
                <input type="hidden" name="csrfToken" value="<%= util.SecurityUtil.getOrCreateCsrfToken(session) %>">

                <!-- Full Name -->
                <div class="form-group" style="margin-bottom: 1.15rem;">
                    <label class="form-label" for="regName" style="font-weight:700; font-size:0.85rem; color:#334155; margin-bottom:0.35rem; display:block;">
                        Full Name
                    </label>
                    <div class="input-with-icon">
                        <svg class="input-icon" width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                            <path d="M20 21v-2a4 4 0 0 0-4-4H8a4 4 0 0 0-4 4v2"></path>
                            <circle cx="12" cy="7" r="4"></circle>
                        </svg>
                        <input type="text" id="regName" name="name" class="form-control" 
                               placeholder="e.g. Rahul Sharma" required 
                               value="<%= enteredName != null ? util.SecurityUtil.escapeHtml(enteredName) : "" %>">
                    </div>
                </div>

                <!-- Email Address -->
                <div class="form-group" style="margin-bottom: 1.15rem;">
                    <label class="form-label" for="regEmail" style="font-weight:700; font-size:0.85rem; color:#334155; margin-bottom:0.35rem; display:block;">
                        Email Address
                    </label>
                    <div class="input-with-icon">
                        <svg class="input-icon" width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                            <rect width="20" height="16" x="2" y="4" rx="2"></rect>
                            <path d="m22 7-8.97 5.7a1.94 1.94 0 0 1-2.06 0L2 7"></path>
                        </svg>
                        <input type="email" id="regEmail" name="email" class="form-control" 
                               placeholder="e.g. yourname@gmail.com or student@ltce.in" required 
                               value="<%= enteredEmail != null ? util.SecurityUtil.escapeHtml(enteredEmail) : "" %>">
                    </div>
                </div>

                <!-- Department & Year (2 Columns) -->
                <div style="display:grid; grid-template-columns: repeat(auto-fit, minmax(200px, 1fr)); gap:1rem; margin-bottom: 1.15rem;">
                    <div class="form-group" style="margin-bottom:0;">
                        <label class="form-label" for="regDepartment" style="font-weight:700; font-size:0.85rem; color:#334155; margin-bottom:0.35rem; display:block;">
                            Department
                        </label>
                        <div class="input-with-icon">
                            <svg class="input-icon" width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                                <path d="M22 10v6M2 10l10-5 10 5-10 5z"></path>
                                <path d="M6 12v5c3 3 9 3 12 0v-5"></path>
                            </svg>
                            <select id="regDepartment" name="department" class="form-control form-select" required style="padding-left: 42px; cursor: pointer; appearance: auto;">
                                <option value="">Select Department</option>
                                <option value="Computer Engineering" <%= "Computer Engineering".equals(enteredDept) ? "selected" : "" %>>Computer Engineering</option>
                                <option value="CSE (AI & ML)" <%= "CSE (AI & ML)".equals(enteredDept) ? "selected" : "" %>>CSE (Artificial Intelligence &amp; Machine Learning)</option>
                                <option value="CSE (Data Science)" <%= "CSE (Data Science)".equals(enteredDept) ? "selected" : "" %>>CSE (Data Science)</option>
                                <option value="CSE (IoT & Cyber Security)" <%= "CSE (IoT & Cyber Security)".equals(enteredDept) ? "selected" : "" %>>CSE (IoT &amp; Cyber Security)</option>
                                <option value="Electronics & Telecom" <%= "Electronics & Telecom".equals(enteredDept) ? "selected" : "" %>>Electronics &amp; Telecommunication (EXTC)</option>
                                <option value="Mechanical Engineering" <%= "Mechanical Engineering".equals(enteredDept) ? "selected" : "" %>>Mechanical Engineering</option>
                                <option value="Electrical Engineering" <%= "Electrical Engineering".equals(enteredDept) ? "selected" : "" %>>Electrical Engineering</option>
                            </select>
                        </div>
                    </div>

                    <div class="form-group" style="margin-bottom:0;">
                        <label class="form-label" for="regYear" style="font-weight:700; font-size:0.85rem; color:#334155; margin-bottom:0.35rem; display:block;">
                            Academic Year
                        </label>
                        <div class="input-with-icon">
                            <svg class="input-icon" width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                                <rect x="3" y="4" width="18" height="18" rx="2" ry="2"></rect>
                                <line x1="16" y1="2" x2="16" y2="6"></line>
                                <line x1="8" y1="2" x2="8" y2="6"></line>
                                <line x1="3" y1="10" x2="21" y2="10"></line>
                            </svg>
                            <select id="regYear" name="year" class="form-control form-select" required style="padding-left: 42px; cursor: pointer; appearance: auto;">
                                <option value="">Select Year</option>
                                <option value="FE - 1st Year" <%= "FE - 1st Year".equals(enteredYear) ? "selected" : "" %>>FE (First Year)</option>
                                <option value="SE - 2nd Year" <%= "SE - 2nd Year".equals(enteredYear) ? "selected" : "" %>>SE (Second Year)</option>
                                <option value="TE - 3rd Year" <%= "TE - 3rd Year".equals(enteredYear) ? "selected" : "" %>>TE (Third Year)</option>
                                <option value="BE - 4th Year" <%= "BE - 4th Year".equals(enteredYear) ? "selected" : "" %>>BE (Final Year)</option>
                            </select>
                        </div>
                    </div>
                </div>

                <!-- Password & Confirm Password (2 Columns with Inside Eye Toggle) -->
                <div style="display:grid; grid-template-columns: repeat(auto-fit, minmax(200px, 1fr)); gap:1rem; margin-bottom: 0.5rem;">
                    <div class="form-group" style="margin-bottom:0;">
                        <label class="form-label" for="regPassword" style="font-weight:700; font-size:0.85rem; color:#334155; margin-bottom:0.35rem; display:block;">
                            Password
                        </label>
                        <div class="input-with-icon">
                            <svg class="input-icon" width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                                <rect width="18" height="11" x="3" y="11" rx="2" ry="2"></rect>
                                <path d="M7 11V7a5 5 0 0 1 10 0v4"></path>
                            </svg>
                            <input type="password" id="regPassword" name="password" class="form-control" 
                                   placeholder="Min 6 chars" required minlength="6" onkeyup="checkPasswordStrength()" style="padding-right: 42px;">
                            <button type="button" class="password-toggle-btn" onclick="togglePasswordVisibility('regPassword', this)" title="Show/Hide password">
                                <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                                    <path d="M2 12s3-7 10-7 10 7 10 7-3 7-10 7-10-7-10-7Z"></path>
                                    <circle cx="12" cy="12" r="3"></circle>
                                </svg>
                            </button>
                        </div>
                    </div>

                    <div class="form-group" style="margin-bottom:0;">
                        <label class="form-label" for="regConfirmPassword" style="font-weight:700; font-size:0.85rem; color:#334155; margin-bottom:0.35rem; display:block;">
                            Confirm Password
                        </label>
                        <div class="input-with-icon">
                            <svg class="input-icon" width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                                <rect width="18" height="11" x="3" y="11" rx="2" ry="2"></rect>
                                <path d="M7 11V7a5 5 0 0 1 10 0v4"></path>
                            </svg>
                            <input type="password" id="regConfirmPassword" name="confirmPassword" class="form-control" 
                                   placeholder="Re-type password" required minlength="6" style="padding-right: 42px;">
                            <button type="button" class="password-toggle-btn" onclick="togglePasswordVisibility('regConfirmPassword', this)" title="Show/Hide password">
                                <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                                    <path d="M2 12s3-7 10-7 10 7 10 7-3 7-10 7-10-7-10-7Z"></path>
                                    <circle cx="12" cy="12" r="3"></circle>
                                </svg>
                            </button>
                        </div>
                    </div>
                </div>

                <!-- Password Strength Visual Indicator -->
                <div style="margin-bottom: 1.25rem;">
                    <div style="height: 4px; width: 100%; background: #e2e8f0; border-radius: 999px; overflow: hidden; margin-top: 6px;">
                        <div id="pwdStrengthBar" style="height: 100%; width: 0%; transition: width 0.3s ease, background-color 0.3s ease; background: #ef4444;"></div>
                    </div>
                    <div style="display:flex; justify-content:space-between; align-items:center; margin-top: 4px;">
                        <span style="font-size: 0.72rem; color: #94a3b8;">Use 6+ characters with a mix of letters and numbers</span>
                        <span id="pwdStrengthLabel" style="font-size: 0.72rem; font-weight:600; color: #94a3b8;">Password strength</span>
                    </div>
                </div>

                <!-- Submit Button -->
                <button type="submit" class="btn btn-primary btn-full" style="padding: 12px; font-size: 0.95rem; font-weight: 700; border-radius: 10px; display:flex; align-items:center; justify-content:center; gap:8px; margin-top: 0.75rem; box-shadow: 0 4px 14px rgba(13, 67, 121, 0.25); cursor:pointer;">
                    <span>Create Student Account</span>
                    <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5" stroke-linecap="round" stroke-linejoin="round">
                        <line x1="5" y1="12" x2="19" y2="12"></line>
                        <polyline points="12 5 19 12 12 19"></polyline>
                    </svg>
                </button>
            </form>

            <div style="text-align: center; margin-top: 1.5rem; font-size: 0.85rem; color: #64748b;">
                Already have an account? 
                <a href="<%= request.getContextPath() %>/login" style="font-weight: 700; color: var(--ltce-blue);">
                    Sign in to Account &rarr;
                </a>
            </div>
        </div>

    </div>
</div>

<script>
function togglePasswordVisibility(fieldId, btn) {
    var field = document.getElementById(fieldId);
    if (!field) return;
    var isPwd = field.type === 'password';
    field.type = isPwd ? 'text' : 'password';
    if (btn) {
        if (isPwd) {
            btn.innerHTML = '<svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M9.88 9.88a3 3 0 1 0 4.24 4.24"></path><path d="M10.73 5.08A10.43 10.43 0 0 1 12 5c7 0 10 7 10 7a13.16 13.16 0 0 1-1.67 2.68"></path><path d="M6.61 6.61A13.526 13.526 0 0 0 2 12s3 7 10 7a9.74 9.74 0 0 0 5.39-1.61"></path><line x1="2" x2="22" y1="2" y2="22"></line></svg>';
        } else {
            btn.innerHTML = '<svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M2 12s3-7 10-7 10 7 10 7-3 7-10 7-10-7-10-7Z"></path><circle cx="12" cy="12" r="3"></circle></svg>';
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
        label.style.color = '#94a3b8';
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
