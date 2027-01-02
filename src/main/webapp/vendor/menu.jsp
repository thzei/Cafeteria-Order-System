<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.util.List, com.cafeteria.vendor.MenuItem, com.cafeteria.vendor.Vendor, com.cafeteria.vendor.Category"%>
<%
    String pageTitle = "Menu";
    String activeTab = "menu";
    Vendor myVendor = (Vendor) request.getAttribute("myVendor");
    @SuppressWarnings("unchecked")
    List<MenuItem> menuItems = (List<MenuItem>) request.getAttribute("menuItems");
    @SuppressWarnings("unchecked")
    List<Category> categories = (List<Category>) request.getAttribute("categories");
    MenuItem editItem = (MenuItem) request.getAttribute("editItem");
    boolean isEditing = (editItem != null);
    boolean openDrawer = isEditing || "1".equals(request.getParameter("new"));

    String filterCategoryId = (String) request.getAttribute("filterCategoryId");
    String filterStatus = (String) request.getAttribute("filterStatus");
    if (filterCategoryId == null) filterCategoryId = "";
    if (filterStatus == null) filterStatus = "";
%>
<%@include file="_vendor_header.jspf"%>

    <div class="vp-topbar">
        <div>
            <h1>Menu</h1>
            <p class="vp-subtitle">Manage dishes, prices, and availability for <strong><%= myVendor != null ? esc(myVendor.getVendorName()) : "your stall" %></strong>.</p>
        </div>
    </div>

    <details class="vp-drawer" <%= openDrawer ? "open" : "" %>>
        <summary>
            <span><%= isEditing ? "Editing: " + esc(editItem.getItemName()) : "+ Add Menu Item" %></span>
            <span class="vp-id"><%= isEditing ? esc(editItem.getItemId()) : "Expand form" %></span>
        </summary>
        <div class="vp-drawer-body">
            <form action="<%= ctx %>/vendor/menu" method="post" enctype="multipart/form-data" class="vp-form-stack">
                <input type="hidden" name="action" value="<%= isEditing ? "update" : "create" %>">
                <% if (isEditing) { %>
                    <input type="hidden" name="itemId" value="<%= esc(editItem.getItemId()) %>">
                <% } %>

                <div class="vp-form-row">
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

                <div class="vp-form-row">
                    <label class="vp-field">
                        <span>Description (optional)</span>
                        <input type="text" name="description" class="vp-input"
                               placeholder="Short note shown to customers"
                               value="<%= isEditing ? esc(editItem.getDescription()) : "" %>">
                    </label>
                    <label class="vp-field">
                        <span>Dish Photo (JPG/PNG/GIF, 200&times;200&ndash;1200&times;1200 px, max 2 MB)</span>
                        <input type="file" id="vpImageInput" name="imageFile" accept="image/png,image/jpeg,image/gif" class="vp-input vp-input-file">
                        <span id="vpImageHint" class="vp-hint">Recommended: square 600&times;600 px.</span>
                    </label>
                </div>

                <% if (isEditing) { %>
                <div class="vp-image-preview">
                    <img src="<%= ctx %>/vendor/menu-image?itemId=<%= esc(editItem.getItemId()) %>" alt="<%= esc(editItem.getItemName()) %>" width="64" height="64" class="vp-thumb-lg">
                    <div>
                        <span class="vp-item-desc"><%= editItem.isHasImage() ? "Current photo uploaded. Choose a new file above to replace it." : "Using placeholder photo. Upload a file above to add a dish image." %></span>
                        <% if (editItem.isHasImage()) { %>
                            <label class="vp-check" style="margin-top:0.35rem;">
                                <input type="checkbox" name="removeImage" value="1">
                                <span>Remove current photo</span>
                            </label>
                        <% } %>
                    </div>
                </div>
                <% } %>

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
            <table class="vp-table vp-table-stack">
                <thead>
                    <tr>
                        <th scope="col">Item</th>
                        <th scope="col">Category</th>
                        <th scope="col" class="num">Price (RM)</th>
                        <th scope="col">Status</th>
                        <th scope="col" class="num">Actions</th>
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
                        <td class="vp-cell-primary" data-label="Item">
                            <div class="vp-item-cell">
                                <img src="<%= ctx %>/vendor/menu-image?itemId=<%= esc(m.getItemId()) %>" alt="<%= esc(m.getItemName()) %>" width="46" height="46" class="vp-thumb" loading="lazy">
                                <div>
                                    <strong><%= esc(m.getItemName()) %></strong>
                                    <% if (m.getDescription() != null && !m.getDescription().isBlank()) { %>
                                        <span class="vp-item-desc"><%= esc(m.getDescription()) %></span>
                                    <% } %>
                                </div>
                            </div>
                        </td>
                        <td data-label="Category"><%= esc(m.getCategoryName()) %></td>
                        <td class="num" data-label="Price">RM <%= esc(m.getPrice()) %></td>
                        <td data-label="Status"><span class="vp-dot <%= dotClass %>"><%= stLabel %></span></td>
                        <td class="vp-cell-actions">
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
                    <tr><td colspan="5" class="vp-empty">No menu items match your current filter.</td></tr>
                <% } %>
                </tbody>
            </table>
        </div>
    </section>

<script>
(function () {
    var input = document.getElementById("vpImageInput");
    var hint = document.getElementById("vpImageHint");
    if (!input || !hint) return;
    var defaultText = "Recommended: square 600\u00d7600 px.";
    input.addEventListener("change", function () {
        var file = input.files && input.files[0];
        hint.className = "vp-hint";
        if (!file) {
            hint.textContent = defaultText;
            return;
        }
        if (file.size > 2 * 1024 * 1024) {
            hint.textContent = "File is too large (max 2 MB). Please choose a smaller image.";
            hint.className = "vp-hint vp-hint-err";
            input.value = "";
            return;
        }
        var url = URL.createObjectURL(file);
        var img = new Image();
        img.onload = function () {
            var w = img.naturalWidth;
            var h = img.naturalHeight;
            URL.revokeObjectURL(url);
            if (w < 200 || h < 200 || w > 1200 || h > 1200) {
                hint.textContent = "Must be 200\u00d7200 to 1200\u00d71200 px (selected: " + w + "\u00d7" + h + " px).";
                hint.className = "vp-hint vp-hint-err";
                input.value = "";
            } else {
                hint.textContent = "Ready: " + w + "\u00d7" + h + " px (" + Math.max(1, Math.round(file.size / 1024)) + " KB).";
            }
        };
        img.onerror = function () {
            URL.revokeObjectURL(url);
            hint.textContent = "Please select a valid JPG, PNG, or GIF image.";
            hint.className = "vp-hint vp-hint-err";
            input.value = "";
        };
        img.src = url;
    });
})();
</script>

<%@include file="_vendor_footer.jspf"%>
