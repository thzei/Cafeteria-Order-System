<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.util.List, com.cafeteria.vendor.LowStockAlert"%>
<%
    String pageTitle = "Low-Stock Alerts";
    String activeTab = "alerts";
    @SuppressWarnings("unchecked")
    List<LowStockAlert> alerts = (List<LowStockAlert>) request.getAttribute("alerts");
    String filterStatus = (String) request.getAttribute("filterStatus");
    if (filterStatus == null) filterStatus = "ALL";
    Integer activeAlertCount = (Integer) request.getAttribute("activeAlertCount");
    int alertCount = activeAlertCount == null ? 0 : activeAlertCount;
%>
<%@include file="_vendor_header.jspf"%>

    <div class="vp-topbar">
        <div>
            <h1>Low-Stock Alerts</h1>
            <p class="vp-subtitle">Items that fell at or below their minimum stock threshold.</p>
        </div>
        <div class="vp-actions">
            <a class="vp-btn vp-btn-secondary <%= "ACTIVE".equals(filterStatus) ? "is-selected" : "" %>"
               href="<%= ctx %>/vendor/alerts?status=ACTIVE">Active (<%= alertCount %>)</a>
            <a class="vp-btn vp-btn-secondary <%= "RESOLVED".equals(filterStatus) ? "is-selected" : "" %>"
               href="<%= ctx %>/vendor/alerts?status=RESOLVED">Resolved</a>
            <a class="vp-btn vp-btn-secondary <%= "ALL".equals(filterStatus) ? "is-selected" : "" %>"
               href="<%= ctx %>/vendor/alerts?status=ALL">All</a>
        </div>
    </div>

    <section class="vp-panel">
        <div class="vp-table-scroll">
            <table class="vp-table vp-table-stack">
                <thead>
                    <tr>
                        <th scope="col">Item</th>
                        <th scope="col">Alert</th>
                        <th scope="col" class="num">Stock / Min</th>
                        <th scope="col">Status</th>
                        <th scope="col">Timestamps</th>
                        <th scope="col" class="num">Action</th>
                    </tr>
                </thead>
                <tbody>
                <% if (alerts != null && !alerts.isEmpty()) {
                    for (LowStockAlert a : alerts) {
                        boolean active = "ACTIVE".equals(a.getStatus()); %>
                    <tr class="<%= active ? "row-warn" : "" %>">
                        <td class="vp-cell-primary" data-label="Item">
                            <strong><%= esc(a.getItemName()) %></strong><br>
                            <span class="vp-id"><%= esc(a.getAlertId()) %></span>
                        </td>
                        <td data-label="Alert"><%= esc(a.getAlertMessage()) %></td>
                        <td class="num" data-label="Stock / Min"><%= a.getCurrentStock() %> / <%= a.getMinStockLevel() %></td>
                        <td data-label="Status">
                            <span class="vp-dot <%= active ? "vp-dot-err" : "vp-dot-ok" %>">
                                <%= active ? "Active" : "Resolved" %>
                            </span>
                        </td>
                        <td data-label="Timestamps">
                            <span>Created: <%= esc(a.getCreatedAt()) %></span>
                            <% if (a.getResolvedAt() != null) { %>
                                <br><span class="vp-item-desc">Resolved: <%= esc(a.getResolvedAt()) %></span>
                            <% } %>
                        </td>
                        <td class="num vp-cell-actions">
                            <% if (active) { %>
                                <form action="<%= ctx %>/vendor/alerts" method="post">
                                    <input type="hidden" name="action" value="resolve">
                                    <input type="hidden" name="alertId" value="<%= esc(a.getAlertId()) %>">
                                    <button type="submit" class="vp-btn vp-btn-primary vp-btn-sm">Resolve</button>
                                </form>
                            <% } else { %>
                                <span class="vp-id">-</span>
                            <% } %>
                        </td>
                    </tr>
                <%  }
                   } else { %>
                    <tr><td colspan="6" class="vp-empty">No alerts in this view.</td></tr>
                <% } %>
                </tbody>
            </table>
        </div>
    </section>

<%@include file="_vendor_footer.jspf"%>
