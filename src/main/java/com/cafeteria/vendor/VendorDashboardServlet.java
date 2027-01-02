package com.cafeteria.vendor;

import jakarta.servlet.RequestDispatcher;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.sql.SQLException;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

/**
 * Loads the signed-in vendor's own stall overview (menu, stock, alerts, recent activity).
 */
@WebServlet("/vendor/dashboard")
public class VendorDashboardServlet extends HttpServlet {

    private final VendorDAO vendorDAO = new VendorDAO();
    private final MenuItemDAO menuItemDAO = new MenuItemDAO();
    private final InventoryDAO inventoryDAO = new InventoryDAO();
    private final StockLogDAO stockLogDAO = new StockLogDAO();
    private final LowStockAlertDAO alertDAO = new LowStockAlertDAO();

    protected void processRequest(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.setContentType("text/html;charset=UTF-8");
        request.setCharacterEncoding("UTF-8");

        String userId = VendorSessionHelper.requireVendorUserId(request, response);
        if (userId == null) {
            return;
        }

        try {
            Vendor myVendor = vendorDAO.findByOwnerId(userId);
            request.setAttribute("myVendor", myVendor);

            if (myVendor != null) {
                String vendorId = myVendor.getVendorId();
                List<MenuItem> menuItems = menuItemDAO.findFiltered(vendorId, null, null);
                List<Inventory> inventoryList = inventoryDAO.findByVendorId(vendorId);
                List<LowStockAlert> activeAlerts = alertDAO.findByVendorId(vendorId, "ACTIVE");
                List<StockLog> recentLogs = stockLogDAO.findRecentByVendorId(vendorId, 5);

                int availableItemCount = 0;
                int soldOutItemCount = 0;
                for (MenuItem m : menuItems) {
                    if ("AVAILABLE".equalsIgnoreCase(m.getAvailabilityStatus())) {
                        availableItemCount++;
                    } else if ("SOLD_OUT".equalsIgnoreCase(m.getAvailabilityStatus())) {
                        soldOutItemCount++;
                    }
                }

                int totalStockUnits = 0;
                int lowStockCount = 0;
                Map<String, Inventory> stockByItemId = new HashMap<>();
                for (Inventory inv : inventoryList) {
                    totalStockUnits += inv.getCurrentStock();
                    if (inv.isLowStock()) {
                        lowStockCount++;
                    }
                    stockByItemId.put(inv.getItemId(), inv);
                }

                request.setAttribute("menuItems", menuItems);
                request.setAttribute("inventoryList", inventoryList);
                request.setAttribute("stockByItemId", stockByItemId);
                request.setAttribute("activeAlerts", activeAlerts);
                request.setAttribute("recentLogs", recentLogs);
                request.setAttribute("availableItemCount", availableItemCount);
                request.setAttribute("soldOutItemCount", soldOutItemCount);
                request.setAttribute("totalStockUnits", totalStockUnits);
                request.setAttribute("lowStockCount", lowStockCount);
                request.setAttribute("activeAlertCount", activeAlerts.size());
            }
        } catch (SQLException e) {
            request.setAttribute("error", "Unable to load your shop overview: " + e.getMessage());
        }

        request.setAttribute("dashboardLoaded", Boolean.TRUE);
        RequestDispatcher dispatcher = request.getRequestDispatcher("/vendor/dashboard.jsp");
        dispatcher.forward(request, response);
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
        return "VendorDashboardServlet";
    }
}
