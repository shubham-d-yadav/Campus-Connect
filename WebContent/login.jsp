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
                    <!-- Category Header: Departmental Student Bodies -->
                    <div class="demo-section-header">Departmental Bodies (Branch Councils)</div>

                    <!-- Chapter 1: CESA Computer Engg -->
                    <div id="chapterCard-cesa" class="demo-chapter-card" onclick="selectLeader(event, 'cesa', 'CESA Computer Engg', 'Ansh Varma', 'cesa.president@campusconnect.com', 'ltce@2026', 'Lead')">
                        <div class="demo-chapter-logo-badge">
                            <img src="<%= request.getContextPath() %>/images/clubs/cesa.png" alt="CESA" class="demo-chapter-logo-img">
                        </div>
                        <div class="demo-chapter-body">
                            <div class="demo-chapter-name">CESA Computer Engg</div>
                            <div class="demo-chapter-sub">Computer Engineering Student Association</div>
                            <div class="demo-leader-pills">
                                <span class="demo-leader-pill" onclick="selectLeader(event, 'cesa', 'CESA Computer Engg', 'Ansh Varma', 'cesa.president@campusconnect.com', 'ltce@2026', 'Lead')">
                                    Ansh Varma <span class="pill-role">(Lead)</span>
                                </span>
                                <span class="demo-leader-pill" onclick="selectLeader(event, 'cesa', 'CESA Computer Engg', 'Shivam Ray', 'cesa.colead@campusconnect.com', 'ltce@2026', 'Co-Lead')">
                                    Shivam Ray <span class="pill-role">(Co-Lead)</span>
                                </span>
                            </div>
                        </div>
                        <svg class="demo-chapter-arrow" width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                            <polyline points="9 18 15 12 9 6"></polyline>
                        </svg>
                    </div>

                    <!-- Chapter 2: AIMSA (CSE AI & ML) -->
                    <div id="chapterCard-aimsa" class="demo-chapter-card" onclick="selectLeader(event, 'aimsa', 'AIMSA (CSE AI &amp; ML)', 'Saniya Pawar', 'aimsa.president@campusconnect.com', 'ltce@2026', 'Lead')">
                        <div class="demo-chapter-logo-badge">
                            <img src="<%= request.getContextPath() %>/images/clubs/aimsa.png" alt="AIMSA" class="demo-chapter-logo-img">
                        </div>
                        <div class="demo-chapter-body">
                            <div class="demo-chapter-name">AIMSA (CSE AI &amp; ML)</div>
                            <div class="demo-chapter-sub">Artificial Intelligence &amp; Machine Learning</div>
                            <div class="demo-leader-pills">
                                <span class="demo-leader-pill" onclick="selectLeader(event, 'aimsa', 'AIMSA (CSE AI &amp; ML)', 'Saniya Pawar', 'aimsa.president@campusconnect.com', 'ltce@2026', 'Lead')">
                                    Saniya Pawar <span class="pill-role">(Lead)</span>
                                </span>
                                <span class="demo-leader-pill" onclick="selectLeader(event, 'aimsa', 'AIMSA (CSE AI &amp; ML)', 'Ved Ringne', 'aimsa.colead@campusconnect.com', 'ltce@2026', 'Co-Lead')">
                                    Ved Ringne <span class="pill-role">(Co-Lead)</span>
                                </span>
                            </div>
                        </div>
                        <svg class="demo-chapter-arrow" width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                            <polyline points="9 18 15 12 9 6"></polyline>
                        </svg>
                    </div>

                    <!-- Chapter 3: DSSA (CSE Data Science) -->
                    <div id="chapterCard-dssa" class="demo-chapter-card" onclick="selectLeader(event, 'dssa', 'DSSA (Data Science)', 'Ankur Singh', 'dssa.president@campusconnect.com', 'ltce@2026', 'Lead')">
                        <div class="demo-chapter-logo-badge">
                            <img src="<%= request.getContextPath() %>/images/clubs/dssa.png" alt="DSSA" class="demo-chapter-logo-img">
                        </div>
                        <div class="demo-chapter-body">
                            <div class="demo-chapter-name">DSSA (Data Science)</div>
                            <div class="demo-chapter-sub">Data Science Student Association</div>
                            <div class="demo-leader-pills">
                                <span class="demo-leader-pill" onclick="selectLeader(event, 'dssa', 'DSSA (Data Science)', 'Ankur Singh', 'dssa.president@campusconnect.com', 'ltce@2026', 'Lead')">
                                    Ankur Singh <span class="pill-role">(Lead)</span>
                                </span>
                            </div>
                        </div>
                        <svg class="demo-chapter-arrow" width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                            <polyline points="9 18 15 12 9 6"></polyline>
                        </svg>
                    </div>

                    <!-- Chapter 4: CSI AIML Chapter -->
                    <div id="chapterCard-csiaiml" class="demo-chapter-card" onclick="selectLeader(event, 'csiaiml', 'CSI AIML Chapter', 'Lucky Wagh', 'csi.aiml.president@campusconnect.com', 'ltce@2026', 'Lead')">
                        <div class="demo-chapter-logo-badge">
                            <img src="<%= request.getContextPath() %>/images/clubs/csi.png" alt="CSI AIML" class="demo-chapter-logo-img">
                        </div>
                        <div class="demo-chapter-body">
                            <div class="demo-chapter-name">CSI AIML Chapter</div>
                            <div class="demo-chapter-sub">Computer Society of India &bull; AI/ML Wing</div>
                            <div class="demo-leader-pills">
                                <span class="demo-leader-pill" onclick="selectLeader(event, 'csiaiml', 'CSI AIML Chapter', 'Lucky Wagh', 'csi.aiml.president@campusconnect.com', 'ltce@2026', 'Lead')">
                                    Lucky Wagh <span class="pill-role">(Lead)</span>
                                </span>
                                <span class="demo-leader-pill" onclick="selectLeader(event, 'csiaiml', 'CSI AIML Chapter', 'Sujal Chand', 'csi.aiml.colead@campusconnect.com', 'ltce@2026', 'Co-Lead')">
                                    Sujal Chand <span class="pill-role">(Co-Lead)</span>
                                </span>
                            </div>
                        </div>
                        <svg class="demo-chapter-arrow" width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                            <polyline points="9 18 15 12 9 6"></polyline>
                        </svg>
                    </div>

                    <!-- Chapter 5: CSI CESA Chapter -->
                    <div id="chapterCard-csicesa" class="demo-chapter-card" onclick="selectLeader(event, 'csicesa', 'CSI CESA Chapter', 'Harsh Singh', 'csi.cesa.president@campusconnect.com', 'ltce@2026', 'Lead')">
                        <div class="demo-chapter-logo-badge">
                            <img src="<%= request.getContextPath() %>/images/clubs/csi.png" alt="CSI CESA" class="demo-chapter-logo-img">
                        </div>
                        <div class="demo-chapter-body">
                            <div class="demo-chapter-name">CSI CESA Chapter</div>
                            <div class="demo-chapter-sub">Computer Society of India &bull; CESA Wing</div>
                            <div class="demo-leader-pills">
                                <span class="demo-leader-pill" onclick="selectLeader(event, 'csicesa', 'CSI CESA Chapter', 'Harsh Singh', 'csi.cesa.president@campusconnect.com', 'ltce@2026', 'Lead')">
                                    Harsh Singh <span class="pill-role">(Lead)</span>
                                </span>
                                <span class="demo-leader-pill" onclick="selectLeader(event, 'csicesa', 'CSI CESA Chapter', 'Aadarsh Pal', 'csi.cesa.colead@campusconnect.com', 'ltce@2026', 'Co-Lead')">
                                    Aadarsh Pal <span class="pill-role">(Co-Lead)</span>
                                </span>
                            </div>
                        </div>
                        <svg class="demo-chapter-arrow" width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                            <polyline points="9 18 15 12 9 6"></polyline>
                        </svg>
                    </div>

                    <!-- Category Header: Technical Chapters & Campus Societies -->
                    <div class="demo-section-header" style="margin-top:10px;">Technical Chapters &amp; Campus Societies</div>

                    <!-- Chapter 6: GDG on Campus LTCE (3 Organizers) -->
                    <div id="chapterCard-gdg" class="demo-chapter-card" onclick="selectLeader(event, 'gdg', 'GDG on Campus LTCE', 'Harsh Singh', 'gdg.president@campusconnect.com', 'ltce@2026', 'Organizer')">
                        <div class="demo-chapter-logo-badge">
                            <img src="<%= request.getContextPath() %>/images/clubs/gdg.png" alt="GDG" class="demo-chapter-logo-img">
                        </div>
                        <div class="demo-chapter-body">
                            <div class="demo-chapter-name">GDG on Campus LTCE</div>
                            <div class="demo-chapter-sub">Google Developer Groups &bull; 3 Organizers</div>
                            <div class="demo-leader-pills">
                                <span class="demo-leader-pill" onclick="selectLeader(event, 'gdg', 'GDG on Campus LTCE', 'Harsh Singh', 'gdg.president@campusconnect.com', 'ltce@2026', 'Organizer')">
                                    Harsh Singh <span class="pill-role">(Org)</span>
                                </span>
                                <span class="demo-leader-pill" onclick="selectLeader(event, 'gdg', 'GDG on Campus LTCE', 'Ananya Agarwal', 'gdg.colead@campusconnect.com', 'ltce@2026', 'Organizer')">
                                    Ananya Agarwal <span class="pill-role">(Org)</span>
                                </span>
                                <span class="demo-leader-pill" onclick="selectLeader(event, 'gdg', 'GDG on Campus LTCE', 'Aadarsh Pal', 'gdg.organizer3@campusconnect.com', 'ltce@2026', 'Organizer')">
                                    Aadarsh Pal <span class="pill-role">(Org)</span>
                                </span>
                            </div>
                        </div>
                        <svg class="demo-chapter-arrow" width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                            <polyline points="9 18 15 12 9 6"></polyline>
                        </svg>
                    </div>

                    <!-- Chapter 7: GFG Student Chapter -->
                    <div id="chapterCard-gfg" class="demo-chapter-card" onclick="selectLeader(event, 'gfg', 'GFG Student Chapter', 'Nitish Jha', 'gfg.president@campusconnect.com', 'ltce@2026', 'Lead')">
                        <div class="demo-chapter-logo-badge">
                            <img src="<%= request.getContextPath() %>/images/clubs/gfg.png" alt="GFG" class="demo-chapter-logo-img">
                        </div>
                        <div class="demo-chapter-body">
                            <div class="demo-chapter-name">GFG Student Chapter</div>
                            <div class="demo-chapter-sub">GeeksforGeeks Student Chapter</div>
                            <div class="demo-leader-pills">
                                <span class="demo-leader-pill" onclick="selectLeader(event, 'gfg', 'GFG Student Chapter', 'Nitish Jha', 'gfg.president@campusconnect.com', 'ltce@2026', 'Lead')">
                                    Nitish Jha <span class="pill-role">(Lead)</span>
                                </span>
                            </div>
                        </div>
                        <svg class="demo-chapter-arrow" width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                            <polyline points="9 18 15 12 9 6"></polyline>
                        </svg>
                    </div>

                    <!-- Chapter 8: Technical Vidya -->
                    <div id="chapterCard-techvidya" class="demo-chapter-card" onclick="selectLeader(event, 'techvidya', 'Technical Vidya', 'Nikhilesh Pal', 'techvidya.president@campusconnect.com', 'ltce@2026', 'Lead')">
                        <div class="demo-chapter-logo-badge">
                            <img src="<%= request.getContextPath() %>/images/clubs/technical_vidya.png" alt="Technical Vidya" class="demo-chapter-logo-img">
                        </div>
                        <div class="demo-chapter-body">
                            <div class="demo-chapter-name">Technical Vidya</div>
                            <div class="demo-chapter-sub">Technical Society &amp; Skill Development</div>
                            <div class="demo-leader-pills">
                                <span class="demo-leader-pill" onclick="selectLeader(event, 'techvidya', 'Technical Vidya', 'Nikhilesh Pal', 'techvidya.president@campusconnect.com', 'ltce@2026', 'Lead')">
                                    Nikhilesh Pal <span class="pill-role">(Lead)</span>
                                </span>
                                <span class="demo-leader-pill" onclick="selectLeader(event, 'techvidya', 'Technical Vidya', 'Anushka Jadhav', 'techvidya.colead@campusconnect.com', 'ltce@2026', 'Co-Lead')">
                                    Anushka Jadhav <span class="pill-role">(Co-Lead)</span>
                                </span>
                            </div>
                        </div>
                        <svg class="demo-chapter-arrow" width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                            <polyline points="9 18 15 12 9 6"></polyline>
                        </svg>
                    </div>

                    <!-- Chapter 9: AWS SBG LTCE -->
                    <div id="chapterCard-aws" class="demo-chapter-card" onclick="selectLeader(event, 'aws', 'AWS SBG LTCE', 'Meet Vishwakarma', 'aws.president@campusconnect.com', 'ltce@2026', 'Lead')">
                        <div class="demo-chapter-logo-badge">
                            <img src="<%= request.getContextPath() %>/images/clubs/aws_sbg.png" alt="AWS SBG" class="demo-chapter-logo-img">
                        </div>
                        <div class="demo-chapter-body">
                            <div class="demo-chapter-name">AWS SBG LTCE</div>
                            <div class="demo-chapter-sub">AWS Student Builder Guild &bull; Cloud &amp; DevOps</div>
                            <div class="demo-leader-pills">
                                <span class="demo-leader-pill" onclick="selectLeader(event, 'aws', 'AWS SBG LTCE', 'Meet Vishwakarma', 'aws.president@campusconnect.com', 'ltce@2026', 'Lead')">
                                    Meet Vishwakarma <span class="pill-role">(Lead)</span>
                                </span>
                            </div>
                        </div>
                        <svg class="demo-chapter-arrow" width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                            <polyline points="9 18 15 12 9 6"></polyline>
                        </svg>
                    </div>

                    <!-- Chapter 10: E-CELL LTCE -->
                    <div id="chapterCard-ecell" class="demo-chapter-card" onclick="selectLeader(event, 'ecell', 'E-CELL LTCE', 'Awasthi', 'ecell.president@campusconnect.com', 'ltce@2026', 'Lead')">
                        <div class="demo-chapter-logo-badge">
                            <img src="<%= request.getContextPath() %>/images/clubs/ecell.png" alt="E-CELL" class="demo-chapter-logo-img">
                        </div>
                        <div class="demo-chapter-body">
                            <div class="demo-chapter-name">E-CELL LTCE</div>
                            <div class="demo-chapter-sub">Entrepreneurship Cell</div>
                            <div class="demo-leader-pills">
                                <span class="demo-leader-pill" onclick="selectLeader(event, 'ecell', 'E-CELL LTCE', 'Awasthi', 'ecell.president@campusconnect.com', 'ltce@2026', 'Lead')">
                                    Awasthi <span class="pill-role">(Lead)</span>
                                </span>
                            </div>
                        </div>
                        <svg class="demo-chapter-arrow" width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                            <polyline points="9 18 15 12 9 6"></polyline>
                        </svg>
                    </div>

                    <!-- Chapter 11: The English Club -->
                    <div id="chapterCard-english" class="demo-chapter-card" onclick="selectLeader(event, 'english', 'The English Club', 'Rutuja Chopdekar', 'english.president@campusconnect.com', 'ltce@2026', 'Lead')">
                        <div class="demo-chapter-logo-badge">
                            <img src="<%= request.getContextPath() %>/images/clubs/english_club.png" alt="The English Club" class="demo-chapter-logo-img">
                        </div>
                        <div class="demo-chapter-body">
                            <div class="demo-chapter-name">The English Club</div>
                            <div class="demo-chapter-sub">Literary, Debates &amp; Soft Skills</div>
                            <div class="demo-leader-pills">
                                <span class="demo-leader-pill" onclick="selectLeader(event, 'english', 'The English Club', 'Rutuja Chopdekar', 'english.president@campusconnect.com', 'ltce@2026', 'Lead')">
                                    Rutuja Chopdekar <span class="pill-role">(Lead)</span>
                                </span>
                            </div>
                        </div>
                        <svg class="demo-chapter-arrow" width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                            <polyline points="9 18 15 12 9 6"></polyline>
                        </svg>
                    </div>

                    <!-- Chapter 12: IIC LTCE -->
                    <div id="chapterCard-iic" class="demo-chapter-card" onclick="selectLeader(event, 'iic', 'IIC LTCE (Innovation Council)', 'Mitali Joshi', 'iic.president@campusconnect.com', 'ltce@2026', 'Lead')">
                        <div class="demo-chapter-logo-badge">
                            <img src="<%= request.getContextPath() %>/images/clubs/iic.png" alt="IIC" class="demo-chapter-logo-img">
                        </div>
                        <div class="demo-chapter-body">
                            <div class="demo-chapter-name">IIC LTCE (Innovation Council)</div>
                            <div class="demo-chapter-sub">Institution's Innovation Council &bull; MoE</div>
                            <div class="demo-leader-pills">
                                <span class="demo-leader-pill" onclick="selectLeader(event, 'iic', 'IIC LTCE (Innovation Council)', 'Mitali Joshi', 'iic.president@campusconnect.com', 'ltce@2026', 'Lead')">
                                    Mitali Joshi <span class="pill-role">(Lead)</span>
                                </span>
                            </div>
                        </div>
                        <svg class="demo-chapter-arrow" width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                            <polyline points="9 18 15 12 9 6"></polyline>
                        </svg>
                    </div>

                    <!-- Chapter 13: T&P Cell -->
                    <div id="chapterCard-tnp" class="demo-chapter-card" onclick="selectLeader(event, 'tnp', 'Training &amp; Placement Cell', 'Hemant More', 'tnp.lead@campusconnect.com', 'ltce@2026', 'Lead')">
                        <div class="demo-chapter-logo-badge">
                            <img src="<%= request.getContextPath() %>/images/clubs/tnp.png" alt="T&P Cell" class="demo-chapter-logo-img">
                        </div>
                        <div class="demo-chapter-body">
                            <div class="demo-chapter-name">T&amp;P Cell (Placement Wing)</div>
                            <div class="demo-chapter-sub">Career, Training &amp; Placements</div>
                            <div class="demo-leader-pills">
                                <span class="demo-leader-pill" onclick="selectLeader(event, 'tnp', 'Training &amp; Placement Cell', 'Hemant More', 'tnp.lead@campusconnect.com', 'ltce@2026', 'Lead')">
                                    Hemant More <span class="pill-role">(Lead)</span>
                                </span>
                            </div>
                        </div>
                        <svg class="demo-chapter-arrow" width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                            <polyline points="9 18 15 12 9 6"></polyline>
                        </svg>
                    </div>
                </div>
            </div>

            <!-- Context Notification for Selected Demo Account -->
            <div id="demoFeedback" class="demo-feedback-banner default">
                <span>Select role or club chapter above for instant test login.</span>
            </div>
        </div>
        <% } %>

        <div style="display:flex; align-items:center; gap:10px; margin: 1.5rem 0 1rem; color: #94a3b8; font-size: 0.75rem; text-transform:uppercase; font-weight:700;">
            <div style="flex:1; height:1px; background:#e2e8f0;"></div>
            <span>or sign in manually</span>
            <div style="flex:1; height:1px; background:#e2e8f0;"></div>
        </div>

        <form id="loginForm" action="<%= request.getContextPath() %>/login" method="POST">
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
        setTimeout(function() {
            drawer.scrollIntoView({ behavior: 'smooth', block: 'nearest' });
        }, 30);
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

