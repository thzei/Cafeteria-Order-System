package com.cafeteria.vendor;

import com.cafeteria.util.DBConnection;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;
import java.util.UUID;

/**
 * JDBC DAO for the {@code categories} table.
 * Assigned slice: Member 1 (Vendors &amp; Categories).
 */
public class CategoryDAO {

    public List<Category> findAll() throws SQLException {
        String sql = "SELECT category_id, category_name FROM categories ORDER BY category_name ASC";
        List<Category> list = new ArrayList<>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                list.add(new Category(rs.getString("category_id"), rs.getString("category_name")));
            }
        }
        return list;
    }

    public Category findById(String categoryId) throws SQLException {
        String sql = "SELECT category_id, category_name FROM categories WHERE category_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, categoryId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return new Category(rs.getString("category_id"), rs.getString("category_name"));
                }
            }
        }
        return null;
    }

    public Category insert(Category category) throws SQLException {
        if (category.getCategoryId() == null || category.getCategoryId().isBlank()) {
            category.setCategoryId("CAT-" + UUID.randomUUID().toString().substring(0, 8).toUpperCase());
        }
        String sql = "INSERT INTO categories (category_id, category_name) VALUES (?, ?)";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, category.getCategoryId());
            ps.setString(2, category.getCategoryName().trim());
            ps.executeUpdate();
        }
        return category;
    }

    public boolean update(Category category) throws SQLException {
        String sql = "UPDATE categories SET category_name = ? WHERE category_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, category.getCategoryName().trim());
            ps.setString(2, category.getCategoryId());
            return ps.executeUpdate() > 0;
        }
    }

    public boolean delete(String categoryId) throws SQLException {
        String sql = "DELETE FROM categories WHERE category_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, categoryId);
            return ps.executeUpdate() > 0;
        }
    }
}
