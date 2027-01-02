<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%
    String ctx = request.getContextPath();
    Object sessionUser = session.getAttribute("username");
    boolean signedIn = (sessionUser != null && !sessionUser.toString().isBlank());
    String displayName = signedIn
            ? sessionUser.toString()
                    .replace("&", "&amp;")
                    .replace("<", "&lt;")
                    .replace(">", "&gt;")
                    .replace("\"", "&quot;")
            : "";
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Cafeteria Order System</title>
    <link rel="stylesheet" href="<%= ctx %>/assets/css/landing.css">
</head>
<body>
<header class="cs-header">
    <nav class="cs-nav" aria-label="Customer navigation">
        <a class="cs-brand" href="<%= ctx %>/index.jsp">Cafeteria Order System</a>

        <div class="cs-links">
            <a href="<%= ctx %>/order/index.jsp">Order</a>
            <a href="<%= ctx %>/venue/index.jsp">Tables &amp; Allergens</a>
            <a href="<%= ctx %>/payment/index.jsp">Payment</a>
            <a href="<%= ctx %>/engagement/index.jsp">Reviews &amp; Vouchers</a>
        </div>

        <div class="cs-auth">
            <a class="cs-portal-link" href="<%= ctx %>/vendor/index.jsp">Vendor Portal</a>
            <% if (signedIn) { %>
                <span class="cs-user">Hi, <strong><%= displayName %></strong></span>
                <a class="cs-btn cs-btn-secondary cs-btn-sm" href="<%= ctx %>/auth/logout">Sign Out</a>
            <% } else { %>
                <a class="cs-btn cs-btn-secondary cs-btn-sm" href="<%= ctx %>/auth/login.jsp">Sign In</a>
                <a class="cs-btn cs-btn-primary cs-btn-sm" href="<%= ctx %>/auth/register.jsp">Register</a>
            <% } %>
        </div>
    </nav>
</header>

<main class="cs-main">
    <section class="cs-hero">
        <div>
            <p class="cs-eyebrow">Campus Dining</p>
            <h1>Order fresh from campus stalls, without waiting in line.</h1>
            <p class="cs-lead">Browse daily dishes across cafeteria stalls, check table availability and allergen notes before you sit, and split bills straight from your phone.</p>
            <div class="cs-cta-row">
                <a class="cs-btn cs-btn-primary" href="<%= ctx %>/order/index.jsp">Start Ordering</a>
                <a class="cs-btn cs-btn-secondary" href="<%= ctx %>/venue/index.jsp">Check Live Tables</a>
            </div>
        </div>

        <aside class="cs-board" aria-label="Today's campus stalls">
            <div class="cs-board-head">
                <span>Today's Stalls</span>
                <span class="cs-board-open">Serving daily</span>
            </div>
            <ul class="cs-board-list">
                <li>
                    <div>
                        <div class="cs-stall-name">Warung Selera Kampus</div>
                        <div class="cs-stall-dish">Nasi Lemak Ayam Goreng</div>
                    </div>
                    <span class="cs-price">RM 8.50</span>
                </li>
                <li>
                    <div>
                        <div class="cs-stall-name">Noodle Express</div>
                        <div class="cs-stall-dish">Laksa Sarawak</div>
                    </div>
                    <span class="cs-price">RM 10.00</span>
                </li>
                <li>
                    <div>
                        <div class="cs-stall-name">Kopi &amp; Chill</div>
                        <div class="cs-stall-dish">Iced Kopi Latte</div>
                    </div>
                    <span class="cs-price">RM 6.50</span>
                </li>
            </ul>
            <div class="cs-board-foot">
                <span>Prices updated directly by stall operators</span>
                <a href="<%= ctx %>/order/index.jsp">Order now &rarr;</a>
            </div>
        </aside>
    </section>

    <section class="cs-services" aria-label="Customer features">
        <div class="cs-service">
            <div class="cs-step">01</div>
            <h2>Browse &amp; Order</h2>
            <p>Add dishes from your preferred stall to one cart and follow your order status until it is ready for pickup.</p>
            <div class="cs-service-links">
                <a class="cs-text-link" href="<%= ctx %>/order/index.jsp">Go to Orders &rarr;</a>
            </div>
        </div>
        <div class="cs-service">
            <div class="cs-step">02</div>
            <h2>Live Tables &amp; Allergens</h2>
            <p>Spot open seating during lunch peak hours and review allergen notices on dishes before placing an order.</p>
            <div class="cs-service-links">
                <a class="cs-text-link" href="<%= ctx %>/venue/index.jsp">View Tables &amp; Allergens &rarr;</a>
            </div>
        </div>
        <div class="cs-service">
            <div class="cs-step">03</div>
            <h2>Split Bills &amp; Rewards</h2>
            <p>Settle payments individually or split with friends, apply available vouchers, and rate meals after dining.</p>
            <div class="cs-service-links">
                <a class="cs-text-link" href="<%= ctx %>/payment/index.jsp">Payment &rarr;</a>
                <a class="cs-text-link" href="<%= ctx %>/engagement/index.jsp">Reviews &amp; Vouchers &rarr;</a>
            </div>
        </div>
    </section>

    <section class="cs-vendor-band" aria-label="Vendor portal access">
        <div>
            <h2>For Stall Operators &amp; Kitchen Staff</h2>
            <p>Manage stall hours, categories, daily menus, stock quantities, and low-stock alerts inside the dedicated vendor workspace.</p>
        </div>
        <div class="cs-cta-row">
            <a class="cs-btn cs-btn-inverse" href="<%= ctx %>/vendor/index.jsp">Open Vendor Portal</a>
            <a class="cs-btn cs-btn-ghost" href="<%= ctx %>/analytics/index.jsp">Sales Analytics</a>
        </div>
    </section>
</main>

<footer class="cs-footer">
    Cafeteria Order System &bull; Campus Dining &amp; Stall Management
</footer>
</body>
</html>
