<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="model.Registration" %>
<%@ page import="model.User" %>
<%@ page import="java.util.List" %>
<%
    request.setAttribute("pageTitle", "My Registrations");
    User authUser = (session != null) ? (User) session.getAttribute("currentUser") : null;
    if (authUser == null) {
        response.sendRedirect(request.getContextPath() + "/login?redirect=" + request.getContextPath() + "/my-registrations");
        return;
    }
    List<Registration> registrations = (List<Registration>) request.getAttribute("registrations");
    String status = request.getParameter("status");
    String msgParam = request.getParameter("msg");
    String errParam = request.getParameter("error");

    Integer currentPage = (Integer) request.getAttribute("currentPage");
    Integer totalPages = (Integer) request.getAttribute("totalPages");
    Integer totalRegs = (Integer) request.getAttribute("totalRegs");
    if (currentPage == null) currentPage = 1;
    if (totalPages == null) totalPages = 1;
    if (totalRegs == null) totalRegs = (registrations != null ? registrations.size() : 0);
%>
<jsp:include page="includes/header.jsp" />

<div class="container" style="padding-top: 1.75rem; padding-bottom: 3.5rem;">

    <div class="page-header" style="display:flex; justify-content:space-between; align-items:flex-end; flex-wrap:wrap; gap:1rem;">
        <div>
            <div style="display:flex; align-items:center; gap:8px; margin-bottom:4px;">
                <span class="user-pill-role-badge badge-student" style="font-size:0.75rem; padding:2px 10px;">
                    Student Passholder: <%= util.SecurityUtil.escapeHtml(authUser.getName()) %>
                </span>
                <span style="font-size:0.8rem; color:var(--text-muted);">&bull; <%= util.SecurityUtil.escapeHtml(authUser.getDepartment() != null ? authUser.getDepartment() : "LTCE") %></span>
            </div>
            <h1 class="page-title">My Registered Events</h1>
            <p class="page-subtitle">Manage your verified college event attendance passes, QR digital receipts, and schedules</p>
        </div>
        <a href="<%= request.getContextPath() %>/dashboard" class="btn btn-outline btn-sm">Explore More Opportunities &rarr;</a>
    </div>

    <% if ("cancelled".equals(status)) { %>
        <div class="alert alert-info">
            Registration has been successfully cancelled.
        </div>
    <% } else if ("feedback_submitted".equals(msgParam)) { %>
        <div class="alert alert-success" style="background:#dcfce7; color:#166534; border:1px solid #86efac; padding:0.85rem 1rem; border-radius:8px; margin-bottom:1.25rem; font-weight:600;">
            &#10003; Thank you! Your event feedback has been recorded and your certificate access is now unlocked.
        </div>
    <% } else if ("feedback_already_submitted".equals(msgParam)) { %>
        <div class="alert alert-info">
            Feedback for this event has already been submitted.
        </div>
    <% } else if ("attendance_required".equals(errParam)) { %>
        <div class="alert alert-danger" style="background:#fee2e2; color:#991b1b; border:1px solid #fecaca; padding:0.85rem 1rem; border-radius:8px; margin-bottom:1.25rem; font-weight:600;">
            Certificates and feedback are only available to students whose attendance was verified by the organizer.
        </div>
    <% } else if ("invalid_rating".equals(errParam) || "invalid_feedback".equals(errParam)) { %>
        <div class="alert alert-danger" style="background:#fee2e2; color:#991b1b; border:1px solid #fecaca; padding:0.85rem 1rem; border-radius:8px; margin-bottom:1.25rem; font-weight:600;">
            Please select a valid star rating (1 to 5) before submitting feedback.
        </div>
    <% } %>

    <% if (registrations != null && !registrations.isEmpty()) { %>
        <div class="pass-tickets-list">
            <% for (Registration r : registrations) { %>
                <div class="pass-ticket-card">
                    <div class="pass-ticket-main">
                        <div class="pass-ticket-img-wrap skeleton-shimmer">
                            <img src="<%= request.getContextPath() %>/images/<%= util.SecurityUtil.escapeHtml(r.getEventImage()) %>" loading="lazy" decoding="async" alt="<%= util.SecurityUtil.escapeHtml(r.getEventTitle()) %>" 
                                 class="pass-ticket-img img-loading"
                                 onload="this.classList.remove('img-loading'); this.parentElement.classList.remove('skeleton-shimmer');"
                                 onerror="this.src='<%= request.getContextPath() %>/images/gdg_hacktoberfest.jpg'; this.classList.remove('img-loading'); this.parentElement.classList.remove('skeleton-shimmer');">
                        </div>
                        <div class="pass-ticket-details">
                            <div class="pass-ticket-tag-row">
                                <span class="cat-pill active" style="font-size: 0.72rem; padding: 2px 8px;"><%= util.SecurityUtil.escapeHtml(r.getEventCategory()) %></span>
                                <% if (r.isAttended()) { %>
                                    <span class="seat-status-pill open" style="padding: 3px 10px; font-size: 0.75rem; background:#dcfce7; color:#15803d; border:1px solid #bbf7d0; font-weight:700;">
                                        &#10003; Attendance Verified (Attended)
                                    </span>
                                <% } else { %>
                                    <span class="seat-status-pill open" style="padding: 3px 8px; font-size: 0.75rem; background:#eff6ff; color:#1e40af; border:1px solid #bfdbfe; font-weight:600;">
                                        &#10003; Pass Confirmed
                                    </span>
                                <% } %>
                            </div>
                            <h3 class="pass-ticket-title">
                                <a href="<%= request.getContextPath() %>/event-details?id=<%= r.getEventId() %>"><%= util.SecurityUtil.escapeHtml(r.getEventTitle()) %></a>
                            </h3>
                            <div class="pass-ticket-meta">
                                <div>&#128197; <strong><%= r.getFormattedEventDate() %></strong> &bull; <%= util.SecurityUtil.escapeHtml(r.getEventStartTime()) %></div>
                                <div>&#128205; <%= util.SecurityUtil.escapeHtml(r.getEventVenue()) %> &bull; <%= util.SecurityUtil.escapeHtml(r.getEventOrganizer()) %></div>
                                <div style="color: var(--text-muted); font-size: 0.75rem; margin-top: 2px;">Registered on <%= r.getFormattedRegisteredAt() %></div>
                            </div>
                        </div>
                    </div>

                    <div class="pass-ticket-actions">
                        <div class="action-btn-group pass-btn-group">
                            <a href="<%= request.getContextPath() %>/event-details?id=<%= r.getEventId() %>" class="btn btn-secondary btn-sm">
                                View Details
                            </a>
                            <% if (r.isEventCompleted()) { %>
                                <% if (r.isAttended()) { %>
                                    <% if (!r.isFeedbackSubmitted()) { %>
                                        <button type="button" class="btn btn-primary btn-sm"
                                                data-event-id="<%= r.getEventId() %>"
                                                data-title="<%= util.SecurityUtil.escapeHtml(r.getEventTitle()) %>"
                                                onclick="openFeedbackModal(this)"
                                                style="background:#d97706; border-color:#d97706; font-weight:700;">
                                            Fill Feedback to Unlock Certificate
                                        </button>
                                    <% } else if (r.hasCertificateDriveUrl()) { %>
                                        <a href="<%= request.getContextPath() %>/certificate?eventId=<%= r.getEventId() %>"
                                           target="_blank" rel="noopener noreferrer"
                                           class="btn btn-primary btn-sm"
                                           style="background:#15803d; border-color:#15803d; font-weight:700;">
                                            Download Certificate
                                        </a>
                                    <% } else { %>
                                        <span class="btn btn-secondary btn-sm" style="opacity:0.85; cursor:default; font-size:0.78rem; background:#f0fdf4; color:#166534; border-color:#bbf7d0;">
                                            &#10003; Feedback Submitted (Certificate Link Pending)
                                        </span>
                                    <% } %>
                                <% } else { %>
                                    <span class="btn btn-secondary btn-sm" style="opacity:0.75; cursor:default; font-size:0.75rem;" title="Only attended students receive certificates">
                                        Attendance Not Verified
                                    </span>
                                <% } %>
                            <% } else { %>
                                <button type="button" class="btn btn-outline btn-sm btn-print-pass" 
                                        data-title="<%= util.SecurityUtil.escapeHtml(r.getEventTitle()) %>"
                                        data-date="<%= util.SecurityUtil.escapeHtml(r.getFormattedEventDate()) %>"
                                        data-time="<%= util.SecurityUtil.escapeHtml(r.getEventStartTime()) %>"
                                        data-venue="<%= util.SecurityUtil.escapeHtml(r.getEventVenue()) %>"
                                        data-student="<%= util.SecurityUtil.escapeHtml(authUser.getName()) %>"
                                        data-email="<%= util.SecurityUtil.escapeHtml(authUser.getEmail()) %>"
                                        onclick="handlePrintPass(this)">
                                    Print Pass
                                </button>
                                <form action="<%= request.getContextPath() %>/cancel-registration" method="POST" onsubmit="return confirm('Cancel this registration?');" style="display:inline; margin:0;">
                                    <input type="hidden" name="csrfToken" value="<%= util.SecurityUtil.getOrCreateCsrfToken(session) %>">
                                    <input type="hidden" name="eventId" value="<%= r.getEventId() %>">
                                    <button type="submit" class="btn btn-danger btn-sm" style="background:#fee2e2; color:#b91c1c; border-color:#fecaca;">
                                        Cancel
                                    </button>
                                </form>
                            <% } %>
                        </div>
                    </div>
                </div>
            <% } %>
        </div>

        <% if (totalPages > 1) { %>
            <div class="pagination-container" style="display:flex; flex-direction:column; align-items:center; gap:8px; margin:2rem 0 1.5rem;">
                <div style="display:flex; justify-content:center; align-items:center; gap:6px; flex-wrap:wrap;">
                    <% if (currentPage > 1) { %>
                        <a href="<%= request.getContextPath() %>/my-registrations?page=<%= currentPage - 1 %>" class="btn btn-secondary btn-sm" style="font-weight:700;">
                            &larr; Prev
                        </a>
                    <% } else { %>
                        <span class="btn btn-secondary btn-sm" style="opacity:0.4; cursor:not-allowed;">&larr; Prev</span>
                    <% } %>

                    <% for (int p = 1; p <= totalPages; p++) { %>
                        <a href="<%= request.getContextPath() %>/my-registrations?page=<%= p %>" 
                           class="btn btn-sm <%= (p == currentPage) ? "btn-primary" : "btn-secondary" %>"
                           style="min-width:36px; padding:6px 10px; font-weight:<%= (p == currentPage ? "800" : "600") %>;">
                            <%= p %>
                        </a>
                    <% } %>

                    <% if (currentPage < totalPages) { %>
                        <a href="<%= request.getContextPath() %>/my-registrations?page=<%= currentPage + 1 %>" class="btn btn-secondary btn-sm" style="font-weight:700;">
                            Next &rarr;
                        </a>
                    <% } else { %>
                        <span class="btn btn-secondary btn-sm" style="opacity:0.4; cursor:not-allowed;">Next &rarr;</span>
                    <% } %>
                </div>
                <div style="font-size:0.8rem; color:var(--text-muted);">
                    Showing Page <strong><%= currentPage %></strong> of <strong><%= totalPages %></strong> (<%= totalRegs %> total confirmed registrations)
                </div>
            </div>
        <% } %>
    <% } else { %>
        <div style="text-align: center; padding: 4.5rem 1.5rem; background: var(--bg-surface); border: 1px dashed var(--border-color); border-radius: var(--radius-md);">
            <div style="font-size: 3rem; margin-bottom: 0.75rem;">&#128197;</div>
            <h3 style="font-size: 1.35rem; font-weight: 700; color: var(--secondary);">No Active Registrations</h3>
            <p style="color: var(--text-muted); font-size: 0.95rem; margin-top: 6px; max-width: 480px; margin-left: auto; margin-right: auto;">
                You haven't signed up for any events yet. Check out upcoming workshops, hackathons, and technical sessions happening across the campus.
            </p>
            <a href="<%= request.getContextPath() %>/dashboard" class="btn btn-primary" style="margin-top: 1.25rem;">
                Explore Campus Events
            </a>
        </div>
    <% } %>

