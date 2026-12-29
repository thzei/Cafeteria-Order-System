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

<div class="card" style="max-width:520px; margin:0 auto;">
    <span class="badge badge-ok">Signed In</span>
    <h2>Welcome, <%= esc(session.getAttribute("username")) %>!</h2>
    <p>You are logged into the Cafeteria Order System.</p>
    <table class="data-table">
        <tbody>
            <tr><th>User ID</th><td><code><%= esc(session.getAttribute("userId")) %></code></td></tr>
            <tr><th>Email</th><td><%= esc(session.getAttribute("email")) %></td></tr>
            <tr><th>Role</th><td><span class="badge badge-p1"><%= esc(session.getAttribute("role")) %></span></td></tr>
        </tbody>
    </table>
    <div style="display:flex; flex-wrap:wrap; gap:0.75rem;">
        <a class="btn" href="<%= ctx %>/index.jsp">Go to Home</a>
        <a class="btn" style="background:#475569;" href="<%= ctx %>/auth/logout">Logout</a>
    </div>
</div>

<%@include file="../includes/footer.jsp"%>
