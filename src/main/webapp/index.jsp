<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.sql.Connection, java.sql.PreparedStatement, java.sql.ResultSet, java.sql.SQLException, java.util.ArrayList, java.util.List, java.math.BigDecimal, com.cafeteria.util.DBConnection"%>
<%!
    private String escLanding(Object value) {
        if (value == null) return "";
        return value.toString()
                .replace("&", "&amp;")
                .replace("<", "&lt;")
                .replace(">", "&gt;")
                .replace("\"", "&quot;");
    }
%>
<%
    String ctx = request.getContextPath();
    Object sessionUser = session.getAttribute("username");
    Object sessionRole = session.getAttribute("role");
    boolean signedIn = (sessionUser != null && !sessionUser.toString().isBlank());
    boolean isVendor = (sessionRole != null && "VENDOR".equalsIgnoreCase(sessionRole.toString()));

    List<String[]> featuredItems = new ArrayList<>();
    String spotlightSql = "SELECT m.item_id, v.vendor_name, m.item_name, m.description, m.price "
            + "FROM menu_items m "
            + "JOIN vendors v ON m.vendor_id = v.vendor_id "
            + "WHERE v.is_open = 1 AND m.availability_status = 'AVAILABLE' "
            + "ORDER BY v.vendor_name ASC, m.item_name ASC "
            + "LIMIT 3";
    try (Connection conn = DBConnection.getConnection();
         PreparedStatement stmt = conn.prepareStatement(spotlightSql);
         ResultSet rs = stmt.executeQuery()) {
        while (rs.next()) {
            BigDecimal price = rs.getBigDecimal("price");
            String desc = rs.getString("description");
            featuredItems.add(new String[] {
                rs.getString("item_id"),
                rs.getString("vendor_name"),
                rs.getString("item_name"),
                desc == null ? "" : desc,
                price == null ? "0.00" : String.format("%.2f", price)
            });
        }
    } catch (SQLException ignored) {
        // Fallback to calm empty state if database or tables are not initialized yet.
    }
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
            <% if (isVendor) { %>
                <a class="cs-portal-link" href="<%= ctx %>/vendor/index.jsp">Vendor Portal</a>
            <% } %>
            <% if (signedIn) { %>
                <span class="cs-user">Hi, <strong><%= escLanding(sessionUser) %></strong></span>
                <a class="cs-btn cs-btn-secondary cs-btn-sm" href="<%= ctx %>/auth/logout">Sign Out</a>
            <% } else { %>
                <a class="cs-btn cs-btn-secondary cs-btn-sm" href="<%= ctx %>/auth/login.jsp">Sign In</a>
                <a class="cs-btn cs-btn-primary cs-btn-sm cs-hide-mobile" href="<%= ctx %>/auth/register.jsp">Register</a>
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

        <aside class="cs-board" aria-label="Featured dishes from open stalls">
            <div class="cs-board-head">
                <span>Featured Today</span>
                <span class="cs-board-open">From open stalls</span>
            </div>
            <% if (!featuredItems.isEmpty()) { %>
                <ul class="cs-board-list">
                <% for (String[] row : featuredItems) { %>
                    <li>
                        <div class="cs-board-item">
                            <img src="<%= ctx %>/vendor/menu-image?itemId=<%= escLanding(row[0]) %>" alt="<%= escLanding(row[2]) %>" width="52" height="52" class="cs-dish-thumb" loading="lazy">
                            <div class="cs-board-info">
                                <div class="cs-stall-eyebrow"><%= escLanding(row[1]) %></div>
                                <div class="cs-stall-name"><%= escLanding(row[2]) %></div>
                                <% if (!row[3].isBlank()) { %>
                                    <div class="cs-stall-dish"><%= escLanding(row[3]) %></div>
                                <% } %>
                            </div>
                        </div>
                        <span class="cs-price">RM <%= escLanding(row[4]) %></span>
                    </li>
                <% } %>
                </ul>
            <% } else { %>
                <div class="cs-board-empty">No featured dishes available right now. Check back during operating hours.</div>
            <% } %>
            <div class="cs-board-foot">
                <a class="cs-board-foot-muted" href="<%= ctx %>/engagement/index.jsp">Reviews &amp; Vouchers</a>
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
</main>

<footer class="cs-footer">
    <span>Cafeteria Order System &bull; Campus Dining</span>
    <span class="cs-footer-sep">&bull;</span>
    <span>Stall Operator? <a href="<%= ctx %>/vendor/index.jsp">Vendor Portal</a></span>
</footer>

<nav class="cs-mobile-bar" aria-label="Mobile navigation">
    <a href="<%= ctx %>/index.jsp" class="is-active">Home</a>
    <a href="<%= ctx %>/order/index.jsp">Order</a>
    <a href="<%= ctx %>/venue/index.jsp">Tables</a>
    <a href="<%= ctx %>/payment/index.jsp">Pay</a>
</nav>
</body>
</html>
