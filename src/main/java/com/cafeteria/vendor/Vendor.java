package com.cafeteria.vendor;

import java.sql.Timestamp;

/**
 * Canonical Vendor entity (unifies VENDOR / vendor / STALL from draw.io).
 * Assigned slice: Member 1 (Vendors &amp; Categories).
 */
public class Vendor {

    private String vendorId;
    private String ownerId;
    private String vendorName;
    private boolean open;
    private Timestamp createdAt;

    public Vendor() {
    }

    public Vendor(String vendorId, String ownerId, String vendorName, boolean open) {
        this.vendorId = vendorId;
        this.ownerId = ownerId;
        this.vendorName = vendorName;
        this.open = open;
    }

    public String getVendorId() {
        return vendorId;
    }

    public void setVendorId(String vendorId) {
        this.vendorId = vendorId;
    }

    public String getOwnerId() {
        return ownerId;
    }

    public void setOwnerId(String ownerId) {
        this.ownerId = ownerId;
    }

    public String getVendorName() {
        return vendorName;
    }

    public void setVendorName(String vendorName) {
        this.vendorName = vendorName;
    }

    public boolean isOpen() {
        return open;
    }

    public void setOpen(boolean open) {
        this.open = open;
    }

    public Timestamp getCreatedAt() {
        return createdAt;
    }

    public void setCreatedAt(Timestamp createdAt) {
        this.createdAt = createdAt;
    }
}
