package com.cafeteria.vendor;

import java.math.BigDecimal;

/**
 * Canonical MenuItem entity referenced by Awliya (orders), Mirzan (allergens),
 * and Afif (analytics).
 * Assigned slice: Member 2 (Menu Item Catalog).
 */
public class MenuItem {

    private String itemId;
    private String vendorId;
    private String categoryId;
    private String itemName;
    private BigDecimal price;
    private String description;
    private String availabilityStatus;
    private boolean hasImage;

    // Display-only fields populated by JOIN queries
    private String vendorName;
    private String categoryName;

    public MenuItem() {
    }

    public MenuItem(String itemId, String vendorId, String categoryId, String itemName,
                    BigDecimal price, String description, String availabilityStatus) {
        this.itemId = itemId;
        this.vendorId = vendorId;
        this.categoryId = categoryId;
        this.itemName = itemName;
        this.price = price;
        this.description = description;
        this.availabilityStatus = availabilityStatus;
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

    public String getCategoryId() {
        return categoryId;
    }

    public void setCategoryId(String categoryId) {
        this.categoryId = categoryId;
    }

    public String getItemName() {
        return itemName;
    }

    public void setItemName(String itemName) {
        this.itemName = itemName;
    }

    public BigDecimal getPrice() {
        return price;
    }

    public void setPrice(BigDecimal price) {
        this.price = price;
    }

    public String getDescription() {
        return description;
    }

    public void setDescription(String description) {
        this.description = description;
    }

    public String getAvailabilityStatus() {
        return availabilityStatus;
    }

    public void setAvailabilityStatus(String availabilityStatus) {
        this.availabilityStatus = availabilityStatus;
    }

    public boolean isHasImage() {
        return hasImage;
    }

    public void setHasImage(boolean hasImage) {
        this.hasImage = hasImage;
    }

    public String getVendorName() {
        return vendorName;
    }

    public void setVendorName(String vendorName) {
        this.vendorName = vendorName;
    }

    public String getCategoryName() {
        return categoryName;
    }

    public void setCategoryName(String categoryName) {
        this.categoryName = categoryName;
    }
}
