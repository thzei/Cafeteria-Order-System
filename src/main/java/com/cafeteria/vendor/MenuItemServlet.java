package com.cafeteria.vendor;

import jakarta.servlet.RequestDispatcher;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.MultipartConfig;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.Part;
import java.awt.image.BufferedImage;
import java.io.ByteArrayInputStream;
import java.io.IOException;
import java.io.InputStream;
import java.math.BigDecimal;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.sql.SQLException;
import java.util.Set;
import javax.imageio.ImageIO;

/**
 * CRUD, filtering, availability toggle &amp; dish image upload controller for the signed-in vendor.
 */
@WebServlet("/vendor/menu")
@MultipartConfig(maxFileSize = 2 * 1024 * 1024, maxRequestSize = 5 * 1024 * 1024)
public class MenuItemServlet extends HttpServlet {

    private static final long MAX_IMAGE_BYTES = 2 * 1024 * 1024;
    private static final int MIN_IMAGE_WIDTH = 200;
    private static final int MIN_IMAGE_HEIGHT = 200;
    private static final int MAX_IMAGE_WIDTH = 1200;
    private static final int MAX_IMAGE_HEIGHT = 1200;
    private static final Set<String> ALLOWED_IMAGE_TYPES = Set.of(
            "image/jpeg", "image/jpg", "image/png", "image/gif"
    );

