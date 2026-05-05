<%@ page import="java.sql.*, java.util.*, java.text.*, java.time.*, java.time.format.*" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    /* ── Auth guard ── */
    String uName  = (String) session.getAttribute("userName");
    String uEmail = (String) session.getAttribute("userEmail");
    if (uEmail == null || uEmail.isEmpty()) {
        response.sendRedirect("login.jsp");
        return;
    }
    if (uName == null) uName = "";

    /* ── Fetch this user's orders ── */
    List<Map<String,Object>> orders = new ArrayList<>();
    String dbError = "";
    try {
        Class.forName("com.mysql.cj.jdbc.Driver");
        Connection con = DriverManager.getConnection(
            "jdbc:mysql://localhost:3306/studentproject1?useUnicode=true&characterEncoding=UTF-8",
            "root", "jiya@123");

        PreparedStatement ps = con.prepareStatement(
            "SELECT * FROM orders WHERE user_email = ? ORDER BY id DESC");
        ps.setString(1, uEmail);
        ResultSet rs = ps.executeQuery();

        while (rs.next()) {
            Map<String,Object> r = new LinkedHashMap<>();
            r.put("id",      rs.getInt("id"));
            r.put("items",   rs.getString("items")   != null ? rs.getString("items")   : "—");
            r.put("address", rs.getString("address") != null ? rs.getString("address") : "—");
            r.put("status",  rs.getString("status")  != null ? rs.getString("status")  : "Pending");
            r.put("date",    rs.getObject("order_date") != null
                             ? rs.getObject("order_date").toString() : "—");

            // Try to read total_amount — column may not exist in older schema
            try { r.put("total", rs.getDouble("total_amount")); }
            catch (Exception ex) { r.put("total", 0.0); }

            orders.add(r);
        }
        con.close();
    } catch (Exception e) {
        dbError = e.getMessage();
        e.printStackTrace();
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>My Orders | Cart.It</title>
    <script src="https://cdn.tailwindcss.com"></script>
    <script src="https://unpkg.com/lucide@latest"></script>
    <link href="https://fonts.googleapis.com/css2?family=Outfit:wght@400;600;700;900&family=Space+Grotesk:wght@400;500;600;700&display=swap" rel="stylesheet">
    <style>
        * { box-sizing: border-box; margin: 0; padding: 0; }
        body { font-family: 'Outfit', sans-serif; background: #f8fafc; min-height: 100vh; }

        .order-card {
            background: white; border-radius: 24px;
            border: 1.5px solid #f1f5f9;
            box-shadow: 0 2px 12px rgba(0,0,0,0.04);
            overflow: hidden;
            transition: box-shadow 0.3s, border-color 0.3s;
        }
        .order-card:hover { box-shadow: 0 8px 32px rgba(99,102,241,0.1); border-color: #c7d2fe; }

        /* Timeline */
        .timeline { display: flex; align-items: flex-start; justify-content: space-between; position: relative; padding: 8px 0; }
        .timeline::before {
            content: ''; position: absolute;
            top: 20px; left: 5%; right: 5%; height: 2px;
            background: #e2e8f0; z-index: 0;
        }
        .tl-step { display: flex; flex-direction: column; align-items: center; gap: 8px; flex: 1; z-index: 1; }
        .tl-dot {
            width: 36px; height: 36px; border-radius: 50%;
            display: flex; align-items: center; justify-content: center;
            font-size: 16px; border: 2px solid #e2e8f0; background: white;
            transition: all 0.3s;
        }
        .tl-dot.done   { background: #6366f1; border-color: #6366f1; color: white; }
        .tl-dot.active { background: white; border-color: #6366f1; color: #6366f1; box-shadow: 0 0 0 4px rgba(99,102,241,0.15); }
        .tl-dot.empty  { background: #f8fafc; border-color: #e2e8f0; color: #cbd5e1; }
        .tl-label { font-size: 11px; font-weight: 700; text-align: center; color: #94a3b8; line-height: 1.3; }
        .tl-label.done   { color: #6366f1; }
        .tl-label.active { color: #0f172a; }

        .status-badge {
            display: inline-flex; align-items: center; gap: 6px;
            padding: 5px 14px; border-radius: 99px;
            font-size: 12px; font-weight: 800; text-transform: capitalize;
        }
        .badge-pending    { background: #fef9c3; color: #854d0e; }
        .badge-processing { background: #dbeafe; color: #1e40af; }
        .badge-shipped    { background: #ede9fe; color: #5b21b6; }
        .badge-delivered  { background: #dcfce7; color: #166534; }
        .badge-cancelled  { background: #fee2e2; color: #991b1b; }
        .badge-issue      { background: #fff7ed; color: #9a3412; }
        .badge-default    { background: #f1f5f9; color: #475569; }

        .empty-state { text-align: center; padding: 80px 20px; }
    </style>
</head>
<body>

    <%@ include file="navbar.jsp" %>
    <div style="padding-top: 100px;"></div>

    <div style="max-width: 860px; margin: 0 auto; padding: 0 20px 60px;">

        <!-- Header -->
        <div style="display:flex;align-items:center;justify-content:space-between;margin-bottom:28px;flex-wrap:wrap;gap:12px;">
            <div>
                <h1 style="font-family:'Space Grotesk',sans-serif;font-size:2rem;font-weight:800;color:#0f172a;">My Orders</h1>
                <p style="color:#94a3b8;font-size:14px;margin-top:4px;">
                    Track all your Cart.It orders &nbsp;|&nbsp;
                    <strong style="color:#6366f1;"><%= uEmail %></strong>
                </p>
            </div>
            <a href="indexx.jsp" style="display:inline-flex;align-items:center;gap:6px;padding:10px 20px;border-radius:12px;background:#f1f5f9;color:#374151;font-weight:700;font-size:13px;text-decoration:none;">
                <i data-lucide="shopping-bag" style="width:15px;height:15px;"></i> Continue Shopping
            </a>
        </div>

        <% if (dbError != null && !dbError.isEmpty()) { %>
        <div style="background:#fee2e2;color:#dc2626;padding:14px 20px;border-radius:14px;font-weight:700;margin-bottom:20px;">
            Error loading orders: <%= dbError %>
        </div>
        <% } %>

        <% if (orders.isEmpty()) { %>
        <!-- Empty state -->
        <div class="order-card">
            <div class="empty-state">
                <div style="width:80px;height:80px;background:#eef2ff;border-radius:50%;display:flex;align-items:center;justify-content:center;margin:0 auto 20px;font-size:2.5rem;">📦</div>
                <h2 style="font-size:1.4rem;font-weight:800;color:#0f172a;margin-bottom:8px;">No orders yet</h2>
                <p style="color:#94a3b8;margin-bottom:24px;">You haven't placed any orders. Start shopping!</p>
                <a href="indexx.jsp" style="display:inline-flex;align-items:center;gap:8px;padding:13px 28px;background:#6366f1;color:white;border-radius:14px;font-weight:800;text-decoration:none;font-size:14px;">
                    <i data-lucide="shopping-bag" style="width:16px;height:16px;"></i> Start Shopping
                </a>
            </div>
        </div>

        <% } else {
            for (Map<String,Object> ord : orders) {
                String rawStatus = ord.get("status").toString();
                String status    = rawStatus.toLowerCase().trim();

                /* ── Timeline step ── */
                int step = 0;
                if (status.equals("processing"))                     step = 1;
                else if (status.equals("shipped"))                   step = 2;
                else if (status.equals("delivered"))                 step = 3;

                /* ── Badge class ── */
                String badgeClass;
                switch(status) {
                    case "pending":    badgeClass = "badge-pending";    break;
                    case "processing": badgeClass = "badge-processing"; break;
                    case "shipped":    badgeClass = "badge-shipped";    break;
                    case "delivered":  badgeClass = "badge-delivered";  break;
                    case "cancelled":  badgeClass = "badge-cancelled";  break;
                    default:           badgeClass = "badge-default";
                }

                String[] stepLabels = {"Placed", "Processing", "Shipped", "Delivered"};
                String[] stepEmojis = {"🧾", "⚙️", "🚚", "✅"};

                /* ── Total ── */
                double total = 0;
                try { total = Double.parseDouble(ord.get("total").toString()); } catch(Exception ignored){}
        %>

        <div class="order-card" style="margin-bottom:20px;">

            <!-- Order header -->
            <div style="display:flex;align-items:center;justify-content:space-between;padding:20px 24px;border-bottom:1px solid #f1f5f9;flex-wrap:wrap;gap:12px;">
                <div style="display:flex;align-items:center;gap:14px;flex-wrap:wrap;">
                    <div style="background:#eef2ff;border-radius:12px;padding:10px 16px;">
                        <p style="font-size:10px;font-weight:800;color:#6366f1;text-transform:uppercase;letter-spacing:0.06em;">Order</p>
                        <p style="font-size:1.2rem;font-weight:900;color:#0f172a;">#<%= ord.get("id") %></p>
                    </div>
                    <div>
                        <span class="status-badge <%= badgeClass %>">
                            <span style="width:6px;height:6px;border-radius:50%;background:currentColor;display:inline-block;"></span>
                            <%= rawStatus %>
                        </span>
                        <p style="font-size:12px;color:#94a3b8;margin-top:5px;">
                            <i data-lucide="calendar" style="width:11px;height:11px;display:inline;"></i>
                            &nbsp;<%= ord.get("date").toString().length() > 10
                                      ? ord.get("date").toString().substring(0,10)
                                      : ord.get("date") %>
                        </p>
                    </div>
                </div>
                <% if (total > 0) { %>
                <div style="text-align:right;">
                    <p style="font-size:11px;font-weight:700;color:#94a3b8;text-transform:uppercase;">Total Paid</p>
                    <p style="font-size:1.6rem;font-weight:900;color:#6366f1;">&#8377;<%= String.format("%.0f", total) %></p>
                </div>
                <% } %>
            </div>

            <!-- Timeline (only for non-cancelled) -->
            <% if (!status.equals("cancelled")) { %>
            <div style="padding:20px 24px;background:#fafbff;border-bottom:1px solid #f1f5f9;">
                <p style="font-size:11px;font-weight:800;color:#94a3b8;text-transform:uppercase;letter-spacing:0.06em;margin-bottom:16px;">Order Progress</p>
                <div class="timeline">
                    <% for (int s = 0; s < stepLabels.length; s++) {
                        String dotClass   = s < step ? "done" : (s == step ? "active" : "empty");
                        String labelClass = s < step ? "done" : (s == step ? "active" : "");
                    %>
                    <div class="tl-step">
                        <div class="tl-dot <%= dotClass %>">
                            <% if (s < step) { %>✓<% } else { %><%= stepEmojis[s] %><% } %>
                        </div>
                        <span class="tl-label <%= labelClass %>"><%= stepLabels[s] %></span>
                    </div>
                    <% } %>
                </div>

                <% if (status.equals("shipped")) { %>
                <div style="margin-top:14px;padding:12px 16px;background:#ede9fe;border-radius:12px;display:flex;align-items:center;gap:10px;">
                    <span style="font-size:1.2rem;">📧</span>
                    <p style="font-size:13px;font-weight:600;color:#5b21b6;">A delivery confirmation email has been sent to <strong><%= uEmail %></strong>. Please check and confirm once received!</p>
                </div>
                <% } %>

                <% if (status.equals("delivered")) { %>
                <div style="margin-top:14px;padding:12px 16px;background:#dcfce7;border-radius:12px;display:flex;align-items:center;gap:10px;">
                    <span style="font-size:1.2rem;">🎉</span>
                    <p style="font-size:13px;font-weight:600;color:#166534;">Order delivered successfully! Thank you for shopping with Cart.It.</p>
                </div>
                <% } %>
            </div>
            <% } else { %>
            <div style="padding:16px 24px;background:#fff5f5;border-bottom:1px solid #f1f5f9;display:flex;align-items:center;gap:10px;">
                <span style="font-size:1.2rem;">❌</span>
                <p style="font-size:13px;font-weight:600;color:#dc2626;">This order was cancelled.</p>
            </div>
            <% } %>

            <!-- Items & Address -->
            <div style="padding:20px 24px;display:grid;grid-template-columns:1fr 1fr;gap:16px;">
                <div style="background:#f8fafc;border-radius:14px;padding:16px;">
                    <p style="font-size:11px;font-weight:800;color:#94a3b8;text-transform:uppercase;margin-bottom:8px;">
                        <i data-lucide="package" style="width:11px;height:11px;display:inline;"></i> Items Ordered
                    </p>
                    <p style="font-size:13px;color:#374151;font-weight:600;line-height:1.6;">
                        <%= ord.get("items").toString().length() > 120
                            ? ord.get("items").toString().substring(0, 120) + "..."
                            : ord.get("items") %>
                    </p>
                </div>
                <div style="background:#f8fafc;border-radius:14px;padding:16px;">
                    <p style="font-size:11px;font-weight:800;color:#94a3b8;text-transform:uppercase;margin-bottom:8px;">
                        <i data-lucide="map-pin" style="width:11px;height:11px;display:inline;"></i> Delivery Address
                    </p>
                    <p style="font-size:13px;color:#374151;font-weight:600;line-height:1.6;">
                        <%= ord.get("address").toString().length() > 120
                            ? ord.get("address").toString().substring(0, 120) + "..."
                            : ord.get("address") %>
                    </p>
                </div>
            </div>

        </div>

        <% } } %>

    </div>

    <script>lucide.createIcons();</script>
</body>
</html>
