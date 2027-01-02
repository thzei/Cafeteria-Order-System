package com.cafeteria.vendor;

import jakarta.servlet.RequestDispatcher;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.io.OutputStream;
import java.sql.SQLException;

/**
 * Streams a menu item's BLOB image from MySQL, falling back to the shared placeholder SVG.
 * Publicly readable so customers and all downstream modules can display dish photos.
 */
@WebServlet("/vendor/menu-image")
public class MenuImageServlet extends HttpServlet {

    private final MenuItemDAO menuItemDAO = new MenuItemDAO();

    protected void processRequest(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String itemId = request.getParameter("itemId");
        if (itemId == null || itemId.isBlank()) {
            servePlaceholder(request, response);
            return;
        }

        try {
            MenuItemDAO.MenuImageData image = menuItemDAO.findImageByItemId(itemId.trim());
            if (image == null || image.getData() == null || image.getData().length == 0) {
                servePlaceholder(request, response);
                return;
            }
            String contentType = image.getContentType();
            if (contentType == null || contentType.isBlank()) {
                contentType = "image/jpeg";
            }
            response.setContentType(contentType);
            response.setHeader("Cache-Control", "no-cache");
            response.setContentLength(image.getData().length);
            try (OutputStream out = response.getOutputStream()) {
                out.write(image.getData());
            }
        } catch (SQLException e) {
            servePlaceholder(request, response);
        }
    }

    private void servePlaceholder(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.setContentType("image/svg+xml");
        response.setHeader("Cache-Control", "public, max-age=3600");
        RequestDispatcher dispatcher = request.getRequestDispatcher("/vendor/dish-placeholder.svg");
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
        return "MenuImageServlet";
    }
}
