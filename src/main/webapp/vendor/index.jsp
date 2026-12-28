<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@include file="../includes/header.jsp"%>

<div class="card">
    <span class="badge badge-p1">Phase 1 (Catalog) &amp; Phase 3 (Inventory) &bull; branch: haikal</span>
    <h1>Vendor Menu &amp; Inventory Management</h1>
    <p><strong>Owner:</strong> Awang Haikal bin Hasmadi</p>
    <p><strong>Package:</strong> <code>com.cafeteria.vendor</code> &bull; <strong>JSP Folder:</strong> <code>webapp/vendor/</code></p>
    <p><strong>Classes:</strong> Vendor, Category, MenuItem, Inventory, StockLog, LowStockAlert</p>
    <a class="btn" href="<%= ctx %>/index.jsp">Back to Home</a>
</div>

<%@include file="../includes/footer.jsp"%>
