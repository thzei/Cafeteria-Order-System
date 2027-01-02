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
 * JDBC DAO for the {@code vendors} table.
 */
public class VendorDAO {

    public List<Vendor> findAll() throws SQLException {
        String sql = "SELECT vendor_id, owner_id, vendor_name, is_open, created_at "
                + "FROM vendors ORDER BY vendor_name ASC";
        List<Vendor> list = new ArrayList<>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql);
             ResultSet rs = stmt.executeQuery()) {
            while (rs.next()) {
                list.add(mapRow(rs));
            }
        }
        return list;
    }

    /** Convenience method for downstream modules (e.g. Team Awliya ordering). */
    public List<Vendor> findOpenVendors() throws SQLException {
        String sql = "SELECT vendor_id, owner_id, vendor_name, is_open, created_at "
                + "FROM vendors WHERE is_open = 1 ORDER BY vendor_name ASC";
        List<Vendor> list = new ArrayList<>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql);
             ResultSet rs = stmt.executeQuery()) {
            while (rs.next()) {
                list.add(mapRow(rs));
            }
        }
        return list;
    }

    public Vendor findById(String vendorId) throws SQLException {
        String sql = "SELECT vendor_id, owner_id, vendor_name, is_open, created_at "
                + "FROM vendors WHERE vendor_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setString(1, vendorId);
            try (ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) {
                    return mapRow(rs);
                }
            }
        }
        return null;
    }

    /** Returns the stall owned by the signed-in vendor account, or null if not set up yet. */
    public Vendor findByOwnerId(String ownerId) throws SQLException {
        String sql = "SELECT vendor_id, owner_id, vendor_name, is_open, created_at "
                + "FROM vendors WHERE owner_id = ? ORDER BY created_at ASC LIMIT 1";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setString(1, ownerId);
            try (ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) {
                    return mapRow(rs);
                }
            }
        }
        return null;
    }

    public Vendor insert(Vendor vendor) throws SQLException {
        if (vendor.getVendorId() == null || vendor.getVendorId().isBlank()) {
            vendor.setVendorId("VND-" + UUID.randomUUID().toString().substring(0, 8).toUpperCase());
        }
        String sql = "INSERT INTO vendors (vendor_id, owner_id, vendor_name, is_open) VALUES (?, ?, ?, ?)";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setString(1, vendor.getVendorId());
            if (vendor.getOwnerId() == null || vendor.getOwnerId().isBlank()) {
                stmt.setNull(2, Types.VARCHAR);
            } else {
                stmt.setString(2, vendor.getOwnerId().trim());
            }
            stmt.setString(3, vendor.getVendorName().trim());
            stmt.setInt(4, vendor.isOpen() ? 1 : 0);
            stmt.executeUpdate();
        }
        return vendor;
    }

    public boolean update(Vendor vendor) throws SQLException {
        String sql = "UPDATE vendors SET vendor_name = ?, is_open = ? WHERE vendor_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setString(1, vendor.getVendorName().trim());
            stmt.setInt(2, vendor.isOpen() ? 1 : 0);
            stmt.setString(3, vendor.getVendorId());
            return stmt.executeUpdate() > 0;
        }
    }

    public boolean updateByOwner(Vendor vendor, String ownerId) throws SQLException {
        String sql = "UPDATE vendors SET vendor_name = ?, is_open = ? WHERE vendor_id = ? AND owner_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setString(1, vendor.getVendorName().trim());
            stmt.setInt(2, vendor.isOpen() ? 1 : 0);
            stmt.setString(3, vendor.getVendorId());
            stmt.setString(4, ownerId);
            return stmt.executeUpdate() > 0;
        }
    }

    public boolean toggleOpen(String vendorId) throws SQLException {
        String sql = "UPDATE vendors SET is_open = NOT is_open WHERE vendor_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setString(1, vendorId);
            return stmt.executeUpdate() > 0;
        }
    }

    public boolean toggleOpenByOwner(String vendorId, String ownerId) throws SQLException {
        String sql = "UPDATE vendors SET is_open = NOT is_open WHERE vendor_id = ? AND owner_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setString(1, vendorId);
            stmt.setString(2, ownerId);
            return stmt.executeUpdate() > 0;
        }
    }

    public boolean delete(String vendorId) throws SQLException {
        String sql = "DELETE FROM vendors WHERE vendor_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setString(1, vendorId);
            return stmt.executeUpdate() > 0;
        }
    }

    private Vendor mapRow(ResultSet rs) throws SQLException {
        Vendor v = new Vendor();
        v.setVendorId(rs.getString("vendor_id"));
        v.setOwnerId(rs.getString("owner_id"));
        v.setVendorName(rs.getString("vendor_name"));
        v.setOpen(rs.getInt("is_open") == 1);
        v.setCreatedAt(rs.getTimestamp("created_at"));
        return v;
    }
}
