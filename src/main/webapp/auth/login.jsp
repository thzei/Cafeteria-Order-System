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
<link rel="stylesheet" href="<%= ctx %>/auth/auth.css">

<section class="au-shell">
    <div class="au-card">
        <div>
            <p class="au-eyebrow">Campus Dining</p>
            <h1 class="au-title">Sign in</h1>
            <p class="au-subtitle">Enter your username and password to continue.</p>
        </div>

        <% if ("true".equals(request.getParameter("registered"))) { %>
            <p class="au-notice au-notice-ok">Registration successful. Please sign in.</p>
        <% } %>
        <% if ("true".equals(request.getParameter("pending"))) { %>
            <p class="au-notice au-notice-warn">Your vendor account is pending Cafeteria Admin approval.</p>
        <% } %>
        <% if ("true".equals(request.getParameter("loggedOut"))) { %>
            <p class="au-notice au-notice-ok">You have been signed out.</p>
        <% } %>
        <% if ("true".equals(request.getParameter("verified"))) { %>
            <p class="au-notice au-notice-ok">Account verified. You can sign in now.</p>
        <% } %>
        <% if (request.getAttribute("error") != null) { %>
            <p class="au-notice au-notice-err"><%= esc(request.getAttribute("error")) %></p>
        <% } %>
        <% if (request.getParameter("err") != null && !request.getParameter("err").isBlank()) { %>
            <p class="au-notice au-notice-err"><%= esc(request.getParameter("err")) %></p>
        <% } %>

        <form action="<%= ctx %>/auth/login" method="post" class="au-form">
            <label class="au-field">
                <span>Username</span>
                <input type="text" name="username" class="au-input" required autocomplete="username">
            </label>

            <label class="au-field">
                <span>Password</span>
                <input type="password" name="password" class="au-input" required autocomplete="current-password">
            </label>

            <button type="submit" class="au-btn au-btn-primary au-btn-full">Sign In</button>
        </form>

        <p class="au-foot-link">New here? <a href="<%= ctx %>/auth/register.jsp">Create an account</a></p>
    </div>
</section>

<%@include file="../includes/footer.jsp"%>
