package com.cafeteria.vendor;

import com.cafeteria.util.DBConnection;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

/**
 * JDBC DAO for reading {@code stock_logs} audit history.
 */
public class StockLogDAO {

    private static final String BASE_SELECT =
            "SELECT s.log_id, s.inventory_id, s.order_id, s.change_type, "
            + "s.quantity_changed, s.reason, s.created_at, m.item_name "
            + "FROM stock_logs s "
            + "JOIN inventory i ON s.inventory_id = i.inventory_id "
            + "JOIN menu_items m ON i.item_id = m.item_id ";

    public List<StockLog> findRecent(int limit) throws SQLException {
        int safeLimit = (limit <= 0 || limit > 500) ? 100 : limit;
        String sql = BASE_SELECT + "ORDER BY s.created_at DESC, s.log_id DESC LIMIT ?";
        List<StockLog> list = new ArrayList<>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setInt(1, safeLimit);
            try (ResultSet rs = stmt.executeQuery()) {
                while (rs.next()) {
                    list.add(mapRow(rs));
                }
            }
        }
        return list;
    }

    public List<StockLog> findRecentByVendorId(String vendorId, int limit) throws SQLException {
        int safeLimit = (limit <= 0 || limit > 500) ? 100 : limit;
        String sql = BASE_SELECT + "WHERE i.vendor_id = ? "
                + "ORDER BY s.created_at DESC, s.log_id DESC LIMIT ?";
        List<StockLog> list = new ArrayList<>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setString(1, vendorId);
            stmt.setInt(2, safeLimit);
            try (ResultSet rs = stmt.executeQuery()) {
                while (rs.next()) {
                    list.add(mapRow(rs));
                }
            }
        }
        return list;
    }

    public List<StockLog> findByInventoryIdAndVendor(String inventoryId, String vendorId)
            throws SQLException {
        String sql = BASE_SELECT + "WHERE s.inventory_id = ? AND i.vendor_id = ? "
                + "ORDER BY s.created_at DESC, s.log_id DESC";
        List<StockLog> list = new ArrayList<>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setString(1, inventoryId);
            stmt.setString(2, vendorId);
            try (ResultSet rs = stmt.executeQuery()) {
                while (rs.next()) {
                    list.add(mapRow(rs));
                }
            }
        }
        return list;
    }

    public List<StockLog> findByInventoryId(String inventoryId) throws SQLException {
        String sql = BASE_SELECT + "WHERE s.inventory_id = ? "
                + "ORDER BY s.created_at DESC, s.log_id DESC";
        List<StockLog> list = new ArrayList<>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setString(1, inventoryId);
            try (ResultSet rs = stmt.executeQuery()) {
                while (rs.next()) {
                    list.add(mapRow(rs));
                }
            }
        }
        return list;
    }

    private StockLog mapRow(ResultSet rs) throws SQLException {
        StockLog log = new StockLog();
        log.setLogId(rs.getString("log_id"));
        log.setInventoryId(rs.getString("inventory_id"));
        log.setOrderId(rs.getString("order_id"));
        log.setChangeType(rs.getString("change_type"));
        log.setQuantityChanged(rs.getInt("quantity_changed"));
        log.setReason(rs.getString("reason"));
        log.setCreatedAt(rs.getTimestamp("created_at"));
        log.setItemName(rs.getString("item_name"));
        return log;
    }
}
