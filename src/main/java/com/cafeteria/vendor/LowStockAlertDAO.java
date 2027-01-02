package com.cafeteria.vendor;

import com.cafeteria.util.DBConnection;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

/**
 * JDBC DAO for reading and resolving {@code low_stock_alerts}.
 */
public class LowStockAlertDAO {

    private static final String BASE_SELECT =
            "SELECT a.alert_id, a.inventory_id, a.alert_message, a.status, "
            + "a.created_at, a.resolved_at, m.item_name, i.current_stock, i.min_stock_level "
            + "FROM low_stock_alerts a "
            + "JOIN inventory i ON a.inventory_id = i.inventory_id "
            + "JOIN menu_items m ON i.item_id = m.item_id ";

    public List<LowStockAlert> findAll(String statusFilter) throws SQLException {
        String normalized = (statusFilter == null) ? "" : statusFilter.trim().toUpperCase();
        boolean filterByStatus = "ACTIVE".equals(normalized) || "RESOLVED".equals(normalized);

        String sql = BASE_SELECT
                + (filterByStatus ? "WHERE a.status = ? " : "")
                + "ORDER BY (a.status = 'ACTIVE') DESC, a.created_at DESC";

        List<LowStockAlert> list = new ArrayList<>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            if (filterByStatus) {
                stmt.setString(1, normalized);
            }
            try (ResultSet rs = stmt.executeQuery()) {
                while (rs.next()) {
                    list.add(mapRow(rs));
                }
            }
        }
        return list;
    }

    public List<LowStockAlert> findByVendorId(String vendorId, String statusFilter)
            throws SQLException {
        String normalized = (statusFilter == null) ? "" : statusFilter.trim().toUpperCase();
        boolean filterByStatus = "ACTIVE".equals(normalized) || "RESOLVED".equals(normalized);

        String sql = BASE_SELECT
                + "WHERE i.vendor_id = ? "
                + (filterByStatus ? "AND a.status = ? " : "")
                + "ORDER BY (a.status = 'ACTIVE') DESC, a.created_at DESC";

        List<LowStockAlert> list = new ArrayList<>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setString(1, vendorId);
            if (filterByStatus) {
                stmt.setString(2, normalized);
            }
            try (ResultSet rs = stmt.executeQuery()) {
                while (rs.next()) {
                    list.add(mapRow(rs));
                }
            }
        }
        return list;
    }

    public int countActiveByVendorId(String vendorId) throws SQLException {
        String sql = "SELECT COUNT(*) FROM low_stock_alerts a "
                + "JOIN inventory i ON a.inventory_id = i.inventory_id "
                + "WHERE i.vendor_id = ? AND a.status = 'ACTIVE'";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setString(1, vendorId);
            try (ResultSet rs = stmt.executeQuery()) {
                return rs.next() ? rs.getInt(1) : 0;
            }
        }
    }

    public boolean resolveAlertByVendor(String alertId, String vendorId) throws SQLException {
        String sql = "UPDATE low_stock_alerts a "
                + "JOIN inventory i ON a.inventory_id = i.inventory_id "
                + "SET a.status = 'RESOLVED', a.resolved_at = NOW() "
                + "WHERE a.alert_id = ? AND i.vendor_id = ? AND a.status = 'ACTIVE'";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setString(1, alertId);
            stmt.setString(2, vendorId);
            return stmt.executeUpdate() > 0;
        }
    }

    public int countActive() throws SQLException {
        String sql = "SELECT COUNT(*) FROM low_stock_alerts WHERE status = 'ACTIVE'";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql);
             ResultSet rs = stmt.executeQuery()) {
            return rs.next() ? rs.getInt(1) : 0;
        }
    }

    public boolean resolveAlert(String alertId) throws SQLException {
        String sql = "UPDATE low_stock_alerts SET status = 'RESOLVED', resolved_at = NOW() "
                + "WHERE alert_id = ? AND status = 'ACTIVE'";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setString(1, alertId);
            return stmt.executeUpdate() > 0;
        }
    }

    private LowStockAlert mapRow(ResultSet rs) throws SQLException {
        LowStockAlert a = new LowStockAlert();
        a.setAlertId(rs.getString("alert_id"));
        a.setInventoryId(rs.getString("inventory_id"));
        a.setAlertMessage(rs.getString("alert_message"));
        a.setStatus(rs.getString("status"));
        a.setCreatedAt(rs.getTimestamp("created_at"));
        a.setResolvedAt(rs.getTimestamp("resolved_at"));
        a.setItemName(rs.getString("item_name"));
        a.setCurrentStock(rs.getInt("current_stock"));
        a.setMinStockLevel(rs.getInt("min_stock_level"));
        return a;
    }
}
