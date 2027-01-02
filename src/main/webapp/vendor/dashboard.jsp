<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.util.List, com.cafeteria.vendor.Vendor, com.cafeteria.vendor.MenuItem, com.cafeteria.vendor.Inventory, com.cafeteria.vendor.LowStockAlert"%>
<%
    if (request.getAttribute("dashboardLoaded") == null) {
        request.getRequestDispatcher("/vendor/dashboard").forward(request, response);
        return;
    }
    String pageTitle = "Operations Dashboard";
    String activeTab = "dashboard";
    @SuppressWarnings("unchecked")
    List<Vendor> vendors = (List<Vendor>) request.getAttribute("vendors");
    @SuppressWarnings("unchecked")
    List<MenuItem> menuItems = (List<MenuItem>) request.getAttribute("menuItems");
    @SuppressWarnings("unchecked")
    List<Inventory> inventoryList = (List<Inventory>) request.getAttribute("inventoryList");
    @SuppressWarnings("unchecked")
    List<LowStockAlert> activeAlerts = (List<LowStockAlert>) request.getAttribute("activeAlerts");

    int totalVendors = vendors == null ? 0 : vendors.size();
    int openVendorCount = request.getAttribute("openVendorCount") instanceof Integer
            ? (Integer) request.getAttribute("openVendorCount") : 0;
    int totalItems = menuItems == null ? 0 : menuItems.size();
    int availableItemCount = request.getAttribute("availableItemCount") instanceof Integer
            ? (Integer) request.getAttribute("availableItemCount") : 0;
    int totalInventory = inventoryList == null ? 0 : inventoryList.size();
    int lowStockCount = request.getAttribute("lowStockCount") instanceof Integer
            ? (Integer) request.getAttribute("lowStockCount") : 0;
    int activeAlertCount = activeAlerts == null ? 0 : activeAlerts.size();
%>
<%@include file="_vendor_header.jspf"%>

    <div class="vp-topbar">
        <div>
            <h1>Operations Dashboard</h1>
            <p class="vp-subtitle">Monitor open stalls, menu availability, and items running low on stock.</p>
        </div>
        <div class="vp-actions">
            <a class="vp-btn vp-btn-secondary" href="<%= ctx %>/vendor/inventory">Update Stock</a>
            <a class="vp-btn vp-btn-primary" href="<%= ctx %>/vendor/menu">Manage Menu</a>
        </div>
    </div>

    <section class="vp-kpi-strip" aria-label="Operational summary">
        <div class="vp-kpi">
            <div class="vp-kpi-label">Open Stalls</div>
            <div class="vp-kpi-value"><%= openVendorCount %> / <%= totalVendors %></div>
            <div class="vp-kpi-meta">Currently serving orders</div>
        </div>
        <div class="vp-kpi">
            <div class="vp-kpi-label">Available Items</div>
            <div class="vp-kpi-value"><%= availableItemCount %> / <%= totalItems %></div>
            <div class="vp-kpi-meta">Listed across all stalls</div>
        </div>
        <div class="vp-kpi">
            <div class="vp-kpi-label">Low Stock</div>
            <div class="vp-kpi-value <%= lowStockCount > 0 ? "is-warn" : "" %>"><%= lowStockCount %></div>
            <div class="vp-kpi-meta">Out of <%= totalInventory %> tracked items</div>
        </div>
        <div class="vp-kpi">
            <div class="vp-kpi-label">Active Alerts</div>
            <div class="vp-kpi-value <%= activeAlertCount > 0 ? "is-alert" : "" %>"><%= activeAlertCount %></div>
            <div class="vp-kpi-meta"><%= activeAlertCount > 0 ? "Requires restock review" : "No open issues" %></div>
        </div>
    </section>

    <div class="vp-grid-main">
        <section class="vp-panel">
            <div class="vp-panel-head">
                <h2>Stall Status</h2>
                <a class="vp-link-subtle" href="<%= ctx %>/vendor/vendors">Manage stalls</a>
            </div>
            <div class="vp-table-scroll">
                <table class="vp-table">
                    <thead>
                        <tr>
                            <th>Stall</th>
                            <th>Status</th>
                            <th class="num">Action</th>
                        </tr>
                    </thead>
                    <tbody>
                    <% if (vendors != null && !vendors.isEmpty()) {
                        for (Vendor v : vendors) { %>
                        <tr>
                            <td>
                                <strong><%= esc(v.getVendorName()) %></strong><br>
                                <span class="vp-id"><%= esc(v.getVendorId()) %></span>
                            </td>
                            <td>
                                <span class="vp-dot <%= v.isOpen() ? "vp-dot-ok" : "vp-dot-err" %>">
                                    <%= v.isOpen() ? "Open" : "Closed" %>
                                </span>
                            </td>
                            <td class="num">
                                <a class="vp-link-subtle" href="<%= ctx %>/vendor/menu?vendorId=<%= esc(v.getVendorId()) %>">View menu</a>
                            </td>
                        </tr>
                    <%  }
                       } else { %>
                        <tr><td colspan="3" class="vp-empty">No stalls registered yet.</td></tr>
                    <% } %>
                    </tbody>
                </table>
            </div>
        </section>

        <section class="vp-panel">
            <div class="vp-panel-head">
                <h2>Low-Stock Attention</h2>
                <a class="vp-link-subtle" href="<%= ctx %>/vendor/alerts?status=ACTIVE">All alerts</a>
            </div>
            <% if (activeAlerts != null && !activeAlerts.isEmpty()) { %>
                <ul class="vp-alert-list">
                <% for (LowStockAlert a : activeAlerts) { %>
                    <li>
                        <div>
                            <div class="vp-alert-title"><%= esc(a.getItemName()) %></div>
                            <div class="vp-alert-msg">Minimum threshold: <%= a.getMinStockLevel() %></div>
                        </div>
                        <div class="vp-alert-qty"><%= a.getCurrentStock() %> left</div>
                    </li>
                <% } %>
                </ul>
            <% } else { %>
                <div class="vp-empty">All stock levels are healthy.</div>
            <% } %>
        </section>
    </div>

<%@include file="_vendor_footer.jspf"%>