function selectLeader(e, code, clubName, presName, email, pass, roleLabel) {
    if (e) {
        e.preventDefault();
        e.stopPropagation();
    }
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

    // Highlight the clicked leader pill if any
    var pills = document.querySelectorAll('.demo-leader-pill');
    pills.forEach(function(p) { p.classList.remove('active'); });
    if (e && e.currentTarget && e.currentTarget.classList.contains('demo-leader-pill')) {
        e.currentTarget.classList.add('active');
    }

    var fb = document.getElementById('demoFeedback');
    if (fb) {
        fb.className = 'demo-feedback-banner success';
        fb.innerHTML = '<div style="display:flex; justify-content:space-between; align-items:center; gap:8px; width:100%; flex-wrap:wrap;">' +
                       '<span>Loaded <strong>' + clubName + '</strong> ' + (roleLabel || 'President') + ' (<strong>' + presName + '</strong>)</span>' +
                       '<button type="button" onclick="document.getElementById(\'loginForm\').submit()" class="btn btn-primary btn-sm" style="padding:4px 12px; font-size:0.75rem; font-weight:700; border-radius:6px; cursor:pointer; background:#2563eb; color:#fff; border:none; display:inline-flex; align-items:center; gap:4px;">Sign In Now &rarr;</button>' +
                       '</div>';
        setTimeout(function() {
            fb.scrollIntoView({ behavior: 'smooth', block: 'nearest' });
        }, 30);
    }
}

