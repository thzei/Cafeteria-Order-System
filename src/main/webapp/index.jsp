<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@include file="includes/header.jsp"%>

<section class="hero">
    <h1>Cafeteria Order System</h1>
    <p>Starter NetBeans 25 Maven Jakarta EE 11 Web Application container. Each teammate develops inside their own package, JSP folder, and Git branch.</p>
</section>

<section class="grid">
    <div class="card">
        <span class="badge badge-p1">Phase 1 &bull; branch: edler</span>
        <h3>Auth &amp; OTP Verification</h3>
        <p>Owner: Edler Miroslav Edward *<br>Package: <code>com.cafeteria.auth</code></p>
        <a class="btn" href="<%= ctx %>/auth/index.jsp">Open Module</a>
    </div>
    <div class="card">
        <span class="badge badge-p1">Phase 1 &amp; 3 &bull; branch: haikal</span>
        <h3>Vendor, Menu &amp; Inventory</h3>
        <p>Owner: Awang Haikal bin Hasmadi<br>Package: <code>com.cafeteria.vendor</code></p>
        <a class="btn" href="<%= ctx %>/vendor/index.jsp">Open Module</a>
    </div>
    <div class="card">
        <span class="badge badge-p2">Phase 1 &amp; 2 &bull; branch: awliya</span>
        <h3>Tables, Cart &amp; Order Tracking</h3>
        <p>Owner: Awliya Quwaidir bin Alias<br>Package: <code>com.cafeteria.order</code></p>
        <a class="btn" href="<%= ctx %>/order/index.jsp">Open Module</a>
    </div>
    <div class="card">
        <span class="badge badge-p2">Phase 2 &bull; branch: hasya</span>
        <h3>Payment &amp; Split Bill</h3>
        <p>Owner: Hasya Damia Husna binti Mazrul<br>Package: <code>com.cafeteria.payment</code></p>
        <a class="btn" href="<%= ctx %>/payment/index.jsp">Open Module</a>
    </div>
    <div class="card">
        <span class="badge badge-p3">Phase 3 &bull; branch: afif</span>
        <h3>Sales, Peak Hours &amp; Recs</h3>
        <p>Owner: Afif Firdaus bin Tamizi *<br>Package: <code>com.cafeteria.analytics</code></p>
        <a class="btn" href="<%= ctx %>/analytics/index.jsp">Open Module</a>
    </div>
    <div class="card">
        <span class="badge badge-p3">Phase 3 &bull; branch: mirzan</span>
        <h3>Allergens &amp; Live Tables</h3>
        <p>Owner: Mirzan bin Bolhasan<br>Package: <code>com.cafeteria.venue</code></p>
        <a class="btn" href="<%= ctx %>/venue/index.jsp">Open Module</a>
    </div>
    <div class="card">
        <span class="badge badge-p3">Phase 3 &bull; branch: azfar</span>
        <h3>Reviews, Ratings &amp; Vouchers</h3>
        <p>Owner: Muhamad Azfar Aniq bin Saffery<br>Package: <code>com.cafeteria.engagement</code></p>
        <a class="btn" href="<%= ctx %>/engagement/index.jsp">Open Module</a>
    </div>
</section>

<%@include file="includes/footer.jsp"%>
