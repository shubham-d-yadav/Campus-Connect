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
                <div class="brand-college-tag">
                    <span>🏛️</span>
                    <span>Autonomous Institute &bull; Univ of Mumbai</span>
                </div>
                <h1 class="brand-college-title">Lokmanya Tilak College of Engineering</h1>
                <p class="brand-college-sub">Sector 4, Vikas Nagar, Koparkhairane, Navi Mumbai &bull; NAAC Accredited</p>
            </div>

            <div class="brand-feature-list">
                <div class="brand-feature-item">
                    <div class="brand-feature-icon">🏛️</div>
                    <div class="brand-feature-text">
                        <strong>13 Official Student Chapters</strong>
                        <span>Governed by authentic department councils: CESA, AIMSA, DSSA, CSI, GDG, GFG, AWS SBG, E-Cell &amp; more.</span>
                    </div>
                </div>

                <div class="brand-feature-item">
                    <div class="brand-feature-icon">⚡</div>
                    <div class="brand-feature-text">
                        <strong>Verified Activity Duty Leaves</strong>
                        <span>Official attendance recorded for institute duty leave approvals and semester academic moderation.</span>
                    </div>
                </div>

                <div class="brand-feature-item">
                    <div class="brand-feature-icon">📢</div>
                    <div class="brand-feature-text">
                        <strong>Direct WhatsApp Broadcasts</strong>
                        <span>Real-time notices, hackathons, and certified workshops directly from student chapter leaders.</span>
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
                        <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M17 21v-2a4 4 0 0 0-4-4H5a4 4 0 0 0-4 4v2"></path><circle cx="9" cy="7" r="4"></circle><path d="M23 21v-2a4 4 0 0 0-3-3.87"></path><path d="M16 3.13a4 4 0 0 1 0 7.75"></path></svg>
                        <span id="labelPresidentTab">Club Leadership (13) &darr;</span>
                    </button>

                    <button type="button" id="tabRoleAdmin" class="auth-role-tab-btn" onclick="selectRoleTab('admin')">
                        <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M12 22s8-4 8-10V5l-8-3-8 3v7c0 6 8 10 8 10z"></path><path d="m9 12 2 2 4-4"></path></svg>
                        <span>Admin</span>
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
                    <button type="button" onclick="document.getElementById('loginForm').submit()" class="btn btn-primary btn-sm" style="font-size:0.75rem; padding:4px 12px; font-weight:700; border-radius:6px; cursor:pointer;">
                        Sign In Now &rarr;
                    </button>
                </div>
            </div>
            <% } %>

            <!-- Manual Sign-In Form -->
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
                               placeholder="e.g. roll_no@ltce.in or student@campusconnect.com" required 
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
            <div>
                <h3 style="margin:0; font-size:1.15rem; font-weight:800; color:var(--ltce-navy); display:flex; align-items:center; gap:8px;">
                    <span>🏛️</span>
                    <span>Official Club Leadership Portals</span>
                </h3>
                <p style="margin:2px 0 0; font-size:0.8rem; color:#64748b;">
                    Select an authentic LTCE student chapter to test designated council capabilities.
                </p>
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
                        <span class="demo-leader-pill" onclick="pickLeader('cesa', 'CESA Computer Engg', 'Ansh Varma', 'cesa.president@campusconnect.com', 'ltce@2026', 'Lead')">
                            Ansh Varma <span class="pill-role">(Lead)</span>
                        </span>
                        <span class="demo-leader-pill" onclick="pickLeader('cesa', 'CESA Computer Engg', 'Shivam Ray', 'cesa.colead@campusconnect.com', 'ltce@2026', 'Co-Lead')">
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
                        <span class="demo-leader-pill" onclick="pickLeader('aimsa', 'AIMSA (CSE AI & ML)', 'Saniya Pawar', 'aimsa.president@campusconnect.com', 'ltce@2026', 'Lead')">
                            Saniya Pawar <span class="pill-role">(Lead)</span>
                        </span>
                        <span class="demo-leader-pill" onclick="pickLeader('aimsa', 'AIMSA (CSE AI & ML)', 'Ved Ringne', 'aimsa.colead@campusconnect.com', 'ltce@2026', 'Co-Lead')">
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
                        <span class="demo-leader-pill" onclick="pickLeader('dssa', 'DSSA (Data Science)', 'Ankur Singh', 'dssa.president@campusconnect.com', 'ltce@2026', 'Lead')">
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
                        <span class="demo-leader-pill" onclick="pickLeader('csiaiml', 'CSI AIML Chapter', 'Lucky Wagh', 'csi.aiml.president@campusconnect.com', 'ltce@2026', 'Lead')">
                            Lucky Wagh <span class="pill-role">(Lead)</span>
                        </span>
                        <span class="demo-leader-pill" onclick="pickLeader('csiaiml', 'CSI AIML Chapter', 'Sujal Chand', 'csi.aiml.colead@campusconnect.com', 'ltce@2026', 'Co-Lead')">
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
                        <span class="demo-leader-pill" onclick="pickLeader('csicesa', 'CSI CESA Chapter', 'Harsh Singh', 'csi.cesa.president@campusconnect.com', 'ltce@2026', 'Lead')">
                            Harsh Singh <span class="pill-role">(Lead)</span>
                        </span>
                        <span class="demo-leader-pill" onclick="pickLeader('csicesa', 'CSI CESA Chapter', 'Aadarsh Pal', 'csi.cesa.colead@campusconnect.com', 'ltce@2026', 'Co-Lead')">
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
                        <span class="demo-leader-pill" onclick="pickLeader('gdg', 'GDG on Campus LTCE', 'Harsh Singh', 'gdg.president@campusconnect.com', 'ltce@2026', 'Organizer')">
                            Harsh Singh <span class="pill-role">(Org)</span>
                        </span>
                        <span class="demo-leader-pill" onclick="pickLeader('gdg', 'GDG on Campus LTCE', 'Ananya Agarwal', 'gdg.colead@campusconnect.com', 'ltce@2026', 'Organizer')">
                            Ananya Agarwal <span class="pill-role">(Org)</span>
                        </span>
                        <span class="demo-leader-pill" onclick="pickLeader('gdg', 'GDG on Campus LTCE', 'Aadarsh Pal', 'gdg.organizer3@campusconnect.com', 'ltce@2026', 'Organizer')">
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
                        <span class="demo-leader-pill" onclick="pickLeader('gfg', 'GFG Student Chapter', 'Nitish Jha', 'gfg.president@campusconnect.com', 'ltce@2026', 'Lead')">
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
                        <span class="demo-leader-pill" onclick="pickLeader('techvidya', 'Technical Vidya', 'Nikhilesh Pal', 'techvidya.president@campusconnect.com', 'ltce@2026', 'Lead')">
                            Nikhilesh Pal <span class="pill-role">(Lead)</span>
                        </span>
                        <span class="demo-leader-pill" onclick="pickLeader('techvidya', 'Technical Vidya', 'Anushka Jadhav', 'techvidya.colead@campusconnect.com', 'ltce@2026', 'Co-Lead')">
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
                        <span class="demo-leader-pill" onclick="pickLeader('aws', 'AWS SBG LTCE', 'Meet Vishwakarma', 'aws.president@campusconnect.com', 'ltce@2026', 'Lead')">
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
            <div class="demo-chapter-card" data-search="ecell e-cell awasthi startup entrepreneurship iit bombay">
                <div class="demo-chapter-logo-badge">
                    <img src="<%= request.getContextPath() %>/images/clubs/ecell.png" alt="E-CELL" class="demo-chapter-logo-img">
                </div>
                <div class="demo-chapter-body">
                    <div class="demo-chapter-name">E-CELL LTCE</div>
                    <div class="demo-chapter-sub">Entrepreneurship Cell &bull; IIT Bombay Network</div>
                    <div class="demo-leader-pills">
                        <span class="demo-leader-pill" onclick="pickLeader('ecell', 'E-CELL LTCE', 'Awasthi', 'ecell.president@campusconnect.com', 'ltce@2026', 'Lead')">
                            Awasthi <span class="pill-role">(Lead)</span>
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
                        <span class="demo-leader-pill" onclick="pickLeader('english', 'The English Club', 'Rutuja Chopdekar', 'english.president@campusconnect.com', 'ltce@2026', 'Lead')">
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
                        <span class="demo-leader-pill" onclick="pickLeader('iic', 'IIC LTCE (Innovation Council)', 'Mitali Joshi', 'iic.president@campusconnect.com', 'ltce@2026', 'Lead')">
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
                        <span class="demo-leader-pill" onclick="pickLeader('tnp', 'Training & Placement Cell', 'Hemant More', 'tnp.lead@campusconnect.com', 'ltce@2026', 'Lead')">
                            Hemant More <span class="pill-role">(Lead)</span>
                        </span>
                    </div>
                </div>
            </div>

        </div>

    </div>
