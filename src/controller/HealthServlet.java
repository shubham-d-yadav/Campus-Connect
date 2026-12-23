package controller;

import util.AppLogger;
import util.DBConnection;

import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.Collections;

/**
 * Health check endpoint verifying database connectivity for load balancers and monitors.
 */
@WebServlet(urlPatterns = {"/health", "/api/health"})
public class HealthServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        resp.setContentType("application/json;charset=UTF-8");
        resp.setHeader("Cache-Control", "no-store");

        long startNs = System.nanoTime();
        boolean dbUp = false;
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement("SELECT 1");
             ResultSet rs = ps.executeQuery()) {
            dbUp = rs.next();
        } catch (Exception e) {
            AppLogger.log("ERROR", "HEALTH_CHECK_FAILED", "Database health probe failed",
                    Collections.singletonMap("error", e.getClass().getSimpleName()));
        }

        long latencyMs = (System.nanoTime() - startNs) / 1_000_000L;
        if (dbUp) {
            resp.setStatus(HttpServletResponse.SC_OK);
            resp.getWriter().write("{\"status\":\"UP\",\"database\":\"UP\",\"latencyMs\":" + latencyMs + "}");
        } else {
            resp.setStatus(HttpServletResponse.SC_SERVICE_UNAVAILABLE);
            resp.getWriter().write("{\"status\":\"DOWN\",\"database\":\"DOWN\",\"latencyMs\":" + latencyMs + "}");
        }
    }
}
