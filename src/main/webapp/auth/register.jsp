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
    <h2>Register New Account</h2>

    <% if (request.getAttribute("error") != null) { %>
        <p class="badge badge-err"><%= esc(request.getAttribute("error")) %></p>
    <% } %>

    <form action="<%= ctx %>/auth/register" method="post" style="display:flex; flex-direction:column; gap:0.75rem; margin-top:0.5rem;">
        <label>
            <strong>Username</strong><br>
            <input type="text" name="username" required style="width:100%; padding:0.5rem; border:1px solid #cbd5e1; border-radius:6px;">
        </label>

        <label>
            <strong>Email</strong><br>
            <input type="email" name="email" required style="width:100%; padding:0.5rem; border:1px solid #cbd5e1; border-radius:6px;">
        </label>

        <label>
            <strong>Phone Number</strong> (optional, for OTP)<br>
            <input type="text" name="phoneNo" placeholder="e.g. 0123456789" style="width:100%; padding:0.5rem; border:1px solid #cbd5e1; border-radius:6px;">
        </label>

        <label>
            <strong>Account Role</strong><br>
            <select name="role" style="width:100%; padding:0.5rem; border:1px solid #cbd5e1; border-radius:6px;">
                <option value="CUSTOMER" selected>Customer</option>
                <option value="VENDOR">Vendor / Stall Operator</option>
            </select>
        </label>

        <label>
            <strong>Password</strong><br>
            <input type="password" name="password" required style="width:100%; padding:0.5rem; border:1px solid #cbd5e1; border-radius:6px;">
        </label>

        <button type="submit" class="btn" style="border:none; cursor:pointer; background:#059669;">Register</button>
    </form>

    <p style="margin-top:0.5rem;">Already have an account? <a href="<%= ctx %>/auth/login.jsp">Login here</a></p>
</div>

<%@include file="../includes/footer.jsp"%>
