<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="model.User" %>
<%
    User currentUser = (User) session.getAttribute("currentUser");
    if (currentUser == null || (!currentUser.isClubPresident() && !currentUser.isAdmin())) {
        response.sendRedirect(request.getContextPath() + "/login");
        return;
    }
    boolean isAdminFaculty = currentUser.isAdmin();
    request.setAttribute("pageTitle", isAdminFaculty ? "Complete Faculty Administrator Profile" : "Complete President Profile");
    String error = (String) request.getAttribute("errorMessage");

    String displayEmail = currentUser.getEmail();
    if (displayEmail != null && (displayEmail.endsWith("@campusconnect.com") || displayEmail.contains("president@") || displayEmail.contains("lead@") || displayEmail.contains("colead@"))) {
        displayEmail = ""; // Clear placeholder domain so they can enter their real personal/college email (e.g. @gmail.com or @ltce.in)
    }
%>
<jsp:include page="../includes/header.jsp" />

<div class="auth-page-wrapper" style="max-width: 600px; margin: 2rem auto; padding: 0 1rem;">
    <div class="card auth-page-card" style="padding: 2.25rem 2.25rem;">
        
        <div style="text-align: center; margin-bottom: 1.75rem;">
            <% if (isAdminFaculty) { %>
                <img src="<%= request.getContextPath() %>/images/ltce_official_logo.png" alt="LTCE Central Administration" onerror="this.onerror=null; this.src='<%= request.getContextPath() %>/images/campusconnect-final-logo-128.png';" style="width: 74px; height: 74px; border-radius: 50%; object-fit: contain; border: 2.5px solid #082c50; background: #fff; padding: 4px; box-shadow: 0 6px 18px rgba(8,44,80,0.25); margin: 0 auto 12px; display: block;">
                <span class="role-tag" style="font-size:0.75rem; letter-spacing:0.5px; text-transform:uppercase; background: #eff6ff; border: 1px solid #bfdbfe; color: #1e40af; font-weight:700;">
                    Central Faculty Administration &bull; <%= currentUser.getSlotType() != null && currentUser.getSlotType().contains("2") ? "Faculty Coordinator 2" : "Faculty Coordinator 1 (Super Admin)" %>
                </span>
                <h2 style="font-size: 1.5rem; font-weight: 800; color: var(--ltce-blue-dark); letter-spacing: -0.02em; margin-top: 8px;">
                    Claim Your Faculty Administrator Profile
                </h2>
                <p style="font-size: 0.85rem; color: var(--text-muted); margin-top: 4px; line-height: 1.45;">
                    Welcome to CampusConnect LTCE! Before managing institutional events, please verify your official faculty credentials and establish your confidential password.
                </p>
            <% } else { %>
                <img src="<%= request.getContextPath() %>/images/clubs/<%= currentUser.getClubLogo() %>" alt="<%= util.SecurityUtil.escapeHtml(currentUser.getClubName()) %>" onerror="this.onerror=null; this.src='<%= request.getContextPath() %>/images/ltce_official_logo.png';" style="width: 74px; height: 74px; border-radius: 50%; object-fit: contain; border: 2.5px solid <%= currentUser.getClubThemeColor() %>; background: #fff; padding: 4px; box-shadow: 0 6px 18px <%= currentUser.getClubThemeColor() %>30; margin: 0 auto 12px; display: block;">
                <span class="role-tag president" style="font-size:0.75rem; letter-spacing:0.5px; text-transform:uppercase; background: #fff; border: 1px solid <%= currentUser.getClubThemeColor() %>44; color: <%= currentUser.getClubThemeColor() %>; font-weight:700;">
                    <%= util.SecurityUtil.escapeHtml(currentUser.getClubName()) %> &bull; <%= "ORGANIZER".equalsIgnoreCase(currentUser.getSlotType()) ? "Organizer" : (currentUser.isCoLead() ? "Co-Lead" : "Lead") %>
                </span>
                <h2 style="font-size: 1.5rem; font-weight: 800; color: var(--ltce-blue-dark); letter-spacing: -0.02em; margin-top: 8px;">
                    Claim Your President Profile
                </h2>
                <p style="font-size: 0.85rem; color: var(--text-muted); margin-top: 4px; line-height: 1.45;">
                    Welcome to CampusConnect LTCE! Before managing events, please verify your official student credentials and establish your confidential password.
                </p>
            <% } %>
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
                <% if (isAdminFaculty) { %>
                    <strong>Institutional Governance Note:</strong> Your name and institutional email will be recorded for central event approvals and official document generation across LTCE.
                <% } else { %>
                    <strong>Institutional Governance Note:</strong> Your name and email will be linked to events published for <strong><%= util.SecurityUtil.escapeHtml(currentUser.getClubName()) %></strong>.
                <% } %>
            </div>
        </div>

        <form action="<%= request.getContextPath() %>/president/claim-profile" method="POST">
            <input type="hidden" name="csrfToken" value="<%= util.SecurityUtil.getOrCreateCsrfToken(session) %>">

            <div class="form-group">
                <label class="form-label" for="presName">Full Legal Name</label>
                <input type="text" id="presName" name="name" class="form-control" placeholder="<%= isAdminFaculty ? "e.g. Dr. Sheeba P.S. or Dr. Chaitrali Chaudhari" : "e.g. Saniya Pawar or Ved Ringne" %>" required value="<%= currentUser.getName() != null ? util.SecurityUtil.escapeHtml(currentUser.getName()) : "" %>">
            </div>

            <div class="form-group">
                <label class="form-label" for="presEmail">Official / Personal Email Address (Gmail or College)</label>
                <input type="email" id="presEmail" name="email" class="form-control" placeholder="<%= isAdminFaculty ? "e.g. admin.ltce@gmail.com or faculty@ltce.in" : "e.g. president.aimsa@gmail.com or yourname@gmail.com" %>" required value="<%= displayEmail != null ? util.SecurityUtil.escapeHtml(displayEmail) : "" %>">
                <small style="color:var(--text-muted); font-size:0.75rem; display:block; margin-top:3px;">
                    Enter your active Gmail or LTCE email. This will become your primary confidential login username.
                </small>
            </div>

            <div style="display: grid; grid-template-columns: repeat(auto-fit, minmax(220px, 1fr)); gap: 14px;">
                <div class="form-group">
                    <label class="form-label" for="presPhone">Contact Mobile No.</label>
                    <input type="tel" id="presPhone" name="phone" class="form-control" placeholder="10-digit number (e.g. 9876543210)" pattern="[0-9]{10}" required value="<%= currentUser.getPhone() != null ? util.SecurityUtil.escapeHtml(currentUser.getPhone()) : "" %>">
                </div>
                <div class="form-group">
                    <label class="form-label" for="presPrn"><%= isAdminFaculty ? "Faculty Employee ID / Cabin No." : "College Roll No. / Student ID" %></label>
                    <input type="text" id="presPrn" name="prn" class="form-control" placeholder="<%= isAdminFaculty ? "e.g. FAC-LTCE-01 or CAB-302" : "e.g. AIMLA160, COMA102, or 20220164..." %>" required value="<%= currentUser.getPrn() != null ? util.SecurityUtil.escapeHtml(currentUser.getPrn()) : (isAdminFaculty ? (currentUser.getSlotType() != null && currentUser.getSlotType().contains("2") ? "FAC-LTCE-02" : "FAC-LTCE-01") : "") %>">
                </div>
            </div>

            <div style="display: grid; grid-template-columns: repeat(auto-fit, minmax(220px, 1fr)); gap: 14px;">
                <div class="form-group">
                    <label class="form-label" for="presPassword">New Confidential Password</label>
                    <div style="position:relative;">
                        <input type="password" id="presPassword" name="newPassword" class="form-control" placeholder="Min 6 characters" required minlength="6" style="padding-right: 36px;">
                        <button type="button" onclick="togglePasswordVisibility('presPassword', this)" style="position:absolute; right:8px; top:50%; transform:translateY(-50%); background:none; border:none; color:#94a3b8; cursor:pointer; padding:4px;" title="Show/Hide Password">
                            <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M1 12s4-8 11-8 11 8 11 8-4 8-11 8-11-8-11-8z"></path><circle cx="12" cy="12" r="3"></circle></svg>
                        </button>
                    </div>
                </div>
                <div class="form-group">
                    <label class="form-label" for="presConfirmPassword">Confirm Password</label>
                    <div style="position:relative;">
                        <input type="password" id="presConfirmPassword" name="confirmPassword" class="form-control" placeholder="Re-enter password" required minlength="6" style="padding-right: 36px;">
                        <button type="button" onclick="togglePasswordVisibility('presConfirmPassword', this)" style="position:absolute; right:8px; top:50%; transform:translateY(-50%); background:none; border:none; color:#94a3b8; cursor:pointer; padding:4px;" title="Show/Hide Password">
                            <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M1 12s4-8 11-8 11 8 11 8-4 8-11 8-11-8-11-8z"></path><circle cx="12" cy="12" r="3"></circle></svg>
                        </button>
                    </div>
                </div>
            </div>

            <button type="submit" class="btn btn-primary btn-full" style="margin-top: 1.25rem; display:flex; align-items:center; justify-content:center; gap:8px; font-weight:700; padding:12px; border-radius:10px;">
                <span><%= isAdminFaculty ? "Activate & Secure Faculty Admin Portal" : "Activate & Secure President Portal" %></span>
                <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5" stroke-linecap="round" stroke-linejoin="round">
                    <polyline points="9 18 15 12 9 6"></polyline>
                </svg>
            </button>
        </form>

    </div>
</div>

<script>
function togglePasswordVisibility(fieldId, btn) {
    var field = document.getElementById(fieldId);
    if (!field) return;
    var isPwd = field.type === 'password';
    field.type = isPwd ? 'text' : 'password';
    btn.style.color = isPwd ? '#2563eb' : '#94a3b8';
}
</script>

<jsp:include page="../includes/footer.jsp" />
