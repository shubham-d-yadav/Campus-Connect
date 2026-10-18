<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="model.User" %>
<%
    User currentUser = (User) session.getAttribute("currentUser");
    if (currentUser == null || !currentUser.isClubPresident()) {
        response.sendRedirect(request.getContextPath() + "/login");
        return;
    }
    request.setAttribute("pageTitle", "Complete President Profile");
    String error = (String) request.getAttribute("errorMessage");
%>
<jsp:include page="../includes/header.jsp" />

<div class="auth-page-wrapper" style="max-width: 580px; margin: 2rem auto; padding: 0 1rem;">
    <div class="card auth-page-card" style="padding: 2.25rem 2rem;">
        
        <div style="text-align: center; margin-bottom: 1.75rem;">
            <img src="<%= request.getContextPath() %>/images/clubs/<%= currentUser.getClubLogo() %>" alt="<%= util.SecurityUtil.escapeHtml(currentUser.getClubName()) %>" style="width: 74px; height: 74px; border-radius: 50%; object-fit: contain; border: 2.5px solid <%= currentUser.getClubThemeColor() %>; background: #fff; padding: 4px; box-shadow: 0 6px 18px <%= currentUser.getClubThemeColor() %>30; margin: 0 auto 12px; display: block;">
            <span class="role-tag president" style="font-size:0.75rem; letter-spacing:0.5px; text-transform:uppercase; background: #fff; border: 1px solid <%= currentUser.getClubThemeColor() %>44; color: <%= currentUser.getClubThemeColor() %>; font-weight:700;">
                <%= util.SecurityUtil.escapeHtml(currentUser.getClubName()) %> &bull; <%= "ORGANIZER".equalsIgnoreCase(currentUser.getSlotType()) ? "Organizer" : (currentUser.isCoLead() ? "Co-Lead" : "Lead") %>
            </span>
            <h2 style="font-size: 1.5rem; font-weight: 800; color: var(--ltce-blue-dark); letter-spacing: -0.02em; margin-top: 8px;">
                Claim Your President Profile
            </h2>
            <p style="font-size: 0.85rem; color: var(--text-muted); margin-top: 4px; line-height: 1.45;">
                Welcome to CampusConnect LTCE! Before managing events, please verify your official student credentials and establish your confidential password.
            </p>
        </div>

        <% if (error != null) { %>
            <div class="alert alert-danger" style="font-size:0.875rem;"><%= util.SecurityUtil.escapeHtml(error) %></div>
        <% } %>

        <div style="background: #f8fafc; border: 1px solid #e2e8f0; border-radius: var(--radius-sm); padding: 0.85rem 1rem; margin-bottom: 1.5rem; font-size: 0.825rem; color: #475569; display:flex; align-items:center; gap:10px;">
            <div style="width:28px; height:28px; border-radius:6px; background:#eff6ff; border:1px solid #bfdbfe; color:#1e40af; display:flex; align-items:center; justify-content:center; flex-shrink:0;">
                <svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round">
                    <path d="M12 22s8-4 8-10V5l-8-3-8 3v7c0 6 8 10 8 10z"></path>
                    <path d="m9 12 2 2 4-4"></path>
                </svg>
            </div>
            <div>
                <strong>Institutional Governance Note:</strong> Your name and email will be linked to events published for <strong><%= util.SecurityUtil.escapeHtml(currentUser.getClubName()) %></strong>.
            </div>
        </div>

        <!-- Developer & Evaluation Mode Quick-Access Banner -->
        <div style="background: #eff6ff; border: 1px dashed #93c5fd; border-radius: var(--radius-sm); padding: 0.85rem 1rem; margin-bottom: 1.5rem; display:flex; align-items:center; justify-content:space-between; flex-wrap:wrap; gap:10px;">
            <div style="font-size:0.8rem; color:#1e40af;">
                <strong>Evaluation / Testing Mode:</strong> Check out the live President Dashboard directly without filling this form.
            </div>
            <div style="display:flex; gap:8px;">
                <button type="button" class="btn btn-outline btn-sm" onclick="autoFillDemoCredentials()" style="display:inline-flex; align-items:center; gap:6px; font-size:0.75rem; padding:5px 12px; font-weight:600; border-color:#93c5fd; background:#fff; color:#1d4ed8;">
                    <svg width="13" height="13" viewBox="0 0 24 24" fill="currentColor"><polygon points="13 2 3 14 12 14 11 22 21 10 12 10 13 2"></polygon></svg>
                    <span>Auto-Fill Sample Data</span>
                </button>
                <a href="<%= request.getContextPath() %>/president/claim-profile?preview=true" class="btn btn-primary btn-sm" style="font-size:0.75rem; padding:5px 14px; text-decoration:none; font-weight:700; background:<%= currentUser.getClubThemeColor() %>; border-color:<%= currentUser.getClubThemeColor() %>;">
                    Preview Dashboard Directly &rarr;
                </a>
            </div>
        </div>

        <form action="<%= request.getContextPath() %>/president/claim-profile" method="POST">
            <input type="hidden" name="csrfToken" value="<%= util.SecurityUtil.getOrCreateCsrfToken(session) %>">

            <div class="form-group">
                <label class="form-label" for="presName">Full Legal Name</label>
                <input type="text" id="presName" name="name" class="form-control" placeholder="e.g. Ansh Varma" required value="<%= currentUser.getName() != null ? util.SecurityUtil.escapeHtml(currentUser.getName()) : "" %>">
            </div>

            <div class="form-group">
                <label class="form-label" for="presEmail">Official / College Email Address</label>
                <input type="email" id="presEmail" name="email" class="form-control" placeholder="e.g. ansh.varma@ltce.in or personal/club email" required value="<%= currentUser.getEmail() != null ? util.SecurityUtil.escapeHtml(currentUser.getEmail()) : "" %>">
                <small style="color:var(--text-muted); font-size:0.75rem; display:block; margin-top:3px;">
                    This will become your new primary login username on CampusConnect.
                </small>
            </div>

            <div style="display: grid; grid-template-columns: 1fr 1fr; gap: 12px;">
                <div class="form-group">
                    <label class="form-label" for="presPhone">Contact Mobile No.</label>
                    <input type="tel" id="presPhone" name="phone" class="form-control" placeholder="10-digit number" pattern="[0-9]{10}" required value="<%= currentUser.getPhone() != null ? util.SecurityUtil.escapeHtml(currentUser.getPhone()) : "" %>">
                </div>
                <div class="form-group">
                    <label class="form-label" for="presPrn">College PRN / Roll No.</label>
                    <input type="text" id="presPrn" name="prn" class="form-control" placeholder="e.g. 2022016400..." required value="<%= currentUser.getPrn() != null ? util.SecurityUtil.escapeHtml(currentUser.getPrn()) : "" %>">
                </div>
            </div>

            <div style="display: grid; grid-template-columns: 1fr 1fr; gap: 12px;">
                <div class="form-group">
                    <label class="form-label" for="presPassword">New Confidential Password</label>
                    <input type="password" id="presPassword" name="newPassword" class="form-control" placeholder="Min 6 characters" required minlength="6">
                </div>
                <div class="form-group">
                    <label class="form-label" for="presConfirmPassword">Confirm Password</label>
                    <input type="password" id="presConfirmPassword" name="confirmPassword" class="form-control" placeholder="Re-enter password" required minlength="6">
                </div>
            </div>

            <button type="submit" class="btn btn-primary btn-full" style="margin-top: 1.25rem; display:flex; align-items:center; justify-content:center; gap:8px; font-weight:700;">
                <span>Activate &amp; Secure President Portal</span>
                <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5" stroke-linecap="round" stroke-linejoin="round">
                    <polyline points="9 18 15 12 9 6"></polyline>
                </svg>
            </button>
        </form>

    </div>
</div>

<script>
function autoFillDemoCredentials() {
    var phoneInput = document.getElementById('presPhone');
    var prnInput = document.getElementById('presPrn');
    var pwdInput = document.getElementById('presPassword');
    var confirmInput = document.getElementById('presConfirmPassword');
    if (phoneInput && !phoneInput.value) phoneInput.value = "9876543210";
    if (prnInput && !prnInput.value) prnInput.value = "20230164009999";
    if (pwdInput) pwdInput.value = "ltce@2026";
    if (confirmInput) confirmInput.value = "ltce@2026";
}
</script>

<jsp:include page="../includes/footer.jsp" />
