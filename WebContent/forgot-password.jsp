<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
    request.setAttribute("pageTitle", "Password Recovery");
    String error = (String) request.getAttribute("errorMessage");
    String msg = request.getParameter("msg");
    String step = (String) request.getAttribute("step");
    if (step == null) step = request.getParameter("step");
    boolean isVerifyStep = "verify".equalsIgnoreCase(step);
    String enteredEmail = (String) request.getAttribute("enteredEmail");
    if (enteredEmail == null) enteredEmail = request.getParameter("email");
    String simulatedOtp = (String) request.getAttribute("simulatedOtp");
%>
<jsp:include page="includes/header.jsp" />

<div class="auth-page-wrapper">
    <div class="card auth-page-card">
        <div style="text-align: center; margin-bottom: 1.75rem;">
            <div style="width: 58px; height: 58px; border-radius: 50%; background: #eff6ff; color: var(--ltce-blue); display: flex; align-items: center; justify-content: center; margin: 0 auto 12px; border: 1px solid #bfdbfe;">
                <svg width="26" height="26" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                    <rect x="3" y="11" width="18" height="11" rx="2" ry="2"></rect>
                    <path d="M7 11V7a5 5 0 0 1 10 0v4"></path>
                </svg>
            </div>
            <h2 style="font-size: 1.45rem; font-weight: 800; color: var(--ltce-blue-dark); letter-spacing: -0.02em;">
                <%= isVerifyStep ? "Enter Security Code" : "Account Recovery" %>
            </h2>
            <p style="font-size: 0.875rem; color: var(--text-muted); margin-top: 4px;">
                <%= isVerifyStep ? "Verify the 6-digit recovery code and choose a new password" : "Recover access for Student, Club President, or Faculty account" %>
            </p>
        </div>

        <% if (error != null) { %>
            <div class="alert alert-danger" style="font-size:0.875rem;"><%= util.SecurityUtil.escapeHtml(error) %></div>
        <% } %>

        <% if ("code_sent".equals(msg) || isVerifyStep) { %>
            <div class="alert alert-info" style="font-size:0.85rem; line-height:1.45;">
                &#9993; A 6-digit security code has been dispatched to <strong><%= enteredEmail != null ? util.SecurityUtil.escapeHtml(enteredEmail) : "your email" %></strong>. Valid for 15 minutes.
            </div>
        <% } %>

        <% if (simulatedOtp != null) { %>
            <div class="alert alert-warning" style="background: #eff6ff; border-color: #93c5fd; color: #1e3a8a; font-size: 0.85rem; line-height: 1.45;">
                <div style="display:flex; align-items:center; gap:6px; margin-bottom:4px; font-weight:700;">
                    <span>🛡️ Institutional Demo / Viva Mode Fallback:</span>
                </div>
                <div>
                    Recovery Code: <strong style="font-family:monospace; background:#fff; padding:2px 8px; border-radius:4px; font-size:1.15rem; letter-spacing:2px; border:1px solid #bfdbfe; color:#1d4ed8;"><%= simulatedOtp %></strong>
                </div>
            </div>
        <% } %>

        <% if (!isVerifyStep) { %>
            <!-- STEP 1: Enter Email to Request 6-digit Recovery Code -->
            <form action="<%= request.getContextPath() %>/forgot-password" method="POST">
                <input type="hidden" name="csrfToken" value="<%= util.SecurityUtil.getOrCreateCsrfToken(session) %>">
                <input type="hidden" name="action" value="request_otp">

                <div class="form-group">
                    <label class="form-label" for="recoveryEmail">Registered College Email</label>
                    <input type="email" id="recoveryEmail" name="email" class="form-control" placeholder="e.g. name@campusconnect.com or student@ltce.in" required value="<%= enteredEmail != null ? util.SecurityUtil.escapeHtml(enteredEmail) : "" %>">
                    <small style="color:var(--text-muted); font-size:0.775rem; display:block; margin-top:4px;">
                        Enter your registered institutional or student account email address.
                    </small>
                </div>

                <button type="submit" class="btn btn-primary btn-full" style="margin-top: 1rem; display:flex; align-items:center; justify-content:center; gap:8px;">
                    <span>Send 6-Digit Security Code</span>
                    <svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5" stroke-linecap="round" stroke-linejoin="round">
                        <line x1="5" y1="12" x2="19" y2="12"></line>
                        <polyline points="12 5 19 12 12 19"></polyline>
                    </svg>
                </button>
            </form>
        <% } else { %>
            <!-- STEP 2: Enter 6-digit OTP and Set New Password -->
            <form action="<%= request.getContextPath() %>/forgot-password" method="POST">
                <input type="hidden" name="csrfToken" value="<%= util.SecurityUtil.getOrCreateCsrfToken(session) %>">
                <input type="hidden" name="action" value="verify_reset">
                <input type="hidden" name="email" value="<%= enteredEmail != null ? util.SecurityUtil.escapeHtml(enteredEmail) : "" %>">

                <div class="form-group">
                    <label class="form-label" for="otpInput">6-Digit Security Code</label>
                    <input type="text" id="otpInput" name="otp" class="form-control" placeholder="123456" maxlength="6" pattern="[0-9]{6}" required style="letter-spacing: 4px; font-weight: 700; font-family: monospace; font-size: 1.15rem; text-align: center;" value="<%= simulatedOtp != null ? simulatedOtp : "" %>">
                </div>

                <div class="form-group">
                    <label class="form-label" for="newPassword">New Password</label>
                    <input type="password" id="newPassword" name="newPassword" class="form-control" placeholder="Enter new secure password (min 6 chars)" required minlength="6">
                </div>

                <div class="form-group">
                    <label class="form-label" for="confirmPassword">Confirm New Password</label>
                    <input type="password" id="confirmPassword" name="confirmPassword" class="form-control" placeholder="Re-enter new password" required minlength="6">
                </div>

                <button type="submit" class="btn btn-primary btn-full" style="margin-top: 1rem; display:flex; align-items:center; justify-content:center; gap:8px;">
                    <span>Reset Password &amp; Log In</span>
                    <svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5" stroke-linecap="round" stroke-linejoin="round">
                        <path d="M22 11.08V12a10 10 0 1 1-5.93-9.14"></path>
                        <polyline points="22 4 12 14.01 9 11.01"></polyline>
                    </svg>
                </button>

                <div style="text-align: center; margin-top: 0.85rem;">
                    <a href="<%= request.getContextPath() %>/forgot-password?email=<%= enteredEmail != null ? java.net.URLEncoder.encode(enteredEmail, "UTF-8") : "" %>" style="font-size:0.8rem; color:var(--text-muted); text-decoration:underline;">
                        Didn't receive code? Request a new one
                    </a>
                </div>
            </form>
        <% } %>

        <div style="text-align: center; margin-top: 1.5rem; font-size: 0.875rem; border-top: 1px solid var(--border-color); padding-top: 1rem;">
            Remember your credentials? <a href="<%= request.getContextPath() %>/login" style="font-weight: 600; color: var(--ltce-blue);">Return to Login</a>
        </div>
    </div>
</div>

<jsp:include page="includes/footer.jsp" />
