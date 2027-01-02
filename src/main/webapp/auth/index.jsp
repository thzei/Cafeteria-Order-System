<%@page contentType="text/html" pageEncoding="UTF-8"%>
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
    String role = roleObj == null ? "" : roleObj.toString();
    boolean signedIn = session.getAttribute("userId") != null;
%>
<link rel="stylesheet" href="<%= ctx %>/auth/auth.css">

<section class="au-shell">
    <div class="au-card au-card-wide">
        <div>
            <p class="au-eyebrow">Account Access</p>
            <h1 class="au-title">Manage your cafeteria account</h1>
            <p class="au-subtitle">Sign in to place orders, register a new account, or verify your account code.</p>
        </div>

        <div class="au-actions">
            <% if (signedIn) { %>
                <a class="au-btn au-btn-primary" href="<%= ctx %>/auth/welcome.jsp">My Account</a>
                <% if ("VENDOR".equalsIgnoreCase(role)) { %>
                    <a class="au-btn au-btn-secondary" href="<%= ctx %>/vendor/dashboard">Open Vendor Portal</a>
                <% } else if ("ADMIN".equalsIgnoreCase(role)) { %>
                    <a class="au-btn au-btn-secondary" href="<%= ctx %>/auth/admin_approvals.jsp">Vendor Approvals</a>
                <% } %>
                <a class="au-btn au-btn-secondary" href="<%= ctx %>/auth/logout">Sign Out</a>
            <% } else { %>
                <a class="au-btn au-btn-primary" href="<%= ctx %>/auth/login.jsp">Sign In</a>
                <a class="au-btn au-btn-secondary" href="<%= ctx %>/auth/register.jsp">Register</a>
                <a class="au-btn au-btn-secondary" href="<%= ctx %>/auth/verify_otp.jsp">Verify OTP</a>
            <% } %>
        </div>
    </div>
</section>

<%@include file="../includes/footer.jsp"%>
