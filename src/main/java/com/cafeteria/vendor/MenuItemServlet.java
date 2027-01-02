package com.cafeteria.vendor;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.math.BigDecimal;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.sql.SQLException;

/**
 * Barebone CRUD, filtering &amp; availability toggle controller for Menu Items.
 * Assigned slice: Member 2 (Menu Item Catalog).
 */
@WebServlet("/vendor/menu")
public class MenuItemServlet extends HttpServlet {

    private final MenuItemDAO menuItemDAO = new MenuItemDAO();
    private final VendorDAO vendorDAO = new VendorDAO();
    private final CategoryDAO categoryDAO = new CategoryDAO();
    private final InventoryDAO inventoryDAO = new InventoryDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String vendorFilter = request.getParameter("vendorId");
        String categoryFilter = request.getParameter("categoryId");
        String statusFilter = request.getParameter("status");

        try {
            request.setAttribute("vendors", vendorDAO.findAll());
            request.setAttribute("categories", categoryDAO.findAll());
            request.setAttribute("menuItems", menuItemDAO.findFiltered(vendorFilter, categoryFilter, statusFilter));
            request.setAttribute("filterVendorId", vendorFilter == null ? "" : vendorFilter);
            request.setAttribute("filterCategoryId", categoryFilter == null ? "" : categoryFilter);
            request.setAttribute("filterStatus", statusFilter == null ? "" : statusFilter);

            String editId = request.getParameter("editId");
            if (editId != null && !editId.isBlank()) {
                request.setAttribute("editItem", menuItemDAO.findById(editId.trim()));
            }
        } catch (SQLException e) {
            request.setAttribute("error", "Database error: " + e.getMessage());
        }
        request.getRequestDispatcher("/vendor/menu.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        String action = request.getParameter("action");
        String ctx = request.getContextPath();

        // TODO (Member 2): Add menu item keyword search & image URL support if team decides.
        try {
            if ("create".equals(action)) {
                String vendorId = request.getParameter("vendorId");
                String categoryId = request.getParameter("categoryId");
                String itemName = request.getParameter("itemName");
                String priceStr = request.getParameter("price");
                String description = request.getParameter("description");
                String status = request.getParameter("availabilityStatus");

                if (isBlank(vendorId) || isBlank(categoryId) || isBlank(itemName) || isBlank(priceStr)) {
                    redirect(response, ctx, "err", "Vendor, category, item name, and price are required.");
                    return;
                }
                BigDecimal price = new BigDecimal(priceStr.trim());
                if (price.compareTo(BigDecimal.ZERO) < 0) {
                    redirect(response, ctx, "err", "Price cannot be negative.");
                    return;
                }

                MenuItem item = new MenuItem(null, vendorId.trim(), categoryId.trim(),
                        itemName.trim(), price, description, status);
                menuItemDAO.insert(item);
                // Keep 1-to-1 inventory row ready for Member 3 & Team Awliya
                inventoryDAO.ensureExists(item.getItemId(), item.getVendorId(), 10, 5);
                redirect(response, ctx, "msg", "Menu item created: " + item.getItemId());
            } else if ("update".equals(action)) {
                String itemId = request.getParameter("itemId");
                String vendorId = request.getParameter("vendorId");
                String categoryId = request.getParameter("categoryId");
                String itemName = request.getParameter("itemName");
                String priceStr = request.getParameter("price");
                String description = request.getParameter("description");
                String status = request.getParameter("availabilityStatus");

                if (isBlank(itemId) || isBlank(vendorId) || isBlank(categoryId)
                        || isBlank(itemName) || isBlank(priceStr)) {
                    redirect(response, ctx, "err", "All required menu item fields must be filled.");
                    return;
                }
                BigDecimal price = new BigDecimal(priceStr.trim());
                if (price.compareTo(BigDecimal.ZERO) < 0) {
                    redirect(response, ctx, "err", "Price cannot be negative.");
                    return;
                }

                MenuItem item = new MenuItem(itemId.trim(), vendorId.trim(), categoryId.trim(),
                        itemName.trim(), price, description, status);
                menuItemDAO.update(item);
                redirect(response, ctx, "msg", "Menu item updated.");
            } else if ("toggleAvailability".equals(action)) {
                String itemId = request.getParameter("itemId");
                String currentStatus = request.getParameter("currentStatus");
                if (isBlank(itemId)) {
                    redirect(response, ctx, "err", "Missing item ID.");
                    return;
                }
                String nextStatus = "AVAILABLE".equalsIgnoreCase(currentStatus) ? "SOLD_OUT" : "AVAILABLE";
                menuItemDAO.updateAvailability(itemId.trim(), nextStatus);
                redirect(response, ctx, "msg", "Item marked as " + nextStatus + ".");
            } else if ("delete".equals(action)) {
                String itemId = request.getParameter("itemId");
                if (!isBlank(itemId)) {
                    menuItemDAO.delete(itemId.trim());
                    redirect(response, ctx, "msg", "Menu item deleted.");
                } else {
                    redirect(response, ctx, "err", "Missing item ID.");
                }
            } else {
                redirect(response, ctx, "err", "Unknown action.");
            }
        } catch (NumberFormatException e) {
            redirect(response, ctx, "err", "Invalid price format.");
        } catch (IllegalArgumentException e) {
            redirect(response, ctx, "err", e.getMessage());
        } catch (SQLException e) {
            redirect(response, ctx, "err", "Database error: " + e.getMessage());
        }
    }

    private boolean isBlank(String value) {
        return value == null || value.isBlank();
    }

    private void redirect(HttpServletResponse response, String ctx, String param, String value)
            throws IOException {
        String encoded = URLEncoder.encode(value, StandardCharsets.UTF_8);
        response.sendRedirect(ctx + "/vendor/menu?" + param + "=" + encoded);
    }
}
