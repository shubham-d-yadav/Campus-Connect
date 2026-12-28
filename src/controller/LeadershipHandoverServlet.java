package controller;

import dao.AuditDAO;
import dao.HandoverDAO;
import dao.UserDAO;
import model.LeadershipHandover;
import model.User;
import util.ClubQuotaManager;
import util.EmailService;
import util.SecurityUtil;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;

/**
 * LeadershipHandoverServlet handles the digital tenure succession workflow:
 * outgoing president nomination, faculty authorization, and direct appointment override.
 */
@WebServlet(urlPatterns = {"/admin/handover"})
public class LeadershipHandoverServlet extends HttpServlet {

    private final HandoverDAO handoverDAO = new HandoverDAO();
    private final UserDAO userDAO = new UserDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        User currentUser = (session != null) ? (User) session.getAttribute("currentUser") : null;

        if (currentUser == null || !currentUser.canManageEvents()) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }

        // Direct GET requests route back to admin dashboard
        resp.sendRedirect(req.getContextPath() + "/admin/dashboard?tab=handovers");
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        User currentUser = (session != null) ? (User) session.getAttribute("currentUser") : null;

        if (currentUser == null || !currentUser.canManageEvents()) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }

        String csrfToken = req.getParameter("csrfToken");
        if (!SecurityUtil.verifyCsrfToken(session, csrfToken)) {
            resp.sendRedirect(req.getContextPath() + "/admin/dashboard?error=csrf_expired");
            return;
        }

        String action = req.getParameter("action");
        String clientIp = SecurityUtil.getClientIp(req);

        // 1. Outgoing Club President initiates leadership handover
        if ("initiate_handover".equalsIgnoreCase(action) && currentUser.isClubPresident()) {
            String successorName = req.getParameter("successor_name");
            String successorEmail = req.getParameter("successor_email");
            String successorPhone = req.getParameter("successor_phone");
            String successorPrn = req.getParameter("successor_prn");
            String department = req.getParameter("department");
            String academicYear = req.getParameter("academic_year");
            String notes = req.getParameter("notes");

            if (successorName == null || successorName.trim().length() < 3 ||
                successorEmail == null || !successorEmail.contains("@") ||
                successorPhone == null || !successorPhone.trim().matches("^[0-9]{10}$") ||
                successorPrn == null || successorPrn.trim().length() < 4) {
                resp.sendRedirect(req.getContextPath() + "/admin/dashboard?tab=handovers&error=invalid_handover_data");
                return;
            }

            String normalizedSuccessorEmail = successorEmail.trim().toLowerCase();
            if (normalizedSuccessorEmail.equalsIgnoreCase(currentUser.getEmail())) {
                resp.sendRedirect(req.getContextPath() + "/admin/dashboard?tab=handovers&error=self_nomination");
                return;
            }

            LeadershipHandover h = new LeadershipHandover();
            h.setClubName(currentUser.getClubName());
            h.setSlotType(currentUser.getSlotType());
            h.setOutgoingUserId(currentUser.getId());
            h.setSuccessorName(successorName.trim());
            h.setSuccessorEmail(normalizedSuccessorEmail);
            h.setSuccessorPhone(successorPhone.trim());
            h.setSuccessorPrn(successorPrn.trim().toUpperCase());
            h.setDepartment(department != null ? department.trim() : currentUser.getDepartment());
            h.setAcademicYear(academicYear != null ? academicYear.trim() : "TE - 3rd Year");
            h.setNotes(notes != null ? notes.trim() : "Annual tenure succession");

            boolean success = handoverDAO.createHandover(h);
            if (success) {
                AuditDAO.log(currentUser.getId(), "HANDOVER_INITIATED",
                        "Handover nominated: " + h.getSuccessorName() + " (" + h.getSuccessorEmail() + ") for " + currentUser.getClubName(), clientIp);

                String rootAdminEmail = util.SecurityUtil.getRootAdminEmail();
                if (!rootAdminEmail.isEmpty()) {
                    EmailService.sendHandoverNotification(rootAdminEmail, currentUser.getClubName(), h.getSuccessorName(), currentUser.getSlotType());
                }
                resp.sendRedirect(req.getContextPath() + "/admin/dashboard?tab=handovers&msg=handover_submitted");
            } else {
                resp.sendRedirect(req.getContextPath() + "/admin/dashboard?tab=handovers&error=handover_failed");
            }

        // 2. Super Admin (Faculty) approves leadership handover
        } else if ("approve_handover".equalsIgnoreCase(action) && currentUser.isAdmin()) {
            String handoverIdStr = req.getParameter("id");
            try {
                int handoverId = Integer.parseInt(handoverIdStr);
                LeadershipHandover h = handoverDAO.getHandoverById(handoverId);

                if (h != null && h.isPending()) {
                    // Demote outgoing president to student
                    if (h.getOutgoingUserId() != null) {
                        userDAO.demoteToStudent(h.getOutgoingUserId());
                    }

                    // Assign president credentials to successor
                    String defaultPasswordHash = SecurityUtil.hashPassword("Welcome@LTCE2026");
                    userDAO.assignPresidentRole(
                            h.getSuccessorName(),
                            h.getSuccessorEmail(),
                            h.getSuccessorPhone(),
                            h.getSuccessorPrn(),
                            h.getDepartment(),
                            h.getAcademicYear(),
                            h.getClubName(),
                            h.getSlotType(),
                            defaultPasswordHash
                    );

                    handoverDAO.updateStatus(handoverId, "APPROVED", currentUser.getId());

                    AuditDAO.log(currentUser.getId(), "HANDOVER_APPROVED",
                            "Approved new president " + h.getSuccessorName() + " (" + h.getSuccessorEmail() + ") for " + h.getClubName(), clientIp);

                    EmailService.sendSecurityAlert(h.getSuccessorEmail(), "Leadership Authorization Approved",
                            "Welcome! Your nomination as President of " + h.getClubName() + " has been approved by Faculty Coordinator "
                                    + currentUser.getName() + ". You may now log in to CampusConnect.");

                    resp.sendRedirect(req.getContextPath() + "/admin/dashboard?tab=handovers&msg=handover_approved");
                    return;
                }
            } catch (Exception e) {
                System.err.println("[LeadershipHandoverServlet.approve] " + e.getMessage());
            }
            resp.sendRedirect(req.getContextPath() + "/admin/dashboard?tab=handovers&error=approval_error");

        // 3. Super Admin (Faculty) rejects leadership handover
        } else if ("reject_handover".equalsIgnoreCase(action) && currentUser.isAdmin()) {
            String handoverIdStr = req.getParameter("id");
            try {
                int handoverId = Integer.parseInt(handoverIdStr);
                handoverDAO.updateStatus(handoverId, "REJECTED", currentUser.getId());

                AuditDAO.log(currentUser.getId(), "HANDOVER_REJECTED", "Rejected handover request ID: " + handoverId, clientIp);
                resp.sendRedirect(req.getContextPath() + "/admin/dashboard?tab=handovers&msg=handover_rejected");
                return;
            } catch (Exception e) {
                System.err.println("[LeadershipHandoverServlet.reject] " + e.getMessage());
            }
            resp.sendRedirect(req.getContextPath() + "/admin/dashboard?tab=handovers&error=rejection_error");

        // 4. Super Admin (Faculty) Direct Appointment Override (e.g. Inactive or Graduated outgoing lead)
        } else if ("direct_appoint".equalsIgnoreCase(action) && currentUser.isAdmin()) {
            String clubName = req.getParameter("club_name");
            String slotType = req.getParameter("slot_type");
            String name = req.getParameter("name");
            String email = req.getParameter("email");
            String phone = req.getParameter("phone");
            String prn = req.getParameter("prn");
            String department = req.getParameter("department");
            String academicYear = req.getParameter("academic_year");

            if (clubName == null || name == null || email == null || !email.contains("@")) {
                resp.sendRedirect(req.getContextPath() + "/admin/dashboard?tab=handovers&error=invalid_appoint_data");
                return;
            }

            String defaultPasswordHash = SecurityUtil.hashPassword("Welcome@LTCE2026");
            boolean assigned = userDAO.assignPresidentRole(
                    name.trim(),
                    email.trim().toLowerCase(),
                    phone != null ? phone.trim() : "",
                    prn != null ? prn.trim().toUpperCase() : "",
                    department != null ? department.trim() : "Computer Engineering",
                    academicYear != null ? academicYear.trim() : "TE - 3rd Year",
                    clubName.trim(),
                    slotType != null ? slotType.trim() : "LEAD",
                    defaultPasswordHash
            );

            if (assigned) {
                AuditDAO.log(currentUser.getId(), "FACULTY_DIRECT_APPOINTMENT",
                        "Directly appointed " + name + " (" + email + ") as " + slotType + " for " + clubName, clientIp);
                resp.sendRedirect(req.getContextPath() + "/admin/dashboard?tab=handovers&msg=direct_appoint_success");
            } else {
                resp.sendRedirect(req.getContextPath() + "/admin/dashboard?tab=handovers&error=direct_appoint_failed");
            }

        } else {
            resp.sendRedirect(req.getContextPath() + "/admin/dashboard");
        }
    }
}
