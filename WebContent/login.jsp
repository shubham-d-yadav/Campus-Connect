<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
    request.setAttribute("pageTitle", "Login");
    String error = (String) request.getAttribute("errorMessage");
    String msg = request.getParameter("msg");
    String redirect = request.getParameter("redirect");
    String enteredEmail = (String) request.getAttribute("enteredEmail");
%>
<jsp:include page="includes/header.jsp" />

<div class="auth-page-wrapper">
    <div class="card auth-page-card">
        <div style="text-align: center; margin-bottom: 1.75rem;">
            <img src="<%= request.getContextPath() %>/images/campusconnect-final-logo-trans.png?v=3.0" alt="CampusConnect" style="width:68px; height:68px; margin:0 auto 12px; display:block; object-fit:contain;">
            <h2 style="font-size: 1.5rem; font-weight: 800; color: var(--ltce-blue-dark); letter-spacing: -0.02em;">Welcome Back</h2>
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

            <button type="submit" class="btn btn-primary btn-full" style="margin-top: 0.5rem; display:flex; align-items:center; justify-content:center; gap:8px;">
                <span>Sign In to Account</span>
                <svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5" stroke-linecap="round" stroke-linejoin="round">
                    <line x1="5" y1="12" x2="19" y2="12"></line>
                    <polyline points="12 5 19 12 12 19"></polyline>
                </svg>
            </button>
        </form>

        <div style="text-align: center; margin-top: 1.5rem; font-size: 0.875rem; color: var(--text-muted);">
            Don't have an account yet? <a href="<%= request.getContextPath() %>/register" style="font-weight: 600; color: var(--ltce-blue);">Sign up as a Student</a>
        </div>

        <!-- Quick 1-Click Institutional Demo Login Panel (Ideal for Evaluator / HOD Demo) -->
        <div class="demo-accounts-panel">
            <div class="demo-panel-header">
                <span class="demo-panel-title">Institutional Demo Logins</span>
                <span class="demo-panel-badge">Quick Test</span>
            </div>
            
            <div class="demo-role-grid">
                <!-- 1. Student Demo Button -->
                <button type="button" id="btnDemoStudent" class="demo-role-btn" onclick="fillDemo('student')">
                    <span class="demo-role-icon">
                        <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                            <path d="M22 10v6M2 10l10-5 10 5-10 5z"/>
                            <path d="M6 12v5c3 3 9 3 12 0v-5"/>
                        </svg>
                    </span>
                    <span>Student</span>
                </button>

                <!-- 2. Club President Toggle Button (Expands Chapter Selector) -->
                <button type="button" id="btnDemoClubPres" class="demo-role-btn" onclick="toggleChapterDrawer(event)">
                    <span class="demo-role-icon">
                        <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                            <path d="M17 21v-2a4 4 0 0 0-4-4H5a4 4 0 0 0-4 4v2"></path>
                            <circle cx="9" cy="7" r="4"></circle>
                            <path d="M23 21v-2a4 4 0 0 0-3-3.87"></path>
                            <path d="M16 3.13a4 4 0 0 1 0 7.75"></path>
                        </svg>
                    </span>
                    <span id="clubPresBtnLabel">Club Pres.</span>
                    <svg id="clubDropdownArrow" width="11" height="11" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5" stroke-linecap="round" stroke-linejoin="round" style="transition: transform 0.2s ease;">
                        <polyline points="6 9 12 15 18 9"></polyline>
                    </svg>
                </button>

                <!-- 3. Super Admin Demo Button -->
                <button type="button" id="btnDemoAdmin" class="demo-role-btn" onclick="fillDemo('admin')">
                    <span class="demo-role-icon">
                        <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                            <path d="M12 22s8-4 8-10V5l-8-3-8 3v7c0 6 8 10 8 10z"></path>
                            <path d="m9 12 2 2 4-4"></path>
                        </svg>
                    </span>
                    <span>Admin</span>
                </button>
            </div>

            <!-- In-Flow Chapter Drawer: Displays all 3 authentic LTCE clubs clearly without clipping -->
            <div id="demoChapterDrawer" class="demo-chapter-drawer" style="display: none;">
                <div class="demo-drawer-header">
                    <span class="demo-drawer-title">Select Club Chapter to Test</span>
                    <span class="demo-drawer-counter">3 Chapters</span>
                </div>

                <div class="demo-chapter-list">
                    <!-- Chapter 1: GDG on Campus LTCE -->
                    <button type="button" id="chapterCard-gdg" class="demo-chapter-card" onclick="selectClub('gdg', 'GDG on Campus LTCE', 'Aarav Patel', 'gdg.president@campusconnect.com', 'gdg123')">
                        <div class="demo-chapter-icon-badge gdg">
                            <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                                <circle cx="12" cy="12" r="10"></circle>
                                <line x1="2" y1="12" x2="22" y2="12"></line>
                                <path d="M12 2a15.3 15.3 0 0 1 4 10 15.3 15.3 0 0 1-4 10 15.3 15.3 0 0 1-4-10 15.3 15.3 0 0 1 4-10z"></path>
                            </svg>
                        </div>
                        <div class="demo-chapter-body">
                            <div class="demo-chapter-name">GDG on Campus LTCE</div>
                            <div class="demo-chapter-sub">Pres. Aarav Patel &bull; Google Dev Groups</div>
                        </div>
                        <svg class="demo-chapter-arrow" width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                            <polyline points="9 18 15 12 9 6"></polyline>
                        </svg>
                    </button>

                    <!-- Chapter 2: AIMSA (CSE AI & ML) -->
                    <button type="button" id="chapterCard-aimsa" class="demo-chapter-card" onclick="selectClub('aimsa', 'AIMSA Student Council', 'Haresh Chavan', 'aimsa.president@campusconnect.com', 'aimsa123')">
                        <div class="demo-chapter-icon-badge aimsa">
                            <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                                <rect x="4" y="4" width="16" height="16" rx="2"></rect>
                                <rect x="9" y="9" width="6" height="6"></rect>
                                <line x1="9" y1="1" x2="9" y2="4"></line>
                                <line x1="15" y1="1" x2="15" y2="4"></line>
                                <line x1="9" y1="20" x2="9" y2="23"></line>
                                <line x1="15" y1="20" x2="15" y2="23"></line>
                                <line x1="20" y1="9" x2="23" y2="9"></line>
                                <line x1="20" y1="14" x2="23" y2="14"></line>
                                <line x1="1" y1="9" x2="4" y2="9"></line>
                                <line x1="1" y1="14" x2="4" y2="14"></line>
                            </svg>
                        </div>
                        <div class="demo-chapter-body">
                            <div class="demo-chapter-name">AIMSA (CSE AI &amp; ML)</div>
                            <div class="demo-chapter-sub">Pres. Haresh Chavan &bull; AIML Dept</div>
                        </div>
                        <svg class="demo-chapter-arrow" width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                            <polyline points="9 18 15 12 9 6"></polyline>
                        </svg>
                    </button>

                    <!-- Chapter 3: CESA Computer Engg -->
                    <button type="button" id="chapterCard-cesa" class="demo-chapter-card" onclick="selectClub('cesa', 'CESA Student Association', 'Tanmay Rane', 'cesa.president@campusconnect.com', 'cesa123')">
                        <div class="demo-chapter-icon-badge cesa">
                            <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                                <rect x="2" y="3" width="20" height="14" rx="2" ry="2"></rect>
                                <line x1="8" y1="21" x2="16" y2="21"></line>
                                <line x1="12" y1="17" x2="12" y2="21"></line>
                                <polyline points="7 8 10 10 7 12"></polyline>
                                <line x1="12" y1="12" x2="16" y2="12"></line>
                            </svg>
                        </div>
                        <div class="demo-chapter-body">
                            <div class="demo-chapter-name">CESA Computer Engg</div>
                            <div class="demo-chapter-sub">Pres. Tanmay Rane &bull; Computer Dept</div>
                        </div>
                        <svg class="demo-chapter-arrow" width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                            <polyline points="9 18 15 12 9 6"></polyline>
                        </svg>
                    </button>
                </div>
            </div>

            <!-- Context Notification for Selected Demo Account -->
            <div id="demoFeedback" class="demo-feedback-banner default">
                <span>Select role or club chapter above for instant test login.</span>
            </div>
        </div>
    </div>
