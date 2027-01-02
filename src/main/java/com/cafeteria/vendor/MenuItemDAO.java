package com.cafeteria.vendor;

import com.cafeteria.util.DBConnection;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Types;
import java.util.ArrayList;
import java.util.List;
import java.util.Set;
import java.util.UUID;

/**
 * JDBC DAO for the {@code menu_items} table.
 */
public class MenuItemDAO {

    private static final Set<String> ALLOWED_STATUSES = Set.of("AVAILABLE", "SOLD_OUT", "HIDDEN");

    private static final String BASE_SELECT =
            "SELECT m.item_id, m.vendor_id, m.category_id, m.item_name, m.price, "
            + "m.description, m.availability_status, (m.image_data IS NOT NULL) AS has_image, "
            + "v.vendor_name, c.category_name "
            + "FROM menu_items m "
            + "JOIN vendors v ON m.vendor_id = v.vendor_id "
            + "JOIN categories c ON m.category_id = c.category_id ";

    public List<MenuItem> findAll() throws SQLException {
        return findFiltered(null, null, null);
    }

    /** Browse/filter helper also reusable by Awliya, Mirzan, and Afif. */
    public List<MenuItem> findFiltered(String vendorId, String categoryId, String status)
            throws SQLException {
        StringBuilder sql = new StringBuilder(BASE_SELECT).append("WHERE 1=1");
        List<String> params = new ArrayList<>();

        if (vendorId != null && !vendorId.isBlank()) {
            sql.append(" AND m.vendor_id = ?");
            params.add(vendorId.trim());
        }
        if (categoryId != null && !categoryId.isBlank()) {
            sql.append(" AND m.category_id = ?");
            params.add(categoryId.trim());
        }
        if (status != null && !status.isBlank()) {
            sql.append(" AND m.availability_status = ?");
            params.add(status.trim().toUpperCase());
        }
        sql.append(" ORDER BY v.vendor_name ASC, c.category_name ASC, m.item_name ASC");

        List<MenuItem> list = new ArrayList<>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql.toString())) {
            for (int i = 0; i < params.size(); i++) {
                stmt.setString(i + 1, params.get(i));
            }
            try (ResultSet rs = stmt.executeQuery()) {
                while (rs.next()) {
                    list.add(mapRow(rs));
                }
            }
        }
        return list;
    }

    public MenuItem findById(String itemId) throws SQLException {
        String sql = BASE_SELECT + "WHERE m.item_id = ?";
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

    public MenuItem findByIdAndVendor(String itemId, String vendorId) throws SQLException {
        String sql = BASE_SELECT + "WHERE m.item_id = ? AND m.vendor_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setString(1, itemId);
            stmt.setString(2, vendorId);
            try (ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) {
                    return mapRow(rs);
                }
            }
        }
        return null;
    }

    public MenuItem insert(MenuItem item) throws SQLException {
        if (item.getItemId() == null || item.getItemId().isBlank()) {
            item.setItemId("ITM-" + UUID.randomUUID().toString().substring(0, 8).toUpperCase());
        }
        String status = normalizeStatus(item.getAvailabilityStatus());
        item.setAvailabilityStatus(status);

        String sql = "INSERT INTO menu_items "
                + "(item_id, vendor_id, category_id, item_name, price, description, availability_status) "
                + "VALUES (?, ?, ?, ?, ?, ?, ?)";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setString(1, item.getItemId());
            stmt.setString(2, item.getVendorId().trim());
            stmt.setString(3, item.getCategoryId().trim());
            stmt.setString(4, item.getItemName().trim());
            stmt.setBigDecimal(5, item.getPrice());
            if (item.getDescription() == null || item.getDescription().isBlank()) {
                stmt.setNull(6, Types.VARCHAR);
            } else {
                stmt.setString(6, item.getDescription().trim());
            }
            stmt.setString(7, status);
            stmt.executeUpdate();
        }
        return item;
    }

    public boolean update(MenuItem item) throws SQLException {
        String status = normalizeStatus(item.getAvailabilityStatus());
        String sql = "UPDATE menu_items SET vendor_id = ?, category_id = ?, item_name = ?, "
                + "price = ?, description = ?, availability_status = ? WHERE item_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setString(1, item.getVendorId().trim());
            stmt.setString(2, item.getCategoryId().trim());
            stmt.setString(3, item.getItemName().trim());
            stmt.setBigDecimal(4, item.getPrice());
            if (item.getDescription() == null || item.getDescription().isBlank()) {
                stmt.setNull(5, Types.VARCHAR);
            } else {
                stmt.setString(5, item.getDescription().trim());
            }
            stmt.setString(6, status);
            stmt.setString(7, item.getItemId());
            return stmt.executeUpdate() > 0;
        }
    }

    public boolean updateByVendor(MenuItem item, String vendorId) throws SQLException {
        String status = normalizeStatus(item.getAvailabilityStatus());
        String sql = "UPDATE menu_items SET category_id = ?, item_name = ?, "
                + "price = ?, description = ?, availability_status = ? "
                + "WHERE item_id = ? AND vendor_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setString(1, item.getCategoryId().trim());
            stmt.setString(2, item.getItemName().trim());
            stmt.setBigDecimal(3, item.getPrice());
            if (item.getDescription() == null || item.getDescription().isBlank()) {
                stmt.setNull(4, Types.VARCHAR);
            } else {
                stmt.setString(4, item.getDescription().trim());
            }
            stmt.setString(5, status);
            stmt.setString(6, item.getItemId());
            stmt.setString(7, vendorId);
            return stmt.executeUpdate() > 0;
        }
    }

    public boolean updateAvailability(String itemId, String status) throws SQLException {
        String normalized = status == null ? "" : status.trim().toUpperCase();
        if (!ALLOWED_STATUSES.contains(normalized)) {
            throw new IllegalArgumentException("Invalid availability status: " + status);
        }
        String sql = "UPDATE menu_items SET availability_status = ? WHERE item_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setString(1, normalized);
            stmt.setString(2, itemId);
            return stmt.executeUpdate() > 0;
        }
    }

    public boolean updateAvailabilityByVendor(String itemId, String vendorId, String status)
            throws SQLException {
        String normalized = status == null ? "" : status.trim().toUpperCase();
        if (!ALLOWED_STATUSES.contains(normalized)) {
            throw new IllegalArgumentException("Invalid availability status: " + status);
        }
        String sql = "UPDATE menu_items SET availability_status = ? WHERE item_id = ? AND vendor_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setString(1, normalized);
            stmt.setString(2, itemId);
            stmt.setString(3, vendorId);
            return stmt.executeUpdate() > 0;
        }
    }

    public static final class MenuImageData {
        private final byte[] data;
        private final String contentType;

        public MenuImageData(byte[] data, String contentType) {
            this.data = data;
            this.contentType = contentType;
        }

        public byte[] getData() {
            return data;
        }

        public String getContentType() {
            return contentType;
        }
    }

    /** Returns raw image bytes and MIME type for a menu item, or null if using placeholder. */
    public MenuImageData findImageByItemId(String itemId) throws SQLException {
        String sql = "SELECT image_data, image_type FROM menu_items WHERE item_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setString(1, itemId);
            try (ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) {
                    byte[] data = rs.getBytes("image_data");
                    String contentType = rs.getString("image_type");
                    if (data != null && data.length > 0) {
                        return new MenuImageData(data, contentType);
                    }
                }
            }
        }
        return null;
    }

    /** Uploads (or clears when imageData is null) a dish photo owned by the given vendor. */
    public boolean updateImageByVendor(String itemId, String vendorId, byte[] imageData, String imageType)
            throws SQLException {
        String sql = "UPDATE menu_items SET image_data = ?, image_type = ? "
                + "WHERE item_id = ? AND vendor_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            if (imageData == null || imageData.length == 0) {
                stmt.setNull(1, Types.LONGVARBINARY);
                stmt.setNull(2, Types.VARCHAR);
            } else {
                stmt.setBytes(1, imageData);
                stmt.setString(2, imageType);
            }
            stmt.setString(3, itemId);
            stmt.setString(4, vendorId);
            return stmt.executeUpdate() > 0;
        }
    }

    public boolean delete(String itemId) throws SQLException {
        String sql = "DELETE FROM menu_items WHERE item_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setString(1, itemId);
            return stmt.executeUpdate() > 0;
        }
    }

    public boolean deleteByVendor(String itemId, String vendorId) throws SQLException {
        String sql = "DELETE FROM menu_items WHERE item_id = ? AND vendor_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setString(1, itemId);
            stmt.setString(2, vendorId);
            return stmt.executeUpdate() > 0;
        }
    }

    private String normalizeStatus(String status) {
        if (status == null || status.isBlank()) {
            return "AVAILABLE";
        }
        String upper = status.trim().toUpperCase();
        return ALLOWED_STATUSES.contains(upper) ? upper : "AVAILABLE";
    }

    private MenuItem mapRow(ResultSet rs) throws SQLException {
        MenuItem m = new MenuItem();
        m.setItemId(rs.getString("item_id"));
        m.setVendorId(rs.getString("vendor_id"));
        m.setCategoryId(rs.getString("category_id"));
        m.setItemName(rs.getString("item_name"));
        m.setPrice(rs.getBigDecimal("price"));
        m.setDescription(rs.getString("description"));
        m.setAvailabilityStatus(rs.getString("availability_status"));
        m.setHasImage(rs.getBoolean("has_image"));
        m.setVendorName(rs.getString("vendor_name"));
        m.setCategoryName(rs.getString("category_name"));
        return m;
    }
}
