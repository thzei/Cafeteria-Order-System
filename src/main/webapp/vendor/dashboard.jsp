<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.util.List, java.util.Map, com.cafeteria.vendor.Vendor, com.cafeteria.vendor.MenuItem, com.cafeteria.vendor.Inventory, com.cafeteria.vendor.StockLog, com.cafeteria.vendor.LowStockAlert"%>
<%
    if (request.getAttribute("dashboardLoaded") == null) {
        request.getRequestDispatcher("/vendor/dashboard").forward(request, response);
        return;
    }
    String pageTitle = "Overview";
    String activeTab = "dashboard";
    Vendor myVendor = (Vendor) request.getAttribute("myVendor");
    @SuppressWarnings("unchecked")
    List<MenuItem> menuItems = (List<MenuItem>) request.getAttribute("menuItems");
    @SuppressWarnings("unchecked")
    Map<String, Inventory> stockByItemId = (Map<String, Inventory>) request.getAttribute("stockByItemId");
    @SuppressWarnings("unchecked")
    List<LowStockAlert> activeAlerts = (List<LowStockAlert>) request.getAttribute("activeAlerts");
    @SuppressWarnings("unchecked")
    List<StockLog> recentLogs = (List<StockLog>) request.getAttribute("recentLogs");

    int totalItems = menuItems == null ? 0 : menuItems.size();
    int availableItemCount = request.getAttribute("availableItemCount") instanceof Integer
            ? (Integer) request.getAttribute("availableItemCount") : 0;
    int soldOutItemCount = request.getAttribute("soldOutItemCount") instanceof Integer
            ? (Integer) request.getAttribute("soldOutItemCount") : 0;
    int totalStockUnits = request.getAttribute("totalStockUnits") instanceof Integer
            ? (Integer) request.getAttribute("totalStockUnits") : 0;
    int lowStockCount = request.getAttribute("lowStockCount") instanceof Integer
            ? (Integer) request.getAttribute("lowStockCount") : 0;
    int activeAlertCount = request.getAttribute("activeAlertCount") instanceof Integer
            ? (Integer) request.getAttribute("activeAlertCount") : 0;
%>
<%@include file="_vendor_header.jspf"%>

