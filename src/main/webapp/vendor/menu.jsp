<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.util.List, com.cafeteria.vendor.MenuItem, com.cafeteria.vendor.Vendor, com.cafeteria.vendor.Category"%>
<%
    String pageTitle = "Menu Catalog";
    String activeTab = "menu";
    @SuppressWarnings("unchecked")
    List<MenuItem> menuItems = (List<MenuItem>) request.getAttribute("menuItems");
    @SuppressWarnings("unchecked")
    List<Vendor> vendors = (List<Vendor>) request.getAttribute("vendors");
    @SuppressWarnings("unchecked")
    List<Category> categories = (List<Category>) request.getAttribute("categories");
    MenuItem editItem = (MenuItem) request.getAttribute("editItem");
    boolean isEditing = (editItem != null);

    String filterVendorId = (String) request.getAttribute("filterVendorId");
    String filterCategoryId = (String) request.getAttribute("filterCategoryId");
    String filterStatus = (String) request.getAttribute("filterStatus");
    if (filterVendorId == null) filterVendorId = "";
    if (filterCategoryId == null) filterCategoryId = "";
    if (filterStatus == null) filterStatus = "";
%>
<%@include file="_vendor_header.jspf"%>

    <div class="vp-topbar">
        <div>
            <h1>Menu Catalog</h1>
            <p class="vp-subtitle">Browse, filter, and maintain dishes and pricing across all stalls.</p>
        </div>
    </div>

    <details class="vp-drawer" <%= isEditing ? "open" : "" %>>
        <summary>
            <span><%= isEditing ? "Editing: " + esc(editItem.getItemName()) : "+ Add Menu Item" %></span>
            <span class="vp-id"><%= isEditing ? esc(editItem.getItemId()) : "Expand form" %></span>
        </summary>
        <div class="vp-drawer-body">
            <form action="<%= ctx %>/vendor/menu" method="post" class="vp-form-stack">
                <input type="hidden" name="action" value="<%= isEditing ? "update" : "create" %>">
                <% if (isEditing) { %>
                    <input type="hidden" name="itemId" value="<%= esc(editItem.getItemId()) %>">
                <% } %>

                <div class="vp-form-row">
                    <label class="vp-field">
                        <span>Stall</span>
                        <select name="vendorId" class="vp-select" required>
                            <option value="">Select stall</option>
                            <% if (vendors != null) {
                                for (Vendor v : vendors) {
                                    String sel = (isEditing && v.getVendorId().equals(editItem.getVendorId())) ? "selected" : ""; %>
                                <option value="<%= esc(v.getVendorId()) %>" <%= sel %>><%= esc(v.getVendorName()) %></option>
                            <%  }
                               } %>
                        </select>
                    </label>
                    <label class="vp-field">
                        <span>Category</span>
                        <select name="categoryId" class="vp-select" required>
                            <option value="">Select category</option>
                            <% if (categories != null) {
                                for (Category c : categories) {
                                    String sel = (isEditing && c.getCategoryId().equals(editItem.getCategoryId())) ? "selected" : ""; %>
                                <option value="<%= esc(c.getCategoryId()) %>" <%= sel %>><%= esc(c.getCategoryName()) %></option>
                            <%  }
                               } %>
                        </select>
                    </label>
                    <label class="vp-field">
                        <span>Item Name</span>
                        <input type="text" name="itemName" class="vp-input" required maxlength="120"
                               placeholder="e.g. Nasi Lemak Ayam Goreng"
                               value="<%= isEditing ? esc(editItem.getItemName()) : "" %>">
                    </label>
                    <label class="vp-field">
                        <span>Price (RM)</span>
                        <input type="number" name="price" class="vp-input" step="0.01" min="0" required
                               placeholder="0.00"
                               value="<%= isEditing && editItem.getPrice() != null ? esc(editItem.getPrice()) : "" %>">
                    </label>
                    <label class="vp-field">
                        <span>Availability</span>
                        <select name="availabilityStatus" class="vp-select">
                            <% String curStatus = isEditing && editItem.getAvailabilityStatus() != null ? editItem.getAvailabilityStatus() : "AVAILABLE"; %>
                            <option value="AVAILABLE" <%= "AVAILABLE".equals(curStatus) ? "selected" : "" %>>Available</option>
                            <option value="SOLD_OUT" <%= "SOLD_OUT".equals(curStatus) ? "selected" : "" %>>Sold Out</option>
                            <option value="HIDDEN" <%= "HIDDEN".equals(curStatus) ? "selected" : "" %>>Hidden</option>
                        </select>
                    </label>
                </div>

                <label class="vp-field">
                    <span>Description (optional)</span>
                    <input type="text" name="description" class="vp-input"
                           placeholder="Short note shown with the item"
                           value="<%= isEditing ? esc(editItem.getDescription()) : "" %>">
                </label>

                <div class="vp-actions">
                    <button type="submit" class="vp-btn vp-btn-primary">
                        <%= isEditing ? "Save Changes" : "Add Item" %>
                    </button>
                    <% if (isEditing) { %>
                        <a class="vp-btn vp-btn-secondary" href="<%= ctx %>/vendor/menu">Cancel</a>
                    <% } %>
                </div>
            </form>
        </div>
    </details>

    <section class="vp-panel">
        <form action="<%= ctx %>/vendor/menu" method="get" class="vp-toolbar">
            <label class="vp-field">
                <span>Stall</span>
                <select name="vendorId" class="vp-select">
                    <option value="">All stalls</option>
                    <% if (vendors != null) {
                        for (Vendor v : vendors) { %>
                        <option value="<%= esc(v.getVendorId()) %>" <%= v.getVendorId().equals(filterVendorId) ? "selected" : "" %>><%= esc(v.getVendorName()) %></option>
                    <%  }
                       } %>
                </select>
            </label>
            <label class="vp-field">
                <span>Category</span>
                <select name="categoryId" class="vp-select">
                    <option value="">All categories</option>
                    <% if (categories != null) {
                        for (Category c : categories) { %>
                        <option value="<%= esc(c.getCategoryId()) %>" <%= c.getCategoryId().equals(filterCategoryId) ? "selected" : "" %>><%= esc(c.getCategoryName()) %></option>
                    <%  }
                       } %>
                </select>
            </label>
            <label class="vp-field">
                <span>Status</span>
                <select name="status" class="vp-select">
                    <option value="">All statuses</option>
                    <option value="AVAILABLE" <%= "AVAILABLE".equals(filterStatus) ? "selected" : "" %>>Available</option>
                    <option value="SOLD_OUT" <%= "SOLD_OUT".equals(filterStatus) ? "selected" : "" %>>Sold Out</option>
                    <option value="HIDDEN" <%= "HIDDEN".equals(filterStatus) ? "selected" : "" %>>Hidden</option>
                </select>
            </label>
            <button type="submit" class="vp-btn vp-btn-primary">Apply</button>
            <a class="vp-btn vp-btn-secondary" href="<%= ctx %>/vendor/menu">Reset</a>
        </form>

        <div class="vp-table-scroll">
            <table class="vp-table">
                <thead>
                    <tr>
                        <th>Item</th>
                        <th>Stall</th>
                        <th>Category</th>
                        <th class="num">Price (RM)</th>
                        <th>Status</th>
                        <th class="num">Actions</th>
                    </tr>
                </thead>
                <tbody>
                <% if (menuItems != null && !menuItems.isEmpty()) {
                    for (MenuItem m : menuItems) {
                        String st = m.getAvailabilityStatus();
                        String dotClass = "AVAILABLE".equals(st) ? "vp-dot-ok"
                                : ("SOLD_OUT".equals(st) ? "vp-dot-err" : "vp-dot-muted");
                        String stLabel = "AVAILABLE".equals(st) ? "Available"
                                : ("SOLD_OUT".equals(st) ? "Sold Out" : "Hidden"); %>
                    <tr>
                        <td>
                            <strong><%= esc(m.getItemName()) %></strong>
                            <% if (m.getDescription() != null && !m.getDescription().isBlank()) { %>
                                <span class="vp-item-desc"><%= esc(m.getDescription()) %></span>
                            <% } %>
                        </td>
                        <td><%= esc(m.getVendorName()) %></td>
                        <td><%= esc(m.getCategoryName()) %></td>
                        <td class="num"><%= esc(m.getPrice()) %></td>
                        <td><span class="vp-dot <%= dotClass %>"><%= stLabel %></span></td>
                        <td>
                            <div class="vp-row-actions">
                                <form action="<%= ctx %>/vendor/menu" method="post">
                                    <input type="hidden" name="action" value="toggleAvailability">
                                    <input type="hidden" name="itemId" value="<%= esc(m.getItemId()) %>">
                                    <input type="hidden" name="currentStatus" value="<%= esc(st) %>">
                                    <button type="submit" class="vp-btn vp-btn-secondary vp-btn-sm">
                                        <%= "AVAILABLE".equals(st) ? "Sold Out" : "Set Available" %>
                                    </button>
                                </form>
                                <a class="vp-btn vp-btn-secondary vp-btn-sm" href="<%= ctx %>/vendor/menu?editId=<%= esc(m.getItemId()) %>">Edit</a>
                                <form action="<%= ctx %>/vendor/menu" method="post"
                                      onsubmit="return confirm('Delete this menu item?');">
                                    <input type="hidden" name="action" value="delete">
                                    <input type="hidden" name="itemId" value="<%= esc(m.getItemId()) %>">
                                    <button type="submit" class="vp-btn vp-btn-danger vp-btn-sm">Delete</button>
                                </form>
                            </div>
                        </td>
                    </tr>
                <%  }
                   } else { %>
                    <tr><td colspan="6" class="vp-empty">No menu items match your current filter.</td></tr>
                <% } %>
                </tbody>
            </table>
        </div>
    </section>

<%@include file="_vendor_footer.jspf"%>
