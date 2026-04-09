<%@ page import="java.sql.*" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    String uName  = (String) session.getAttribute("userName");
    String uEmail = (String) session.getAttribute("userEmail");

    if (uName == null || uEmail == null) {
        response.sendRedirect("login.jsp");
        return;
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>My Orders - Cart.It</title>
    <script src="https://cdn.tailwindcss.com"></script>
    <script src="https://unpkg.com/lucide@latest"></script>
    <link href="https://fonts.googleapis.com/css2?family=Outfit:wght@400;600;800&display=swap" rel="stylesheet">
    <style>
        body { font-family: 'Outfit', sans-serif; background: #f0f9ff; }
        .glass { background: rgba(255,255,255,0.85); backdrop-filter: blur(10px); border: 1px solid rgba(0,0,0,0.05); }
    </style>
</head>
<body class="p-6 min-h-screen">

    <%@ include file="navbar.jsp" %>

    <main class="max-w-3xl mx-auto pt-32">

        <!-- Header -->
        <div class="flex items-center gap-4 mb-8">
            <a href="indexx.jsp" class="text-indigo-600 hover:text-indigo-800 transition">
                <i data-lucide="arrow-left" class="w-5 h-5"></i>
            </a>
            <h1 class="text-3xl font-bold text-gray-900">My Orders</h1>
        </div>

        <%
            boolean hasOrders = false;
            int orderNum = 0;
            try {
                Class.forName("com.mysql.cj.jdbc.Driver");
                Connection conn = DriverManager.getConnection(
                    "jdbc:mysql://localhost:3306/StudentProject1", "root", "jiya@123");

                // Uses exact column names from your PlaceOrderServlet: user_email, items, address
                PreparedStatement ps = conn.prepareStatement(
                    "SELECT * FROM orders WHERE user_email = ? ORDER BY id DESC");
                ps.setString(1, uEmail);
                ResultSet rs = ps.executeQuery();

                while (rs.next()) {
                    hasOrders = true;
                    orderNum++;
                    String items   = rs.getString("items");
                    String address = rs.getString("address");

                    String orderId = "";
                    try { orderId = String.valueOf(rs.getInt("id")); } catch(Exception ex) { orderId = String.valueOf(orderNum); }

                    String orderDate = "";
                    try { orderDate = rs.getString("order_date"); } catch(Exception ex) { orderDate = ""; }
        %>
        <!-- Order Card -->
        <div class="glass rounded-3xl p-6 mb-5 shadow-md">
            <div class="flex justify-between items-start mb-4">
                <div>
                    <p class="text-xs text-gray-400 font-bold uppercase tracking-widest mb-1">Order ID</p>
                    <p class="text-lg font-bold text-gray-900">#ORD-<%= orderId %></p>
                </div>
                <span class="text-xs font-bold px-3 py-1 rounded-full bg-green-100 text-green-600">
                    Confirmed
                </span>
            </div>

            <!-- Items -->
            <div class="bg-gray-50 rounded-2xl p-4 mb-3 text-sm text-gray-700 leading-relaxed">
                <p class="text-xs font-bold text-gray-400 uppercase tracking-wide mb-1">Items</p>
                <%= items %>
            </div>

            <!-- Address -->
            <% if (address != null && !address.isEmpty()) { %>
            <div class="bg-indigo-50 rounded-2xl p-4 mb-3 text-sm text-gray-700">
                <p class="text-xs font-bold text-indigo-400 uppercase tracking-wide mb-1">Delivery Address</p>
                <%= address %>
            </div>
            <% } %>

            <div class="flex justify-between items-center text-xs text-gray-400 mt-2">
                <% if (orderDate != null && !orderDate.isEmpty()) { %>
                <span><i data-lucide="calendar" class="w-3.5 h-3.5 inline mr-1"></i><%= orderDate %></span>
                <% } else { %><span></span><% } %>
                <span class="text-indigo-500 font-semibold">Cash on Delivery</span>
            </div>
        </div>
        <%
                }
                rs.close();
                ps.close();
                conn.close();
            } catch (Exception e) {
                e.printStackTrace();
            }

            if (!hasOrders) {
        %>
        <!-- Empty State -->
        <div class="glass rounded-3xl p-12 text-center shadow-md">
            <div class="text-6xl mb-4">📦</div>
            <h2 class="text-2xl font-bold text-gray-800 mb-2">No Orders Yet</h2>
            <p class="text-gray-500 mb-6">You haven't placed any orders. Start shopping!</p>
            <a href="indexx.jsp"
               class="inline-block px-8 py-3 bg-indigo-600 text-white font-bold rounded-2xl
                      hover:bg-indigo-700 transition shadow-lg">
                Go Shopping
            </a>
        </div>
        <% } %>

    </main>

    <script>lucide.createIcons();</script>
</body>
</html>
