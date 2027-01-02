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
 * Inventory controller scoped strictly to the signed-in vendor's own stall.
 */
@WebServlet("/vendor/inventory")
public class InventoryServlet extends HttpServlet {

    private final VendorDAO vendorDAO = new VendorDAO();
    private final InventoryDAO inventoryDAO = new InventoryDAO();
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
            request.getRequestDispatcher("/vendor/inventory.jsp").forward(request, response);
            return;
        }

        String vendorId = myVendor.getVendorId();
        String ctx = request.getContextPath();

        if ("POST".equalsIgnoreCase(request.getMethod())) {
            String action = request.getParameter("action");
            String inventoryId = request.getParameter("inventoryId");
            String reason = request.getParameter("reason");

            if (inventoryId == null || inventoryId.isBlank()) {
                redirect(response, ctx, "err", "Missing inventory ID.");
                return;
            }

            try {
                if ("restock".equals(action)) {
                    int qty = Integer.parseInt(request.getParameter("quantity").trim());
                    if (qty <= 0) {
                        redirect(response, ctx, "err", "Restock quantity must be positive.");
                        return;
                    }
                    int updated = inventoryDAO.adjustStockByVendor(
                            inventoryId.trim(), vendorId, null, "RESTOCK", qty,
                            (reason == null || reason.isBlank()) ? "Manual restock" : reason);
                    redirect(response, ctx, "msg", "Restocked successfully. New stock: " + updated);
                } else if ("deduct".equals(action)) {
                    int qty = Integer.parseInt(request.getParameter("quantity").trim());
                    if (qty <= 0) {
                        redirect(response, ctx, "err", "Deduct quantity must be positive.");
                        return;
                    }
                    int updated = inventoryDAO.adjustStockByVendor(
                            inventoryId.trim(), vendorId, null, "DEDUCT", -qty,
                            (reason == null || reason.isBlank()) ? "Manual deduction" : reason);
                    redirect(response, ctx, "msg", "Deducted successfully. New stock: " + updated);
                } else if ("adjust".equals(action)) {
                    int delta = Integer.parseInt(request.getParameter("quantity").trim());
                    if (delta == 0) {
                        redirect(response, ctx, "err", "Adjustment delta cannot be zero.");
                        return;
                    }
                    int updated = inventoryDAO.adjustStockByVendor(
                            inventoryId.trim(), vendorId, null, "ADJUST", delta,
                            (reason == null || reason.isBlank()) ? "Manual adjustment" : reason);
                    redirect(response, ctx, "msg", "Stock adjusted. New stock: " + updated);
                } else if ("updateMin".equals(action)) {
                    int minLevel = Integer.parseInt(request.getParameter("minStockLevel").trim());
                    boolean ok = inventoryDAO.updateMinStockLevelByVendor(inventoryId.trim(), vendorId, minLevel);
                    if (ok) {
                        redirect(response, ctx, "msg", "Minimum stock level updated to " + minLevel + ".");
                    } else {
                        redirect(response, ctx, "err", "Inventory item not found in your stall.");
                    }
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
            return;
        }

        try {
            request.setAttribute("inventoryList", inventoryDAO.findByVendorId(vendorId));
            request.setAttribute("activeAlertCount", alertDAO.countActiveByVendorId(vendorId));
        } catch (SQLException e) {
            request.setAttribute("error", "Database error: " + e.getMessage());
        }
        RequestDispatcher dispatcher = request.getRequestDispatcher("/vendor/inventory.jsp");
        dispatcher.forward(request, response);
    }

    private void redirect(HttpServletResponse response, String ctx, String param, String value)
            throws IOException {
        String encoded = URLEncoder.encode(value, StandardCharsets.UTF_8);
        response.sendRedirect(ctx + "/vendor/inventory?" + param + "=" + encoded);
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
        return "InventoryServlet";
    }
}
