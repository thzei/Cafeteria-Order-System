package com.cafeteria.vendor;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.sql.SQLException;

/**
 * Barebone read-only controller for Stock Log history.
 * Assigned slice: Member 3 (Inventory, Stock Logs &amp; Low-Stock Alerts).
 */
@WebServlet("/vendor/stock-logs")
public class StockLogServlet extends HttpServlet {

    private final StockLogDAO stockLogDAO = new StockLogDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String inventoryId = request.getParameter("inventoryId");
        try {
            if (inventoryId != null && !inventoryId.isBlank()) {
                request.setAttribute("stockLogs", stockLogDAO.findByInventoryId(inventoryId.trim()));
                request.setAttribute("filterInventoryId", inventoryId.trim());
            } else {
                request.setAttribute("stockLogs", stockLogDAO.findRecent(100));
                request.setAttribute("filterInventoryId", "");
            }
        } catch (SQLException e) {
            request.setAttribute("error", "Database error: " + e.getMessage());
        }
        request.getRequestDispatcher("/vendor/stock_logs.jsp").forward(request, response);
    }
}
