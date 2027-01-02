package com.cafeteria.vendor;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.sql.SQLException;

/**
 * Shared guard ensuring every Vendor Portal page is accessed only by a signed-in
 * VENDOR account and scoped strictly to that vendor's own stall.
 */
final class VendorSessionHelper {

    private VendorSessionHelper() {
    }

    static String requireVendorUserId(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        String ctx = request.getContextPath();
        HttpSession session = request.getSession(false);

        if (session == null || session.getAttribute("userId") == null) {
            String msg = URLEncoder.encode(
                    "Please sign in with a vendor account to open your shop.",
                    StandardCharsets.UTF_8);
            response.sendRedirect(ctx + "/auth/login.jsp?err=" + msg);
            return null;
        }

        Object roleObj = session.getAttribute("role");
        String role = roleObj == null ? "" : roleObj.toString();
        if (!"VENDOR".equalsIgnoreCase(role)) {
            response.sendRedirect(ctx + "/index.jsp");
            return null;
        }

        return session.getAttribute("userId").toString();
    }

    static Vendor requireOwnedVendor(HttpServletRequest request, HttpServletResponse response,
                                     VendorDAO vendorDAO) throws IOException, SQLException {
        String userId = requireVendorUserId(request, response);
        if (userId == null) {
            return null;
        }

        Vendor myVendor = vendorDAO.findByOwnerId(userId);
        if (myVendor == null) {
            response.sendRedirect(request.getContextPath() + "/vendor/dashboard");
            return null;
        }

        request.setAttribute("myVendor", myVendor);
        return myVendor;
    }
}
