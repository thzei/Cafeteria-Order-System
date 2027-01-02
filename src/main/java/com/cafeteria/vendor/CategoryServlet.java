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
import java.util.ArrayList;
import java.util.List;

/**
 * Displays shared cafeteria categories (read-only) and manages custom categories
 * belonging strictly to the signed-in vendor's stall.
 */
@WebServlet("/vendor/categories")
public class CategoryServlet extends HttpServlet {

    private final VendorDAO vendorDAO = new VendorDAO();
    private final CategoryDAO categoryDAO = new CategoryDAO();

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
            request.getRequestDispatcher("/vendor/categories.jsp").forward(request, response);
            return;
        }

        String vendorId = myVendor.getVendorId();
        String ctx = request.getContextPath();

        if ("POST".equalsIgnoreCase(request.getMethod())) {
            String action = request.getParameter("action");

            try {
                if ("create".equals(action)) {
                    String categoryName = request.getParameter("categoryName");
                    if (categoryName == null || categoryName.isBlank()) {
                        redirect(response, ctx, "err", "Category name is required.");
                        return;
                    }
                    String trimmedName = categoryName.trim();
                    if (categoryDAO.existsNameForVendor(vendorId, trimmedName, null)) {
                        redirect(response, ctx, "err", "A shared or custom category with that name already exists.");
                        return;
                    }
                    Category c = categoryDAO.insert(new Category(null, vendorId, trimmedName));
                    redirect(response, ctx, "msg", "Custom category added: " + c.getCategoryName());
                } else if ("update".equals(action)) {
                    String categoryId = request.getParameter("categoryId");
                    String categoryName = request.getParameter("categoryName");
                    if (categoryId == null || categoryId.isBlank() || categoryName == null || categoryName.isBlank()) {
                        redirect(response, ctx, "err", "Category ID and name are required.");
                        return;
                    }
                    String trimmedName = categoryName.trim();
                    if (categoryDAO.existsNameForVendor(vendorId, trimmedName, categoryId.trim())) {
                        redirect(response, ctx, "err", "A shared or custom category with that name already exists.");
                        return;
                    }
                    boolean updated = categoryDAO.updateByVendor(
                            new Category(categoryId.trim(), vendorId, trimmedName), vendorId);
                    if (updated) {
                        redirect(response, ctx, "msg", "Custom category updated.");
                    } else {
                        redirect(response, ctx, "err", "Shared categories cannot be renamed.");
                    }
                } else if ("delete".equals(action)) {
                    String categoryId = request.getParameter("categoryId");
                    if (categoryId != null && !categoryId.isBlank()) {
                        boolean deleted = categoryDAO.deleteByVendor(categoryId.trim(), vendorId);
                        if (deleted) {
                            redirect(response, ctx, "msg", "Custom category deleted.");
                        } else {
                            redirect(response, ctx, "err", "Shared categories cannot be deleted.");
                        }
                    } else {
                        redirect(response, ctx, "err", "Missing category ID.");
                    }
                } else {
                    redirect(response, ctx, "err", "Unknown action.");
                }
            } catch (SQLException e) {
                String message = e.getErrorCode() == 1062
                        ? "You already have a category with that name."
                        : (e.getErrorCode() == 1451
                                ? "Cannot delete this category while your menu items still use it."
                                : "Database error: " + e.getMessage());
                redirect(response, ctx, "err", message);
            }
            return;
        }

        try {
            List<Category> allAvailable = categoryDAO.findAvailableForVendor(vendorId);
            List<Category> sharedCategories = new ArrayList<>();
            List<Category> customCategories = new ArrayList<>();
            for (Category c : allAvailable) {
                if (c.isShared()) {
                    sharedCategories.add(c);
                } else {
                    customCategories.add(c);
                }
            }
            request.setAttribute("sharedCategories", sharedCategories);
            request.setAttribute("customCategories", customCategories);

            String editId = request.getParameter("editId");
            if (editId != null && !editId.isBlank()) {
                request.setAttribute("editCategory", categoryDAO.findByIdAndVendor(editId.trim(), vendorId));
            }
        } catch (SQLException e) {
            request.setAttribute("error", "Database error: " + e.getMessage());
        }
        RequestDispatcher dispatcher = request.getRequestDispatcher("/vendor/categories.jsp");
        dispatcher.forward(request, response);
    }

    private void redirect(HttpServletResponse response, String ctx, String param, String value)
            throws IOException {
        String encoded = URLEncoder.encode(value, StandardCharsets.UTF_8);
        response.sendRedirect(ctx + "/vendor/categories?" + param + "=" + encoded);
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
        return "CategoryServlet";
    }
}
