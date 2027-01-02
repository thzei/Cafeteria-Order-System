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
 * Manages the signed-in vendor's own stall settings and Open/Close status.
 */
@WebServlet("/vendor/vendors")
public class VendorServlet extends HttpServlet {

    private final VendorDAO vendorDAO = new VendorDAO();
    private final MenuItemDAO menuItemDAO = new MenuItemDAO();
    private final InventoryDAO inventoryDAO = new InventoryDAO();
    private final LowStockAlertDAO alertDAO = new LowStockAlertDAO();

    protected void processRequest(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.setContentType("text/html;charset=UTF-8");
        request.setCharacterEncoding("UTF-8");

        String userId = VendorSessionHelper.requireVendorUserId(request, response);
        if (userId == null) {
            return;
        }

        String ctx = request.getContextPath();
        String returnTo = request.getParameter("returnTo");
        String targetPath = "dashboard".equals(returnTo) ? "/vendor/dashboard" : "/vendor/vendors";

        if ("POST".equalsIgnoreCase(request.getMethod())) {
            String action = request.getParameter("action");
            try {
                Vendor myVendor = vendorDAO.findByOwnerId(userId);
                if ("create".equals(action)) {
                    if (myVendor != null) {
                        redirect(response, ctx, targetPath, "err", "Your account already has a registered stall.");
                        return;
                    }
                    String vendorName = request.getParameter("vendorName");
                    if (vendorName == null || vendorName.isBlank()) {
                        redirect(response, ctx, "/vendor/dashboard", "err", "Stall name is required.");
                        return;
                    }
                    boolean isOpen = "on".equals(request.getParameter("isOpen"))
                            || "1".equals(request.getParameter("isOpen"))
                            || "true".equalsIgnoreCase(request.getParameter("isOpen"));
                    Vendor v = new Vendor(null, userId, vendorName.trim(), isOpen);
                    vendorDAO.insert(v);
                    redirect(response, ctx, "/vendor/dashboard", "msg", "Stall created: " + v.getVendorName());
                } else if ("update".equals(action)) {
                    if (myVendor == null) {
                        redirect(response, ctx, "/vendor/dashboard", "err", "Please create your stall first.");
                        return;
                    }
                    String vendorName = request.getParameter("vendorName");
                    if (vendorName == null || vendorName.isBlank()) {
                        redirect(response, ctx, targetPath, "err", "Stall name is required.");
                        return;
                    }
                    boolean isOpen = "on".equals(request.getParameter("isOpen"))
                            || "1".equals(request.getParameter("isOpen"))
                            || "true".equalsIgnoreCase(request.getParameter("isOpen"));
                    myVendor.setVendorName(vendorName.trim());
                    myVendor.setOpen(isOpen);
                    vendorDAO.updateByOwner(myVendor, userId);
                    redirect(response, ctx, targetPath, "msg", "Stall settings saved.");
                } else if ("toggle".equals(action)) {
                    if (myVendor == null) {
                        redirect(response, ctx, "/vendor/dashboard", "err", "Please create your stall first.");
                        return;
                    }
                    vendorDAO.toggleOpenByOwner(myVendor.getVendorId(), userId);
                    String statusMsg = myVendor.isOpen() ? "Stall is now closed." : "Stall is now open for orders.";
                    redirect(response, ctx, targetPath, "msg", statusMsg);
                } else {
                    redirect(response, ctx, targetPath, "err", "Unsupported action.");
                }
            } catch (SQLException e) {
                redirect(response, ctx, targetPath, "err", "Database error: " + e.getMessage());
            }
            return;
        }

        try {
            Vendor myVendor = vendorDAO.findByOwnerId(userId);
            if (myVendor == null) {
                response.sendRedirect(ctx + "/vendor/dashboard");
                return;
            }
            request.setAttribute("myVendor", myVendor);
            request.setAttribute("menuCount", menuItemDAO.findFiltered(myVendor.getVendorId(), null, null).size());
            request.setAttribute("inventoryCount", inventoryDAO.findByVendorId(myVendor.getVendorId()).size());
            request.setAttribute("activeAlertCount", alertDAO.countActiveByVendorId(myVendor.getVendorId()));
        } catch (SQLException e) {
            request.setAttribute("error", "Database error: " + e.getMessage());
        }
        RequestDispatcher dispatcher = request.getRequestDispatcher("/vendor/vendors.jsp");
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
        return "VendorServlet";
    }
}
