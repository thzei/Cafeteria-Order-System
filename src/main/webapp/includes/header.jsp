<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%
    String ctx = request.getContextPath();
    String hdrUri = request.getRequestURI();
    Object hdrSessionUser = session.getAttribute("username");
    Object hdrRole = session.getAttribute("role");
    boolean hdrSignedIn = (hdrSessionUser != null && !hdrSessionUser.toString().isBlank());
    boolean hdrIsVendor = (hdrRole != null && "VENDOR".equalsIgnoreCase(hdrRole.toString()));
    String hdrDisplayName = hdrSignedIn
            ? hdrSessionUser.toString()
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
    <link rel="stylesheet" href="<%= ctx %>/assets/css/style.css">
</head>
<body>
<header class="site-header">
    <nav class="navbar" aria-label="Customer navigation">
        <a class="navbar-brand" href="<%= ctx %>/index.jsp">Cafeteria Order System</a>

        <div class="navbar-links">
            <a href="<%= ctx %>/order/index.jsp" class="<%= hdrUri.contains("/order/") ? "is-active" : "" %>">Order</a>
            <a href="<%= ctx %>/venue/index.jsp" class="<%= hdrUri.contains("/venue/") ? "is-active" : "" %>">Tables &amp; Allergens</a>
            <a href="<%= ctx %>/payment/index.jsp" class="<%= hdrUri.contains("/payment/") ? "is-active" : "" %>">Payment</a>
            <a href="<%= ctx %>/engagement/index.jsp" class="<%= hdrUri.contains("/engagement/") ? "is-active" : "" %>">Reviews &amp; Vouchers</a>
        </div>

        <div class="navbar-auth">
            <% if (hdrIsVendor) { %>
                <a class="navbar-portal-link" href="<%= ctx %>/vendor/index.jsp">Vendor Portal</a>
            <% } %>
            <% if (hdrSignedIn) { %>
                <span class="navbar-user"><%= hdrDisplayName %></span>
                <a class="nav-btn nav-btn-secondary" href="<%= ctx %>/auth/logout">Sign Out</a>
            <% } else { %>
                <a class="nav-btn nav-btn-secondary" href="<%= ctx %>/auth/login.jsp">Sign In</a>
                <a class="nav-btn nav-btn-primary nav-hide-mobile" href="<%= ctx %>/auth/register.jsp">Register</a>
            <% } %>
        </div>
    </nav>
</header>
<main class="container">
