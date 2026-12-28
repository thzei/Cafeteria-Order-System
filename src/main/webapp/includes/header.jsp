<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%
    String ctx = request.getContextPath();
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
<nav class="navbar">
    <a class="navbar-brand" href="<%= ctx %>/index.jsp">Cafeteria Order System</a>
    <div class="navbar-links">
        <a href="<%= ctx %>/auth/index.jsp">Auth</a>
        <a href="<%= ctx %>/vendor/index.jsp">Vendor</a>
        <a href="<%= ctx %>/order/index.jsp">Order</a>
        <a href="<%= ctx %>/payment/index.jsp">Payment</a>
        <a href="<%= ctx %>/analytics/index.jsp">Analytics</a>
        <a href="<%= ctx %>/venue/index.jsp">Venue</a>
        <a href="<%= ctx %>/engagement/index.jsp">Engagement</a>
    </div>
</nav>
<main class="container">