function selectClub(code, clubName, presName, email, pass) {
    selectLeader(null, code, clubName, presName, email, pass, 'President');
}

function fillDemo(role) {
    var drawer = document.getElementById('demoChapterDrawer');
    var arrow = document.getElementById('clubDropdownArrow');
    if (drawer) drawer.style.display = 'none';
    if (arrow) arrow.style.transform = 'rotate(0deg)';
    clearChapterSelected();
    var pills = document.querySelectorAll('.demo-leader-pill');
    pills.forEach(function(p) { p.classList.remove('active'); });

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
            fb.innerHTML = '<div style="display:flex; justify-content:space-between; align-items:center; gap:8px; width:100%; flex-wrap:wrap;">' +
                           '<span>Loaded <strong>Student Account</strong> (Rahul Sharma &bull; Computer Engg)</span>' +
                           '<button type="button" onclick="document.getElementById(\'loginForm\').submit()" class="btn btn-primary btn-sm" style="padding:4px 12px; font-size:0.75rem; font-weight:700; border-radius:6px; cursor:pointer; background:#2563eb; color:#fff; border:none; display:inline-flex; align-items:center; gap:4px;">Sign In Now &rarr;</button>' +
                           '</div>';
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
            fb.innerHTML = '<div style="display:flex; justify-content:space-between; align-items:center; gap:8px; width:100%; flex-wrap:wrap;">' +
                           '<span>Loaded <strong>Faculty Coordinator 1</strong> (Super Admin Demo)</span>' +
                           '<button type="button" onclick="document.getElementById(\'loginForm\').submit()" class="btn btn-primary btn-sm" style="padding:4px 12px; font-size:0.75rem; font-weight:700; border-radius:6px; cursor:pointer; background:#2563eb; color:#fff; border:none; display:inline-flex; align-items:center; gap:4px;">Sign In Now &rarr;</button>' +
                           '</div>';
        }
    }
}
</script>

<jsp:include page="includes/footer.jsp" />
