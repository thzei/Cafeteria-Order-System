<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.util.List, java.util.Map"%>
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
    Team Edler Admin Vendor-Approval template (matches Vendor Portal dark operator shell).
    Suggested servlet: @WebServlet("/auth/admin-approvals")
      - Guard: require session role == "ADMIN".
      - GET attributes:
          pendingVendors: List<Map<String, String>> (keys: userId, username, email, phoneNo, createdAt, accountStatus)
          managedVendors: List<Map<String, String>> (keys: userId, username, email, accountStatus)
          pendingCount, activeCount, endedCount (Integer)
      - POST params: action = approve | reject | end | reactivate, userId
          Updates users.account_status (PENDING -> ACTIVE / REJECTED, ACTIVE -> ENDED, ENDED -> ACTIVE).
--%>
<%
    String ctx = request.getContextPath();
    Object adminUser = session.getAttribute("username");
    boolean signedIn = (adminUser != null && !adminUser.toString().isBlank());

    @SuppressWarnings("unchecked")
    List<Map<String, String>> pendingVendors = (List<Map<String, String>>) request.getAttribute("pendingVendors");
    @SuppressWarnings("unchecked")
    List<Map<String, String>> managedVendors = (List<Map<String, String>>) request.getAttribute("managedVendors");

    int pendingCount = request.getAttribute("pendingCount") instanceof Integer
            ? (Integer) request.getAttribute("pendingCount")
            : (pendingVendors == null ? 0 : pendingVendors.size());
    int activeCount = request.getAttribute("activeCount") instanceof Integer
            ? (Integer) request.getAttribute("activeCount") : 0;
    int endedCount = request.getAttribute("endedCount") instanceof Integer
            ? (Integer) request.getAttribute("endedCount") : 0;

    String msg = request.getParameter("msg");
    String err = request.getParameter("err");
    Object reqErr = request.getAttribute("error");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Vendor Approvals &mdash; Cafeteria Admin</title>
    <link rel="stylesheet" href="<%= ctx %>/auth/auth.css">
</head>
<body class="au-admin-body">
<header class="au-admin-header">
    <nav class="au-admin-nav" aria-label="Admin navigation">
        <div class="au-admin-top">
            <a class="au-admin-brand" href="<%= ctx %>/auth/admin_approvals.jsp">
                Cafeteria <span class="au-admin-tag">Admin</span>
            </a>
            <div class="au-admin-right">
                <a class="au-admin-exit" href="<%= ctx %>/index.jsp">Customer Site</a>
                <% if (signedIn) { %>
                    <span class="au-admin-user"><%= esc(adminUser) %></span>
                    <a class="au-admin-auth" href="<%= ctx %>/auth/logout">Sign Out</a>
                <% } else { %>
                    <a class="au-admin-auth" href="<%= ctx %>/auth/login.jsp">Sign In</a>
                <% } %>
            </div>
        </div>
        <div class="au-admin-links">
            <a href="<%= ctx %>/auth/admin_approvals.jsp" class="is-active">Vendor Approvals</a>
        </div>
    </nav>
</header>

