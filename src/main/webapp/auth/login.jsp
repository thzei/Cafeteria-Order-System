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

<div class="card" style="max-width:460px; margin:0 auto;">
    <span class="badge badge-p1">Cafeteria Order System &bull; Auth</span>
    <h2>User Login</h2>

    <% if ("true".equals(request.getParameter("registered"))) { %>
        <p class="badge badge-ok">Registration successful! Please log in.</p>
    <% } %>
    <% if ("true".equals(request.getParameter("loggedOut"))) { %>
        <p class="badge badge-p1">You have been logged out.</p>
    <% } %>
    <% if (request.getAttribute("error") != null) { %>
        <p class="badge badge-err"><%= esc(request.getAttribute("error")) %></p>
    <% } %>
    <% if (request.getParameter("err") != null && !request.getParameter("err").isBlank()) { %>
        <p class="badge badge-err"><%= esc(request.getParameter("err")) %></p>
    <% } %>

    <form action="<%= ctx %>/auth/login" method="post" style="display:flex; flex-direction:column; gap:0.75rem; margin-top:0.5rem;">
        <label>
            <strong>Username</strong><br>
            <input type="text" name="username" required style="width:100%; padding:0.5rem; border:1px solid #cbd5e1; border-radius:6px;">
        </label>

        <label>
            <strong>Password</strong><br>
            <input type="password" name="password" required style="width:100%; padding:0.5rem; border:1px solid #cbd5e1; border-radius:6px;">
        </label>

        <button type="submit" class="btn" style="border:none; cursor:pointer;">Login</button>
    </form>

    <p style="margin-top:0.5rem;">Don't have an account? <a href="<%= ctx %>/auth/register.jsp">Register here</a></p>
</div>

<%@include file="../includes/footer.jsp"%>
