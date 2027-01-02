package com.cafeteria.vendor;

import jakarta.servlet.RequestDispatcher;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.sql.SQLException;

/**
 * Read-only stock history controller scoped to the signed-in vendor's own stall.
 */
@WebServlet("/vendor/stock-logs")
public class StockLogServlet extends HttpServlet {

    private final VendorDAO vendorDAO = new VendorDAO();
    private final StockLogDAO stockLogDAO = new StockLogDAO();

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
            request.getRequestDispatcher("/vendor/stock_logs.jsp").forward(request, response);
            return;
        }

        String vendorId = myVendor.getVendorId();
        String inventoryId = request.getParameter("inventoryId");
        try {
            if (inventoryId != null && !inventoryId.isBlank()) {
                request.setAttribute("stockLogs",
                        stockLogDAO.findByInventoryIdAndVendor(inventoryId.trim(), vendorId));
                request.setAttribute("filterInventoryId", inventoryId.trim());
            } else {
                request.setAttribute("stockLogs", stockLogDAO.findRecentByVendorId(vendorId, 100));
                request.setAttribute("filterInventoryId", "");
            }
        } catch (SQLException e) {
            request.setAttribute("error", "Database error: " + e.getMessage());
        }
        RequestDispatcher dispatcher = request.getRequestDispatcher("/vendor/stock_logs.jsp");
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
        return "StockLogServlet";
    }
}
