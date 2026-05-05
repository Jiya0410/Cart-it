<%@ page import="java.sql.*, java.util.*, java.text.*, java.time.*, java.time.format.*" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    /* ── Admin guard ── */
    String adminEmail = (String) session.getAttribute("adminEmail");
    if (adminEmail == null || adminEmail.isEmpty()) {
        response.sendRedirect("admin_login.jsp");
        return;
    }

    /* ── Filter params ── */
    String filter = request.getParameter("filter");
    if (filter == null) filter = "month"; // default

    String customFrom = request.getParameter("from");
    String customTo   = request.getParameter("to");

    /* ── Build WHERE clause based on filter ── */
    String whereClause;
    String filterLabel;
    switch(filter) {
        case "today":
            whereClause  = "WHERE DATE(order_date) = CURDATE()";
            filterLabel  = "Today";
            break;
        case "week":
            whereClause  = "WHERE YEARWEEK(order_date, 1) = YEARWEEK(CURDATE(), 1)";
            filterLabel  = "This Week";
            break;
        case "year":
            whereClause  = "WHERE YEAR(order_date) = YEAR(CURDATE())";
            filterLabel  = "This Year";
            break;
        case "custom":
            whereClause  = "WHERE DATE(order_date) BETWEEN '" +
                           (customFrom != null ? customFrom : "2024-01-01") + "' AND '" +
                           (customTo   != null ? customTo   : "2099-12-31") + "'";
            filterLabel  = "Custom Range";
            break;
        default: // month
            filter       = "month";
            whereClause  = "WHERE YEAR(order_date) = YEAR(CURDATE()) AND MONTH(order_date) = MONTH(CURDATE())";
            filterLabel  = "This Month";
    }

    /* ── Data containers ── */
    int    totalOrders   = 0;
    double totalRevenue  = 0;
    int    deliveredCount= 0;
    int    pendingCount  = 0;
    int    cancelledCount= 0;

    List<Map<String,Object>> orders      = new ArrayList<>();
    List<Map<String,Object>> dailySales  = new ArrayList<>(); // for chart
    String dbError = "";

    try {
        Class.forName("com.mysql.cj.jdbc.Driver");
        Connection con = DriverManager.getConnection(
            "jdbc:mysql://localhost:3306/studentproject1?useUnicode=true&characterEncoding=UTF-8",
            "root", "jiya@123");

        /* Summary stats */
        ResultSet rs = con.createStatement().executeQuery(
            "SELECT COUNT(*) as cnt, COALESCE(SUM(total_amount),0) as rev FROM orders " + whereClause);
        if(rs.next()) { totalOrders = rs.getInt("cnt"); totalRevenue = rs.getDouble("rev"); }

        rs = con.createStatement().executeQuery(
            "SELECT COUNT(*) FROM orders " + whereClause + " AND LOWER(status)='delivered'");
        if(rs.next()) deliveredCount = rs.getInt(1);

        rs = con.createStatement().executeQuery(
            "SELECT COUNT(*) FROM orders " + whereClause + " AND LOWER(status)='pending'");
        if(rs.next()) pendingCount = rs.getInt(1);

        rs = con.createStatement().executeQuery(
            "SELECT COUNT(*) FROM orders " + whereClause + " AND LOWER(status)='cancelled'");
        if(rs.next()) cancelledCount = rs.getInt(1);

        /* Order list */
        rs = con.createStatement().executeQuery(
            "SELECT * FROM orders " + whereClause + " ORDER BY id DESC");
        while(rs.next()) {
            Map<String,Object> r = new LinkedHashMap<>();
            r.put("id",     rs.getInt("id"));
            r.put("email",  rs.getString("user_email") != null ? rs.getString("user_email") : "—");
            r.put("items",  rs.getString("items") != null ? rs.getString("items") : "—");
            r.put("total",  rs.getObject("total_amount") != null ? rs.getDouble("total_amount") : 0.0);
            r.put("status", rs.getString("status") != null ? rs.getString("status") : "Pending");
            r.put("date",   rs.getObject("order_date") != null ? rs.getObject("order_date").toString() : "—");
            r.put("address",rs.getString("address") != null ? rs.getString("address") : "—");
            orders.add(r);
        }

        /* Daily sales trend (last 30 rows in range) */
        rs = con.createStatement().executeQuery(
            "SELECT DATE(order_date) as day, COUNT(*) as cnt, COALESCE(SUM(total_amount),0) as rev " +
            "FROM orders " + whereClause +
            " GROUP BY DATE(order_date) ORDER BY day ASC LIMIT 30");
        while(rs.next()) {
            Map<String,Object> r = new LinkedHashMap<>();
            r.put("day", rs.getString("day"));
            r.put("cnt", rs.getInt("cnt"));
            r.put("rev", rs.getDouble("rev"));
            dailySales.add(r);
        }

        con.close();
    } catch(Exception e) {
        dbError = e.getMessage();
        e.printStackTrace();
    }

    /* ── Format revenue ── */
    DecimalFormat df = new DecimalFormat("#,##0.00");
    String revenueFormatted = df.format(totalRevenue);
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Sales Analytics | Cart.It Admin</title>
    <script src="https://cdn.tailwindcss.com"></script>
    <script src="https://unpkg.com/lucide@latest"></script>
    <script src="https://cdn.jsdelivr.net/npm/chart.js"></script>
    <link href="https://fonts.googleapis.com/css2?family=Outfit:wght@300;400;600;700;900&family=Space+Grotesk:wght@400;500;600;700&display=swap" rel="stylesheet">
    <style>
        * { box-sizing:border-box; margin:0; padding:0; }
        body { font-family:'Outfit',sans-serif; background:#f1f5f9; min-height:100vh; }
        .card { background:white; border-radius:20px; border:1px solid #e2e8f0; padding:24px; }
        .filter-btn { padding:9px 20px; border-radius:10px; font-weight:700; font-size:13px; border:1.5px solid #e2e8f0; background:white; color:#64748b; cursor:pointer; font-family:'Outfit',sans-serif; transition:all 0.2s; }
        .filter-btn:hover { border-color:#6366f1; color:#6366f1; }
        .filter-btn.active { background:#6366f1; color:white; border-color:#6366f1; }
        .inp { padding:9px 14px; border:1.5px solid #e2e8f0; border-radius:10px; font-family:'Outfit',sans-serif; font-size:13px; outline:none; }
        .inp:focus { border-color:#6366f1; }
        table { width:100%; border-collapse:collapse; }
        th { padding:12px 16px; text-align:left; font-size:11px; font-weight:800; color:#94a3b8; text-transform:uppercase; background:#f8fafc; }
        td { padding:12px 16px; font-size:13px; border-top:1px solid #f1f5f9; }
        tr:hover td { background:#fafbfc; }
        .export-btn { display:inline-flex; align-items:center; gap:8px; padding:10px 22px; border-radius:10px; font-weight:800; font-size:13px; border:none; cursor:pointer; font-family:'Outfit',sans-serif; transition:all 0.2s; }
        .export-xml { background:#0f172a; color:white; }
        .export-xml:hover { background:#1e293b; transform:scale(1.03); }
        .export-csv { background:#22c55e; color:white; }
        .export-csv:hover { background:#16a34a; transform:scale(1.03); }
        .stat-val { font-size:2.2rem; font-weight:900; line-height:1; }
        .stat-lbl { font-size:11px; font-weight:800; color:#94a3b8; text-transform:uppercase; letter-spacing:0.06em; margin-bottom:8px; }
    </style>
</head>
<body style="padding:28px;max-width:1300px;margin:0 auto;">

    <!-- Header -->
    <div style="display:flex;align-items:center;justify-content:space-between;margin-bottom:28px;flex-wrap:wrap;gap:12px;">
        <div>
            <a href="admin_dashboard.jsp" style="display:inline-flex;align-items:center;gap:6px;font-size:13px;font-weight:700;color:#94a3b8;text-decoration:none;margin-bottom:8px;">
                <i data-lucide="arrow-left" style="width:14px;height:14px;"></i> Back to Dashboard
            </a>
            <h1 style="font-family:'Space Grotesk',sans-serif;font-size:2rem;font-weight:800;color:#0f172a;">
                Sales Analytics
            </h1>
            <p style="color:#94a3b8;font-size:14px;margin-top:4px;">Filter: <strong style="color:#6366f1;"><%= filterLabel %></strong> &nbsp;|&nbsp; <%= totalOrders %> orders &nbsp;|&nbsp; &#8377;<%= revenueFormatted %> revenue</p>
        </div>
        <div style="display:flex;gap:10px;flex-wrap:wrap;">
            <button class="export-btn export-xml" onclick="exportXML()">
                <i data-lucide="file-code" style="width:15px;height:15px;"></i> Export XML
            </button>
            <button class="export-btn export-csv" onclick="exportCSV()">
                <i data-lucide="file-spreadsheet" style="width:15px;height:15px;"></i> Export CSV
            </button>
        </div>
    </div>

    <% if(!dbError.isEmpty()){ %>
    <div style="background:#fee2e2;color:#dc2626;padding:14px 20px;border-radius:14px;margin-bottom:20px;font-weight:700;">DB Error: <%= dbError %></div>
    <% } %>

    <!-- Filter Bar -->
    <form method="get" action="admin_analytics.jsp" style="display:flex;align-items:center;gap:10px;flex-wrap:wrap;margin-bottom:24px;">
        <button type="submit" name="filter" value="today"  class="filter-btn <%= filter.equals("today")  ? "active" : "" %>">Today</button>
        <button type="submit" name="filter" value="week"   class="filter-btn <%= filter.equals("week")   ? "active" : "" %>">This Week</button>
        <button type="submit" name="filter" value="month"  class="filter-btn <%= filter.equals("month")  ? "active" : "" %>">This Month</button>
        <button type="submit" name="filter" value="year"   class="filter-btn <%= filter.equals("year")   ? "active" : "" %>">This Year</button>

        <div style="display:flex;align-items:center;gap:8px;border:1.5px solid #e2e8f0;border-radius:12px;padding:6px 14px;background:white;">
            <input type="date" name="from" class="inp" style="border:none;padding:0;font-size:13px;"
                   value="<%= customFrom != null ? customFrom : "" %>">
            <span style="color:#94a3b8;font-size:12px;">to</span>
            <input type="date" name="to" class="inp" style="border:none;padding:0;font-size:13px;"
                   value="<%= customTo != null ? customTo : "" %>">
            <button type="submit" name="filter" value="custom" class="filter-btn <%= filter.equals("custom") ? "active" : "" %>" style="padding:6px 16px;">Apply</button>
        </div>
    </form>

    <!-- Stat Cards -->
    <div style="display:grid;grid-template-columns:repeat(auto-fill,minmax(160px,1fr));gap:16px;margin-bottom:28px;">
        <div class="card">
            <p class="stat-lbl">Total Orders</p>
            <p class="stat-val" style="color:#6366f1;"><%= totalOrders %></p>
        </div>
        <div class="card">
            <p class="stat-lbl">Revenue</p>
            <p class="stat-val" style="color:#22c55e;font-size:1.6rem;">&#8377;<%= revenueFormatted %></p>
        </div>
        <div class="card">
            <p class="stat-lbl">Delivered</p>
            <p class="stat-val" style="color:#22c55e;"><%= deliveredCount %></p>
        </div>
        <div class="card">
            <p class="stat-lbl">Pending</p>
            <p class="stat-val" style="color:#f59e0b;"><%= pendingCount %></p>
        </div>
        <div class="card">
            <p class="stat-lbl">Cancelled</p>
            <p class="stat-val" style="color:#ef4444;"><%= cancelledCount %></p>
        </div>
        <div class="card">
            <p class="stat-lbl">Avg Order Value</p>
            <p class="stat-val" style="color:#0f172a;font-size:1.5rem;">
                &#8377;<%= totalOrders > 0 ? df.format(totalRevenue / totalOrders) : "0" %>
            </p>
        </div>
    </div>

    <!-- Chart -->
    <div class="card" style="margin-bottom:28px;">
        <p style="font-family:'Space Grotesk',sans-serif;font-weight:700;font-size:1rem;color:#0f172a;margin-bottom:20px;">
            Daily Orders & Revenue Trend
        </p>
        <canvas id="salesChart" height="80"></canvas>
    </div>

    <!-- Orders Table -->
    <div class="card">
        <div style="display:flex;align-items:center;justify-content:space-between;margin-bottom:18px;">
            <p style="font-family:'Space Grotesk',sans-serif;font-weight:700;font-size:1rem;color:#0f172a;">
                Order Details (<%= orders.size() %>)
            </p>
            <input type="text" id="search-inp" placeholder="Search by email or status..." class="inp"
                   style="width:260px;" oninput="searchOrders(this.value)">
        </div>
        <div style="overflow-x:auto;">
            <table id="orders-table">
                <thead>
                    <tr>
                        <th>Order #</th><th>Customer Email</th><th>Items</th>
                        <th>Total</th><th>Date</th><th>Status</th>
                    </tr>
                </thead>
                <tbody>
                <% for(Map<String,Object> ord : orders) {
                    String st = ord.get("status").toString();
                    String stColor = st.equalsIgnoreCase("delivered") ? "#22c55e"
                                   : st.equalsIgnoreCase("pending")   ? "#f59e0b"
                                   : st.equalsIgnoreCase("cancelled") ? "#ef4444"
                                   : "#6366f1";
                %>
                <tr class="order-row"
                    data-email="<%= ord.get("email").toString().toLowerCase() %>"
                    data-status="<%= st.toLowerCase() %>">
                    <td style="font-weight:800;color:#6366f1;">#<%= ord.get("id") %></td>
                    <td style="color:#374151;"><%= ord.get("email") %></td>
                    <td style="color:#64748b;font-size:12px;max-width:200px;overflow:hidden;text-overflow:ellipsis;white-space:nowrap;" title="<%= ord.get("items") %>">
                        <%= ord.get("items") %>
                    </td>
                    <td style="font-weight:800;">&#8377;<%= ord.get("total") %></td>
                    <td style="color:#94a3b8;font-size:12px;"><%= ord.get("date") %></td>
                    <td>
                        <span style="display:inline-block;padding:4px 12px;border-radius:99px;font-size:11px;font-weight:800;background:<%= stColor %>22;color:<%= stColor %>;">
                            <%= st %>
                        </span>
                    </td>
                </tr>
                <% } if(orders.isEmpty()){ %>
                <tr><td colspan="6" style="text-align:center;padding:40px;color:#94a3b8;">No orders in this period.</td></tr>
                <% } %>
                </tbody>
            </table>
        </div>
    </div>

    <!-- Hidden data for JS export -->
    <script id="orders-json" type="application/json">
    [
        <% for(int i=0;i<orders.size();i++){
            Map<String,Object> o = orders.get(i);
            String comma = i < orders.size()-1 ? "," : "";
            // Escape quotes for JSON safety
            String emailE = o.get("email").toString().replace("\"","\\\"");
            String itemsE = o.get("items").toString().replace("\"","\\\"");
            String addrE  = o.get("address").toString().replace("\"","\\\"");
        %>
        {"id":<%= o.get("id") %>,"email":"<%= emailE %>","items":"<%= itemsE %>","total":<%= o.get("total") %>,"status":"<%= o.get("status") %>","date":"<%= o.get("date") %>","address":"<%= addrE %>"}<%=comma%>
        <% } %>
    ]
    </script>

    <script id="chart-json" type="application/json">
    {
        "labels": [<% for(int i=0;i<dailySales.size();i++){ %>"<%= dailySales.get(i).get("day") %>"<%= i<dailySales.size()-1?",":"" %><% } %>],
        "orders": [<% for(int i=0;i<dailySales.size();i++){ %><%= dailySales.get(i).get("cnt") %><%= i<dailySales.size()-1?",":"" %><% } %>],
        "revenue":[<% for(int i=0;i<dailySales.size();i++){ %><%= dailySales.get(i).get("rev") %><%= i<dailySales.size()-1?",":"" %><% } %>]
    }
    </script>

    <script>
        lucide.createIcons();

        var ordersData = JSON.parse(document.getElementById('orders-json').textContent);
        var chartData  = JSON.parse(document.getElementById('chart-json').textContent);

        // ── Chart ─────────────────────────────────────────────────────────────
        var ctx = document.getElementById('salesChart').getContext('2d');
        new Chart(ctx, {
            type: 'bar',
            data: {
                labels: chartData.labels,
                datasets: [
                    {
                        label: 'Orders',
                        data: chartData.orders,
                        backgroundColor: 'rgba(99,102,241,0.7)',
                        borderRadius: 6,
                        yAxisID: 'y'
                    },
                    {
                        label: 'Revenue (₹)',
                        data: chartData.revenue,
                        type: 'line',
                        borderColor: '#22c55e',
                        backgroundColor: 'rgba(34,197,94,0.08)',
                        tension: 0.4,
                        fill: true,
                        pointRadius: 4,
                        pointBackgroundColor: '#22c55e',
                        yAxisID: 'y1'
                    }
                ]
            },
            options: {
                responsive: true,
                interaction: { mode:'index', intersect:false },
                plugins: { legend:{ position:'top' } },
                scales: {
                    y:  { type:'linear', position:'left',  title:{ display:true, text:'Orders' } },
                    y1: { type:'linear', position:'right', title:{ display:true, text:'Revenue (₹)' }, grid:{ drawOnChartArea:false } }
                }
            }
        });

        // ── Search ────────────────────────────────────────────────────────────
        function searchOrders(q) {
            q = q.toLowerCase();
            document.querySelectorAll('.order-row').forEach(function(row) {
                var email  = row.getAttribute('data-email');
                var status = row.getAttribute('data-status');
                row.style.display = (email.includes(q) || status.includes(q)) ? '' : 'none';
            });
        }

        // ── Export XML ────────────────────────────────────────────────────────
        function exportXML() {
            var filter = '<%= filter %>';
            var label  = '<%= filterLabel %>';
            var xml = '<?xml version="1.0" encoding="UTF-8"?>\n';
            xml += '<SalesReport filter="' + escXml(label) + '" generated="' + new Date().toISOString() + '">\n';
            xml += '  <Summary>\n';
            xml += '    <TotalOrders><%= totalOrders %></TotalOrders>\n';
            xml += '    <TotalRevenue><%= revenueFormatted %></TotalRevenue>\n';
            xml += '    <Delivered><%= deliveredCount %></Delivered>\n';
            xml += '    <Pending><%= pendingCount %></Pending>\n';
            xml += '    <Cancelled><%= cancelledCount %></Cancelled>\n';
            xml += '  </Summary>\n';
            xml += '  <Orders>\n';
            for (var i = 0; i < ordersData.length; i++) {
                var o = ordersData[i];
                xml += '    <Order>\n';
                xml += '      <Id>'      + o.id              + '</Id>\n';
                xml += '      <Email>'   + escXml(o.email)   + '</Email>\n';
                xml += '      <Items>'   + escXml(o.items)   + '</Items>\n';
                xml += '      <Total>'   + o.total            + '</Total>\n';
                xml += '      <Status>'  + escXml(o.status)  + '</Status>\n';
                xml += '      <Date>'    + escXml(o.date)    + '</Date>\n';
                xml += '      <Address>' + escXml(o.address) + '</Address>\n';
                xml += '    </Order>\n';
            }
            xml += '  </Orders>\n';
            xml += '</SalesReport>';
            download('CartIt_Sales_' + filter + '_' + today() + '.xml', xml, 'application/xml');
        }

        // ── Export CSV ────────────────────────────────────────────────────────
        function exportCSV() {
            var filter = '<%= filter %>';
            var rows = [['Order ID','Customer Email','Items','Total (INR)','Status','Date','Address']];
            for (var i = 0; i < ordersData.length; i++) {
                var o = ordersData[i];
                rows.push([o.id, o.email, o.items, o.total, o.status, o.date, o.address]);
            }
            var csv = rows.map(function(r) {
                return r.map(function(v) { return '"' + String(v).replace(/"/g,'""') + '"'; }).join(',');
            }).join('\n');
            // Add BOM for Excel UTF-8 compatibility
            download('CartIt_Sales_' + filter + '_' + today() + '.csv', '\uFEFF' + csv, 'text/csv');
        }

        function escXml(s) {
            return String(s||'')
                .replace(/&/g,'&amp;').replace(/</g,'&lt;')
                .replace(/>/g,'&gt;').replace(/"/g,'&quot;').replace(/'/g,'&apos;');
        }

        function today() {
            return new Date().toISOString().slice(0,10);
        }

        function download(filename, content, type) {
            var blob = new Blob([content], { type: type + ';charset=utf-8;' });
            var url  = URL.createObjectURL(blob);
            var a    = document.createElement('a');
            a.href = url; a.download = filename; a.click();
            URL.revokeObjectURL(url);
        }
    </script>
</body>
</html>
