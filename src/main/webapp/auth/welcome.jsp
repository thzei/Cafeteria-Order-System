<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%
    String ctxCheck = request.getContextPath();
    if (session.getAttribute("userId") == null) {
        response.sendRedirect(ctxCheck + "/auth/login.jsp");
        return;
    }
%>
<%@include file="../includes/header.jsp"%>
<%!
    private String esc(Object value) {
        if (value == null) return "";
        return value.toString()
                .replace("&", "&amp;")
                .replace("<", "&lt;")
                .replace(">", "&gt;")
                .replace("\"", "&quot;");
    }
%>
<%
    Object roleObj = session.getAttribute("role");
    String role = roleObj == null ? "CUSTOMER" : roleObj.toString();
    String roleDot = "VENDOR".equalsIgnoreCase(role) ? "au-dot-warn" : "au-dot-ok";
    String roleLabel = "VENDOR".equalsIgnoreCase(role) ? "Vendor"
            : ("ADMIN".equalsIgnoreCase(role) ? "Cafeteria Admin" : "Customer");
%>
<link rel="stylesheet" href="<%= ctx %>/auth/auth.css">

<section class="au-shell">
    <div class="au-card au-card-wide">
        <div>
            <p class="au-eyebrow">My Account</p>
            <h1 class="au-title">Welcome, <%= esc(session.getAttribute("username")) %></h1>
            <p class="au-subtitle">Your account is signed in and ready to use.</p>
        </div>

        <ul class="au-meta-list">
            <li>
                <span class="au-meta-label">Account ID</span>
                <span class="au-id"><%= esc(session.getAttribute("userId")) %></span>
            </li>
            <li>
                <span class="au-meta-label">Email</span>
                <span><%= esc(session.getAttribute("email")) %></span>
            </li>
            <li>
                <span class="au-meta-label">Role</span>
                <span class="au-dot <%= roleDot %>"><%= esc(roleLabel) %></span>
            </li>
        </ul>

        <div class="au-actions">
            <% if ("VENDOR".equalsIgnoreCase(role)) { %>
                <a class="au-btn au-btn-primary" href="<%= ctx %>/vendor/dashboard">Open Vendor Portal</a>
            <% } else if ("ADMIN".equalsIgnoreCase(role)) { %>
                <a class="au-btn au-btn-primary" href="<%= ctx %>/auth/admin_approvals.jsp">Vendor Approvals</a>
            <% } else { %>
                <a class="au-btn au-btn-primary" href="<%= ctx %>/order/index.jsp">Start Ordering</a>
            <% } %>
            <a class="au-btn au-btn-secondary" href="<%= ctx %>/index.jsp">Home</a>
            <a class="au-btn au-btn-secondary" href="<%= ctx %>/auth/logout">Sign Out</a>
        </div>
    </div>
</section>

<%@include file="../includes/footer.jsp"%>
