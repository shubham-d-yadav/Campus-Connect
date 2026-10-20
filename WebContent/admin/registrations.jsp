<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="model.Event" %>
<%@ page import="model.Registration" %>
<%@ page import="model.User" %>
<%@ page import="dao.EventDAO" %>
<%@ page import="java.util.List" %>
<%
    User adminUser = (session != null) ? (User) session.getAttribute("currentUser") : null;
    if (adminUser == null || !adminUser.canManageEvents()) {
        response.sendRedirect(request.getContextPath() + "/login");
        return;
    }
    request.setAttribute("pageTitle", "Attendee Roster");
    Event event = (Event) request.getAttribute("event");
    List<Registration> attendees = (List<Registration>) request.getAttribute("attendees");

    EventDAO eventDAO = new EventDAO();
    List<Event> allEvents = adminUser.isAdmin() ? eventDAO.getAllEventsForAdmin() : eventDAO.getEventsByClub(adminUser.getClubName());
    String csrfToken = util.SecurityUtil.getOrCreateCsrfToken(session);
%>
<jsp:include page="../includes/header.jsp" />

<div class="container">

    <div style="margin-bottom: 1.5rem; display: flex; align-items: center; justify-content: space-between; flex-wrap:wrap; gap:1rem;">
        <div>
            <div style="display:flex; align-items:center; gap:8px;">
                <a href="<%= request.getContextPath() %>/admin/dashboard" style="display:inline-flex; align-items:center; gap:6px; font-weight:600; font-size:0.9rem;">
                    &larr; Back to Dashboard
                </a>
                <span class="role-tag <%= adminUser.isAdmin() ? "admin" : "president" %>">
                    <%= adminUser.isAdmin() ? "Super Admin" : (adminUser.getClubName() + " President") %>
                </span>
            </div>
            <h1 class="page-title" style="margin-top:6px;">
                <%= event != null ? "Attendees: " + util.SecurityUtil.escapeHtml(event.getTitle()) : (adminUser.isAdmin() ? "All Event Registrations" : (adminUser.getClubName() + " Registrations")) %>
            </h1>
            <p class="page-subtitle">
                Official registration roster for faculty coordinators and club management.
            </p>
        </div>

        <div style="display:flex; gap:10px;">
            <a href="<%= request.getContextPath() %>/admin/export-registrations<%= event != null ? "?eventId=" + event.getId() : "" %>" class="btn btn-outline" style="font-weight:600;">
                &#128190; Download CSV
            </a>
            <button type="button" class="btn btn-secondary" onclick="window.print()">
                &#128424; Print Roster
            </button>
        </div>
    </div>

    <!-- Event Filter Dropdown -->
    <div class="card" style="padding: 1rem 1.25rem; margin-bottom: 1.5rem;">
        <form action="<%= request.getContextPath() %>/admin/registrations" method="GET" style="display:flex; gap:1rem; align-items:center; flex-wrap:wrap;">
            <label style="font-weight:600; font-size:0.875rem;">Filter by Event:</label>
            <select name="eventId" class="form-select" style="max-width:400px;" onchange="this.form.submit()">
                <option value="">-- All Recent Registrations --</option>
                <% for (Event e : allEvents) { %>
                    <option value="<%= e.getId() %>" <%= (event != null && event.getId() == e.getId()) ? "selected" : "" %>>
                        <%= util.SecurityUtil.escapeHtml(e.getTitle()) %> (<%= e.getFormattedDate() %>)
                    </option>
                <% } %>
            </select>
            <span style="font-size:0.85rem; color:var(--text-muted); margin-left:auto;">
                Total Registered: <strong><%= attendees != null ? attendees.size() : 0 %></strong> students
            </span>
        </form>
    </div>

    <!-- Attendees Table -->
    <div class="card" style="overflow:hidden;">
        <div class="table-responsive">
            <table class="admin-table" id="attendeesTable">
                <thead>
                    <tr>
                        <th>#</th>
                        <th>Student Name</th>
                        <th>College Email</th>
                        <th>Department</th>
                        <th>Academic Year</th>
                        <th>Event</th>
                        <th>Registered At</th>
                        <th>Status &amp; Attendance</th>
                        <th style="text-align:right; min-width:120px;">Actions</th>
                    </tr>
                </thead>
                <tbody>
                    <% if (attendees != null && !attendees.isEmpty()) { 
                        int idx = 1;
                        for (Registration reg : attendees) { 
                    %>
                        <tr>
                            <td><%= idx++ %></td>
                            <td><strong style="color:var(--secondary);"><%= util.SecurityUtil.escapeHtml(reg.getUserName()) %></strong></td>
                            <td><%= util.SecurityUtil.escapeHtml(reg.getUserEmail()) %></td>
                            <td><%= util.SecurityUtil.escapeHtml(reg.getUserDepartment()) %></td>
                            <td><%= util.SecurityUtil.escapeHtml(reg.getUserYear()) %></td>
                            <td><%= util.SecurityUtil.escapeHtml(reg.getEventTitle()) %></td>
                            <td style="font-size:0.8rem; color:var(--text-muted);"><%= reg.getFormattedRegisteredAt() %></td>
                            <td>
                                <% boolean isAttended = "ATTENDED".equalsIgnoreCase(reg.getStatus()); %>
                                <% if (isAttended) { %>
                                    <span class="attendance-badge-present" style="display:inline-flex; align-items:center; gap:5px; font-weight:700; font-size:0.75rem; padding:3px 8px; border-radius:999px;">
                                        &#10003; Present (Duty Leave)
                                    </span>
                                <% } else { %>
                                    <span class="attendance-badge-pending" style="display:inline-flex; align-items:center; gap:5px; font-weight:600; font-size:0.75rem; padding:3px 8px; border-radius:999px;">
                                        &#9203; Confirmed (Pending Check-in)
                                    </span>
                                <% } %>
                            </td>
                            <td style="text-align:right;">
                                <% if (isAttended) { %>
                                    <button type="button" class="btn btn-outline btn-xs" style="font-size:0.75rem; padding:3px 10px; border-color:#cbd5e1; color:#64748b;" onclick="toggleAttendance(<%= reg.getId() %>, 'CONFIRMED', this)" title="Undo attendance check-in">
                                        Undo
                                    </button>
                                <% } else { %>
                                    <button type="button" class="btn btn-primary btn-xs" style="font-size:0.75rem; padding:3px 10px; background:#059669; border-color:#059669; color:#fff;" onclick="toggleAttendance(<%= reg.getId() %>, 'ATTENDED', this)" title="Grant verified duty leave attendance">
                                        &#10003; Mark Present
                                    </button>
                                <% } %>
                            </td>
                        </tr>
                    <%  } 
                       } else { %>
                        <tr>
                            <td colspan="9" style="text-align: center; padding: 2.5rem; color: var(--text-muted);">
                                No students have registered for this event yet.
                            </td>
                        </tr>
                    <% } %>
                </tbody>
            </table>
        </div>
    </div>