</div>

<script>
function toggleChapterDrawer(e) {
    if (e) {
        e.preventDefault();
        e.stopPropagation();
    }
    var drawer = document.getElementById('demoChapterDrawer');
    var arrow = document.getElementById('clubDropdownArrow');
    var btn = document.getElementById('btnDemoClubPres');
    if (!drawer) return;

    if (drawer.style.display === 'none' || drawer.style.display === '') {
        drawer.style.display = 'block';
        if (arrow) arrow.style.transform = 'rotate(180deg)';
        if (btn) btn.classList.add('active');
        clearOtherBtnActive('btnDemoClubPres');
    } else {
        drawer.style.display = 'none';
        if (arrow) arrow.style.transform = 'rotate(0deg)';
        if (btn) btn.classList.remove('active');
    }
}

function clearOtherBtnActive(exceptId) {
    var ids = ['btnDemoStudent', 'btnDemoClubPres', 'btnDemoAdmin'];
    ids.forEach(function(id) {
        if (id !== exceptId) {
            var b = document.getElementById(id);
            if (b) b.classList.remove('active');
        }
    });
}

function clearChapterSelected() {
    var cards = document.querySelectorAll('.demo-chapter-card');
    cards.forEach(function(c) {
        c.classList.remove('selected');
    });
}

