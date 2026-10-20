<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
    request.setAttribute("pageTitle", "Institutional Login");
    String error = (String) request.getAttribute("errorMessage");
    String msg = request.getParameter("msg");
    String redirect = request.getParameter("redirect");
    String enteredEmail = (String) request.getAttribute("enteredEmail");
    boolean ENABLE_DEMO_CREDENTIALS = true;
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
                    <div class="brand-feature-text">
                        <strong>Priority Access to Hackathons &amp; Swags</strong>
                        <span>First dibs on flagship hackathons, Devcon passes worth $99, cash prize pools, and exclusive tech swag before limited seats vanish.</span>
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
                        <strong>Clear Duty Leave &amp; Attendance Status</strong>
                        <span>Know upfront if an event is eligible for duty leave. Official attendance records &amp; letters are verified and submitted by the organizing club's documentation team.</span>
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
                        <strong>Build Winning Squads &amp; Skip Group Spam</strong>
                        <span>Team up with top departmental coders and seniors across GDG, AIMSA, CESA &amp; CSI. Instant official circulars and passes without chat clutter.</span>
                    </div>
                </div>
            </div>

            <div class="brand-pane-footer">
                <span>CampusConnect LTCE &bull; Central Ecosystem</span>
                <span style="opacity:0.8;">AY 2026-27</span>
            </div>
        </div>

        <!-- Right Form Pane: Authentication Command Center -->
        <div class="auth-form-pane">
            <div class="auth-form-header">
                <h2 class="auth-form-title">Welcome Back</h2>
                <p class="auth-form-subtitle">Sign in to your student account or official council management desk.</p>
            </div>

            <% if (error != null) { %>
                <div class="alert alert-danger" style="display:flex; align-items:center; gap:8px; margin-bottom:1.25rem;">
                    <span>⚠️</span>
                    <span><%= util.SecurityUtil.escapeHtml(error) %></span>
                </div>
            <% } %>

            <% if ("logged_out".equals(msg)) { %>
                <div class="alert alert-info" style="display:flex; align-items:center; gap:8px; margin-bottom:1.25rem;">
                    <span>🔒</span>
                    <span>You have been signed out securely.</span>
                </div>
            <% } %>

            <% if ("browser_closed".equals(msg)) { %>
                <div class="alert alert-info" style="display:flex; align-items:center; gap:8px; margin-bottom:1.25rem;">
                    <span>🔒</span>
                    <span><strong>Session Terminated:</strong> For your security, your session was signed out because the browser was closed. Please sign in again.</span>
                </div>
            <% } %>

            <% if ("pwd_reset_success".equals(msg)) { %>
                <div class="alert alert-success" style="display:flex; align-items:center; gap:8px; margin-bottom:1.25rem;">
                    <span>&#10003;</span>
                    <span><strong>Success:</strong> Password updated! Please sign in with your new credentials.</span>
                </div>
            <% } %>

            <% if (ENABLE_DEMO_CREDENTIALS) { %>
            <!-- Interactive Segmented Role Portal Switcher -->
            <div style="margin-bottom: 1.25rem;">
                <div style="display:flex; justify-content:space-between; align-items:center; margin-bottom: 6px;">
                    <span style="font-size:0.72rem; font-weight:700; text-transform:uppercase; color:#64748b; letter-spacing:0.04em;">
                        Institutional Quick Portals
                    </span>
                    <span style="font-size:0.65rem; font-weight:700; background:#e2e8f0; color:#475569; padding:2px 6px; border-radius:4px;">
                        Evaluation Testbed
                    </span>
                </div>

                <div class="auth-role-tabs">
                    <button type="button" id="tabRoleStudent" class="auth-role-tab-btn" onclick="selectRoleTab('student')">
                        <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M22 10v6M2 10l10-5 10 5-10 5z"/><path d="M6 12v5c3 3 9 3 12 0v-5"/></svg>
                        <span>Student</span>
                    </button>

                    <button type="button" id="tabRolePresident" class="auth-role-tab-btn president-tab" onclick="openClubSelectorModal()">
                        <span id="presTabInner" style="display:inline-flex; align-items:center; gap:7px;">
                            <svg id="presDefaultIcon" width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M17 21v-2a4 4 0 0 0-4-4H5a4 4 0 0 0-4 4v2"></path><circle cx="9" cy="7" r="4"></circle><path d="M23 21v-2a4 4 0 0 0-3-3.87"></path><path d="M16 3.13a4 4 0 0 1 0 7.75"></path></svg>
                            <img id="presClubLogo" src="" alt="Club Logo" style="display:none; width:18px; height:18px; border-radius:50%; object-fit:contain; background:#fff; border:1px solid #cbd5e1; padding:1px; flex-shrink:0;">
                            <span id="labelPresidentTab">Club Leadership (13) &darr;</span>
                        </span>
                    </button>

                    <button type="button" id="tabRoleAdmin" class="auth-role-tab-btn" onclick="openFacultySelectorModal()">
                        <span id="facultyTabInner" style="display:inline-flex; align-items:center; gap:7px;">
                            <svg id="facultyDefaultIcon" width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M12 22s8-4 8-10V5l-8-3-8 3v7c0 6 8 10 8 10z"></path><path d="m9 12 2 2 4-4"></path></svg>
                            <span id="labelAdminTab">Faculty Leadership (2) &darr;</span>
                        </span>
                    </button>
                </div>

                <!-- Active Loaded Profile Chip with 1-Click Direct Sign In -->
                <div id="activeProfileChip" class="auth-active-chip" style="display:none;">
                    <div style="display:flex; align-items:center; gap:8px;">
                        <span style="font-size:1rem;">⚡</span>
                        <div>
                            <strong id="activeChipTitle" style="display:block; font-size:0.825rem; font-weight:700;">Profile Loaded</strong>
                            <span id="activeChipSub" style="font-size:0.75rem; opacity:0.9;">Credentials ready</span>
                        </div>
                    </div>
                    <button type="button" onclick="submitQuickDemoLogin()" class="btn btn-primary btn-sm" style="font-size:0.75rem; padding:4px 12px; font-weight:700; border-radius:6px; cursor:pointer;" title="Direct Sign In to President Portal without Activation Form">
                        Sign In Now &rarr;
                    </button>
                </div>
            </div>
            <% } %>

            <!-- Manual Sign-In Form -->
            <form id="loginForm" action="<%= request.getContextPath() %>/login" method="POST">
                <input type="hidden" name="csrfToken" value="<%= util.SecurityUtil.getOrCreateCsrfToken(session) %>">
                <input type="hidden" id="evaluatorPreviewInput" name="evaluatorPreview" value="false">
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
                               placeholder="e.g. student.ltce@gmail.com or yourname@gmail.com" required 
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

