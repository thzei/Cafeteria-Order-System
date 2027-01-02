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
 * Barebone Inventory dashboard controller (Restock / Deduct / Adjust / Min Level).
 * Assigned slice: Member 3 (Inventory, Stock Logs &amp; Low-Stock Alerts).
 */
@WebServlet("/vendor/inventory")
public class InventoryServlet extends HttpServlet {

    private final InventoryDAO inventoryDAO = new InventoryDAO();
    private final LowStockAlertDAO alertDAO = new LowStockAlertDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        try {
            request.setAttribute("inventoryList", inventoryDAO.findAll());
            request.setAttribute("activeAlertCount", alertDAO.countActive());
        } catch (SQLException e) {
            request.setAttribute("error", "Database error: " + e.getMessage());
        }
        request.getRequestDispatcher("/vendor/inventory.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        String action = request.getParameter("action");
        String inventoryId = request.getParameter("inventoryId");
        String reason = request.getParameter("reason");
        String ctx = request.getContextPath();

        if (inventoryId == null || inventoryId.isBlank()) {
            redirect(response, ctx, "err", "Missing inventory ID.");
            return;
        }

        // TODO (Member 3): Add batch restock, vendor filter, and export if needed.
        try {
            if ("restock".equals(action)) {
                int qty = Integer.parseInt(request.getParameter("quantity").trim());
                if (qty <= 0) {
                    redirect(response, ctx, "err", "Restock quantity must be positive.");
                    return;
                }
                int updated = inventoryDAO.adjustStock(
                        inventoryId.trim(), null, "RESTOCK", qty,
                        (reason == null || reason.isBlank()) ? "Manual restock" : reason);
                redirect(response, ctx, "msg", "Restocked successfully. New stock: " + updated);
            } else if ("deduct".equals(action)) {
                int qty = Integer.parseInt(request.getParameter("quantity").trim());
                if (qty <= 0) {
                    redirect(response, ctx, "err", "Deduct quantity must be positive.");
                    return;
                }
                int updated = inventoryDAO.adjustStock(
                        inventoryId.trim(), null, "DEDUCT", -qty,
                        (reason == null || reason.isBlank()) ? "Manual deduction" : reason);
                redirect(response, ctx, "msg", "Deducted successfully. New stock: " + updated);
            } else if ("adjust".equals(action)) {
                int delta = Integer.parseInt(request.getParameter("quantity").trim());
                if (delta == 0) {
                    redirect(response, ctx, "err", "Adjustment delta cannot be zero.");
                    return;
                }
                int updated = inventoryDAO.adjustStock(
                        inventoryId.trim(), null, "ADJUST", delta,
                        (reason == null || reason.isBlank()) ? "Manual adjustment" : reason);
                redirect(response, ctx, "msg", "Stock adjusted. New stock: " + updated);
            } else if ("updateMin".equals(action)) {
                int minLevel = Integer.parseInt(request.getParameter("minStockLevel").trim());
                inventoryDAO.updateMinStockLevel(inventoryId.trim(), minLevel);
                redirect(response, ctx, "msg", "Minimum stock level updated to " + minLevel + ".");
            } else {
                redirect(response, ctx, "err", "Unknown action.");
            }
        } catch (NumberFormatException | NullPointerException e) {
            redirect(response, ctx, "err", "Please enter a valid whole number.");
        } catch (IllegalArgumentException e) {
            redirect(response, ctx, "err", e.getMessage());
        } catch (SQLException e) {
            redirect(response, ctx, "err", "Database error: " + e.getMessage());
        }
    }

    private void redirect(HttpServletResponse response, String ctx, String param, String value)
            throws IOException {
        String encoded = URLEncoder.encode(value, StandardCharsets.UTF_8);
        response.sendRedirect(ctx + "/vendor/inventory?" + param + "=" + encoded);
    }
}
