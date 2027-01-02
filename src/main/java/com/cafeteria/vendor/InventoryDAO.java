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
 * JDBC DAO for the {@code inventory} table, including transactional stock
 * adjustments that write {@code stock_logs}, sync {@code menu_items.availability_status},
 * and create {@code low_stock_alerts}.
 */
public class InventoryDAO {

    private static final String BASE_SELECT =
            "SELECT i.inventory_id, i.item_id, i.vendor_id, i.current_stock, i.min_stock_level, "
            + "m.item_name, m.availability_status, v.vendor_name "
            + "FROM inventory i "
            + "JOIN menu_items m ON i.item_id = m.item_id "
            + "JOIN vendors v ON i.vendor_id = v.vendor_id ";

    public List<Inventory> findAll() throws SQLException {
        String sql = BASE_SELECT + "ORDER BY v.vendor_name ASC, m.item_name ASC";
        List<Inventory> list = new ArrayList<>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql);
             ResultSet rs = stmt.executeQuery()) {
            while (rs.next()) {
                list.add(mapRow(rs));
            }
        }
        return list;
    }

    public List<Inventory> findByVendorId(String vendorId) throws SQLException {
        String sql = BASE_SELECT + "WHERE i.vendor_id = ? ORDER BY m.item_name ASC";
        List<Inventory> list = new ArrayList<>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setString(1, vendorId);
            try (ResultSet rs = stmt.executeQuery()) {
                while (rs.next()) {
                    list.add(mapRow(rs));
                }
            }
        }
        return list;
    }

    public Inventory findByIdAndVendor(String inventoryId, String vendorId) throws SQLException {
        String sql = BASE_SELECT + "WHERE i.inventory_id = ? AND i.vendor_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setString(1, inventoryId);
            stmt.setString(2, vendorId);
            try (ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) {
                    return mapRow(rs);
                }
            }
        }
        return null;
    }

    public Inventory findById(String inventoryId) throws SQLException {
        String sql = BASE_SELECT + "WHERE i.inventory_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setString(1, inventoryId);
            try (ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) {
                    return mapRow(rs);
                }
            }
        }
        return null;
    }

    /** Public helper for Team Awliya's cart/order stock check. */
    public Inventory findByItemId(String itemId) throws SQLException {
        String sql = BASE_SELECT + "WHERE i.item_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setString(1, itemId);
            try (ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) {
                    return mapRow(rs);
                }
            }
        }
        return null;
    }

    /** Ensures a 1-to-1 inventory row exists when a new menu item is created. */
    public void ensureExists(String itemId, String vendorId, int initialStock, int minStockLevel)
            throws SQLException {
        String checkSql = "SELECT inventory_id FROM inventory WHERE item_id = ?";
        String insertSql = "INSERT INTO inventory "
                + "(inventory_id, item_id, vendor_id, current_stock, min_stock_level) "
                + "VALUES (?, ?, ?, ?, ?)";
        try (Connection conn = DBConnection.getConnection()) {
            try (PreparedStatement stmt = conn.prepareStatement(checkSql)) {
                stmt.setString(1, itemId);
                try (ResultSet rs = stmt.executeQuery()) {
                    if (rs.next()) {
                        return;
                    }
                }
            }
            try (PreparedStatement stmt = conn.prepareStatement(insertSql)) {
                stmt.setString(1, "INV-" + UUID.randomUUID().toString().substring(0, 8).toUpperCase());
                stmt.setString(2, itemId);
                stmt.setString(3, vendorId);
                stmt.setInt(4, Math.max(0, initialStock));
                stmt.setInt(5, Math.max(0, minStockLevel));
                stmt.executeUpdate();
            }
        }
    }

    public boolean updateMinStockLevel(String inventoryId, int minStockLevel) throws SQLException {
        if (minStockLevel < 0) {
            throw new IllegalArgumentException("Minimum stock level cannot be negative.");
        }
        String sql = "UPDATE inventory SET min_stock_level = ? WHERE inventory_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setInt(1, minStockLevel);
            stmt.setString(2, inventoryId);
            return stmt.executeUpdate() > 0;
        }
    }

    public boolean updateMinStockLevelByVendor(String inventoryId, String vendorId, int minStockLevel)
            throws SQLException {
        if (minStockLevel < 0) {
            throw new IllegalArgumentException("Minimum stock level cannot be negative.");
        }
        String sql = "UPDATE inventory SET min_stock_level = ? WHERE inventory_id = ? AND vendor_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setInt(1, minStockLevel);
            stmt.setString(2, inventoryId);
            stmt.setString(3, vendorId);
            return stmt.executeUpdate() > 0;
        }
    }

    /** Verifies stall ownership before applying an atomic stock adjustment. */
    public int adjustStockByVendor(String inventoryId, String vendorId, String orderId,
                                   String changeType, int quantityDelta, String reason)
            throws SQLException {
        if (findByIdAndVendor(inventoryId, vendorId) == null) {
            throw new IllegalArgumentException("Inventory item does not belong to your stall.");
        }
        return adjustStock(inventoryId, orderId, changeType, quantityDelta, reason);
    }

    /**
     * Convenience helper for Team Awliya (Order placement deduction).
     * {@code quantity} must be positive.
     */
    public int deductStockByItemId(String itemId, String orderId, int quantity, String reason)
            throws SQLException {
        if (quantity <= 0) {
            throw new IllegalArgumentException("Quantity to deduct must be greater than zero.");
        }
        Inventory inv = findByItemId(itemId);
        if (inv == null) {
            throw new IllegalArgumentException("No inventory record found for item: " + itemId);
        }
        return adjustStock(inv.getInventoryId(), orderId, "DEDUCT", -quantity, reason);
    }

    /**
     * Atomically updates stock, writes a {@code stock_logs} audit row,
     * syncs {@code menu_items.availability_status}, and inserts a
     * {@code low_stock_alerts} row if stock hits or drops below {@code min_stock_level}
     * (without creating duplicate ACTIVE alerts).
     *
     * @return the updated {@code current_stock} value
     */
    public int adjustStock(String inventoryId, String orderId, String changeType,
                           int quantityDelta, String reason) throws SQLException {
        String lockSql = "SELECT i.current_stock, i.min_stock_level, i.item_id, m.item_name "
                + "FROM inventory i JOIN menu_items m ON i.item_id = m.item_id "
                + "WHERE i.inventory_id = ? FOR UPDATE";
        String updateInvSql = "UPDATE inventory SET current_stock = ? WHERE inventory_id = ?";
        String insertLogSql = "INSERT INTO stock_logs "
                + "(log_id, inventory_id, order_id, change_type, quantity_changed, reason) "
                + "VALUES (?, ?, ?, ?, ?, ?)";
        String markSoldOutSql = "UPDATE menu_items SET availability_status = 'SOLD_OUT' WHERE item_id = ?";
        String markAvailableSql = "UPDATE menu_items SET availability_status = 'AVAILABLE' "
                + "WHERE item_id = ? AND availability_status = 'SOLD_OUT'";
        String countActiveAlertSql = "SELECT COUNT(*) FROM low_stock_alerts "
                + "WHERE inventory_id = ? AND status = 'ACTIVE'";
        String insertAlertSql = "INSERT INTO low_stock_alerts "
                + "(alert_id, inventory_id, alert_message, status) VALUES (?, ?, ?, 'ACTIVE')";

        try (Connection conn = DBConnection.getConnection()) {
            boolean previousAutoCommit = conn.getAutoCommit();
            conn.setAutoCommit(false);
            try {
                int currentStock;
                int minStockLevel;
                String itemId;
                String itemName;

                try (PreparedStatement stmt = conn.prepareStatement(lockSql)) {
                    stmt.setString(1, inventoryId);
                    try (ResultSet rs = stmt.executeQuery()) {
                        if (!rs.next()) {
                            throw new IllegalArgumentException("Inventory record not found: " + inventoryId);
                        }
                        currentStock = rs.getInt("current_stock");
                        minStockLevel = rs.getInt("min_stock_level");
                        itemId = rs.getString("item_id");
                        itemName = rs.getString("item_name");
                    }
                }

                int newStock = currentStock + quantityDelta;
                if (newStock < 0) {
                    throw new IllegalArgumentException(
                            "Insufficient stock for " + itemName + " (available: " + currentStock + ").");
                }

                try (PreparedStatement stmt = conn.prepareStatement(updateInvSql)) {
                    stmt.setInt(1, newStock);
                    stmt.setString(2, inventoryId);
                    stmt.executeUpdate();
                }

                try (PreparedStatement stmt = conn.prepareStatement(insertLogSql)) {
                    stmt.setString(1, "LOG-" + UUID.randomUUID().toString().substring(0, 8).toUpperCase());
                    stmt.setString(2, inventoryId);
                    if (orderId == null || orderId.isBlank()) {
                        stmt.setNull(3, Types.VARCHAR);
                    } else {
                        stmt.setString(3, orderId.trim());
                    }
                    stmt.setString(4, changeType == null || changeType.isBlank()
                            ? "ADJUST" : changeType.trim().toUpperCase());
                    stmt.setInt(5, quantityDelta);
                    if (reason == null || reason.isBlank()) {
                        stmt.setNull(6, Types.VARCHAR);
                    } else {
                        stmt.setString(6, reason.trim());
                    }
                    stmt.executeUpdate();
                }

                if (newStock == 0) {
                    try (PreparedStatement stmt = conn.prepareStatement(markSoldOutSql)) {
                        stmt.setString(1, itemId);
                        stmt.executeUpdate();
                    }
                } else {
                    try (PreparedStatement stmt = conn.prepareStatement(markAvailableSql)) {
                        stmt.setString(1, itemId);
                        stmt.executeUpdate();
                    }
                }

                if (newStock <= minStockLevel) {
                    int activeCount = 0;
                    try (PreparedStatement stmt = conn.prepareStatement(countActiveAlertSql)) {
                        stmt.setString(1, inventoryId);
                        try (ResultSet rs = stmt.executeQuery()) {
                            if (rs.next()) {
                                activeCount = rs.getInt(1);
                            }
                        }
                    }
                    if (activeCount == 0) {
                        String msg = "Low stock: " + itemName + " has " + newStock
                                + " left (min: " + minStockLevel + ").";
                        try (PreparedStatement stmt = conn.prepareStatement(insertAlertSql)) {
                            stmt.setString(1, "ALT-" + UUID.randomUUID().toString().substring(0, 8).toUpperCase());
                            stmt.setString(2, inventoryId);
                            stmt.setString(3, msg);
                            stmt.executeUpdate();
                        }
                    }
                }

                conn.commit();
                return newStock;
            } catch (SQLException | RuntimeException ex) {
                conn.rollback();
                throw ex;
            } finally {
                conn.setAutoCommit(previousAutoCommit);
            }
        }
    }

    private Inventory mapRow(ResultSet rs) throws SQLException {
        Inventory inv = new Inventory();
        inv.setInventoryId(rs.getString("inventory_id"));
        inv.setItemId(rs.getString("item_id"));
        inv.setVendorId(rs.getString("vendor_id"));
        inv.setCurrentStock(rs.getInt("current_stock"));
        inv.setMinStockLevel(rs.getInt("min_stock_level"));
        inv.setItemName(rs.getString("item_name"));
        inv.setVendorName(rs.getString("vendor_name"));
        inv.setAvailabilityStatus(rs.getString("availability_status"));
        return inv;
    }
}
