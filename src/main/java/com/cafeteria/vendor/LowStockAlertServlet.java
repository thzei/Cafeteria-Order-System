package com.cafeteria.vendor;

import jakarta.servlet.RequestDispatcher;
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
 * Lists and resolves low-stock alerts for the signed-in vendor's own stall.
 */
@WebServlet("/vendor/alerts")
public class LowStockAlertServlet extends HttpServlet {

    private final VendorDAO vendorDAO = new VendorDAO();
    private final LowStockAlertDAO alertDAO = new LowStockAlertDAO();

    protected void processRequest(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.setContentType("text/html;charset=UTF-8");
        request.setCharacterEncoding("UTF-8");

        Vendor myVendor;
        try {
            myVendor = VendorSessionHelper.requireOwnedVendor(request, response, vendorDAO);
            if (myVendor == null) {
                return;
            }
        } catch (SQLException e) {
            request.setAttribute("error", "Database error: " + e.getMessage());
            request.getRequestDispatcher("/vendor/alerts.jsp").forward(request, response);
            return;
        }

        String vendorId = myVendor.getVendorId();
        String ctx = request.getContextPath();
        String returnTo = request.getParameter("returnTo");
        String targetPath = "dashboard".equals(returnTo) ? "/vendor/dashboard" : "/vendor/alerts";

        if ("POST".equalsIgnoreCase(request.getMethod())) {
            String action = request.getParameter("action");
            String alertId = request.getParameter("alertId");

            try {
                if ("resolve".equals(action) && alertId != null && !alertId.isBlank()) {
                    boolean ok = alertDAO.resolveAlertByVendor(alertId.trim(), vendorId);
                    if (ok) {
                        redirect(response, ctx, targetPath, "msg", "Alert resolved.");
                    } else {
                        redirect(response, ctx, targetPath, "err", "Alert was already resolved or not found.");
                    }
                } else {
                    redirect(response, ctx, targetPath, "err", "Invalid alert action.");
                }
            } catch (SQLException e) {
                redirect(response, ctx, targetPath, "err", "Database error: " + e.getMessage());
            }
            return;
        }

        String statusFilter = request.getParameter("status");
        if (statusFilter == null || statusFilter.isBlank()) {
            statusFilter = "ALL";
        }
        try {
            request.setAttribute("alerts", alertDAO.findByVendorId(vendorId, statusFilter));
            request.setAttribute("filterStatus", statusFilter.toUpperCase());
            request.setAttribute("activeAlertCount", alertDAO.countActiveByVendorId(vendorId));
        } catch (SQLException e) {
            request.setAttribute("error", "Database error: " + e.getMessage());
        }
        RequestDispatcher dispatcher = request.getRequestDispatcher("/vendor/alerts.jsp");
        dispatcher.forward(request, response);
    }

    private void redirect(HttpServletResponse response, String ctx, String path, String param, String value)
            throws IOException {
        String encoded = URLEncoder.encode(value, StandardCharsets.UTF_8);
        response.sendRedirect(ctx + path + "?" + param + "=" + encoded);
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        processRequest(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        processRequest(request, response);
    }

    @Override
    public String getServletInfo() {
        return "LowStockAlertServlet";
    }
}