<!-- ========================================================================================= -->
<!-- INTERACTIVE CLUB LEADERSHIP PORTAL MODAL (13 AUTHENTIC CHAPTERS) -->
<!-- ========================================================================================= -->
<div id="clubLeadershipModal" class="club-modal-overlay" style="display:none;" onclick="handleModalBackdropClick(event)">
    <div class="club-modal-card" onclick="event.stopPropagation()">
        
        <div class="club-modal-header">
            <div style="display:flex; align-items:center; gap:12px;">
                <div style="width:36px; height:36px; border-radius:10px; background:#eff6ff; color:#2563eb; display:flex; align-items:center; justify-content:center; flex-shrink:0;">
                    <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                        <path d="M12 22s8-4 8-10V5l-8-3-8 3v7c0 6 8 10 8 10z"></path>
                    </svg>
                </div>
                <div>
                    <h3 style="margin:0; font-size:1.15rem; font-weight:800; color:var(--ltce-navy);">
                        Official Student Chapter Leadership
                    </h3>
                    <p style="margin:2px 0 0; font-size:0.8rem; color:#64748b;">
                        Select an authentic LTCE student chapter to test designated council capabilities.
                    </p>
                </div>
            </div>
            <button type="button" onclick="closeClubSelectorModal()" style="background:#f1f5f9; border:none; width:32px; height:32px; border-radius:50%; cursor:pointer; font-size:1.1rem; display:flex; align-items:center; justify-content:center; color:#64748b;">
                &times;
            </button>
        </div>

        <!-- Filter Search Bar -->
        <div style="padding: 10px 1.5rem; background: #fff; border-bottom: 1px solid #f1f5f9;">
            <div style="position:relative;">
                <input type="text" id="clubFilterInput" onkeyup="filterClubCards()" placeholder="Search club by name, acronym or branch (e.g. CESA, GDG, AIML)..." style="width:100%; padding: 8px 12px 8px 36px; border: 1px solid #cbd5e1; border-radius: 8px; font-size: 0.85rem;">
                <svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="#94a3b8" stroke-width="2" style="position:absolute; left:12px; top:50%; transform:translateY(-50%); pointer-events:none;"><circle cx="11" cy="11" r="8"></circle><line x1="21" y1="21" x2="16.65" y2="16.65"></line></svg>
            </div>
        </div>

        <div class="club-modal-body" id="clubModalBody">
            
            <!-- Category 1: Departmental Student Bodies -->
            <div class="demo-section-header" style="font-size:0.75rem; font-weight:800; color:#475569; text-transform:uppercase; letter-spacing:0.05em; margin: 0.5rem 0 0.75rem;">
                Departmental Associations (Branch Councils)
            </div>

            <!-- Chapter 1: CESA -->
            <div class="demo-chapter-card" data-search="cesa computer engineering student association ansh varma shivam ray">
                <div class="demo-chapter-logo-badge">
                    <img src="<%= request.getContextPath() %>/images/clubs/cesa.png" alt="CESA" class="demo-chapter-logo-img">
                </div>
                <div class="demo-chapter-body">
                    <div class="demo-chapter-name">CESA &bull; Computer Engineering</div>
                    <div class="demo-chapter-sub">Computer Engineering Student Association</div>
                    <div class="demo-leader-pills">
                        <span class="demo-leader-pill" onclick="pickLeader('cesa', 'CESA Computer Engg', 'Ansh Varma', 'cesa.president@gmail.com', 'ltce@2026', 'Lead')">
                            Ansh Varma <span class="pill-role">(Lead)</span>
                        </span>
                        <span class="demo-leader-pill" onclick="pickLeader('cesa', 'CESA Computer Engg', 'Shivam Ray', 'cesa.colead@gmail.com', 'ltce@2026', 'Co-Lead')">
                            Shivam Ray <span class="pill-role">(Co-Lead)</span>
                        </span>
                    </div>
                </div>
            </div>

            <!-- Chapter 2: AIMSA -->
            <div class="demo-chapter-card" data-search="aimsa cse ai ml artificial intelligence saniya pawar ved ringne">
                <div class="demo-chapter-logo-badge">
                    <img src="<%= request.getContextPath() %>/images/clubs/aimsa.png" alt="AIMSA" class="demo-chapter-logo-img">
                </div>
                <div class="demo-chapter-body">
                    <div class="demo-chapter-name">AIMSA &bull; CSE (AI &amp; ML)</div>
                    <div class="demo-chapter-sub">Artificial Intelligence &amp; Machine Learning Council</div>
                    <div class="demo-leader-pills">
                        <span class="demo-leader-pill" onclick="pickLeader('aimsa', 'AIMSA (CSE AI & ML)', 'Saniya Pawar', 'aimsa.president@gmail.com', 'ltce@2026', 'Lead')">
                            Saniya Pawar <span class="pill-role">(Lead)</span>
                        </span>
                        <span class="demo-leader-pill" onclick="pickLeader('aimsa', 'AIMSA (CSE AI & ML)', 'Ved Ringne', 'aimsa.colead@gmail.com', 'ltce@2026', 'Co-Lead')">
                            Ved Ringne <span class="pill-role">(Co-Lead)</span>
                        </span>
                    </div>
                </div>
            </div>

            <!-- Chapter 3: DSSA -->
            <div class="demo-chapter-card" data-search="dssa cse data science ankur singh analytics">
                <div class="demo-chapter-logo-badge">
                    <img src="<%= request.getContextPath() %>/images/clubs/dssa.png" alt="DSSA" class="demo-chapter-logo-img">
                </div>
                <div class="demo-chapter-body">
                    <div class="demo-chapter-name">DSSA &bull; CSE (Data Science)</div>
                    <div class="demo-chapter-sub">Data Science Student Association</div>
                    <div class="demo-leader-pills">
                        <span class="demo-leader-pill" onclick="pickLeader('dssa', 'DSSA (Data Science)', 'Ankur Singh', 'dssa.president@gmail.com', 'ltce@2026', 'Lead')">
                            Ankur Singh <span class="pill-role">(Lead)</span>
                        </span>
                    </div>
                </div>
            </div>

            <!-- Chapter 4: CSI AIML Chapter -->
            <div class="demo-chapter-card" data-search="csi aiml lucky wagh sujal chand computer society of india">
                <div class="demo-chapter-logo-badge">
                    <img src="<%= request.getContextPath() %>/images/clubs/csi.png" alt="CSI AIML" class="demo-chapter-logo-img">
                </div>
                <div class="demo-chapter-body">
                    <div class="demo-chapter-name">CSI AIML Chapter</div>
                    <div class="demo-chapter-sub">Computer Society of India &bull; AI/ML Wing</div>
                    <div class="demo-leader-pills">
                        <span class="demo-leader-pill" onclick="pickLeader('csiaiml', 'CSI AIML Chapter', 'Lucky Wagh', 'csi.aiml.president@gmail.com', 'ltce@2026', 'Lead')">
                            Lucky Wagh <span class="pill-role">(Lead)</span>
                        </span>
                        <span class="demo-leader-pill" onclick="pickLeader('csiaiml', 'CSI AIML Chapter', 'Sujal Chand', 'csi.aiml.colead@gmail.com', 'ltce@2026', 'Co-Lead')">
                            Sujal Chand <span class="pill-role">(Co-Lead)</span>
                        </span>
                    </div>
                </div>
            </div>

            <!-- Chapter 5: CSI CESA Chapter -->
            <div class="demo-chapter-card" data-search="csi cesa harsh singh aadarsh pal computer society of india">
                <div class="demo-chapter-logo-badge">
                    <img src="<%= request.getContextPath() %>/images/clubs/csi.png" alt="CSI CESA" class="demo-chapter-logo-img">
                </div>
                <div class="demo-chapter-body">
                    <div class="demo-chapter-name">CSI CESA Chapter</div>
                    <div class="demo-chapter-sub">Computer Society of India &bull; CESA Wing</div>
                    <div class="demo-leader-pills">
                        <span class="demo-leader-pill" onclick="pickLeader('csicesa', 'CSI CESA Chapter', 'Harsh Singh', 'csi.cesa.president@gmail.com', 'ltce@2026', 'Lead')">
                            Harsh Singh <span class="pill-role">(Lead)</span>
                        </span>
                        <span class="demo-leader-pill" onclick="pickLeader('csicesa', 'CSI CESA Chapter', 'Aadarsh Pal', 'csi.cesa.colead@gmail.com', 'ltce@2026', 'Co-Lead')">
                            Aadarsh Pal <span class="pill-role">(Co-Lead)</span>
                        </span>
                    </div>
                </div>
            </div>

            <!-- Category 2: Tech & Global Developer Chapters -->
            <div class="demo-section-header" style="font-size:0.75rem; font-weight:800; color:#475569; text-transform:uppercase; letter-spacing:0.05em; margin: 1.25rem 0 0.75rem;">
                Global Developer Societies &amp; Technical Wings
            </div>

            <!-- Chapter 6: GDG on Campus LTCE (3 Organizers) -->
            <div class="demo-chapter-card" data-search="gdg on campus google developer groups harsh singh ananya agarwal aadarsh pal open source flutter">
                <div class="demo-chapter-logo-badge">
                    <img src="<%= request.getContextPath() %>/images/clubs/gdg.png" alt="GDG" class="demo-chapter-logo-img">
                </div>
                <div class="demo-chapter-body">
                    <div class="demo-chapter-name">GDG on Campus LTCE</div>
                    <div class="demo-chapter-sub">Google Developer Groups &bull; 3 Organizers</div>
                    <div class="demo-leader-pills">
                        <span class="demo-leader-pill" onclick="pickLeader('gdg', 'GDG on Campus LTCE', 'Harsh Singh', 'gdg.president@gmail.com', 'ltce@2026', 'Organizer')">
                            Harsh Singh <span class="pill-role">(Org)</span>
                        </span>
                        <span class="demo-leader-pill" onclick="pickLeader('gdg', 'GDG on Campus LTCE', 'Ananya Agarwal', 'gdg.colead@gmail.com', 'ltce@2026', 'Organizer')">
                            Ananya Agarwal <span class="pill-role">(Org)</span>
                        </span>
                        <span class="demo-leader-pill" onclick="pickLeader('gdg', 'GDG on Campus LTCE', 'Aadarsh Pal', 'gdg.organizer3@gmail.com', 'ltce@2026', 'Organizer')">
                            Aadarsh Pal <span class="pill-role">(Org)</span>
                        </span>
                    </div>
                </div>
            </div>

            <!-- Chapter 7: GFG Student Chapter -->
            <div class="demo-chapter-card" data-search="gfg geeksforgeeks nitish jha dsa competitive programming">
                <div class="demo-chapter-logo-badge">
                    <img src="<%= request.getContextPath() %>/images/clubs/gfg.png" alt="GFG" class="demo-chapter-logo-img">
                </div>
                <div class="demo-chapter-body">
                    <div class="demo-chapter-name">GFG Student Chapter</div>
                    <div class="demo-chapter-sub">GeeksforGeeks Student Chapter &bull; DSA &amp; CP</div>
                    <div class="demo-leader-pills">
                        <span class="demo-leader-pill" onclick="pickLeader('gfg', 'GFG Student Chapter', 'Nitish Jha', 'gfg.president@gmail.com', 'ltce@2026', 'Lead')">
                            Nitish Jha <span class="pill-role">(Lead)</span>
                        </span>
                    </div>
                </div>
            </div>

            <!-- Chapter 8: Technical Vidya -->
            <div class="demo-chapter-card" data-search="technical vidya techvidya nikhilesh pal anushka jadhav hardware software">
                <div class="demo-chapter-logo-badge">
                    <img src="<%= request.getContextPath() %>/images/clubs/technical_vidya.png" alt="Technical Vidya" class="demo-chapter-logo-img">
                </div>
                <div class="demo-chapter-body">
                    <div class="demo-chapter-name">Technical Vidya</div>
                    <div class="demo-chapter-sub">Technical Society &amp; Skill Development</div>
                    <div class="demo-leader-pills">
                        <span class="demo-leader-pill" onclick="pickLeader('techvidya', 'Technical Vidya', 'Nikhilesh Pal', 'techvidya.president@gmail.com', 'ltce@2026', 'Lead')">
                            Nikhilesh Pal <span class="pill-role">(Lead)</span>
                        </span>
                        <span class="demo-leader-pill" onclick="pickLeader('techvidya', 'Technical Vidya', 'Anushka Jadhav', 'techvidya.colead@gmail.com', 'ltce@2026', 'Co-Lead')">
                            Anushka Jadhav <span class="pill-role">(Co-Lead)</span>
                        </span>
                    </div>
                </div>
            </div>

            <!-- Chapter 9: AWS SBG LTCE -->
            <div class="demo-chapter-card" data-search="aws sbg amazon web services meet vishwakarma cloud devops">
                <div class="demo-chapter-logo-badge">
                    <img src="<%= request.getContextPath() %>/images/clubs/aws_sbg.png" alt="AWS SBG" class="demo-chapter-logo-img">
                </div>
                <div class="demo-chapter-body">
                    <div class="demo-chapter-name">AWS SBG LTCE</div>
                    <div class="demo-chapter-sub">AWS Student Builder Guild &bull; Cloud &amp; Serverless</div>
                    <div class="demo-leader-pills">
                        <span class="demo-leader-pill" onclick="pickLeader('aws', 'AWS SBG LTCE', 'Meet Vishwakarma', 'aws.president@gmail.com', 'ltce@2026', 'Lead')">
                            Meet Vishwakarma <span class="pill-role">(Lead)</span>
                        </span>
                    </div>
                </div>
            </div>

            <!-- Category 3: Special Focus & Councils -->
            <div class="demo-section-header" style="font-size:0.75rem; font-weight:800; color:#475569; text-transform:uppercase; letter-spacing:0.05em; margin: 1.25rem 0 0.75rem;">
                Entrepreneurship, Culture &amp; Careers
            </div>

            <!-- Chapter 10: E-CELL LTCE -->
            <div class="demo-chapter-card" data-search="ecell e-cell pari tiwari raghvendra k awasthi startup entrepreneurship iit bombay">
                <div class="demo-chapter-logo-badge">
                    <img src="<%= request.getContextPath() %>/images/clubs/ecell.png" alt="E-CELL" class="demo-chapter-logo-img">
                </div>
                <div class="demo-chapter-body">
                    <div class="demo-chapter-name">E-CELL LTCE</div>
                    <div class="demo-chapter-sub">Entrepreneurship Cell &bull; 2 Presidents</div>
                    <div class="demo-leader-pills">
                        <span class="demo-leader-pill" onclick="pickLeader('ecell', 'E-CELL LTCE', 'Pari Tiwari', 'ecell.president@gmail.com', 'ltce@2026', 'President')">
                            Pari Tiwari <span class="pill-role">(President)</span>
                        </span>
                        <span class="demo-leader-pill" onclick="pickLeader('ecell', 'E-CELL LTCE', 'Raghvendra K Awasthi', 'ecell.colead@gmail.com', 'ltce@2026', 'President')">
                            Raghvendra K Awasthi <span class="pill-role">(President)</span>
                        </span>
                    </div>
                </div>
            </div>

            <!-- Chapter 11: The English Club -->
            <div class="demo-chapter-card" data-search="the english club rutuja chopdekar literary debates public speaking">
                <div class="demo-chapter-logo-badge">
                    <img src="<%= request.getContextPath() %>/images/clubs/english_club.png" alt="The English Club" class="demo-chapter-logo-img">
                </div>
                <div class="demo-chapter-body">
                    <div class="demo-chapter-name">The English Club</div>
                    <div class="demo-chapter-sub">Literary, Debates &amp; Anchoring Society</div>
                    <div class="demo-leader-pills">
                        <span class="demo-leader-pill" onclick="pickLeader('english', 'The English Club', 'Rutuja Chopdekar', 'english.president@gmail.com', 'ltce@2026', 'Lead')">
                            Rutuja Chopdekar <span class="pill-role">(Lead)</span>
                        </span>
                    </div>
                </div>
            </div>

            <!-- Chapter 12: IIC LTCE -->
            <div class="demo-chapter-card" data-search="iic innovation council mitali joshi ministry of education patents">
                <div class="demo-chapter-logo-badge">
                    <img src="<%= request.getContextPath() %>/images/clubs/iic.png" alt="IIC" class="demo-chapter-logo-img">
                </div>
                <div class="demo-chapter-body">
                    <div class="demo-chapter-name">IIC LTCE (Innovation Council)</div>
                    <div class="demo-chapter-sub">Institution's Innovation Council &bull; MoE</div>
                    <div class="demo-leader-pills">
                        <span class="demo-leader-pill" onclick="pickLeader('iic', 'IIC LTCE (Innovation Council)', 'Mitali Joshi', 'iic.president@gmail.com', 'ltce@2026', 'Lead')">
                            Mitali Joshi <span class="pill-role">(Lead)</span>
                        </span>
                    </div>
                </div>
            </div>

            <!-- Chapter 13: T&P Placement Wing -->
            <div class="demo-chapter-card" data-search="tnp training placement cell hemant more jobs crt interviews">
                <div class="demo-chapter-logo-badge">
                    <img src="<%= request.getContextPath() %>/images/clubs/tnp.png" alt="T&P Cell" class="demo-chapter-logo-img">
                </div>
                <div class="demo-chapter-body">
                    <div class="demo-chapter-name">T&amp;P Cell (Central Placement Wing)</div>
                    <div class="demo-chapter-sub">Corporate Relations, Training &amp; Placements</div>
                    <div class="demo-leader-pills">
                        <span class="demo-leader-pill" onclick="pickLeader('tnp', 'Training & Placement Cell', 'Hemant More', 'tnp.lead@gmail.com', 'ltce@2026', 'Lead')">
                            Hemant More <span class="pill-role">(Lead)</span>
                        </span>
                    </div>
                </div>
            </div>

        </div>

    </div>