<main class="au-admin-shell">
    <% if (msg != null && !msg.isBlank()) { %>
        <div class="au-notice au-notice-ok"><%= esc(msg) %></div>
    <% } %>
    <% if (err != null && !err.isBlank()) { %>
        <div class="au-notice au-notice-err"><%= esc(err) %></div>
    <% } %>
    <% if (reqErr != null) { %>
        <div class="au-notice au-notice-err"><%= esc(reqErr) %></div>
    <% } %>

    <div class="au-topbar">
        <h1>Vendor Approvals</h1>
        <p>Approve new stall operator registrations and disable accounts when contracts end.</p>
    </div>

    <section class="au-kpi-strip" aria-label="Vendor account summary">
        <div class="au-kpi">
            <div class="au-kpi-label">Pending Approval</div>
            <div class="au-kpi-value <%= pendingCount > 0 ? "is-warn" : "" %>"><%= pendingCount %></div>
        </div>
        <div class="au-kpi">
            <div class="au-kpi-label">Active Vendors</div>
            <div class="au-kpi-value"><%= activeCount %></div>
        </div>
        <div class="au-kpi">
            <div class="au-kpi-label">Ended / Rejected</div>
            <div class="au-kpi-value"><%= endedCount %></div>
        </div>
    </section>

    <section class="au-panel">
        <div class="au-panel-head">
            <h2>Pending Vendor Requests</h2>
            <span class="au-id"><%= pendingCount %> waiting</span>
        </div>
        <div class="au-table-scroll">
            <table class="au-table au-table-stack">
                <thead>
                    <tr>
                        <th scope="col">Account</th>
                        <th scope="col">Email</th>
                        <th scope="col">Phone</th>
                        <th scope="col">Registered</th>
                        <th scope="col">Status</th>
                        <th scope="col" class="num">Actions</th>
                    </tr>
                </thead>
                <tbody>
                <% if (pendingVendors != null && !pendingVendors.isEmpty()) {
                    for (Map<String, String> v : pendingVendors) { %>
                    <tr>
                        <td class="au-cell-primary" data-label="Account">
                            <strong><%= esc(v.get("username")) %></strong><br>
                            <span class="au-id"><%= esc(v.get("userId")) %></span>
                        </td>
                        <td data-label="Email"><%= esc(v.get("email")) %></td>
                        <td data-label="Phone"><%= esc(v.get("phoneNo")) %></td>
                        <td data-label="Registered"><%= esc(v.get("createdAt")) %></td>
                        <td data-label="Status"><span class="au-dot au-dot-warn">Pending</span></td>
                        <td class="au-cell-actions">
                            <div class="au-row-actions">
                                <form action="<%= ctx %>/auth/admin-approvals" method="post">
                                    <input type="hidden" name="action" value="approve">
                                    <input type="hidden" name="userId" value="<%= esc(v.get("userId")) %>">
                                    <button type="submit" class="au-btn au-btn-primary au-btn-sm">Approve</button>
                                </form>
                                <form action="<%= ctx %>/auth/admin-approvals" method="post">
                                    <input type="hidden" name="action" value="reject">
                                    <input type="hidden" name="userId" value="<%= esc(v.get("userId")) %>">
                                    <button type="submit" class="au-btn au-btn-danger au-btn-sm">Reject</button>
                                </form>
                            </div>
                        </td>
                    </tr>
                <%  }
                   } else { %>
                    <tr><td colspan="6" class="au-empty">No pending vendor sign-in requests right now.</td></tr>
                <% } %>
                </tbody>
            </table>
        </div>
    </section>

    <section class="au-panel">
        <div class="au-panel-head">
            <h2>Active &amp; Ended Vendor Accounts</h2>
        </div>
        <div class="au-table-scroll">
            <table class="au-table au-table-stack">
                <thead>
                    <tr>
                        <th scope="col">Account</th>
                        <th scope="col">Email</th>
                        <th scope="col">Status</th>
                        <th scope="col" class="num">Actions</th>
                    </tr>
                </thead>
                <tbody>
                <% if (managedVendors != null && !managedVendors.isEmpty()) {
                    for (Map<String, String> v : managedVendors) {
                        String st = v.get("accountStatus");
                        boolean active = "ACTIVE".equalsIgnoreCase(st);
                        String dotClass = active ? "au-dot-ok" : "au-dot-err"; %>
                    <tr>
                        <td class="au-cell-primary" data-label="Account">
                            <strong><%= esc(v.get("username")) %></strong><br>
                            <span class="au-id"><%= esc(v.get("userId")) %></span>
                        </td>
                        <td data-label="Email"><%= esc(v.get("email")) %></td>
                        <td data-label="Status"><span class="au-dot <%= dotClass %>"><%= esc(st) %></span></td>
                        <td class="au-cell-actions">
                            <div class="au-row-actions">
                                <form action="<%= ctx %>/auth/admin-approvals" method="post">
                                    <input type="hidden" name="action" value="<%= active ? "end" : "reactivate" %>">
                                    <input type="hidden" name="userId" value="<%= esc(v.get("userId")) %>">
                                    <button type="submit" class="au-btn <%= active ? "au-btn-danger" : "au-btn-secondary" %> au-btn-sm">
                                        <%= active ? "End Contract" : "Reactivate" %>
                                    </button>
                                </form>
                            </div>
                        </td>
                    </tr>
                <%  }
                   } else { %>
                    <tr><td colspan="4" class="au-empty">No approved or ended vendor accounts to show yet.</td></tr>
                <% } %>
                </tbody>
            </table>
        </div>
    </section>
</main>

<footer class="au-footer">
    Cafeteria Admin &bull; <a href="<%= ctx %>/index.jsp">Customer Storefront</a>
</footer>
</body>
</html>
