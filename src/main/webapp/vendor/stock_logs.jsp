<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.util.List, com.cafeteria.vendor.StockLog"%>
<%
    String pageTitle = "Stock History";
    String activeTab = "logs";
    @SuppressWarnings("unchecked")
    List<StockLog> stockLogs = (List<StockLog>) request.getAttribute("stockLogs");
    String filterInventoryId = (String) request.getAttribute("filterInventoryId");
%>
<%@include file="_vendor_header.jspf"%>

    <div class="vp-topbar">
        <div>
            <h1>Stock History</h1>
            <p class="vp-subtitle">Audit log of all restocks, deductions, and manual stock adjustments.</p>
        </div>
        <div class="vp-actions">
            <% if (filterInventoryId != null && !filterInventoryId.isBlank()) { %>
                <a class="vp-btn vp-btn-secondary" href="<%= ctx %>/vendor/stock-logs">Show All Items</a>
            <% } %>
            <a class="vp-btn vp-btn-secondary" href="<%= ctx %>/vendor/inventory">Back to Inventory</a>
        </div>
    </div>

    <section class="vp-panel">
        <div class="vp-table-scroll">
            <table class="vp-table vp-table-stack">
                <thead>
                    <tr>
                        <th scope="col">Timestamp</th>
                        <th scope="col">Item</th>
                        <th scope="col">Type</th>
                        <th scope="col" class="num">Change</th>
                        <th scope="col">Order Ref</th>
                        <th scope="col">Reason</th>
                    </tr>
                </thead>
                <tbody>
                <% if (stockLogs != null && !stockLogs.isEmpty()) {
                    for (StockLog log : stockLogs) {
                        boolean positive = log.getQuantityChanged() >= 0; %>
                    <tr>
                        <td data-label="Timestamp"><%= esc(log.getCreatedAt()) %></td>
                        <td class="vp-cell-primary" data-label="Item">
                            <strong><%= esc(log.getItemName()) %></strong><br>
                            <span class="vp-id"><%= esc(log.getLogId()) %></span>
                        </td>
                        <td data-label="Type">
                            <span class="vp-dot <%= positive ? "vp-dot-ok" : "vp-dot-err" %>">
                                <%= esc(log.getChangeType()) %>
                            </span>
                        </td>
                        <td class="num <%= positive ? "vp-delta-pos" : "vp-delta-neg" %>" data-label="Change">
                            <%= positive ? "+" + log.getQuantityChanged() : log.getQuantityChanged() %>
                        </td>
                        <td data-label="Order Ref"><span class="vp-id"><%= log.getOrderId() == null ? "-" : esc(log.getOrderId()) %></span></td>
                        <td data-label="Reason"><%= log.getReason() == null ? "-" : esc(log.getReason()) %></td>
                    </tr>
                <%  }
                   } else { %>
                    <tr><td colspan="6" class="vp-empty">No stock activity recorded yet.</td></tr>
                <% } %>
                </tbody>
            </table>
        </div>
    </section>

<%@include file="_vendor_footer.jspf"%>
