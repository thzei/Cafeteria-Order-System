package com.cafeteria.vendor;

/**
 * Menu category entity.
 * Shared cafeteria categories have {@code vendorId == null}; custom stall
 * categories belong strictly to the stall matching {@code vendorId}.
 */
public class Category {

    private String categoryId;
    private String vendorId;
    private String categoryName;
    private int itemCount;

    public Category() {
    }

    public Category(String categoryId, String categoryName) {
        this(categoryId, null, categoryName);
    }

    public Category(String categoryId, String vendorId, String categoryName) {
        this.categoryId = categoryId;
        this.vendorId = vendorId;
        this.categoryName = categoryName;
    }

    public boolean isShared() {
        return vendorId == null || vendorId.isBlank();
    }

    public String getCategoryId() {
        return categoryId;
    }

    public void setCategoryId(String categoryId) {
        this.categoryId = categoryId;
    }

    public String getVendorId() {
        return vendorId;
    }

    public void setVendorId(String vendorId) {
        this.vendorId = vendorId;
    }

    public String getCategoryName() {
        return categoryName;
    }

    public void setCategoryName(String categoryName) {
        this.categoryName = categoryName;
    }

    public int getItemCount() {
        return itemCount;
    }

    public void setItemCount(int itemCount) {
        this.itemCount = itemCount;
    }
}
