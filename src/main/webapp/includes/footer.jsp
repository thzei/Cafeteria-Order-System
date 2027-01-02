</main>
<footer class="footer">
    <span>Cafeteria Order System &bull; Campus Dining</span>
    <span class="footer-sep">&bull;</span>
    <span>Stall Operator? <a href="<%= ctx %>/vendor/index.jsp">Vendor Portal</a></span>
</footer>

<nav class="mobile-bottom-nav" aria-label="Mobile navigation">
    <a href="<%= ctx %>/index.jsp" class="<%= hdrUri.endsWith("/index.jsp") && !hdrUri.contains("/order/") && !hdrUri.contains("/venue/") && !hdrUri.contains("/payment/") && !hdrUri.contains("/auth/") && !hdrUri.contains("/engagement/") && !hdrUri.contains("/analytics/") ? "is-active" : "" %>">Home</a>
    <a href="<%= ctx %>/order/index.jsp" class="<%= hdrUri.contains("/order/") ? "is-active" : "" %>">Order</a>
    <a href="<%= ctx %>/venue/index.jsp" class="<%= hdrUri.contains("/venue/") ? "is-active" : "" %>">Tables</a>
    <a href="<%= ctx %>/payment/index.jsp" class="<%= hdrUri.contains("/payment/") ? "is-active" : "" %>">Pay</a>
</nav>
</body>
</html>