</div>

<!-- ========================================================================================= -->
<!-- INTERACTIVE FACULTY LEADERSHIP PORTAL MODAL (2 OFFICIAL FACULTY COORDINATORS)             -->
<!-- ========================================================================================= -->
<div id="facultyLeadershipModal" class="club-modal-overlay" style="display:none;" onclick="handleFacultyModalBackdrop(event)">
    <div class="club-modal-card" style="max-width: 580px;" onclick="event.stopPropagation()">
        
        <div class="club-modal-header">
            <div style="display:flex; align-items:center; gap:12px;">
                <div style="width:36px; height:36px; border-radius:10px; background:#eff6ff; color:#1e40af; display:flex; align-items:center; justify-content:center; flex-shrink:0;">
                    <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                        <path d="M12 22s8-4 8-10V5l-8-3-8 3v7c0 6 8 10 8 10z"></path><path d="m9 12 2 2 4-4"></path>
                    </svg>
                </div>
                <div>
                    <h3 style="margin:0; font-size:1.15rem; font-weight:800; color:var(--ltce-navy);">
                        Central Faculty Administration (2)
                    </h3>
                    <p style="margin:2px 0 0; font-size:0.8rem; color:#64748b;">
                        Select a designated institutional administrator to test central coordination capabilities.
                    </p>
                </div>
            </div>
            <button type="button" onclick="closeFacultySelectorModal()" style="background:#f1f5f9; border:none; width:32px; height:32px; border-radius:50%; cursor:pointer; font-size:1.1rem; display:flex; align-items:center; justify-content:center; color:#64748b;">
                &times;
            </button>
        </div>

        <div class="club-modal-body" style="padding: 1.25rem 1.5rem; display:flex; flex-direction:column; gap:12px;">
            
            <!-- Faculty 1 Card -->
            <div class="demo-chapter-card" style="border: 1.5px solid #bfdbfe; background: #f8fafc; border-radius: 10px; padding: 12px 14px; display:flex; align-items:center; gap:14px; cursor:pointer; transition:all 0.2s ease;" onclick="pickFaculty('admin1', 'Faculty Coordinator 1', 'Dr. Subhash K. Shinde', 'admin.ltce@gmail.com', 'admin123', 'Principal & Chief Admin')">
                <div style="width:48px; height:48px; border-radius:10px; background:#fff; border:1px solid #cbd5e1; display:flex; align-items:center; justify-content:center; flex-shrink:0; padding:3px;">
                    <img src="<%= request.getContextPath() %>/images/ltce_official_logo.png" alt="LTCE Logo" style="width:100%; height:100%; object-fit:contain;">
                </div>
                <div style="flex:1;">
                    <div style="display:flex; align-items:center; justify-content:space-between; margin-bottom:2px;">
                        <span style="font-weight:800; font-size:0.9rem; color:#082c50;">Faculty Admin 1 &bull; Super Admin</span>
                        <span style="font-size:0.7rem; font-weight:800; background:#dbeafe; color:#1e40af; padding:2px 8px; border-radius:12px;">Chief Admin</span>
                    </div>
                    <div style="font-size:0.825rem; font-weight:700; color:#1e293b;">Dr. Subhash K. Shinde</div>
                    <div style="font-size:0.75rem; color:#64748b; margin-top:1px;">admin.ltce@gmail.com &bull; Pass: admin123</div>
                </div>
                <div style="font-size:0.85rem; font-weight:800; color:#2563eb;">&rarr;</div>
            </div>

            <!-- Faculty 2 Card -->
            <div class="demo-chapter-card" style="border: 1.5px solid #bbf7d0; background: #f8fafc; border-radius: 10px; padding: 12px 14px; display:flex; align-items:center; gap:14px; cursor:pointer; transition:all 0.2s ease;" onclick="pickFaculty('admin2', 'Faculty Coordinator 2', 'Dr. Prerana Shrivastava', 'faculty2.ltce@gmail.com', 'admin123', 'Faculty Convener')">
                <div style="width:48px; height:48px; border-radius:10px; background:#fff; border:1px solid #cbd5e1; display:flex; align-items:center; justify-content:center; flex-shrink:0; padding:3px;">
                    <img src="<%= request.getContextPath() %>/images/ltce_official_logo.png" alt="LTCE Logo" style="width:100%; height:100%; object-fit:contain;">
                </div>
                <div style="flex:1;">
                    <div style="display:flex; align-items:center; justify-content:space-between; margin-bottom:2px;">
                        <span style="font-weight:800; font-size:0.9rem; color:#082c50;">Faculty Admin 2 &bull; Super Admin</span>
                        <span style="font-size:0.7rem; font-weight:800; background:#dcfce7; color:#166534; padding:2px 8px; border-radius:12px;">Convener</span>
                    </div>
                    <div style="font-size:0.825rem; font-weight:700; color:#1e293b;">Dr. Prerana Shrivastava</div>
                    <div style="font-size:0.75rem; color:#64748b; margin-top:1px;">faculty2.ltce@gmail.com &bull; Pass: admin123</div>
                </div>
                <div style="font-size:0.85rem; font-weight:800; color:#16a34a;">&rarr;</div>
            </div>

        </div>
    </div>