<% if (myVendor == null) { %>
    <section class="vp-setup-wrap">
        <div class="vp-panel">
            <div class="vp-panel-head">
                <h2>Set Up Your Stall</h2>
            </div>
            <div class="vp-panel-body">
                <p class="vp-subtitle" style="margin-bottom:1rem;">Your vendor account does not have a stall yet. Create your shop below to start managing dishes and stock.</p>
                <form action="<%= ctx %>/vendor/vendors" method="post" class="vp-form-stack">
                    <input type="hidden" name="action" value="create">
                    <label class="vp-field">
                        <span>Stall Name</span>
                        <input type="text" name="vendorName" class="vp-input" required maxlength="120"
                               placeholder="e.g. Warung Selera Kampus">
                    </label>
                    <label class="vp-check">
                        <input type="checkbox" name="isOpen" value="1" checked>
                        <span>Open for orders right away</span>
                    </label>
                    <div class="vp-actions">
                        <button type="submit" class="vp-btn vp-btn-primary">Create Stall</button>
                    </div>
                </form>
            </div>
        </div>
    </section>
<% } else { %>
    <div class="vp-topbar">
        <div>
            <h1><%= esc(myVendor.getVendorName()) %></h1>
            <p class="vp-subtitle">
                <span class="vp-dot <%= myVendor.isOpen() ? "vp-dot-ok" : "vp-dot-err" %>">
                    <%= myVendor.isOpen() ? "Open for orders" : "Closed" %>
                </span>
                <span class="vp-meta-sep">&bull;</span>
                <span class="vp-id"><%= esc(myVendor.getVendorId()) %></span>
            </p>
        </div>
        <div class="vp-actions">
            <form action="<%= ctx %>/vendor/vendors" method="post">
                <input type="hidden" name="action" value="toggle">
                <input type="hidden" name="returnTo" value="dashboard">
                <button type="submit" class="vp-btn <%= myVendor.isOpen() ? "vp-btn-danger" : "vp-btn-secondary" %>">
                    <%= myVendor.isOpen() ? "Close Stall" : "Open Stall" %>
                </button>
            </form>
            <a class="vp-btn vp-btn-secondary" href="<%= ctx %>/vendor/inventory">Update Stock</a>
            <a class="vp-btn vp-btn-primary" href="<%= ctx %>/vendor/menu?new=1">+ Add Menu Item</a>
        </div>
    </div>

    <section class="vp-kpi-strip" aria-label="Shop summary">
        <div class="vp-kpi">
            <div class="vp-kpi-label">Available Menu</div>
            <div class="vp-kpi-value"><%= availableItemCount %> / <%= totalItems %></div>
            <div class="vp-kpi-meta"><%= soldOutItemCount > 0 ? soldOutItemCount + " sold out" : "All listed items ready" %></div>
        </div>
        <div class="vp-kpi">
            <div class="vp-kpi-label">Stock Units</div>
            <div class="vp-kpi-value"><%= totalStockUnits %></div>
            <div class="vp-kpi-meta">Total portions on hand</div>
        </div>
        <div class="vp-kpi">
            <div class="vp-kpi-label">Low Stock</div>
            <div class="vp-kpi-value <%= lowStockCount > 0 ? "is-warn" : "" %>"><%= lowStockCount %></div>
            <div class="vp-kpi-meta">At or below min level</div>
        </div>
        <div class="vp-kpi">
            <div class="vp-kpi-label">Active Alerts</div>
            <div class="vp-kpi-value <%= activeAlertCount > 0 ? "is-alert" : "" %>"><%= activeAlertCount %></div>
            <div class="vp-kpi-meta"><%= activeAlertCount > 0 ? "Needs restock review" : "All levels healthy" %></div>
        </div>
    </section>

    <div class="vp-grid-main">
        <section class="vp-panel">
            <div class="vp-panel-head">
                <h2>Your Menu &amp; Live Stock</h2>
                <a class="vp-link-subtle" href="<%= ctx %>/vendor/menu">Manage menu</a>
            </div>
            <div class="vp-table-scroll">
                <table class="vp-table vp-table-stack">
                    <thead>
                        <tr>
                            <th scope="col">Item</th>
                            <th scope="col">Category</th>
                            <th scope="col" class="num">Price</th>
                            <th scope="col" class="num">Stock</th>
                            <th scope="col">Status</th>
                            <th scope="col" class="num">Quick Toggle</th>
                        </tr>
                    </thead>
                    <tbody>
                    <% if (menuItems != null && !menuItems.isEmpty()) {
                        for (MenuItem m : menuItems) {
                            Inventory inv = stockByItemId != null ? stockByItemId.get(m.getItemId()) : null;
                            boolean low = (inv != null && inv.isLowStock());
                            String st = m.getAvailabilityStatus();
                            String dotClass = "AVAILABLE".equals(st) ? "vp-dot-ok"
                                    : ("SOLD_OUT".equals(st) ? "vp-dot-err" : "vp-dot-muted");
                            String stLabel = "AVAILABLE".equals(st) ? "Available"
                                    : ("SOLD_OUT".equals(st) ? "Sold Out" : "Hidden"); %>
                        <tr class="<%= low ? "row-warn" : "" %>">
                            <td class="vp-cell-primary" data-label="Item">
                                <div class="vp-item-cell">
                                    <img src="<%= ctx %>/vendor/menu-image?itemId=<%= esc(m.getItemId()) %>" alt="<%= esc(m.getItemName()) %>" width="46" height="46" class="vp-thumb" loading="lazy">
                                    <div>
                                        <strong><%= esc(m.getItemName()) %></strong><br>
                                        <span class="vp-id"><%= esc(m.getItemId()) %></span>
                                    </div>
                                </div>
                            </td>
                            <td data-label="Category"><%= esc(m.getCategoryName()) %></td>
                            <td class="num" data-label="Price">RM <%= esc(m.getPrice()) %></td>
                            <td class="num" data-label="Stock">
                                <%= inv != null ? inv.getCurrentStock() : "-" %>
                            </td>
                            <td data-label="Status">
                                <span class="vp-dot <%= dotClass %>"><%= stLabel %></span>
                            </td>
                            <td class="num vp-cell-actions">
                                <form action="<%= ctx %>/vendor/menu" method="post">
                                    <input type="hidden" name="action" value="toggleAvailability">
                                    <input type="hidden" name="returnTo" value="dashboard">
                                    <input type="hidden" name="itemId" value="<%= esc(m.getItemId()) %>">
                                    <input type="hidden" name="currentStatus" value="<%= esc(st) %>">
                                    <button type="submit" class="vp-btn vp-btn-secondary vp-btn-sm">
                                        <%= "AVAILABLE".equals(st) ? "Sold Out" : "Available" %>
                                    </button>
                                </form>
                            </td>
                        </tr>
                    <%  }
                       } else { %>
                        <tr><td colspan="6" class="vp-empty">No menu items yet. Click <strong>+ Add Menu Item</strong> to list your first dish.</td></tr>
                    <% } %>
                    </tbody>
                </table>
            </div>
        </section>

        <div class="vp-stack-col">
            <section class="vp-panel">
                <div class="vp-panel-head">
                    <h2>Low-Stock Alerts</h2>
                    <a class="vp-link-subtle" href="<%= ctx %>/vendor/alerts?status=ACTIVE">All alerts</a>
                </div>
                <% if (activeAlerts != null && !activeAlerts.isEmpty()) { %>
                    <ul class="vp-alert-list">
                    <% for (LowStockAlert a : activeAlerts) { %>
                        <li>
                            <div>
                                <div class="vp-alert-title"><%= esc(a.getItemName()) %></div>
                                <div class="vp-alert-msg"><%= a.getCurrentStock() %> left &middot; min <%= a.getMinStockLevel() %></div>
                            </div>
                            <form action="<%= ctx %>/vendor/alerts" method="post">
                                <input type="hidden" name="action" value="resolve">
                                <input type="hidden" name="returnTo" value="dashboard">
                                <input type="hidden" name="alertId" value="<%= esc(a.getAlertId()) %>">
                                <button type="submit" class="vp-btn vp-btn-secondary vp-btn-sm">Resolve</button>
                            </form>
                        </li>
                    <% } %>
                    </ul>
                <% } else { %>
                    <div class="vp-empty">All stock levels are healthy.</div>
                <% } %>
            </section>

            <section class="vp-panel">
                <div class="vp-panel-head">
                    <h2>Recent Stock Activity</h2>
                    <a class="vp-link-subtle" href="<%= ctx %>/vendor/stock-logs">Full history</a>
                </div>
                <% if (recentLogs != null && !recentLogs.isEmpty()) { %>
                    <ul class="vp-alert-list">
                    <% for (StockLog log : recentLogs) {
                        boolean positive = log.getQuantityChanged() >= 0; %>
                        <li>
                            <div>
                                <div class="vp-alert-title"><%= esc(log.getItemName()) %></div>
                                <div class="vp-alert-msg"><%= esc(log.getReason() == null ? log.getChangeType() : log.getReason()) %></div>
                            </div>
                            <div class="<%= positive ? "vp-delta-pos" : "vp-delta-neg" %>">
                                <%= positive ? "+" + log.getQuantityChanged() : log.getQuantityChanged() %>
                            </div>
                        </li>
                    <% } %>
                    </ul>
                <% } else { %>
                    <div class="vp-empty">No stock movements recorded yet.</div>
                <% } %>
            </section>
        </div>
    </div>
<% } %>

<%@include file="_vendor_footer.jspf"%>
