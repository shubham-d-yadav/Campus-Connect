<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
    request.setAttribute("pageTitle", "Login");
    String error = (String) request.getAttribute("errorMessage");
    String msg = request.getParameter("msg");
    String redirect = request.getParameter("redirect");
    String enteredEmail = (String) request.getAttribute("enteredEmail");

    // Production Deployment Flag:
    // When deploying for live institutional usage with official Mam accounts, set to false.
    // When true, enables 1-click test credentials drawer for evaluations and viva demos.
    boolean ENABLE_DEMO_CREDENTIALS = true;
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
        <% if ("pwd_reset_success".equals(msg)) { %>
            <div class="alert alert-success">&#10003; <strong>Success:</strong> Your password was successfully reset! Please sign in with your new password.</div>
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
                <div style="display:flex; justify-content:space-between; align-items:center; margin-bottom: 0.35rem;">
                    <label class="form-label" for="loginPassword" style="margin-bottom:0;">Password</label>
                    <a href="<%= request.getContextPath() %>/forgot-password" style="font-size:0.8rem; font-weight:600; color:var(--ltce-blue);">Forgot password?</a>
                </div>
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

        <% if (ENABLE_DEMO_CREDENTIALS) { %>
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

            <!-- In-Flow Chapter Drawer: Displays all authentic LTCE club chapters -->
            <div id="demoChapterDrawer" class="demo-chapter-drawer" style="display: none;">
                <div class="demo-drawer-header">
                    <span class="demo-drawer-title">Select Club Chapter to Test</span>
                    <span class="demo-drawer-counter">13 Chapters</span>
                </div>

                <div class="demo-chapter-list">
                    <!-- Chapter 1: GDG on Campus LTCE -->
                    <button type="button" id="chapterCard-gdg" class="demo-chapter-card" onclick="selectClub('gdg', 'GDG on Campus LTCE', 'Harsh Singh &amp; Ananya Agarwal', 'gdg.president@campusconnect.com', 'ltce@2026')">
                        <div class="demo-chapter-icon-badge gdg">
                            <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                                <circle cx="12" cy="12" r="10"></circle>
                                <line x1="2" y1="12" x2="22" y2="12"></line>
                                <path d="M12 2a15.3 15.3 0 0 1 4 10 15.3 15.3 0 0 1-4 10 15.3 15.3 0 0 1-4-10 15.3 15.3 0 0 1 4-10z"></path>
                            </svg>
                        </div>
                        <div class="demo-chapter-body">
                            <div class="demo-chapter-name">GDG on Campus LTCE</div>
                            <div class="demo-chapter-sub">Harsh Singh (Lead) &bull; Ananya Agarwal (Co-Lead)</div>
                        </div>
                        <svg class="demo-chapter-arrow" width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                            <polyline points="9 18 15 12 9 6"></polyline>
                        </svg>
                    </button>

                    <!-- Chapter 2: AIMSA (CSE AI & ML) -->
                    <button type="button" id="chapterCard-aimsa" class="demo-chapter-card" onclick="selectClub('aimsa', 'AIMSA (CSE AI &amp; ML)', 'Saniya Pawar &amp; Ved Ringne', 'aimsa.president@campusconnect.com', 'ltce@2026')">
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
                            <div class="demo-chapter-sub">Saniya Pawar (Lead) &bull; Ved Ringne (Co-Lead)</div>
                        </div>
                        <svg class="demo-chapter-arrow" width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                            <polyline points="9 18 15 12 9 6"></polyline>
                        </svg>
                    </button>

                    <!-- Chapter 3: CESA Computer Engg -->
                    <button type="button" id="chapterCard-cesa" class="demo-chapter-card" onclick="selectClub('cesa', 'CESA Computer Engg', 'Ansh Varma &amp; Shivam Ray', 'cesa.president@campusconnect.com', 'ltce@2026')">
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
                            <div class="demo-chapter-sub">Ansh Varma (Lead) &bull; Shivam Ray (Co-Lead)</div>
                        </div>
                        <svg class="demo-chapter-arrow" width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                            <polyline points="9 18 15 12 9 6"></polyline>
                        </svg>
                    </button>

                    <!-- Chapter 4: DSSA (CSE Data Science) -->
                    <button type="button" id="chapterCard-dssa" class="demo-chapter-card" onclick="selectClub('dssa', 'DSSA (Data Science)', 'Ankur Singh', 'dssa.president@campusconnect.com', 'ltce@2026')">
                        <div class="demo-chapter-icon-badge dssa">
                            <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                                <ellipse cx="12" cy="5" rx="9" ry="3"></ellipse>
                                <path d="M21 12c0 1.66-4 3-9 3s-9-1.34-9-3"></path>
                                <path d="M3 5v14c0 1.66 4 3 9 3s9-1.34 9-3V5"></path>
                            </svg>
                        </div>
                        <div class="demo-chapter-body">
                            <div class="demo-chapter-name">DSSA (Data Science)</div>
                            <div class="demo-chapter-sub">Ankur Singh (Lead) &bull; Data Science Dept</div>
                        </div>
                        <svg class="demo-chapter-arrow" width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                            <polyline points="9 18 15 12 9 6"></polyline>
                        </svg>
                    </button>

                    <!-- Chapter 5: CSI AIML Chapter -->
                    <button type="button" id="chapterCard-csiaiml" class="demo-chapter-card" onclick="selectClub('csiaiml', 'CSI AIML Chapter', 'Lucky Wagh &amp; Sujal Chand', 'csi.aiml.president@campusconnect.com', 'ltce@2026')">
                        <div class="demo-chapter-icon-badge csi">
                            <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                                <rect x="2" y="2" width="20" height="8" rx="2" ry="2"></rect>
                                <rect x="2" y="14" width="20" height="8" rx="2" ry="2"></rect>
                                <line x1="6" y1="6" x2="6.01" y2="6"></line>
                                <line x1="6" y1="18" x2="6.01" y2="18"></line>
                            </svg>
                        </div>
                        <div class="demo-chapter-body">
                            <div class="demo-chapter-name">CSI AIML Chapter</div>
                            <div class="demo-chapter-sub">Lucky Wagh (Lead) &bull; Sujal Chand (Co-Lead)</div>
                        </div>
                        <svg class="demo-chapter-arrow" width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                            <polyline points="9 18 15 12 9 6"></polyline>
                        </svg>
                    </button>

                    <!-- Chapter 6: CSI CESA Chapter -->
                    <button type="button" id="chapterCard-csicesa" class="demo-chapter-card" onclick="selectClub('csicesa', 'CSI CESA Chapter', 'Harsh Singh &amp; Aadarsh Pal', 'csi.cesa.president@campusconnect.com', 'ltce@2026')">
                        <div class="demo-chapter-icon-badge csi">
                            <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                                <rect x="2" y="2" width="20" height="8" rx="2" ry="2"></rect>
                                <rect x="2" y="14" width="20" height="8" rx="2" ry="2"></rect>
                                <line x1="6" y1="6" x2="6.01" y2="6"></line>
                                <line x1="6" y1="18" x2="6.01" y2="18"></line>
                            </svg>
                        </div>
                        <div class="demo-chapter-body">
                            <div class="demo-chapter-name">CSI CESA Chapter</div>
                            <div class="demo-chapter-sub">Harsh Singh (Lead) &bull; Aadarsh Pal (Co-Lead)</div>
                        </div>
                        <svg class="demo-chapter-arrow" width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                            <polyline points="9 18 15 12 9 6"></polyline>
                        </svg>
                    </button>

                    <!-- Chapter 7: GFG Student Chapter -->
                    <button type="button" id="chapterCard-gfg" class="demo-chapter-card" onclick="selectClub('gfg', 'GFG Student Chapter', 'Nitish Jha', 'gfg.president@campusconnect.com', 'ltce@2026')">
                        <div class="demo-chapter-icon-badge gfg">
                            <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                                <polyline points="16 18 22 12 16 6"></polyline>
                                <polyline points="8 6 2 12 8 18"></polyline>
                            </svg>
                        </div>
                        <div class="demo-chapter-body">
                            <div class="demo-chapter-name">GFG Student Chapter</div>
                            <div class="demo-chapter-sub">Nitish Jha (Lead) &bull; Algorithmic Coding</div>
                        </div>
                        <svg class="demo-chapter-arrow" width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                            <polyline points="9 18 15 12 9 6"></polyline>
                        </svg>
                    </button>

                    <!-- Chapter 8: E-CELL LTCE -->
                    <button type="button" id="chapterCard-ecell" class="demo-chapter-card" onclick="selectClub('ecell', 'E-CELL LTCE', 'Awasthi', 'ecell.president@campusconnect.com', 'ltce@2026')">
                        <div class="demo-chapter-icon-badge ecell">
                            <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                                <path d="M4.5 16.5c-1.5 1.26-2 5-2 5s3.74-.5 5-2c.71-.84.7-2.13-.09-2.91a2.18 2.18 0 0 0-2.91-.09z"></path>
                                <path d="m12 15-3-3a22 22 0 0 1 2-3.95A12.88 12.88 0 0 1 22 2c0 2.72-.78 7.5-6 11a22.35 22.35 0 0 1-4 2z"></path>
                                <path d="M9 12H4s.55-3.03 2-4c1.62-1.08 5 0 5 0"></path>
                                <path d="M12 15v5s3.03-.55 4-2c1.08-1.62 0-5 0-5"></path>
                            </svg>
                        </div>
                        <div class="demo-chapter-body">
                            <div class="demo-chapter-name">E-CELL LTCE</div>
                            <div class="demo-chapter-sub">Awasthi (Lead) &bull; Entrepreneurship &amp; Startups</div>
                        </div>
                        <svg class="demo-chapter-arrow" width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                            <polyline points="9 18 15 12 9 6"></polyline>
                        </svg>
                    </button>

                    <!-- Chapter 9: Technical Vidya -->
                    <button type="button" id="chapterCard-techvidya" class="demo-chapter-card" onclick="selectClub('techvidya', 'Technical Vidya', 'Nikhilesh Pal &amp; Anushka Jadhav', 'techvidya.president@campusconnect.com', 'ltce@2026')">
                        <div class="demo-chapter-icon-badge techvidya">
                            <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                                <circle cx="12" cy="12" r="3"></circle>
                                <path d="M19.4 15a1.65 1.65 0 0 0 .33 1.82l.06.06a2 2 0 0 1 0 2.83 2 2 0 0 1-2.83 0l-.06-.06a1.65 1.65 0 0 0-1.82-.33 1.65 1.65 0 0 0-1 1.51V21a2 2 0 0 1-2 2 2 2 0 0 1-2-2v-.09A1.65 1.65 0 0 0 9 19.4a1.65 1.65 0 0 0-1.82.33l-.06.06a2 2 0 0 1-2.83 0 2 2 0 0 1 0-2.83l.06-.06a1.65 1.65 0 0 0 .33-1.82 1.65 1.65 0 0 0-1.51-1H3a2 2 0 0 1-2-2 2 2 0 0 1 2-2h.09A1.65 1.65 0 0 0 4.6 9a1.65 1.65 0 0 0-.33-1.82l-.06-.06a2 2 0 0 1 0-2.83 2 2 0 0 1 2.83 0l.06.06a1.65 1.65 0 0 0 1.82.33H9a1.65 1.65 0 0 0 1-1.51V3a2 2 0 0 1 2-2 2 2 0 0 1 2 2v.09a1.65 1.65 0 0 0 1 1.51 1.65 1.65 0 0 0 1.82-.33l.06-.06a2 2 0 0 1 2.83 0 2 2 0 0 1 0 2.83l-.06.06a1.65 1.65 0 0 0-.33 1.82V9a1.65 1.65 0 0 0 1.51 1H21a2 2 0 0 1 2 2 2 2 0 0 1-2 2h-.09a1.65 1.65 0 0 0-1.51 1z"></path>
                            </svg>
                        </div>
                        <div class="demo-chapter-body">
                            <div class="demo-chapter-name">Technical Vidya</div>
                            <div class="demo-chapter-sub">Nikhilesh Pal (Lead) &bull; Anushka Jadhav (Co-Lead)</div>
                        </div>
                        <svg class="demo-chapter-arrow" width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                            <polyline points="9 18 15 12 9 6"></polyline>
                        </svg>
                    </button>

                    <!-- Chapter 10: The English Club -->
                    <button type="button" id="chapterCard-english" class="demo-chapter-card" onclick="selectClub('english', 'The English Club', 'Rutuja Chopdekar', 'english.president@campusconnect.com', 'ltce@2026')">
                        <div class="demo-chapter-icon-badge english">
                            <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                                <path d="M4 19.5A2.5 2.5 0 0 1 6.5 17H20"></path>
                                <path d="M6.5 2H20v20H6.5A2.5 2.5 0 0 1 4 19.5v-15A2.5 2.5 0 0 1 6.5 2z"></path>
                            </svg>
                        </div>
                        <div class="demo-chapter-body">
                            <div class="demo-chapter-name">The English Club</div>
                            <div class="demo-chapter-sub">Rutuja Chopdekar (Lead) &bull; Literary &amp; GDs</div>
                        </div>
                        <svg class="demo-chapter-arrow" width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                            <polyline points="9 18 15 12 9 6"></polyline>
                        </svg>
                    </button>

                    <!-- Chapter 11: IIC LTCE -->
                    <button type="button" id="chapterCard-iic" class="demo-chapter-card" onclick="selectClub('iic', 'IIC LTCE (Innovation Council)', 'Mitali Joshi', 'iic.president@campusconnect.com', 'ltce@2026')">
                        <div class="demo-chapter-icon-badge iic">
                            <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                                <polygon points="12 2 15.09 8.26 22 9.27 17 14.14 18.18 21.02 12 17.77 5.82 21.02 7 14.14 2 9.27 8.91 8.26 12 2"></polygon>
                            </svg>
                        </div>
                        <div class="demo-chapter-body">
                            <div class="demo-chapter-name">IIC LTCE (Innovation Council)</div>
                            <div class="demo-chapter-sub">Mitali Joshi (Lead) &bull; MoE Innovation</div>
                        </div>
                        <svg class="demo-chapter-arrow" width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                            <polyline points="9 18 15 12 9 6"></polyline>
                        </svg>
                    </button>

                    <!-- Chapter 12: AWS SBG LTCE -->
                    <button type="button" id="chapterCard-aws" class="demo-chapter-card" onclick="selectClub('aws', 'AWS SBG LTCE', 'Meet Vishwakarma', 'aws.president@campusconnect.com', 'ltce@2026')">
                        <div class="demo-chapter-icon-badge aws">
                            <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                                <path d="M17.5 19H9a7 7 0 1 1 6.71-9h1.79a4.5 4.5 0 1 1 0 9Z"></path>
                            </svg>
                        </div>
                        <div class="demo-chapter-body">
                            <div class="demo-chapter-name">AWS SBG LTCE</div>
                            <div class="demo-chapter-sub">Meet Vishwakarma (Lead) &bull; Cloud &amp; DevOps</div>
                        </div>
                        <svg class="demo-chapter-arrow" width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                            <polyline points="9 18 15 12 9 6"></polyline>
                        </svg>
                    </button>

                    <!-- Chapter 13: T&P Cell -->
                    <button type="button" id="chapterCard-tnp" class="demo-chapter-card" onclick="selectClub('tnp', 'Training &amp; Placement Cell', 'Hemant More', 'tnp.lead@campusconnect.com', 'ltce@2026')">
                        <div class="demo-chapter-icon-badge tnp">
                            <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                                <rect x="2" y="7" width="20" height="14" rx="2" ry="2"></rect>
                                <path d="M16 21V5a2 2 0 0 0-2-2h-4a2 2 0 0 0-2 2v16"></path>
                            </svg>
                        </div>
                        <div class="demo-chapter-body">
                            <div class="demo-chapter-name">T&amp;P Cell (Placement Wing)</div>
                            <div class="demo-chapter-sub">Hemant More (Lead) &bull; Career &amp; Placements</div>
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
        <% } %>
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
                           '<span>Loaded <strong>Faculty Coordinator 1</strong> (Super Admin Demo Account)</span>';
        }
    }
}
</script>

<jsp:include page="includes/footer.jsp" />
