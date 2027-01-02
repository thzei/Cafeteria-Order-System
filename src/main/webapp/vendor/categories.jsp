<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.util.List, com.cafeteria.vendor.Category, com.cafeteria.vendor.Vendor"%>
<%
    String pageTitle = "Categories";
    String activeTab = "categories";
    Vendor myVendor = (Vendor) request.getAttribute("myVendor");
    @SuppressWarnings("unchecked")
    List<Category> customCategories = (List<Category>) request.getAttribute("customCategories");
    @SuppressWarnings("unchecked")
    List<Category> sharedCategories = (List<Category>) request.getAttribute("sharedCategories");
    Category editCategory = (Category) request.getAttribute("editCategory");
    boolean isEditing = (editCategory != null);
%>
<%@include file="_vendor_header.jspf"%>

    <div class="vp-topbar">
        <div>
            <h1>Categories</h1>
            <p class="vp-subtitle">Use the 5 shared cafeteria categories or create custom ones exclusively for <strong><%= myVendor != null ? esc(myVendor.getVendorName()) : "your stall" %></strong>.</p>
        </div>
    </div>

    <div class="vp-grid-crud">
        <div class="vp-stack-col">
            <section class="vp-panel">
                <div class="vp-panel-head">
                    <h2>My Stall Categories</h2>
                    <span class="vp-id"><%= customCategories == null ? 0 : customCategories.size() %> custom</span>
                </div>
                <div class="vp-table-scroll">
                    <table class="vp-table vp-table-stack">
                        <thead>
                            <tr>
                                <th scope="col">ID</th>
                                <th scope="col">Category Name</th>
                                <th scope="col" class="num">Your Items</th>
                                <th scope="col" class="num">Actions</th>
                            </tr>
                        </thead>
                        <tbody>
                        <% if (customCategories != null && !customCategories.isEmpty()) {
                            for (Category c : customCategories) { %>
                            <tr>
                                <td data-label="ID"><span class="vp-id"><%= esc(c.getCategoryId()) %></span></td>
                                <td class="vp-cell-primary" data-label="Category"><strong><%= esc(c.getCategoryName()) %></strong></td>
                                <td class="num" data-label="Your Items"><%= c.getItemCount() %></td>
                                <td class="vp-cell-actions">
                                    <div class="vp-row-actions">
                                        <a class="vp-btn vp-btn-secondary vp-btn-sm" href="<%= ctx %>/vendor/categories?editId=<%= esc(c.getCategoryId()) %>">Edit</a>
                                        <% if (c.getItemCount() == 0) { %>
                                            <form action="<%= ctx %>/vendor/categories" method="post"
                                                  onsubmit="return confirm('Delete this custom category?');">
                                                <input type="hidden" name="action" value="delete">
                                                <input type="hidden" name="categoryId" value="<%= esc(c.getCategoryId()) %>">
                                                <button type="submit" class="vp-btn vp-btn-danger vp-btn-sm">Delete</button>
                                            </form>
                                        <% } else { %>
                                            <span class="vp-id">In use</span>
                                        <% } %>
                                    </div>
                                </td>
                            </tr>
                        <%  }
                           } else { %>
                            <tr><td colspan="4" class="vp-empty">No custom categories yet. Add one on the right for dishes unique to your stall.</td></tr>
                        <% } %>
                        </tbody>
                    </table>
                </div>
            </section>

            <section class="vp-panel">
                <div class="vp-panel-head">
                    <h2>Shared Cafeteria Categories</h2>
                    <span class="vp-id"><%= sharedCategories == null ? 0 : sharedCategories.size() %> standard</span>
                </div>
                <div class="vp-table-scroll">
                    <table class="vp-table vp-table-stack">
                        <thead>
                            <tr>
                                <th scope="col">ID</th>
                                <th scope="col">Category Name</th>
                                <th scope="col" class="num">Your Items</th>
                                <th scope="col">Scope</th>
                            </tr>
                        </thead>
                        <tbody>
                        <% if (sharedCategories != null && !sharedCategories.isEmpty()) {
                            for (Category c : sharedCategories) { %>
                            <tr>
                                <td data-label="ID"><span class="vp-id"><%= esc(c.getCategoryId()) %></span></td>
                                <td class="vp-cell-primary" data-label="Category"><strong><%= esc(c.getCategoryName()) %></strong></td>
                                <td class="num" data-label="Your Items"><%= c.getItemCount() %></td>
                                <td data-label="Scope"><span class="vp-dot vp-dot-muted">Shared (read-only)</span></td>
                            </tr>
                        <%  }
                           } else { %>
                            <tr><td colspan="4" class="vp-empty">No shared categories found.</td></tr>
                        <% } %>
                        </tbody>
                    </table>
                </div>
            </section>
        </div>

        <aside class="vp-panel vp-panel-sticky">
            <div class="vp-panel-head">
                <h2><%= isEditing ? "Edit Custom Category" : "Add Custom Category" %></h2>
            </div>
            <div class="vp-panel-body">
                <form action="<%= ctx %>/vendor/categories" method="post" class="vp-form-stack">
                    <input type="hidden" name="action" value="<%= isEditing ? "update" : "create" %>">
                    <% if (isEditing) { %>
                        <input type="hidden" name="categoryId" value="<%= esc(editCategory.getCategoryId()) %>">
                    <% } %>
                    <label class="vp-field">
                        <span>Category Name</span>
                        <input type="text" name="categoryName" class="vp-input" required maxlength="80"
                               placeholder="e.g. Signature Bowls"
                               value="<%= isEditing ? esc(editCategory.getCategoryName()) : "" %>">
                        <span class="vp-hint">Only visible to your stall and customers browsing your menu.</span>
                    </label>
                    <div class="vp-actions">
                        <button type="submit" class="vp-btn vp-btn-primary">
                            <%= isEditing ? "Save Changes" : "Add Custom Category" %>
                        </button>
                        <% if (isEditing) { %>
                            <a class="vp-btn vp-btn-secondary" href="<%= ctx %>/vendor/categories">Cancel</a>
                        <% } %>
                    </div>
                </form>
            </div>
        </aside>
    </div>

<%@include file="_vendor_footer.jspf"%>
