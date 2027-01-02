package com.cafeteria.vendor;

/**
 * Canonical Inventory entity (1-to-1 with MenuItem).
 * Assigned slice: Member 3 (Inventory, Stock Logs &amp; Low-Stock Alerts).
 */
public class Inventory {

    private String inventoryId;
    private String itemId;
    private String vendorId;
    private int currentStock;
    private int minStockLevel;

    // Display-only fields populated by JOIN queries
    private String itemName;
    private String vendorName;
    private String availabilityStatus;

    public Inventory() {
    }

    public Inventory(String inventoryId, String itemId, String vendorId,
                     int currentStock, int minStockLevel) {
        this.inventoryId = inventoryId;
        this.itemId = itemId;
        this.vendorId = vendorId;
        this.currentStock = currentStock;
        this.minStockLevel = minStockLevel;
    }

    public boolean isLowStock() {
        return currentStock <= minStockLevel;
    }

    public String getInventoryId() {
        return inventoryId;
    }

    public void setInventoryId(String inventoryId) {
        this.inventoryId = inventoryId;
    }

    public String getItemId() {
        return itemId;
    }

    public void setItemId(String itemId) {
        this.itemId = itemId;
    }

    public String getVendorId() {
        return vendorId;
    }

    public void setVendorId(String vendorId) {
        this.vendorId = vendorId;
    }

    public int getCurrentStock() {
        return currentStock;
    }

    public void setCurrentStock(int currentStock) {
        this.currentStock = currentStock;
    }

    public int getMinStockLevel() {
        return minStockLevel;
    }

    public void setMinStockLevel(int minStockLevel) {
        this.minStockLevel = minStockLevel;
    }

    public String getItemName() {
        return itemName;
    }

    public void setItemName(String itemName) {
        this.itemName = itemName;
    }

    public String getVendorName() {
        return vendorName;
    }

    public void setVendorName(String vendorName) {
        this.vendorName = vendorName;
    }

    public String getAvailabilityStatus() {
        return availabilityStatus;
    }

    public void setAvailabilityStatus(String availabilityStatus) {
        this.availabilityStatus = availabilityStatus;
    }
}