</div>

<!-- Event Pass Print Modal Script -->
<script>
function handlePrintPass(btn) {
    if (!btn) return;
    printPass(
        btn.getAttribute('data-title') || '',
        btn.getAttribute('data-date') || '',
        btn.getAttribute('data-time') || '',
        btn.getAttribute('data-venue') || '',
        btn.getAttribute('data-student') || '',
        btn.getAttribute('data-email') || ''
    );
}

function printPass(title, date, time, venue, student, email) {
    const printWindow = window.open('', '_blank', 'width=700,height=550');
    printWindow.document.write(`
        <html>
        <head>
            <title>CampusConnect Official Event Pass</title>
            <style>
                body { font-family: 'Roboto', 'Segoe UI', Tahoma, sans-serif; padding: 30px; background: #f8fafc; color: #0f172a; }
                .ticket { border: 2.5px dashed #0d4379; background: #fff; padding: 25px; border-radius: 10px; max-width: 600px; margin: 0 auto; box-shadow: 0 4px 12px rgba(8,44,80,0.1); border-top: 6px solid #ff9600; }
                .header { border-bottom: 2px solid #eff6ff; padding-bottom: 12px; margin-bottom: 16px; display: flex; justify-content: space-between; align-items: center; }
                .title { font-size: 20px; font-weight: 800; color: #0d4379; margin-top: 10px; }
                .meta { font-size: 14px; margin: 6px 0; color: #334155; }
                .badge { background: #dcfce7; color: #166534; padding: 4px 10px; border-radius: 4px; font-weight: bold; font-size: 12px; border: 1px solid #bbf7d0; }
            </style>
        </head>
        <body>
            <div class="ticket">
                <div class="header">
                    <div>
                        <div style="font-size: 11px; text-transform: uppercase; color: #475569; font-weight: bold; letter-spacing:0.5px;">Lokmanya Tilak College of Engineering</div>
                        <div style="font-size: 20px; font-weight: 900; color: #0d4379;">CAMPUS<span style="color:#ff9600;">CONNECT</span> ENTRY PASS</div>
                    </div>
                    <span class="badge">&#10003; VERIFIED PASS</span>
                </div>
                <div class="title">\${title}</div>
                <div class="meta"><strong>Date & Time:</strong> \${date} at \${time}</div>
                <div class="meta"><strong>Venue:</strong> \${venue}</div>
                <hr style="border:none; border-top: 1px solid #e2e8f0; margin: 16px 0;">
                <div class="meta"><strong>Student Name:</strong> \${student}</div>
                <div class="meta"><strong>Email ID:</strong> \${email}</div>
                <div style="font-size: 11px; color: #94a3b8; margin-top: 20px; text-align: center; border-top: 1px dashed #e2e8f0; padding-top: 12px;">
                    Present this verified pass along with your LTCE College ID card at the entry gate.
                </div>
            </div>
            <script>window.onload = function() { window.print(); };<\/script>
        </body>
        </html>
    `);
    printWindow.document.close();
}

