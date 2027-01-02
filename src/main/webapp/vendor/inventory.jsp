<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.util.List, com.cafeteria.vendor.Inventory"%>
<%
    String pageTitle = "Inventory";
    String activeTab = "inventory";
    @SuppressWarnings("unchecked")
    List<Inventory> inventoryList = (List<Inventory>) request.getAttribute("inventoryList");
    Integer activeAlertCount = (Integer) request.getAttribute("activeAlertCount");
    int alertCount = activeAlertCount == null ? 0 : activeAlertCount;
%>
<%@include file="_vendor_header.jspf"%>

    <div class="vp-topbar">
        <div>
            <h1>Inventory</h1>
            <p class="vp-subtitle">Track stock counts, adjust minimum thresholds, and record restocks or deductions.</p>
        </div>
        <div class="vp-actions">
            <a class="vp-btn vp-btn-secondary" href="<%= ctx %>/vendor/stock-logs">Stock History</a>
            <a class="vp-btn <%= alertCount > 0 ? "vp-btn-danger" : "vp-btn-secondary" %>" href="<%= ctx %>/vendor/alerts?status=ACTIVE">
                Active Alerts (<%= alertCount %>)
            </a>
        </div>
    </div>

    <section class="vp-panel">
        <div class="vp-table-scroll">
            <table class="vp-table">
                <thead>
                    <tr>
                        <th>Item</th>
                        <th>Stall</th>
                        <th class="num">In Stock</th>
                        <th>Min Threshold</th>
                        <th>Status</th>
                        <th>Adjust Stock</th>
                    </tr>
                </thead>
                <tbody>
                <% if (inventoryList != null && !inventoryList.isEmpty()) {
                    for (Inventory inv : inventoryList) {
                        boolean outOfStock = inv.getCurrentStock() == 0;
                        boolean lowStock = !outOfStock && inv.isLowStock();
                        String dotClass = outOfStock ? "vp-dot-err" : (lowStock ? "vp-dot-warn" : "vp-dot-ok");
                        String statusLabel = outOfStock ? "Out of stock" : (lowStock ? "Low stock" : "In stock"); %>
                    <tr class="<%= (outOfStock || lowStock) ? "row-warn" : "" %>">
                        <td>
                            <strong><%= esc(inv.getItemName()) %></strong><br>
                            <span class="vp-id"><%= esc(inv.getInventoryId()) %></span>
                        </td>
                        <td><%= esc(inv.getVendorName()) %></td>
                        <td class="num"><strong><%= inv.getCurrentStock() %></strong></td>
                        <td>
                            <form action="<%= ctx %>/vendor/inventory" method="post" class="vp-inline-form">
                                <input type="hidden" name="action" value="updateMin">
                                <input type="hidden" name="inventoryId" value="<%= esc(inv.getInventoryId()) %>">
                                <input type="number" name="minStockLevel" min="0" value="<%= inv.getMinStockLevel() %>"
                                       class="vp-input vp-input-xs" aria-label="Minimum stock level">
                                <button type="submit" class="vp-btn vp-btn-secondary vp-btn-sm">Set</button>
                            </form>
                        </td>
                        <td>
                            <span class="vp-dot <%= dotClass %>"><%= statusLabel %></span>
                        </td>
                        <td>
                            <form action="<%= ctx %>/vendor/inventory" method="post" class="vp-inline-form">
                                <input type="hidden" name="inventoryId" value="<%= esc(inv.getInventoryId()) %>">
                                <input type="number" name="quantity" min="1" value="5" required
                                       class="vp-input vp-input-xs" aria-label="Quantity">
                                <input type="text" name="reason" placeholder="Reason"
                                       class="vp-input vp-input-reason" aria-label="Reason">
                                <button type="submit" name="action" value="restock" class="vp-btn vp-btn-primary vp-btn-sm">+ Restock</button>
                                <button type="submit" name="action" value="deduct" class="vp-btn vp-btn-danger vp-btn-sm">- Deduct</button>
                            </form>
                        </td>
                    </tr>
                <%  }
                   } else { %>
                    <tr><td colspan="6" class="vp-empty">No inventory records found.</td></tr>
                <% } %>
                </tbody>
            </table>
        </div>
    </section>

<%@include file="_vendor_footer.jspf"%>
