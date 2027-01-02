<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.util.List, com.cafeteria.vendor.Vendor"%>
<%
    String pageTitle = "Stalls";
    String activeTab = "vendors";
    @SuppressWarnings("unchecked")
    List<Vendor> vendors = (List<Vendor>) request.getAttribute("vendors");
    Vendor editVendor = (Vendor) request.getAttribute("editVendor");
    boolean isEditing = (editVendor != null);
%>
<%@include file="_vendor_header.jspf"%>

    <div class="vp-topbar">
        <div>
            <h1>Stalls</h1>
            <p class="vp-subtitle">Register cafeteria stalls and control whether each stall accepts orders.</p>
        </div>
    </div>

    <div class="vp-grid-crud">
        <section class="vp-panel">
            <div class="vp-panel-head">
                <h2>Registered Stalls</h2>
                <span class="vp-id"><%= vendors == null ? 0 : vendors.size() %> total</span>
            </div>
            <div class="vp-table-scroll">
                <table class="vp-table">
                    <thead>
                        <tr>
                            <th>ID</th>
                            <th>Stall Name</th>
                            <th>Status</th>
                            <th class="num">Actions</th>
                        </tr>
                    </thead>
                    <tbody>
                    <% if (vendors != null && !vendors.isEmpty()) {
                        for (Vendor v : vendors) { %>
                        <tr>
                            <td><span class="vp-id"><%= esc(v.getVendorId()) %></span></td>
                            <td><strong><%= esc(v.getVendorName()) %></strong></td>
                            <td>
                                <span class="vp-dot <%= v.isOpen() ? "vp-dot-ok" : "vp-dot-err" %>">
                                    <%= v.isOpen() ? "Open" : "Closed" %>
                                </span>
                            </td>
                            <td>
                                <div class="vp-row-actions">
                                    <form action="<%= ctx %>/vendor/vendors" method="post">
                                        <input type="hidden" name="action" value="toggle">
                                        <input type="hidden" name="vendorId" value="<%= esc(v.getVendorId()) %>">
                                        <button type="submit" class="vp-btn vp-btn-secondary vp-btn-sm">
                                            <%= v.isOpen() ? "Close" : "Open" %>
                                        </button>
                                    </form>
                                    <a class="vp-btn vp-btn-secondary vp-btn-sm" href="<%= ctx %>/vendor/vendors?editId=<%= esc(v.getVendorId()) %>">Edit</a>
                                    <form action="<%= ctx %>/vendor/vendors" method="post"
                                          onsubmit="return confirm('Delete this stall and its menu items?');">
                                        <input type="hidden" name="action" value="delete">
                                        <input type="hidden" name="vendorId" value="<%= esc(v.getVendorId()) %>">
                                        <button type="submit" class="vp-btn vp-btn-danger vp-btn-sm">Delete</button>
                                    </form>
                                </div>
                            </td>
                        </tr>
                    <%  }
                       } else { %>
                        <tr><td colspan="4" class="vp-empty">No stalls found. Add your first stall using the form.</td></tr>
                    <% } %>
                    </tbody>
                </table>
            </div>
        </section>

        <aside class="vp-panel vp-panel-sticky">
            <div class="vp-panel-head">
                <h2><%= isEditing ? "Edit Stall" : "Add Stall" %></h2>
            </div>
            <div class="vp-panel-body">
                <form action="<%= ctx %>/vendor/vendors" method="post" class="vp-form-stack">
                    <input type="hidden" name="action" value="<%= isEditing ? "update" : "create" %>">
                    <% if (isEditing) { %>
                        <input type="hidden" name="vendorId" value="<%= esc(editVendor.getVendorId()) %>">
                    <% } %>
                    <label class="vp-field">
                        <span>Stall Name</span>
                        <input type="text" name="vendorName" class="vp-input" required maxlength="120"
                               placeholder="e.g. Warung Selera Kampus"
                               value="<%= isEditing ? esc(editVendor.getVendorName()) : "" %>">
                    </label>
                    <label class="vp-check">
                        <input type="checkbox" name="isOpen" value="1" <%= (!isEditing || editVendor.isOpen()) ? "checked" : "" %>>
                        <span>Open for orders</span>
                    </label>
                    <div class="vp-actions">
                        <button type="submit" class="vp-btn vp-btn-primary">
                            <%= isEditing ? "Save Changes" : "Add Stall" %>
                        </button>
                        <% if (isEditing) { %>
                            <a class="vp-btn vp-btn-secondary" href="<%= ctx %>/vendor/vendors">Cancel</a>
                        <% } %>
                    </div>
                </form>
            </div>
        </aside>
    </div>

<%@include file="_vendor_footer.jspf"%>
