package com.cafeteria.vendor;

import com.cafeteria.util.DBConnection;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Types;
import java.util.ArrayList;
import java.util.List;
import java.util.UUID;

/**
 * JDBC DAO for the {@code categories} table.
 * Supports shared cafeteria categories ({@code vendor_id IS NULL}) and custom
 * per-stall categories ({@code vendor_id = ?}).
 */
public class CategoryDAO {

    /** Cross-team helper listing all categories (shared first, then custom). */
    public List<Category> findAll() throws SQLException {
        String sql = "SELECT category_id, vendor_id, category_name "
                + "FROM categories ORDER BY (vendor_id IS NOT NULL) ASC, category_name ASC";
        List<Category> list = new ArrayList<>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql);
             ResultSet rs = stmt.executeQuery()) {
            while (rs.next()) {
                list.add(new Category(
                        rs.getString("category_id"),
                        rs.getString("vendor_id"),
                        rs.getString("category_name")));
            }
        }
        return list;
    }

    /**
     * Lists shared cafeteria categories plus this stall's own custom categories,
     * with {@code itemCount} scoped strictly to this stall's menu items.
     */
    public List<Category> findAvailableForVendor(String vendorId) throws SQLException {
        String sql = "SELECT c.category_id, c.vendor_id, c.category_name, "
                + "COUNT(m.item_id) AS item_count "
                + "FROM categories c "
                + "LEFT JOIN menu_items m ON m.category_id = c.category_id AND m.vendor_id = ? "
                + "WHERE c.vendor_id IS NULL OR c.vendor_id = ? "
                + "GROUP BY c.category_id, c.vendor_id, c.category_name "
                + "ORDER BY (c.vendor_id IS NOT NULL) ASC, c.category_name ASC";
        List<Category> list = new ArrayList<>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setString(1, vendorId);
            stmt.setString(2, vendorId);
            try (ResultSet rs = stmt.executeQuery()) {
                while (rs.next()) {
                    Category c = new Category(
                            rs.getString("category_id"),
                            rs.getString("vendor_id"),
                            rs.getString("category_name"));
                    c.setItemCount(rs.getInt("item_count"));
                    list.add(c);
                }
            }
        }
        return list;
    }

    public Category findById(String categoryId) throws SQLException {
        String sql = "SELECT category_id, vendor_id, category_name FROM categories WHERE category_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setString(1, categoryId);
            try (ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) {
                    return new Category(
                            rs.getString("category_id"),
                            rs.getString("vendor_id"),
                            rs.getString("category_name"));
                }
            }
        }
        return null;
    }

    /** Returns a custom category owned by {@code vendorId}; returns null for shared or other stalls. */
    public Category findByIdAndVendor(String categoryId, String vendorId) throws SQLException {
        String sql = "SELECT category_id, vendor_id, category_name "
                + "FROM categories WHERE category_id = ? AND vendor_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setString(1, categoryId);
            stmt.setString(2, vendorId);
            try (ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) {
                    return new Category(
                            rs.getString("category_id"),
                            rs.getString("vendor_id"),
                            rs.getString("category_name"));
                }
            }
        }
        return null;
    }

    /** Checks if a category is either shared or owned by this vendor (safe for menu assignment). */
    public boolean isUsableByVendor(String categoryId, String vendorId) throws SQLException {
        String sql = "SELECT COUNT(*) FROM categories "
                + "WHERE category_id = ? AND (vendor_id IS NULL OR vendor_id = ?)";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setString(1, categoryId);
            stmt.setString(2, vendorId);
            try (ResultSet rs = stmt.executeQuery()) {
                return rs.next() && rs.getInt(1) > 0;
            }
        }
    }

    /** Prevents duplicate names against both shared categories and this stall's custom categories. */
    public boolean existsNameForVendor(String vendorId, String categoryName, String excludeCategoryId)
            throws SQLException {
        boolean hasExclude = excludeCategoryId != null && !excludeCategoryId.isBlank();
        String sql = "SELECT COUNT(*) FROM categories "
                + "WHERE LOWER(category_name) = LOWER(?) AND (vendor_id IS NULL OR vendor_id = ?)"
                + (hasExclude ? " AND category_id <> ?" : "");
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setString(1, categoryName.trim());
            stmt.setString(2, vendorId);
            if (hasExclude) {
                stmt.setString(3, excludeCategoryId.trim());
            }
            try (ResultSet rs = stmt.executeQuery()) {
                return rs.next() && rs.getInt(1) > 0;
            }
        }
    }

    public Category insert(Category category) throws SQLException {
        if (category.getCategoryId() == null || category.getCategoryId().isBlank()) {
            category.setCategoryId("CAT-" + UUID.randomUUID().toString().substring(0, 8).toUpperCase());
        }
        String sql = "INSERT INTO categories (category_id, vendor_id, category_name) VALUES (?, ?, ?)";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setString(1, category.getCategoryId());
            if (category.isShared()) {
                stmt.setNull(2, Types.VARCHAR);
            } else {
                stmt.setString(2, category.getVendorId().trim());
            }
            stmt.setString(3, category.getCategoryName().trim());
            stmt.executeUpdate();
        }
        return category;
    }

    public boolean update(Category category) throws SQLException {
        String sql = "UPDATE categories SET category_name = ? WHERE category_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setString(1, category.getCategoryName().trim());
            stmt.setString(2, category.getCategoryId());
            return stmt.executeUpdate() > 0;
        }
    }

    public boolean updateByVendor(Category category, String vendorId) throws SQLException {
        String sql = "UPDATE categories SET category_name = ? WHERE category_id = ? AND vendor_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setString(1, category.getCategoryName().trim());
            stmt.setString(2, category.getCategoryId());
            stmt.setString(3, vendorId);
            return stmt.executeUpdate() > 0;
        }
    }

    public boolean delete(String categoryId) throws SQLException {
        String sql = "DELETE FROM categories WHERE category_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setString(1, categoryId);
            return stmt.executeUpdate() > 0;
        }
    }

    public boolean deleteByVendor(String categoryId, String vendorId) throws SQLException {
        String sql = "DELETE FROM categories WHERE category_id = ? AND vendor_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setString(1, categoryId);
            stmt.setString(2, vendorId);
            return stmt.executeUpdate() > 0;
        }
    }
}
