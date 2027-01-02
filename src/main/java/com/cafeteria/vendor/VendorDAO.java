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
 * Assigned slice: Member 1 (Vendors &amp; Categories).
 */
public class VendorDAO {

    public List<Vendor> findAll() throws SQLException {
        String sql = "SELECT vendor_id, owner_id, vendor_name, is_open, created_at "
                + "FROM vendors ORDER BY vendor_name ASC";
        List<Vendor> list = new ArrayList<>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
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
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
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
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, vendorId);
            try (ResultSet rs = ps.executeQuery()) {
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
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, vendor.getVendorId());
            if (vendor.getOwnerId() == null || vendor.getOwnerId().isBlank()) {
                ps.setNull(2, Types.VARCHAR);
            } else {
                ps.setString(2, vendor.getOwnerId().trim());
            }
            ps.setString(3, vendor.getVendorName().trim());
            ps.setInt(4, vendor.isOpen() ? 1 : 0);
            ps.executeUpdate();
        }
        return vendor;
    }

    public boolean update(Vendor vendor) throws SQLException {
        String sql = "UPDATE vendors SET vendor_name = ?, is_open = ? WHERE vendor_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, vendor.getVendorName().trim());
            ps.setInt(2, vendor.isOpen() ? 1 : 0);
            ps.setString(3, vendor.getVendorId());
            return ps.executeUpdate() > 0;
        }
    }

    public boolean toggleOpen(String vendorId) throws SQLException {
        String sql = "UPDATE vendors SET is_open = NOT is_open WHERE vendor_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, vendorId);
            return ps.executeUpdate() > 0;
        }
    }

    public boolean delete(String vendorId) throws SQLException {
        String sql = "DELETE FROM vendors WHERE vendor_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, vendorId);
            return ps.executeUpdate() > 0;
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