</div>

<script>
// Role Selection Controller
function submitQuickDemoLogin() {
    var input = document.getElementById('evaluatorPreviewInput');
    if (input) input.value = 'true';
    var redirectInput = document.querySelector('#loginForm input[name="redirect"]');
    if (redirectInput) {
        redirectInput.value = '';
    }
    document.getElementById('loginForm').submit();
}

function selectRoleTab(role) {
    resetPresidentTabVisuals();
    resetFacultyTabVisuals();
    var tabs = document.querySelectorAll('.auth-role-tab-btn');
    tabs.forEach(function(t) { t.classList.remove('active'); });

    var targetBtn = document.getElementById(role === 'student' ? 'tabRoleStudent' : 'tabRoleAdmin');
    if (targetBtn) targetBtn.classList.add('active');

    var emailInput = document.getElementById('loginEmail');
    var passInput = document.getElementById('loginPassword');
    var chip = document.getElementById('activeProfileChip');
    var chipTitle = document.getElementById('activeChipTitle');
    var chipSub = document.getElementById('activeChipSub');

    if (role === 'student') {
        emailInput.value = 'student.ltce@gmail.com';
        passInput.value = 'student123';
        chip.style.display = 'flex';
        chip.className = 'auth-active-chip';
        chipTitle.innerText = 'Rahul Sharma (Student Account)';
        chipSub.innerText = 'TE Computer Engineering • student.ltce@gmail.com';
    } else if (role === 'admin') {
        pickFaculty('admin1', 'Faculty Coordinator 1', 'Dr. Subhash K. Shinde', 'admin.ltce@gmail.com', 'admin123', 'Principal & Chief Admin');
    }
}

