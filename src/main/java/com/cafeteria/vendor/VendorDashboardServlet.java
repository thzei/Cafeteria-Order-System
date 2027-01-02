package com.cafeteria.vendor;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.sql.SQLException;
import java.util.List;

/**
 * Loads live stall, menu, inventory, and alert summaries for the Vendor Operations overview.
 */
@WebServlet("/vendor/dashboard")
public class VendorDashboardServlet extends HttpServlet {

    private final VendorDAO vendorDAO = new VendorDAO();
    private final MenuItemDAO menuItemDAO = new MenuItemDAO();
    private final InventoryDAO inventoryDAO = new InventoryDAO();
    private final LowStockAlertDAO alertDAO = new LowStockAlertDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        try {
            List<Vendor> vendors = vendorDAO.findAll();
            int openVendorCount = 0;
            for (Vendor v : vendors) {
                if (v.isOpen()) {
                    openVendorCount++;
                }
            }

            List<MenuItem> menuItems = menuItemDAO.findAll();
            int availableItemCount = 0;
            for (MenuItem m : menuItems) {
                if ("AVAILABLE".equalsIgnoreCase(m.getAvailabilityStatus())) {
                    availableItemCount++;
                }
            }

            List<Inventory> inventoryList = inventoryDAO.findAll();
            int lowStockCount = 0;
            for (Inventory inv : inventoryList) {
                if (inv.isLowStock()) {
                    lowStockCount++;
                }
            }

            List<LowStockAlert> activeAlerts = alertDAO.findAll("ACTIVE");

            request.setAttribute("vendors", vendors);
            request.setAttribute("openVendorCount", openVendorCount);
            request.setAttribute("menuItems", menuItems);
            request.setAttribute("availableItemCount", availableItemCount);
            request.setAttribute("inventoryList", inventoryList);
            request.setAttribute("lowStockCount", lowStockCount);
            request.setAttribute("activeAlerts", activeAlerts);
        } catch (SQLException e) {
            request.setAttribute("error", "Unable to load dashboard data: " + e.getMessage());
        }

        request.setAttribute("dashboardLoaded", Boolean.TRUE);
        request.getRequestDispatcher("/vendor/dashboard.jsp").forward(request, response);
    }
}
