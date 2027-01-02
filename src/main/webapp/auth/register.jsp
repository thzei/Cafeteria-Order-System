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
<%-- Team Edler note: when role is VENDOR, save users.account_status = 'PENDING' and redirect to /auth/login.jsp?pending=true --%>
<link rel="stylesheet" href="<%= ctx %>/auth/auth.css">

<section class="au-shell">
    <div class="au-card">
        <div>
            <p class="au-eyebrow">Campus Dining</p>
            <h1 class="au-title">Create an account</h1>
            <p class="au-subtitle">Sign up to order from campus stalls or apply as a stall operator.</p>
        </div>

        <% if (request.getAttribute("error") != null) { %>
            <p class="au-notice au-notice-err"><%= esc(request.getAttribute("error")) %></p>
        <% } %>

        <form action="<%= ctx %>/auth/register" method="post" class="au-form">
            <label class="au-field">
                <span>Username</span>
                <input type="text" name="username" class="au-input" required autocomplete="username">
            </label>

            <label class="au-field">
                <span>Email</span>
                <input type="email" name="email" class="au-input" required autocomplete="email">
            </label>

            <label class="au-field">
                <span>Phone Number (optional)</span>
                <input type="tel" name="phoneNo" class="au-input" placeholder="e.g. 0123456789" autocomplete="tel">
            </label>

            <label class="au-field">
                <span>Account Type</span>
                <select id="auRoleSelect" name="role" class="au-select">
                    <option value="CUSTOMER" selected>Customer</option>
                    <option value="VENDOR">Vendor / Stall Operator</option>
                </select>
            </label>

            <p id="auVendorNote" class="au-role-note">
                Vendor accounts require Cafeteria Admin approval before you can sign in.
            </p>

            <label class="au-field">
                <span>Password</span>
                <input type="password" name="password" class="au-input" required autocomplete="new-password">
            </label>

            <button type="submit" class="au-btn au-btn-primary au-btn-full">Create Account</button>
        </form>

        <p class="au-foot-link">Already have an account? <a href="<%= ctx %>/auth/login.jsp">Sign in</a></p>
    </div>
</section>

<script>
(function () {
    var select = document.getElementById("auRoleSelect");
    var note = document.getElementById("auVendorNote");
    if (!select || !note) return;
    function sync() {
        note.className = select.value === "VENDOR" ? "au-role-note is-visible" : "au-role-note";
    }
    select.addEventListener("change", sync);
    sync();
})();
</script>

<%@include file="../includes/footer.jsp"%>
