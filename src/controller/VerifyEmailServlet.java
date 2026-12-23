package controller;

import dao.AuditDAO;
import dao.UserDAO;
import util.SecurityUtil;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;

/**
 * VerifyEmailServlet completes student email verification via single-use hashed tokens.
 */
@WebServlet("/verify-email")
public class VerifyEmailServlet extends HttpServlet {

    private final UserDAO userDAO = new UserDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String token = req.getParameter("token");
        Integer verifiedUserId = userDAO.verifyEmailToken(token);
        if (verifiedUserId != null) {
            AuditDAO.log(verifiedUserId, "EMAIL_VERIFIED",
                    "Verified institutional email address via verification link",
                    SecurityUtil.getClientIp(req));
            resp.sendRedirect(req.getContextPath() + "/login?msg=email_verified");
        } else {
            resp.sendRedirect(req.getContextPath() + "/login?error=invalid_verification_link");
        }
    }
}