function openFeedbackModal(btn) {
    document.getElementById('fbEventId').value = btn.getAttribute('data-event-id') || '';
    document.getElementById('fbEventTitle').innerText = btn.getAttribute('data-title') || '';
    document.getElementById('feedbackModal').style.display = 'flex';
}
function closeFeedbackModal() {
    document.getElementById('feedbackModal').style.display = 'none';
}
</script>

<!-- Mandatory Event Feedback Modal -->
<div id="feedbackModal" style="display:none; position:fixed; inset:0; background:rgba(15,23,42,0.65); z-index:9999; align-items:center; justify-content:center; padding:1rem; backdrop-filter:blur(4px);">
    <div style="background:#fff; border-radius:12px; max-width:500px; width:100%; padding:1.5rem; box-shadow:0 20px 25px -5px rgba(0,0,0,0.2);">
        <div style="display:flex; justify-content:space-between; align-items:center; margin-bottom:1rem; border-bottom:1px solid #e2e8f0; padding-bottom:0.75rem;">
            <div>
                <h3 style="margin:0; font-size:1.1rem; font-weight:700; color:var(--ltce-navy);">Mandatory Event Feedback</h3>
                <span id="fbEventTitle" style="font-size:0.8rem; color:#64748b; font-weight:600;">Event Title</span>
            </div>
            <button type="button" onclick="closeFeedbackModal()" style="background:none; border:none; font-size:1.5rem; cursor:pointer; color:#94a3b8;">&times;</button>
        </div>
        <form action="<%= request.getContextPath() %>/submit-feedback" method="POST">
            <input type="hidden" name="csrfToken" value="<%= util.SecurityUtil.getOrCreateCsrfToken(session) %>">
            <input type="hidden" name="eventId" id="fbEventId" value="">
            <input type="hidden" name="redirect" value="my-registrations">
            <div class="form-group" style="margin-bottom:1rem;">
                <label class="form-label" for="fbRating" style="font-weight:700;">Overall Event Rating *</label>
                <select id="fbRating" name="rating" class="form-select" required>
                    <option value="">-- Select Rating --</option>
                    <option value="5">&#9733;&#9733;&#9733;&#9733;&#9733; (5 - Excellent)</option>
                    <option value="4">&#9733;&#9733;&#9733;&#9733; (4 - Very Good)</option>
                    <option value="3">&#9733;&#9733;&#9733; (3 - Good)</option>
                    <option value="2">&#9733;&#9733; (2 - Fair)</option>
                    <option value="1">&#9733; (1 - Needs Improvement)</option>
                </select>
            </div>
            <div class="form-group" style="margin-bottom:1.25rem;">
                <label class="form-label" for="fbComments" style="font-weight:700;">Suggestions / Key Takeaways (Optional)</label>
                <textarea id="fbComments" name="comments" class="form-control" rows="3" maxlength="1000" placeholder="Share your experience or suggestions for future sessions..."></textarea>
            </div>
            <div style="display:flex; justify-content:flex-end; gap:8px;">
                <button type="button" class="btn btn-secondary btn-sm" onclick="closeFeedbackModal()">Cancel</button>
                <button type="submit" class="btn btn-primary btn-sm" style="background:#15803d; border-color:#15803d;">Submit &amp; Unlock Certificate</button>
            </div>
        </form>
    </div>
</div>

<jsp:include page="includes/footer.jsp" />
