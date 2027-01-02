package com.cafeteria.vendor;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.sql.SQLException;

/**
 * Barebone controller for listing and resolving Low-Stock Alerts.
 * Assigned slice: Member 3 (Inventory, Stock Logs &amp; Low-Stock Alerts).
 */
@WebServlet("/vendor/alerts")
public class LowStockAlertServlet extends HttpServlet {

    private final LowStockAlertDAO alertDAO = new LowStockAlertDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String statusFilter = request.getParameter("status");
        if (statusFilter == null || statusFilter.isBlank()) {
            statusFilter = "ALL";
        }
        try {
            request.setAttribute("alerts", alertDAO.findAll(statusFilter));
            request.setAttribute("filterStatus", statusFilter.toUpperCase());
            request.setAttribute("activeAlertCount", alertDAO.countActive());
        } catch (SQLException e) {
            request.setAttribute("error", "Database error: " + e.getMessage());
        }
        request.getRequestDispatcher("/vendor/alerts.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        String action = request.getParameter("action");
        String alertId = request.getParameter("alertId");
        String ctx = request.getContextPath();

        try {
            if ("resolve".equals(action) && alertId != null && !alertId.isBlank()) {
                boolean ok = alertDAO.resolveAlert(alertId.trim());
                if (ok) {
                    redirect(response, ctx, "msg", "Alert resolved.");
                } else {
                    redirect(response, ctx, "err", "Alert was already resolved or not found.");
                }
            } else {
                redirect(response, ctx, "err", "Invalid alert action.");
            }
        } catch (SQLException e) {
            redirect(response, ctx, "err", "Database error: " + e.getMessage());
        }
    }

    private void redirect(HttpServletResponse response, String ctx, String param, String value)
            throws IOException {
        String encoded = URLEncoder.encode(value, StandardCharsets.UTF_8);
        response.sendRedirect(ctx + "/vendor/alerts?" + param + "=" + encoded);
    }
}