function selectClub(code, clubName, presName, email, pass) {
    document.getElementById('loginEmail').value = email;
    document.getElementById('loginPassword').value = pass;
    
    var btnLabel = document.getElementById('clubPresBtnLabel');
    if (btnLabel) {
        btnLabel.textContent = code.toUpperCase() + ' Pres.';
    }
    
    var btn = document.getElementById('btnDemoClubPres');
    if (btn) btn.classList.add('active');
    clearOtherBtnActive('btnDemoClubPres');
    clearChapterSelected();

    var selectedCard = document.getElementById('chapterCard-' + code);
    if (selectedCard) selectedCard.classList.add('selected');

    var fb = document.getElementById('demoFeedback');
    if (fb) {
        fb.className = 'demo-feedback-banner success';
        fb.innerHTML = '<svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5" stroke-linecap="round" stroke-linejoin="round" style="flex-shrink:0;"><path d="M22 11.08V12a10 10 0 1 1-5.93-9.14"></path><polyline points="22 4 12 14.01 9 11.01"></polyline></svg>' +
                       '<span>Loaded <strong>' + clubName + '</strong> President (' + presName + ')</span>';
    }
}

function fillDemo(role) {
    var drawer = document.getElementById('demoChapterDrawer');
    var arrow = document.getElementById('clubDropdownArrow');
    if (drawer) drawer.style.display = 'none';
    if (arrow) arrow.style.transform = 'rotate(0deg)';
    clearChapterSelected();

    var btnLabel = document.getElementById('clubPresBtnLabel');
    if (btnLabel) {
        btnLabel.textContent = 'Club Pres.';
    }

    if (role === 'student') {
        clearOtherBtnActive('btnDemoStudent');
        var sBtn = document.getElementById('btnDemoStudent');
        if (sBtn) sBtn.classList.add('active');

        document.getElementById('loginEmail').value = 'student@campusconnect.com';
        document.getElementById('loginPassword').value = 'student123';
        var fb = document.getElementById('demoFeedback');
        if (fb) {
            fb.className = 'demo-feedback-banner success';
            fb.innerHTML = '<svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5" stroke-linecap="round" stroke-linejoin="round" style="flex-shrink:0;"><path d="M22 11.08V12a10 10 0 1 1-5.93-9.14"></path><polyline points="22 4 12 14.01 9 11.01"></polyline></svg>' +
                           '<span>Loaded <strong>Student Account</strong> (Rahul Sharma &bull; Computer Engg)</span>';
        }
    } else if (role === 'admin') {
        clearOtherBtnActive('btnDemoAdmin');
        var aBtn = document.getElementById('btnDemoAdmin');
        if (aBtn) aBtn.classList.add('active');

        document.getElementById('loginEmail').value = 'admin@campusconnect.com';
        document.getElementById('loginPassword').value = 'admin123';
        var fb = document.getElementById('demoFeedback');
        if (fb) {
            fb.className = 'demo-feedback-banner success';
            fb.innerHTML = '<svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5" stroke-linecap="round" stroke-linejoin="round" style="flex-shrink:0;"><path d="M22 11.08V12a10 10 0 1 1-5.93-9.14"></path><polyline points="22 4 12 14.01 9 11.01"></polyline></svg>' +
                           '<span>Loaded <strong>Super Admin</strong> (Chief Institutional Administrator)</span>';
        }
    }
}
</script>

<jsp:include page="includes/footer.jsp" />