</div>

<script>
// Role Selection Controller
function selectRoleTab(role) {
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
        emailInput.value = 'student@campusconnect.com';
        passInput.value = 'student123';
        chip.style.display = 'flex';
        chip.className = 'auth-active-chip';
        chipTitle.innerText = 'Rahul Sharma (Student Account)';
        chipSub.innerText = 'TE Computer Engineering • student@campusconnect.com';
    } else if (role === 'admin') {
        emailInput.value = 'admin@campusconnect.com';
        passInput.value = 'admin123';
        chip.style.display = 'flex';
        chip.className = 'auth-active-chip admin-chip';
        chipTitle.innerText = 'Faculty Coordinator 1 (Super Admin)';
        chipSub.innerText = 'Central Institutional Admin • admin@campusconnect.com';
    }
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

function pickLeader(clubCode, clubTitle, leaderName, email, pass, roleLabel) {
    document.getElementById('loginEmail').value = email;
    document.getElementById('loginPassword').value = pass;

    var tabs = document.querySelectorAll('.auth-role-tab-btn');
    tabs.forEach(function(t) { t.classList.remove('active'); });
    var presBtn = document.getElementById('tabRolePresident');
    if (presBtn) presBtn.classList.add('active');

    var tabLabel = document.getElementById('labelPresidentTab');
    if (tabLabel) {
        tabLabel.innerHTML = '🏛️ ' + clubTitle + ' &check;';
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
