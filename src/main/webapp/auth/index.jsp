<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@include file="../includes/header.jsp"%>

<div class="card">
    <span class="badge badge-p1">Phase 1 &bull; branch: edler</span>
    <h1>Authentication, Registration &amp; OTP Verification</h1>
    <p><strong>Owner:</strong> Edler Miroslav Edward *</p>
    <p><strong>Package:</strong> <code>com.cafeteria.auth</code> &bull; <strong>JSP Folder:</strong> <code>webapp/auth/</code></p>
    <p><strong>SQL:</strong> <code>database/auth_users.sql</code> (shared <code>cafeteria_db.users</code> table)</p>

    <div style="display:flex; flex-wrap:wrap; gap:0.75rem; margin-top:0.5rem;">
        <% if (session.getAttribute("userId") != null) { %>
            <a class="btn" href="<%= ctx %>/auth/welcome.jsp">Go to Welcome Page</a>
            <a class="btn" style="background:#475569;" href="<%= ctx %>/auth/logout">Logout</a>
        <% } else { %>
            <a class="btn" href="<%= ctx %>/auth/login.jsp">Login</a>
            <a class="btn" style="background:#059669;" href="<%= ctx %>/auth/register.jsp">Register</a>
        <% } %>
        <a class="btn" style="background:#64748b;" href="<%= ctx %>/index.jsp">Back to Home</a>
    </div>
</div>

<%@include file="../includes/footer.jsp"%>