// Modal Controllers for Faculty Leadership
function openFacultySelectorModal() {
    var modal = document.getElementById('facultyLeadershipModal');
    if (modal) {
        modal.style.display = 'flex';
        document.body.style.overflow = 'hidden';
    }
}

function closeFacultySelectorModal() {
    var modal = document.getElementById('facultyLeadershipModal');
    if (modal) {
        modal.style.display = 'none';
        document.body.style.overflow = '';
    }
}

function handleFacultyModalBackdrop(e) {
    if (e.target.id === 'facultyLeadershipModal') {
        closeFacultySelectorModal();
    }
}

function pickFaculty(facCode, facTitle, leaderName, email, pass, roleLabel) {
    document.getElementById('loginEmail').value = email;
    document.getElementById('loginPassword').value = pass;

    resetPresidentTabVisuals();
    var tabs = document.querySelectorAll('.auth-role-tab-btn');
    tabs.forEach(function(t) { t.classList.remove('active'); });
    var adminBtn = document.getElementById('tabRoleAdmin');
    if (adminBtn) adminBtn.classList.add('active');

    var tabLabel = document.getElementById('labelAdminTab');
    if (tabLabel) {
        tabLabel.innerText = leaderName.replace('Dr. ', '') + ' ✓';
    }

    var chip = document.getElementById('activeProfileChip');
    var chipTitle = document.getElementById('activeChipTitle');
    var chipSub = document.getElementById('activeChipSub');
    chip.style.display = 'flex';
    chip.className = 'auth-active-chip admin-chip';
    chipTitle.innerText = leaderName + ' (' + facTitle + ')';
    chipSub.innerText = email + ' • Pass: ' + pass;

    closeFacultySelectorModal();

    setTimeout(function() {
        chip.scrollIntoView({ behavior: 'smooth', block: 'nearest' });
    }, 50);
}