    private final MenuItemDAO menuItemDAO = new MenuItemDAO();
    private final VendorDAO vendorDAO = new VendorDAO();
    private final CategoryDAO categoryDAO = new CategoryDAO();
    private final InventoryDAO inventoryDAO = new InventoryDAO();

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
            request.getRequestDispatcher("/vendor/menu.jsp").forward(request, response);
            return;
        }

        String vendorId = myVendor.getVendorId();
        String ctx = request.getContextPath();
        String returnTo = request.getParameter("returnTo");
        String targetPath = "dashboard".equals(returnTo) ? "/vendor/dashboard" : "/vendor/menu";

        if ("POST".equalsIgnoreCase(request.getMethod())) {
            String action;
            try {
                action = request.getParameter("action");
            } catch (IllegalStateException e) {
                redirect(response, ctx, targetPath, "err", "Image file must be 2 MB or smaller.");
                return;
            }

            try {
                if ("create".equals(action)) {
                    String categoryId = request.getParameter("categoryId");
                    String itemName = request.getParameter("itemName");
                    String priceStr = request.getParameter("price");
                    String description = request.getParameter("description");
                    String status = request.getParameter("availabilityStatus");

                    if (isBlank(categoryId) || isBlank(itemName) || isBlank(priceStr)) {
                        redirect(response, ctx, targetPath, "err", "Category, item name, and price are required.");
                        return;
                    }
                    if (!categoryDAO.isUsableByVendor(categoryId.trim(), vendorId)) {
                        redirect(response, ctx, targetPath, "err", "Selected category is not available for your stall.");
                        return;
                    }
                    BigDecimal price = new BigDecimal(priceStr.trim());
                    if (price.compareTo(BigDecimal.ZERO) < 0) {
                        redirect(response, ctx, targetPath, "err", "Price cannot be negative.");
                        return;
                    }

                    MenuItemDAO.MenuImageData uploadedImage = readUploadedImage(request);
                    MenuItem item = new MenuItem(null, vendorId, categoryId.trim(),
                            itemName.trim(), price, description, status);
                    menuItemDAO.insert(item);
                    inventoryDAO.ensureExists(item.getItemId(), vendorId, 10, 5);
                    if (uploadedImage != null) {
                        menuItemDAO.updateImageByVendor(item.getItemId(), vendorId,
                                uploadedImage.getData(), uploadedImage.getContentType());
                    }
                    redirect(response, ctx, targetPath, "msg", "Added \"" + item.getItemName() + "\" to your menu.");
                } else if ("update".equals(action)) {
                    String itemId = request.getParameter("itemId");
                    String categoryId = request.getParameter("categoryId");
                    String itemName = request.getParameter("itemName");
                    String priceStr = request.getParameter("price");
                    String description = request.getParameter("description");
                    String status = request.getParameter("availabilityStatus");
                    boolean removeImage = "1".equals(request.getParameter("removeImage"));

                    if (isBlank(itemId) || isBlank(categoryId) || isBlank(itemName) || isBlank(priceStr)) {
                        redirect(response, ctx, targetPath, "err", "All required menu item fields must be filled.");
                        return;
                    }
                    if (!categoryDAO.isUsableByVendor(categoryId.trim(), vendorId)) {
                        redirect(response, ctx, targetPath, "err", "Selected category is not available for your stall.");
                        return;
                    }
                    BigDecimal price = new BigDecimal(priceStr.trim());
                    if (price.compareTo(BigDecimal.ZERO) < 0) {
                        redirect(response, ctx, targetPath, "err", "Price cannot be negative.");
                        return;
                    }

                    MenuItemDAO.MenuImageData uploadedImage = readUploadedImage(request);
                    MenuItem item = new MenuItem(itemId.trim(), vendorId, categoryId.trim(),
                            itemName.trim(), price, description, status);
                    boolean updated = menuItemDAO.updateByVendor(item, vendorId);
                    if (updated) {
                        if (uploadedImage != null) {
                            menuItemDAO.updateImageByVendor(item.getItemId(), vendorId,
                                    uploadedImage.getData(), uploadedImage.getContentType());
                        } else if (removeImage) {
                            menuItemDAO.updateImageByVendor(item.getItemId(), vendorId, null, null);
                        }
                        redirect(response, ctx, targetPath, "msg", "Menu item updated.");
                    } else {
                        redirect(response, ctx, targetPath, "err", "Menu item not found in your stall.");
                    }
                } else if ("toggleAvailability".equals(action)) {
                    String itemId = request.getParameter("itemId");
                    String currentStatus = request.getParameter("currentStatus");
                    if (isBlank(itemId)) {
                        redirect(response, ctx, targetPath, "err", "Missing item ID.");
                        return;
                    }
                    String nextStatus = "AVAILABLE".equalsIgnoreCase(currentStatus) ? "SOLD_OUT" : "AVAILABLE";
                    boolean updated = menuItemDAO.updateAvailabilityByVendor(itemId.trim(), vendorId, nextStatus);
                    if (updated) {
                        String label = "AVAILABLE".equals(nextStatus) ? "Available" : "Sold Out";
                        redirect(response, ctx, targetPath, "msg", "Item marked as " + label + ".");
                    } else {
                        redirect(response, ctx, targetPath, "err", "Menu item not found in your stall.");
                    }
                } else if ("delete".equals(action)) {
                    String itemId = request.getParameter("itemId");
                    if (!isBlank(itemId)) {
                        boolean deleted = menuItemDAO.deleteByVendor(itemId.trim(), vendorId);
                        redirect(response, ctx, targetPath,
                                deleted ? "msg" : "err",
                                deleted ? "Menu item removed." : "Menu item not found in your stall.");
                    } else {
                        redirect(response, ctx, targetPath, "err", "Missing item ID.");
                    }
                } else {
                    redirect(response, ctx, targetPath, "err", "Unknown action.");
                }
            } catch (NumberFormatException e) {
                redirect(response, ctx, targetPath, "err", "Invalid price format.");
            } catch (IllegalArgumentException | IllegalStateException e) {
                redirect(response, ctx, targetPath, "err", e.getMessage());
            } catch (SQLException e) {
                redirect(response, ctx, targetPath, "err", "Database error: " + e.getMessage());
            }
            return;
        }

        String categoryFilter = request.getParameter("categoryId");
        String statusFilter = request.getParameter("status");

        try {
            request.setAttribute("categories", categoryDAO.findAvailableForVendor(vendorId));
            request.setAttribute("menuItems", menuItemDAO.findFiltered(vendorId, categoryFilter, statusFilter));
            request.setAttribute("filterCategoryId", categoryFilter == null ? "" : categoryFilter);
            request.setAttribute("filterStatus", statusFilter == null ? "" : statusFilter);

            String editId = request.getParameter("editId");
            if (editId != null && !editId.isBlank()) {
                request.setAttribute("editItem", menuItemDAO.findByIdAndVendor(editId.trim(), vendorId));
            }
        } catch (SQLException e) {
            request.setAttribute("error", "Database error: " + e.getMessage());
        }
        RequestDispatcher dispatcher = request.getRequestDispatcher("/vendor/menu.jsp");
        dispatcher.forward(request, response);
    }

    private MenuItemDAO.MenuImageData readUploadedImage(HttpServletRequest request)
            throws IOException, ServletException {
        String reqType = request.getContentType();
        if (reqType == null || !reqType.toLowerCase().startsWith("multipart/")) {
            return null;
        }
        Part part;
        try {
            part = request.getPart("imageFile");
        } catch (IllegalStateException e) {
            throw new IllegalArgumentException("Image file must be 2 MB or smaller.");
        }
        if (part == null || part.getSize() == 0) {
            return null;
        }
        if (part.getSize() > MAX_IMAGE_BYTES) {
            throw new IllegalArgumentException("Image file must be 2 MB or smaller.");
        }
        String contentType = part.getContentType();
        String normalized = contentType == null ? "" : contentType.toLowerCase().trim();
        if (!ALLOWED_IMAGE_TYPES.contains(normalized)) {
            throw new IllegalArgumentException("Please upload a JPG, PNG, or GIF image.");
        }
        if ("image/jpg".equals(normalized)) {
            normalized = "image/jpeg";
        }
        byte[] data;
        try (InputStream in = part.getInputStream()) {
            data = in.readAllBytes();
        }
        BufferedImage img = ImageIO.read(new ByteArrayInputStream(data));
        if (img == null) {
            throw new IllegalArgumentException("Uploaded file is not a valid JPG, PNG, or GIF image.");
        }
        int width = img.getWidth();
        int height = img.getHeight();
        if (width < MIN_IMAGE_WIDTH || height < MIN_IMAGE_HEIGHT
                || width > MAX_IMAGE_WIDTH || height > MAX_IMAGE_HEIGHT) {
            throw new IllegalArgumentException(
                    "Image dimensions must be between "
                    + MIN_IMAGE_WIDTH + "x" + MIN_IMAGE_HEIGHT + " and "
                    + MAX_IMAGE_WIDTH + "x" + MAX_IMAGE_HEIGHT + " px "
                    + "(uploaded: " + width + "x" + height + " px).");
        }
        return new MenuItemDAO.MenuImageData(data, normalized);
    }

    private boolean isBlank(String value) {
        return value == null || value.isBlank();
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
        return "MenuItemServlet";
    }
}
