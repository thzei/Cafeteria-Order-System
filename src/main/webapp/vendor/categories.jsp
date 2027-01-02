<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.util.List, com.cafeteria.vendor.Category"%>
<%
    String pageTitle = "Categories";
    String activeTab = "categories";
    @SuppressWarnings("unchecked")
    List<Category> categories = (List<Category>) request.getAttribute("categories");
    Category editCategory = (Category) request.getAttribute("editCategory");
    boolean isEditing = (editCategory != null);
%>
<%@include file="_vendor_header.jspf"%>

    <div class="vp-topbar">
        <div>
            <h1>Categories</h1>
            <p class="vp-subtitle">Organize menu items into consistent cafeteria food and drink groups.</p>
        </div>
    </div>

    <div class="vp-grid-crud">
        <section class="vp-panel">
            <div class="vp-panel-head">
                <h2>All Categories</h2>
                <span class="vp-id"><%= categories == null ? 0 : categories.size() %> total</span>
            </div>
            <div class="vp-table-scroll">
                <table class="vp-table">
                    <thead>
                        <tr>
                            <th>ID</th>
                            <th>Category Name</th>
                            <th class="num">Actions</th>
                        </tr>
                    </thead>
                    <tbody>
                    <% if (categories != null && !categories.isEmpty()) {
                        for (Category c : categories) { %>
                        <tr>
                            <td><span class="vp-id"><%= esc(c.getCategoryId()) %></span></td>
                            <td><strong><%= esc(c.getCategoryName()) %></strong></td>
                            <td>
                                <div class="vp-row-actions">
                                    <a class="vp-btn vp-btn-secondary vp-btn-sm" href="<%= ctx %>/vendor/categories?editId=<%= esc(c.getCategoryId()) %>">Edit</a>
                                    <form action="<%= ctx %>/vendor/categories" method="post"
                                          onsubmit="return confirm('Delete this category?');">
                                        <input type="hidden" name="action" value="delete">
                                        <input type="hidden" name="categoryId" value="<%= esc(c.getCategoryId()) %>">
                                        <button type="submit" class="vp-btn vp-btn-danger vp-btn-sm">Delete</button>
                                    </form>
                                </div>
                            </td>
                        </tr>
                    <%  }
                       } else { %>
                        <tr><td colspan="3" class="vp-empty">No categories found.</td></tr>
                    <% } %>
                    </tbody>
                </table>
            </div>
        </section>

        <aside class="vp-panel vp-panel-sticky">
            <div class="vp-panel-head">
                <h2><%= isEditing ? "Edit Category" : "Add Category" %></h2>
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
                               placeholder="e.g. Beverages"
                               value="<%= isEditing ? esc(editCategory.getCategoryName()) : "" %>">
                    </label>
                    <div class="vp-actions">
                        <button type="submit" class="vp-btn vp-btn-primary">
                            <%= isEditing ? "Save Changes" : "Add Category" %>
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