function resetFacultyTabVisuals() {
    var tabLabel = document.getElementById('labelAdminTab');
    if (tabLabel) tabLabel.innerText = 'Faculty Leadership (2) ↓';
}

// Modal Controllers for Club Leadership
function openClubSelectorModal() {
    var modal = document.getElementById('clubLeadershipModal');
    if (modal) {
        modal.style.display = 'flex';
        document.body.style.overflow = 'hidden';
        setTimeout(function() {
            var search = document.getElementById('clubFilterInput');
            if (search) search.focus();
        }, 100);
    }
}

function closeClubSelectorModal() {
    var modal = document.getElementById('clubLeadershipModal');
    if (modal) {
        modal.style.display = 'none';
        document.body.style.overflow = '';
    }
}

function handleModalBackdropClick(e) {
    if (e.target.id === 'clubLeadershipModal') {
        closeClubSelectorModal();
    }
}

function filterClubCards() {
    var filter = document.getElementById('clubFilterInput').value.toLowerCase().trim();
    var cards = document.querySelectorAll('#clubModalBody .demo-chapter-card');
    cards.forEach(function(card) {
        var text = (card.getAttribute('data-search') || '') + ' ' + card.innerText.toLowerCase();
        card.style.display = (filter === '' || text.indexOf(filter) !== -1) ? 'flex' : 'none';
    });
}

