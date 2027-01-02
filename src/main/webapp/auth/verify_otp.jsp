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
<%--
    Team Edler OTP template.
    Wire POST /auth/verify-otp (otpCode, channel) and POST /auth/resend-otp (channel).
    Optional request attributes: msg, error, channel (EMAIL/SMS), target (masked email or phone).
--%>
<%
    String channel = request.getAttribute("channel") != null
            ? request.getAttribute("channel").toString()
            : "EMAIL";
    String target = request.getAttribute("target") != null
            ? request.getAttribute("target").toString()
            : "";
%>
<link rel="stylesheet" href="<%= ctx %>/auth/auth.css">

<section class="au-shell">
    <div class="au-card">
        <div>
            <p class="au-eyebrow">Verification</p>
            <h1 class="au-title">Verify your account</h1>
            <p class="au-subtitle">
                Enter the 6-digit code sent via <%= esc(channel) %><% if (!target.isBlank()) { %> to <strong><%= esc(target) %></strong><% } %>.
            </p>
        </div>

        <% if (request.getAttribute("msg") != null) { %>
            <p class="au-notice au-notice-ok"><%= esc(request.getAttribute("msg")) %></p>
        <% } %>
        <% if (request.getParameter("msg") != null && !request.getParameter("msg").isBlank()) { %>
            <p class="au-notice au-notice-ok"><%= esc(request.getParameter("msg")) %></p>
        <% } %>
        <% if (request.getAttribute("error") != null) { %>
            <p class="au-notice au-notice-err"><%= esc(request.getAttribute("error")) %></p>
        <% } %>
        <% if (request.getParameter("err") != null && !request.getParameter("err").isBlank()) { %>
            <p class="au-notice au-notice-err"><%= esc(request.getParameter("err")) %></p>
        <% } %>

        <form action="<%= ctx %>/auth/verify-otp" method="post" class="au-form">
            <input type="hidden" name="channel" value="<%= esc(channel) %>">
            <label class="au-field">
                <span>6-Digit Code</span>
                <input type="text" name="otpCode" class="au-input au-otp-input"
                       inputmode="numeric" pattern="[0-9]{6}" maxlength="6"
                       autocomplete="one-time-code" placeholder="000000" required>
            </label>
            <button type="submit" class="au-btn au-btn-primary au-btn-full">Verify Account</button>
        </form>

        <form action="<%= ctx %>/auth/resend-otp" method="post" class="au-form">
            <label class="au-field">
                <span>Delivery Channel</span>
                <select name="channel" class="au-select">
                    <option value="EMAIL" <%= "EMAIL".equalsIgnoreCase(channel) ? "selected" : "" %>>Email</option>
                    <option value="SMS" <%= "SMS".equalsIgnoreCase(channel) ? "selected" : "" %>>SMS</option>
                </select>
            </label>
            <button type="submit" class="au-btn au-btn-secondary au-btn-full">Resend Code</button>
        </form>

        <p class="au-foot-link"><a href="<%= ctx %>/auth/login.jsp">&larr; Back to sign in</a></p>
    </div>
</section>

<%@include file="../includes/footer.jsp"%>
