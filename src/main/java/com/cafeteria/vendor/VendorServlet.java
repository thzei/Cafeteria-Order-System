package com.cafeteria.vendor;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.sql.SQLException;

/**
 * Barebone CRUD &amp; Open/Close toggle controller for Vendors.
 * Assigned slice: Member 1 (Vendors &amp; Categories).
 */
@WebServlet("/vendor/vendors")
public class VendorServlet extends HttpServlet {

    private final VendorDAO vendorDAO = new VendorDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        try {
            request.setAttribute("vendors", vendorDAO.findAll());
            String editId = request.getParameter("editId");
            if (editId != null && !editId.isBlank()) {
                request.setAttribute("editVendor", vendorDAO.findById(editId.trim()));
            }
        } catch (SQLException e) {
            request.setAttribute("error", "Database error: " + e.getMessage());
        }
        request.getRequestDispatcher("/vendor/vendors.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        String action = request.getParameter("action");
        String ctx = request.getContextPath();

        // TODO (Member 1): Enforce VENDOR/owner role check once Team Edler finalizes login flow.
        try {
            if ("create".equals(action)) {
                String vendorName = request.getParameter("vendorName");
                if (vendorName == null || vendorName.isBlank()) {
                    redirect(response, ctx, "err", "Vendor name is required.");
                    return;
                }
                HttpSession session = request.getSession(false);
                String ownerId = (session != null && session.getAttribute("userId") != null)
                        ? session.getAttribute("userId").toString()
                        : null;
                boolean isOpen = "on".equals(request.getParameter("isOpen"))
                        || "1".equals(request.getParameter("isOpen"))
                        || "true".equalsIgnoreCase(request.getParameter("isOpen"));
                Vendor v = new Vendor(null, ownerId, vendorName.trim(), isOpen);
                vendorDAO.insert(v);
                redirect(response, ctx, "msg", "Vendor created: " + v.getVendorId());
            } else if ("update".equals(action)) {
                String vendorId = request.getParameter("vendorId");
                String vendorName = request.getParameter("vendorName");
                if (vendorId == null || vendorId.isBlank() || vendorName == null || vendorName.isBlank()) {
                    redirect(response, ctx, "err", "Vendor ID and name are required.");
                    return;
                }
                boolean isOpen = "on".equals(request.getParameter("isOpen"))
                        || "1".equals(request.getParameter("isOpen"))
                        || "true".equalsIgnoreCase(request.getParameter("isOpen"));
                Vendor v = new Vendor(vendorId.trim(), null, vendorName.trim(), isOpen);
                vendorDAO.update(v);
                redirect(response, ctx, "msg", "Vendor updated.");
            } else if ("toggle".equals(action)) {
                String vendorId = request.getParameter("vendorId");
                if (vendorId != null && !vendorId.isBlank()) {
                    vendorDAO.toggleOpen(vendorId.trim());
                    redirect(response, ctx, "msg", "Vendor status toggled.");
                } else {
                    redirect(response, ctx, "err", "Missing vendor ID.");
                }
            } else if ("delete".equals(action)) {
                String vendorId = request.getParameter("vendorId");
                if (vendorId != null && !vendorId.isBlank()) {
                    vendorDAO.delete(vendorId.trim());
                    redirect(response, ctx, "msg", "Vendor deleted.");
                } else {
                    redirect(response, ctx, "err", "Missing vendor ID.");
                }
            } else {
                redirect(response, ctx, "err", "Unknown action.");
            }
        } catch (SQLException e) {
            redirect(response, ctx, "err", "Database error: " + e.getMessage());
        }
    }

    private void redirect(HttpServletResponse response, String ctx, String param, String value)
            throws IOException {
        String encoded = URLEncoder.encode(value, StandardCharsets.UTF_8);
        response.sendRedirect(ctx + "/vendor/vendors?" + param + "=" + encoded);
    }
}
