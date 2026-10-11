<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
    request.setAttribute("pageTitle", "Login");
    String error = (String) request.getAttribute("errorMessage");
    String msg = request.getParameter("msg");
    String redirect = request.getParameter("redirect");
    String enteredEmail = (String) request.getAttribute("enteredEmail");
%>
<jsp:include page="includes/header.jsp" />

<div class="container auth-page-container">
    <div class="card auth-page-card">
        <div style="text-align: center; margin-bottom: 1.75rem;">
            <img src="<%= request.getContextPath() %>/images/campusconnect-final-logo-trans.png?v=3.0" alt="CampusConnect" style="width:68px; height:68px; margin:0 auto 12px; display:block; object-fit:contain;">
            <h2 style="font-size: 1.5rem; font-weight: 800; color: var(--ltce-blue-dark);">Welcome Back</h2>
            <p style="font-size: 0.875rem; color: var(--text-muted); margin-top: 4px;">Log in to your CampusConnect LTCE account</p>
        </div>

        <% if (error != null) { %>
            <div class="alert alert-danger"><%= util.SecurityUtil.escapeHtml(error) %></div>
        <% } %>
        <% if ("logged_out".equals(msg)) { %>
            <div class="alert alert-info">You have been logged out successfully.</div>
        <% } %>

        <form action="<%= request.getContextPath() %>/login" method="POST">
            <input type="hidden" name="csrfToken" value="<%= util.SecurityUtil.getOrCreateCsrfToken(session) %>">
            <% if (redirect != null) { %>
                <input type="hidden" name="redirect" value="<%= util.SecurityUtil.escapeHtml(redirect) %>">
            <% } %>

            <div class="form-group">
                <label class="form-label" for="loginEmail">College Email</label>
                <input type="email" id="loginEmail" name="email" class="form-control" placeholder="Enter your college email" required value="<%= enteredEmail != null ? util.SecurityUtil.escapeHtml(enteredEmail) : "" %>">
            </div>

            <div class="form-group">
                <label class="form-label" for="loginPassword">Password</label>
                <input type="password" id="loginPassword" name="password" class="form-control" placeholder="Enter your password" required>
            </div>

            <button type="submit" class="btn btn-primary btn-full" style="margin-top: 0.5rem;">Log In to Account</button>
        </form>

        <div style="text-align: center; margin-top: 1.5rem; font-size: 0.875rem; color: var(--text-muted);">
            Don't have an account yet? <a href="<%= request.getContextPath() %>/register" style="font-weight: 600;">Sign up as a Student</a>
        </div>

        <!-- Quick 1-Click Demo Login Panel (Ideal for Evaluator / HOD Demo) -->
        <div style="margin-top: 2rem; padding-top: 1.5rem; border-top: 1px dashed var(--border-color); position: relative;">
            <div style="font-size: 0.775rem; font-weight: 700; color: var(--text-muted); text-transform: uppercase; margin-bottom: 0.75rem; text-align: center; letter-spacing: 0.05em;">
                Academic Demonstration Accounts
            </div>
            
            <div style="display: flex; gap: 8px; flex-wrap: wrap; position: relative;">
                <!-- 1. Student Demo Button -->
                <button type="button" class="btn btn-outline btn-sm" style="flex:1; min-width:90px;" onclick="fillDemo('student')">
                    &#127891; Student
                </button>

                <!-- 2. Club President Dropdown Selector with All College Chapters -->
                <div style="flex:1.2; min-width:145px; position:relative;">
                    <button type="button" id="clubPresDropdownBtn" class="btn btn-outline btn-sm" style="width:100%; display:flex; align-items:center; justify-content:center; gap:6px; font-weight:600;" onclick="toggleClubDropdown(event)">
                        <span id="clubPresBtnLabel">&#127963; Club President</span>
                        <svg width="12" height="12" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5" stroke-linecap="round" stroke-linejoin="round" id="clubDropdownArrow"><polyline points="6 9 12 15 18 9"></polyline></svg>
                    </button>
                    
                    <!-- Dropdown Menu of Participating LTCE Club Chapters -->
                    <div id="clubPresMenu" class="demo-club-menu" style="display:none;">
                        <div class="demo-club-header">Select College Chapter:</div>
                        <button type="button" class="demo-club-item" onclick="selectClub('gdg', 'GDG on Campus LTCE', 'Aarav Patel', 'gdg.president@campusconnect.com', 'gdg123')">
                            <span class="demo-club-icon">&#127760;</span>
                            <div class="demo-club-info">
                                <div class="demo-club-name">GDG on Campus LTCE</div>
                                <div class="demo-club-pres">Pres. Aarav Patel &bull; Google Dev Groups</div>
                            </div>
                        </button>
                        <button type="button" class="demo-club-item" onclick="selectClub('aimsa', 'AIMSA Student Council', 'Haresh Chavan', 'aimsa.president@campusconnect.com', 'aimsa123')">
                            <span class="demo-club-icon">&#129302;</span>
                            <div class="demo-club-info">
                                <div class="demo-club-name">AIMSA (CSE AI &amp; ML)</div>
                                <div class="demo-club-pres">Pres. Haresh Chavan &bull; AIML Dept</div>
                            </div>
                        </button>
                        <button type="button" class="demo-club-item" onclick="selectClub('cesa', 'CESA Student Association', 'Tanmay Rane', 'cesa.president@campusconnect.com', 'cesa123')">
                            <span class="demo-club-icon">&#128187;</span>
                            <div class="demo-club-info">
                                <div class="demo-club-name">CESA Computer Engg</div>
                                <div class="demo-club-pres">Pres. Tanmay Rane &bull; Computer Dept</div>
                            </div>
                        </button>
                    </div>
                </div>

                <!-- 3. Super Admin Demo Button -->
                <button type="button" class="btn btn-outline btn-sm" style="flex:1; min-width:90px;" onclick="fillDemo('admin')">
                    &#128737; Super Admin
                </button>
            </div>

            <!-- Context Notification for Selected Demo Account -->
            <div id="demoFeedback" style="font-size: 0.73rem; color: var(--text-muted); text-align: center; margin-top: 10px; min-height: 18px;">
                Instant 1-click test login for Student, Club Presidents, or Super Admin.
            </div>
        </div>
    </div>
