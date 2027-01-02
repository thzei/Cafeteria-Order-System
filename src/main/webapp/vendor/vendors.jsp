<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="com.cafeteria.vendor.Vendor"%>
<%
    String pageTitle = "My Stall";
    String activeTab = "vendors";
    Vendor myVendor = (Vendor) request.getAttribute("myVendor");
    int menuCount = request.getAttribute("menuCount") instanceof Integer
            ? (Integer) request.getAttribute("menuCount") : 0;
    int inventoryCount = request.getAttribute("inventoryCount") instanceof Integer
            ? (Integer) request.getAttribute("inventoryCount") : 0;
    int activeAlertCount = request.getAttribute("activeAlertCount") instanceof Integer
            ? (Integer) request.getAttribute("activeAlertCount") : 0;
%>
<%@include file="_vendor_header.jspf"%>

    <div class="vp-topbar">
        <div>
            <h1>My Stall</h1>
            <p class="vp-subtitle">Update your stall name and control whether your shop accepts orders.</p>
        </div>
        <% if (myVendor != null) { %>
        <div class="vp-actions">
            <form action="<%= ctx %>/vendor/vendors" method="post">
                <input type="hidden" name="action" value="toggle">
                <button type="submit" class="vp-btn <%= myVendor.isOpen() ? "vp-btn-danger" : "vp-btn-primary" %>">
                    <%= myVendor.isOpen() ? "Close Stall Now" : "Open Stall Now" %>
                </button>
            </form>
        </div>
        <% } %>
    </div>

    <% if (myVendor != null) { %>
    <div class="vp-grid-crud">
        <section class="vp-panel">
            <div class="vp-panel-head">
                <h2>Stall Details</h2>
                <span class="vp-id"><%= esc(myVendor.getVendorId()) %></span>
            </div>
            <div class="vp-panel-body">
                <form action="<%= ctx %>/vendor/vendors" method="post" class="vp-form-stack">
                    <input type="hidden" name="action" value="update">
                    <label class="vp-field">
                        <span>Stall Name</span>
                        <input type="text" name="vendorName" class="vp-input" required maxlength="120"
                               value="<%= esc(myVendor.getVendorName()) %>">
                    </label>
                    <label class="vp-check">
                        <input type="checkbox" name="isOpen" value="1" <%= myVendor.isOpen() ? "checked" : "" %>>
                        <span>Open for customer orders</span>
                    </label>
                    <div class="vp-actions">
                        <button type="submit" class="vp-btn vp-btn-primary">Save Changes</button>
                        <a class="vp-btn vp-btn-secondary" href="<%= ctx %>/vendor/dashboard">Back to Overview</a>
                    </div>
                </form>
            </div>
        </section>

        <aside class="vp-panel">
            <div class="vp-panel-head">
                <h2>Shop Summary</h2>
            </div>
            <ul class="vp-alert-list">
                <li>
                    <span class="vp-alert-msg">Current Status</span>
                    <span class="vp-dot <%= myVendor.isOpen() ? "vp-dot-ok" : "vp-dot-err" %>">
                        <%= myVendor.isOpen() ? "Open" : "Closed" %>
                    </span>
                </li>
                <li>
                    <span class="vp-alert-msg">Menu Items</span>
                    <strong><%= menuCount %></strong>
                </li>
                <li>
                    <span class="vp-alert-msg">Tracked Stock Items</span>
                    <strong><%= inventoryCount %></strong>
                </li>
                <li>
                    <span class="vp-alert-msg">Active Alerts</span>
                    <strong><%= activeAlertCount %></strong>
                </li>
            </ul>
        </aside>
    </div>
    <% } %>

<%@include file="_vendor_footer.jspf"%>