</div>

<!-- CSV Export Script -->
<script>

function toggleAttendance(regId, newStatus, btn) {
    if (!regId) return;
    btn.disabled = true;
    btn.innerText = 'Updating...';

    var params = new URLSearchParams();
    params.append('registrationId', regId);
    params.append('newStatus', newStatus);
    params.append('csrfToken', '<%= csrfToken %>');

    fetch('<%= request.getContextPath() %>/admin/toggle-attendance', {
        method: 'POST',
        headers: {
            'Content-Type': 'application/x-www-form-urlencoded',
            'X-Requested-With': 'XMLHttpRequest'
        },
        body: params.toString()
    })
    .then(function(res) { return res.json(); })
    .then(function(data) {
        if (data.status === 'success') {
            window.location.reload();
        } else {
            alert('Could not update attendance: ' + (data.message || 'Unauthorized'));
            btn.disabled = false;
        }
    })
    .catch(function(e) {
        window.location.reload();
    });
}

function exportTableToCSV(filename) {
    var csv = [];
    var rows = document.querySelectorAll("#attendeesTable tr");
    
    for (var i = 0; i < rows.length; i++) {
        var row = [], cols = rows[i].querySelectorAll("td, th");
        for (var j = 0; j < cols.length; j++) {
            var text = cols[j].innerText.replace(/(\r\n|\n|\r)/gm, "").replace(/"/g, '""');
            row.push('"' + text.trim() + '"');
        }
        csv.push(row.join(","));
    }

    var csvFile = new Blob([csv.join("\n")], { type: "text/csv" });
    var downloadLink = document.createElement("a");
    downloadLink.download = filename;
    downloadLink.href = window.URL.createObjectURL(csvFile);
    downloadLink.style.display = "none";
    document.body.appendChild(downloadLink);
    downloadLink.click();
    document.body.removeChild(downloadLink);
}
</script>

<jsp:include page="../includes/footer.jsp" />