</div>

<script>
function toggleClubDropdown(e) {
    if (e) {
        e.preventDefault();
        e.stopPropagation();
    }
    var menu = document.getElementById('clubPresMenu');
    var arrow = document.getElementById('clubDropdownArrow');
    if (menu.style.display === 'none' || menu.style.display === '') {
        menu.style.display = 'block';
        if (arrow) arrow.style.transform = 'rotate(180deg)';
    } else {
        menu.style.display = 'none';
        if (arrow) arrow.style.transform = 'rotate(0deg)';
    }
}

function closeClubDropdown() {
    var menu = document.getElementById('clubPresMenu');
    var arrow = document.getElementById('clubDropdownArrow');
    if (menu) menu.style.display = 'none';
    if (arrow) arrow.style.transform = 'rotate(0deg)';
}

document.addEventListener('click', function(e) {
    var menu = document.getElementById('clubPresMenu');
    var btn = document.getElementById('clubPresDropdownBtn');
    if (menu && menu.style.display === 'block') {
        if (!menu.contains(e.target) && !btn.contains(e.target)) {
            closeClubDropdown();
        }
    }
});

function selectClub(code, clubName, presName, email, pass) {
    document.getElementById('loginEmail').value = email;
    document.getElementById('loginPassword').value = pass;
    
    var btnLabel = document.getElementById('clubPresBtnLabel');
    if (btnLabel) {
        btnLabel.innerHTML = '&#127963; ' + code.toUpperCase() + ' Pres.';
    }
    
    var fb = document.getElementById('demoFeedback');
    if (fb) {
        fb.innerHTML = '<span style="color:#0d9488; font-weight:600;">&#10003; Loaded ' + clubName + ' President (' + presName + ')</span>';
    }
    closeClubDropdown();
}

function fillDemo(role) {
    closeClubDropdown();
    var btnLabel = document.getElementById('clubPresBtnLabel');
    if (btnLabel) {
        btnLabel.innerHTML = '&#127963; Club President';
    }

    if (role === 'student') {
        document.getElementById('loginEmail').value = 'student@campusconnect.com';
        document.getElementById('loginPassword').value = 'student123';
        var fb = document.getElementById('demoFeedback');
        if (fb) {
            fb.innerHTML = '<span style="color:#0284c7; font-weight:600;">&#10003; Loaded Student Account (Rahul Sharma &bull; Computer Engg)</span>';
        }
    } else if (role === 'admin') {
        document.getElementById('loginEmail').value = 'admin@campusconnect.com';
        document.getElementById('loginPassword').value = 'admin123';
        var fb = document.getElementById('demoFeedback');
        if (fb) {
            fb.innerHTML = '<span style="color:#d97706; font-weight:600;">&#10003; Loaded Super Admin (Chief Institutional Administrator &bull; Apex Access)</span>';
        }
    }
}
</script>

<jsp:include page="includes/footer.jsp" />