// Map clubCode to authentic logo filename
var clubLogoMap = {
    'cesa': 'cesa.png',
    'aimsa': 'aimsa.png',
    'dssa': 'dssa.png',
    'csiaiml': 'csi.png',
    'csicesa': 'csi.png',
    'gdg': 'gdg.png',
    'gfg': 'gfg.png',
    'aws': 'aws.png',
    'awssbg': 'aws.png',
    'ecell': 'ecell.png',
    'english': 'english_club.png',
    'cultural': 'cultural_club.png',
    'techvidya': 'technical_vidya.png',
    'technicalvidya': 'technical_vidya.png',
    'iic': 'iic.png',
    'tnp': 'tnp.png'
};

function pickLeader(clubCode, clubTitle, leaderName, email, pass, roleLabel, explicitLogo) {
    document.getElementById('loginEmail').value = email;
    document.getElementById('loginPassword').value = pass;

    resetFacultyTabVisuals();
    var tabs = document.querySelectorAll('.auth-role-tab-btn');
    tabs.forEach(function(t) { t.classList.remove('active'); });
    var presBtn = document.getElementById('tabRolePresident');
    if (presBtn) presBtn.classList.add('active');

    // Display authentic club logo in tab pill and hide default icon
    var defaultIcon = document.getElementById('presDefaultIcon');
    var clubLogoImg = document.getElementById('presClubLogo');
    var tabLabel = document.getElementById('labelPresidentTab');
    var logoFile = explicitLogo || clubLogoMap[clubCode] || (clubCode + '.png');

    if (defaultIcon) defaultIcon.style.display = 'none';
    if (clubLogoImg) {
        clubLogoImg.src = '<%= request.getContextPath() %>/images/clubs/' + logoFile;
        clubLogoImg.style.display = 'inline-block';
    }
    if (tabLabel) {
        tabLabel.innerText = clubTitle + ' ✓';
    }

    var chip = document.getElementById('activeProfileChip');
    var chipTitle = document.getElementById('activeChipTitle');
    var chipSub = document.getElementById('activeChipSub');
    chip.style.display = 'flex';
    chip.className = 'auth-active-chip';
    chipTitle.innerText = leaderName + ' (' + clubTitle + ' ' + (roleLabel || 'Lead') + ')';
    chipSub.innerText = email + ' • Pass: ltce@2026';

    closeClubSelectorModal();

    // Smooth scroll to action
    setTimeout(function() {
        chip.scrollIntoView({ behavior: 'smooth', block: 'nearest' });
    }, 50);
}

function resetPresidentTabVisuals() {
    var defaultIcon = document.getElementById('presDefaultIcon');
    var clubLogoImg = document.getElementById('presClubLogo');
    var tabLabel = document.getElementById('labelPresidentTab');
    if (defaultIcon) defaultIcon.style.display = 'inline-block';
    if (clubLogoImg) clubLogoImg.style.display = 'none';
    if (tabLabel) tabLabel.innerText = 'Club Leadership (13) ↓';
}

// Password Visibility Toggle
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

// Auto-fill student by default if URL param or first time
document.addEventListener('DOMContentLoaded', function() {
    var emailField = document.getElementById('loginEmail');
    if (!emailField.value) {
        selectRoleTab('student');
    }
});
</script>

<jsp:include page="includes/footer.jsp" />
