<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@include file="../includes/header.jsp"%>

<div class="card">
    <span class="badge badge-p2">Phase 1 (Tables) &amp; Phase 2 (Cart/Order) &bull; branch: awliya</span>
    <h1>Tables, Multi-Vendor Cart &amp; Order Tracking</h1>
    <p><strong>Owner:</strong> Awliya Quwaidir bin Alias</p>
    <p><strong>Package:</strong> <code>com.cafeteria.order</code> &bull; <strong>JSP Folder:</strong> <code>webapp/order/</code></p>
    <p><strong>Classes:</strong> DiningTable, CartService, Cart, VendorCartGroup, CartItem, Order, StallOrder, Notification</p>
    <a class="btn" href="<%= ctx %>/index.jsp">Back to Home</a>
</div>

<%@include file="../includes/footer.jsp"%>
