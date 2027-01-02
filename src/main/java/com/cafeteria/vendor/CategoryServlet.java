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
 * Barebone CRUD controller for menu categories.
 * Assigned slice: Member 1 (Vendors &amp; Categories).
 */
@WebServlet("/vendor/categories")
public class CategoryServlet extends HttpServlet {

    private final CategoryDAO categoryDAO = new CategoryDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        try {
            request.setAttribute("categories", categoryDAO.findAll());
            String editId = request.getParameter("editId");
            if (editId != null && !editId.isBlank()) {
                request.setAttribute("editCategory", categoryDAO.findById(editId.trim()));
            }
        } catch (SQLException e) {
            request.setAttribute("error", "Database error: " + e.getMessage());
        }
        request.getRequestDispatcher("/vendor/categories.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        String action = request.getParameter("action");
        String ctx = request.getContextPath();

        // TODO (Member 1): Add category item-count summary & search if needed.
        try {
            if ("create".equals(action)) {
                String categoryName = request.getParameter("categoryName");
                if (categoryName == null || categoryName.isBlank()) {
                    redirect(response, ctx, "err", "Category name is required.");
                    return;
                }
                Category c = categoryDAO.insert(new Category(null, categoryName.trim()));
                redirect(response, ctx, "msg", "Category created: " + c.getCategoryId());
            } else if ("update".equals(action)) {
                String categoryId = request.getParameter("categoryId");
                String categoryName = request.getParameter("categoryName");
                if (categoryId == null || categoryId.isBlank() || categoryName == null || categoryName.isBlank()) {
                    redirect(response, ctx, "err", "Category ID and name are required.");
                    return;
                }
                categoryDAO.update(new Category(categoryId.trim(), categoryName.trim()));
                redirect(response, ctx, "msg", "Category updated.");
            } else if ("delete".equals(action)) {
                String categoryId = request.getParameter("categoryId");
                if (categoryId != null && !categoryId.isBlank()) {
                    categoryDAO.delete(categoryId.trim());
                    redirect(response, ctx, "msg", "Category deleted.");
                } else {
                    redirect(response, ctx, "err", "Missing category ID.");
                }
            } else {
                redirect(response, ctx, "err", "Unknown action.");
            }
        } catch (SQLException e) {
            String message = e.getErrorCode() == 1062
                    ? "Category name already exists."
                    : (e.getErrorCode() == 1451
                            ? "Cannot delete category while menu items still use it."
                            : "Database error: " + e.getMessage());
            redirect(response, ctx, "err", message);
        }
    }

    private void redirect(HttpServletResponse response, String ctx, String param, String value)
            throws IOException {
        String encoded = URLEncoder.encode(value, StandardCharsets.UTF_8);
        response.sendRedirect(ctx + "/vendor/categories?" + param + "=" + encoded);
    }
}
