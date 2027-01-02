<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%
    String pageTitle = "Welcome";
    String activeTab = "welcome";
%>
<%@include file="_vendor_header.jspf"%>

    <section class="vp-welcome">
        <p class="vp-eyebrow">Vendor Portal</p>
        <% if (vpSignedIn) { %>
            <h1>Welcome back, <%= esc(vpSessionUser) %>.</h1>
        <% } else { %>
            <h1>Manage your stalls, daily menu, and kitchen stock.</h1>
        <% } %>
        <p class="vp-lead">A dedicated workspace for cafeteria stall operators to open or close stalls, keep menu prices current, track stock levels, and act on low-stock alerts.</p>
        <div class="vp-actions">
            <a class="vp-btn vp-btn-primary" href="<%= ctx %>/vendor/dashboard">Open Operations Dashboard</a>
            <a class="vp-btn vp-btn-secondary" href="<%= ctx %>/vendor/menu">Manage Menu Catalog</a>
            <a class="vp-btn vp-btn-secondary" href="<%= ctx %>/vendor/inventory">Check Inventory</a>
        </div>
    </section>

    <section class="vp-workflow-band" aria-label="Shift workflow">
        <div class="vp-workflow-step">
            <div class="vp-step-no">01</div>
            <h2>Stall &amp; Category Setup</h2>
            <p>Register stalls, toggle open or closed status during service hours, and maintain shared food categories.</p>
            <div class="vp-actions">
                <a class="vp-link-subtle" href="<%= ctx %>/vendor/vendors">Stalls &rarr;</a>
                <a class="vp-link-subtle" href="<%= ctx %>/vendor/categories">Categories &rarr;</a>
            </div>
        </div>
        <div class="vp-workflow-step">
            <div class="vp-step-no">02</div>
            <h2>Menu &amp; Pricing</h2>
            <p>Add new dishes, update RM prices, filter the catalog by stall or category, and mark sold-out items immediately.</p>
            <div class="vp-actions">
                <a class="vp-link-subtle" href="<%= ctx %>/vendor/menu">Menu Catalog &rarr;</a>
            </div>
        </div>
        <div class="vp-workflow-step">
            <div class="vp-step-no">03</div>
            <h2>Kitchen Stock &amp; Alerts</h2>
            <p>Record restocks or deductions, review the full stock change history, and clear low-stock alerts once replenished.</p>
            <div class="vp-actions">
                <a class="vp-link-subtle" href="<%= ctx %>/vendor/inventory">Inventory &rarr;</a>
                <a class="vp-link-subtle" href="<%= ctx %>/vendor/stock-logs">Stock Logs &rarr;</a>
                <a class="vp-link-subtle" href="<%= ctx %>/vendor/alerts">Alerts &rarr;</a>
            </div>
        </div>
    </section>

    <div class="vp-shortcuts">
        <span>Need sales figures or peak-hour trends? <a class="vp-link-subtle" href="<%= ctx %>/analytics/index.jsp">Open Sales Analytics &rarr;</a></span>
        <a class="vp-link-subtle" href="<%= ctx %>/index.jsp">&larr; Return to Customer Storefront</a>
    </div>

<%@include file="_vendor_footer.jspf"%>
