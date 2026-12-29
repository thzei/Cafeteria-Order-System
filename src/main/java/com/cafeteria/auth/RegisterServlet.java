package com.cafeteria.auth;

import com.cafeteria.util.DBConnection;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.SQLException;
import java.util.UUID;

@WebServlet("/auth/register")
public class RegisterServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.getRequestDispatcher("/auth/register.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        String username = request.getParameter("username");
        String email = request.getParameter("email");
        String phoneNo = request.getParameter("phoneNo");
        String roleParam = request.getParameter("role");
        String password = request.getParameter("password");

        if (username == null || username.isBlank()
                || email == null || email.isBlank()
                || password == null || password.isBlank()) {
            request.setAttribute("error", "Username, email, and password are required.");
            request.getRequestDispatcher("/auth/register.jsp").forward(request, response);
            return;
        }

        // Allow only CUSTOMER or VENDOR self-registration; default to CUSTOMER.
        String role = "VENDOR".equalsIgnoreCase(roleParam) ? "VENDOR" : "CUSTOMER";
        String userId = "U-" + UUID.randomUUID().toString().substring(0, 8).toUpperCase();
        String trimmedPhone = (phoneNo == null || phoneNo.isBlank()) ? null : phoneNo.trim();

        String sql = "INSERT INTO users (user_id, username, email, phone_no, password, role) VALUES (?, ?, ?, ?, ?, ?)";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setString(1, userId);
            stmt.setString(2, username.trim());
            stmt.setString(3, email.trim());
            stmt.setString(4, trimmedPhone);
            stmt.setString(5, password); // TODO (Team Edler): hash password before final submission
            stmt.setString(6, role);

            int rows = stmt.executeUpdate();
            if (rows > 0) {
                response.sendRedirect(request.getContextPath() + "/auth/login.jsp?registered=true");
            } else {
                request.setAttribute("error", "Registration failed. Please try again.");
                request.getRequestDispatcher("/auth/register.jsp").forward(request, response);
            }
        } catch (SQLException e) {
            request.setAttribute("error", "Database error: " + e.getMessage());
            request.getRequestDispatcher("/auth/register.jsp").forward(request, response);
        }
    }
}
