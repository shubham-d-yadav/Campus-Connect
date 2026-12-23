<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
    request.setAttribute("pageTitle", "Institutional Login");
    String error = (String) request.getAttribute("errorMessage");
    String msg = request.getParameter("msg");
    String redirect = request.getParameter("redirect");
    String enteredEmail = (String) request.getAttribute("enteredEmail");
%>
<jsp:include page="includes/header.jsp" />

<div class="auth-split-container">
    <div class="auth-split-card">

        <!-- Left Brand Pane: Institutional Identity & Campus Highlights -->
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
                    <div>
                        <strong>Verified Campus Passes</strong>
                        <p>1-Click instant registration &amp; downloadable digital entry passes for hackathons and seminars.</p>
                    </div>
                </div>
                <div class="brand-feature-item">
                    <div class="brand-feature-icon" style="background: rgba(255,255,255,0.12); color:#fbbf24; display:flex; align-items:center; justify-content:center; width:38px; height:38px; border-radius:10px; flex-shrink:0;">
                        <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                            <path d="M22 10v6M2 10l10-5 10 5-10 5z"/>
                            <path d="M6 12v5c3 3 9 3 12 0v-5"/>
                        </svg>
                    </div>
                    <div>
                        <strong>Institutional Attendance Tracking</strong>
                        <p>Official attendance records &amp; verified participation logs managed directly by faculty and club leads.</p>
                    </div>
                </div>
                <div class="brand-feature-item">
                    <div class="brand-feature-icon" style="background: rgba(255,255,255,0.12); color:#6ee7b7; display:flex; align-items:center; justify-content:center; width:38px; height:38px; border-radius:10px; flex-shrink:0;">
                        <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                            <path d="M12 22s8-4 8-10V5l-8-3-8 3v7c0 6 8 10 8 10z"></path>
                        </svg>
                    </div>
                    <div>
                        <strong>Role-Scoped Administration</strong>
                        <p>Central faculty oversight &amp; dedicated workspaces for every student chapter.</p>
                    </div>
                </div>
            </div>

            <div class="brand-pane-footer">
                &copy; <%= java.time.Year.now() %> CampusConnect &bull; LTCE Student Affairs
            </div>
        </div>

        <!-- Right Form Pane: Clean Production Sign-In -->
        <div class="auth-form-pane">
            <div style="margin-bottom: 1.5rem;">
                <h2 style="font-size: 1.6rem; font-weight: 800; color: var(--ltce-navy); margin-bottom: 4px; letter-spacing: -0.02em;">
                    Sign In to CampusConnect
                </h2>
                <p style="font-size: 0.875rem; color: var(--text-muted); margin: 0;">
                    Sign in with your institutional student, club leadership, or faculty credentials.
                </p>
            </div>

            <% if (error != null) { %>
                <div class="alert alert-danger" style="margin-bottom:1.25rem;">
                    <span><%= util.SecurityUtil.escapeHtml(error) %></span>
                </div>
            <% } %>

            <% if ("logged_out".equals(msg)) { %>
                <div class="alert alert-info" style="margin-bottom:1.25rem;">
                    <span>You have been signed out securely.</span>
                </div>
            <% } %>

            <% if ("browser_closed".equals(msg)) { %>
                <div class="alert alert-info" style="margin-bottom:1.25rem;">
                    <span><strong>Session Terminated:</strong> For your security, your session was signed out because the browser was closed. Please sign in again.</span>
                </div>
            <% } %>

            <% if ("pwd_reset_success".equals(msg)) { %>
                <div class="alert alert-success" style="margin-bottom:1.25rem;">
                    <span><strong>Success:</strong> Password updated! Please sign in with your new credentials.</span>
                </div>
            <% } else if ("email_verified".equals(msg)) { %>
                <div class="alert alert-success" style="margin-bottom:1.25rem;">
                    <span><strong>Email Verified:</strong> Your institutional email is confirmed. You may now sign in.</span>
                </div>
            <% } else if ("session_expired".equals(msg)) { %>
                <div class="alert alert-info" style="margin-bottom:1.25rem;">
                    <span>Your session expired due to a security/password update. Please sign in again.</span>
                </div>
            <% } %>
            <% if ("invalid_verification_link".equals(request.getParameter("error"))) { %>
                <div class="alert alert-danger" style="margin-bottom:1.25rem;">
                    <span>The email verification link is invalid or has expired.</span>
                </div>
            <% } %>

            <!-- Sign-In Form -->
            <form id="loginForm" action="<%= request.getContextPath() %>/login" method="POST">
                <input type="hidden" name="csrfToken" value="<%= util.SecurityUtil.getOrCreateCsrfToken(session) %>">
                <% if (redirect != null) { %>
                    <input type="hidden" name="redirect" value="<%= util.SecurityUtil.escapeHtml(redirect) %>">
                <% } %>

                <div class="form-group" style="margin-bottom: 1.15rem;">
                    <label class="form-label" for="loginEmail" style="font-weight:700; font-size:0.85rem; color:#334155;">
                        College Email Address
                    </label>
                    <div class="input-with-icon">
                        <svg class="input-icon" width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                            <rect width="20" height="16" x="2" y="4" rx="2"></rect>
                            <path d="m22 7-8.97 5.7a1.94 1.94 0 0 1-2.06 0L2 7"></path>
                        </svg>
                        <input type="email" id="loginEmail" name="email" class="form-control"
                               placeholder="Enter your registered email" required
                               value="<%= enteredEmail != null ? util.SecurityUtil.escapeHtml(enteredEmail) : "" %>">
                    </div>
                </div>

                <div class="form-group" style="margin-bottom: 1.25rem;">
                    <div style="display:flex; justify-content:space-between; align-items:center; margin-bottom: 0.35rem;">
                        <label class="form-label" for="loginPassword" style="margin-bottom:0; font-weight:700; font-size:0.85rem; color:#334155;">
                            Password
                        </label>
                        <a href="<%= request.getContextPath() %>/forgot-password" style="font-size:0.8rem; font-weight:600; color:var(--ltce-blue);">
                            Forgot password?
                        </a>
                    </div>
                    <div class="input-with-icon">
                        <svg class="input-icon" width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                            <rect width="18" height="11" x="3" y="11" rx="2" ry="2"></rect>
                            <path d="M7 11V7a5 5 0 0 1 10 0v4"></path>
                        </svg>
                        <input type="password" id="loginPassword" name="password" class="form-control"
                               placeholder="Enter your account password" required style="padding-right: 42px;">
                        <button type="button" class="password-toggle-btn" onclick="togglePasswordVisibility()" title="Show/Hide password">
                            <svg id="eyeIcon" width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                                <path d="M2 12s3-7 10-7 10 7 10 7-3 7-10 7-10-7-10-7Z"></path>
                                <circle cx="12" cy="12" r="3"></circle>
                            </svg>
                        </button>
                    </div>
                </div>

                <button type="submit" class="btn btn-primary btn-full" style="padding: 12px; font-size: 0.95rem; font-weight: 700; border-radius: 10px; display:flex; align-items:center; justify-content:center; gap:8px;">
                    <span>Sign In to Account</span>
                    <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5" stroke-linecap="round" stroke-linejoin="round">
                        <line x1="5" y1="12" x2="19" y2="12"></line>
                        <polyline points="12 5 19 12 12 19"></polyline>
                    </svg>
                </button>
            </form>

            <div style="text-align: center; margin-top: 1.5rem; font-size: 0.85rem; color: #64748b;">
                First time student at LTCE?
                <a href="<%= request.getContextPath() %>/register" style="font-weight: 700; color: var(--ltce-blue);">
                    Create Student Account &rarr;
                </a>
            </div>
        </div>

    </div>
</div>

<script>
function togglePasswordVisibility() {
    var pwd = document.getElementById('loginPassword');
    var icon = document.getElementById('eyeIcon');
    if (pwd.type === 'password') {
        pwd.type = 'text';
        icon.innerHTML = '<path d="M9.88 9.88a3 3 0 1 0 4.24 4.24"></path><path d="M10.73 5.08A10.43 10.43 0 0 1 12 5c7 0 10 7 10 7a13.16 13.16 0 0 1-1.67 2.68"></path><path d="M6.61 6.61A13.526 13.526 0 0 0 2 12s3 7 10 7a9.74 9.74 0 0 0 5.39-1.61"></path><line x1="2" x2="22" y1="2" y2="22"></line>';
    } else {
        pwd.type = 'password';
        icon.innerHTML = '<path d="M2 12s3-7 10-7 10 7 10 7-3 7-10 7-10-7-10-7Z"></path><circle cx="12" cy="12" r="3"></circle>';
    }
}
</script>

<jsp:include page="includes/footer.jsp" />
