package servlet;

import java.io.IOException;
import java.sql.*;
import java.util.*;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

@WebServlet("/PlaceOrderServlet")
public class PlaceOrderServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("userEmail") == null) {
            response.sendRedirect("login.jsp?error=session_expired");
            return;
        }

        String email   = (String) session.getAttribute("userEmail");
        String name    = (String) session.getAttribute("userName");
        if (name == null || name.isEmpty()) {
            name = email.contains("@") ? email.substring(0, email.indexOf("@")) : "Customer";
            name = name.substring(0,1).toUpperCase() + name.substring(1);
        }

        String address = request.getParameter("address");
        String payment = request.getParameter("payment");
        if (payment == null || payment.isEmpty()) payment = "Cash on Delivery";

        String cartData   = request.getParameter("cartData");
        double totalAmount = 0;

        if (cartData == null || cartData.trim().isEmpty()) {
            @SuppressWarnings("unchecked")
            List<Map<String, String>> cart =
                (List<Map<String, String>>) session.getAttribute("cart");

            if (cart != null && !cart.isEmpty()) {
                StringBuilder sb = new StringBuilder();
                for (Map<String, String> item : cart) {
                    String iName  = item.get("name")  != null ? item.get("name")  : "Item";
                    String iPrice = item.get("price") != null ? item.get("price") : "0";
                    sb.append(iName).append(" (₹").append(iPrice).append("), ");
                    try { totalAmount += Double.parseDouble(iPrice.trim()); }
                    catch (Exception ignored) {}
                }
                if (sb.length() > 2) sb.setLength(sb.length() - 2);
                cartData = sb.toString();
            } else {
                cartData = "No items";
            }
        } else {
            try {
                String t = request.getParameter("totalAmount");
                if (t != null) totalAmount = Double.parseDouble(t.trim());
            } catch (Exception ignored) {}
        }

        if (address == null || address.trim().isEmpty()) address = "Not provided";

        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            Connection conn = DriverManager.getConnection(
                "jdbc:mysql://localhost:3306/studentproject1?useUnicode=true&characterEncoding=UTF-8",
                "root", "jiya@123");

            String sql = "INSERT INTO orders (user_email, items, address, payment, total_price, total_amount, status, order_date) " +
                         "VALUES (?, ?, ?, ?, ?, ?, 'Pending', NOW())";

            PreparedStatement ps = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS);
            ps.setString(1, email);
            ps.setString(2, cartData);
            ps.setString(3, address.trim());
            ps.setString(4, payment);
            ps.setDouble(5, totalAmount);
            ps.setDouble(6, totalAmount);
            ps.executeUpdate();

            ResultSet keys = ps.getGeneratedKeys();
            int orderId = 0;
            if (keys.next()) orderId = keys.getInt(1);
            ps.close();
            conn.close();

            session.removeAttribute("cart");

            // Send order confirmation email
            final String finalName     = name;
            final String finalEmail    = email;
            final String finalItems    = cartData;
            final double finalTotal    = totalAmount;
            final String finalAddress  = address;
            final String finalPayment  = payment;
            final int    finalOrderId  = orderId;

            // Run in background thread so it doesn't slow down redirect
            new Thread(new Runnable() {
                public void run() {
                    sendConfirmationEmail(finalEmail, finalName, finalOrderId,
                                          finalItems, finalTotal, finalAddress, finalPayment);
                }
            }).start();

            response.sendRedirect("order_success.jsp?id=" + orderId);

        } catch (Exception e) {
            e.printStackTrace();
            response.getWriter().println(
                "<h2 style='color:red;font-family:Arial;padding:40px;'>Order Error: " +
                e.getMessage() + "<br><br><a href='cart.jsp'>Go Back</a></h2>");
        }
    }

    private void sendConfirmationEmail(String toEmail, String name, int orderId,
                                        String items, double total, String address, String payment) {
        String subject = "🎉 Order Confirmed! #ORD-" + orderId + " | Cart.It";

        String html =
            "<!DOCTYPE html><html><body style='margin:0;padding:0;background:#f8fafc;font-family:Arial,sans-serif;'>" +
            "<div style='max-width:560px;margin:40px auto;background:white;border-radius:24px;overflow:hidden;box-shadow:0 4px 24px rgba(0,0,0,0.08);'>" +

            // Header
            "<div style='background:linear-gradient(135deg,#6366f1,#ec4899);padding:36px 40px;text-align:center;'>" +
            "<h1 style='color:white;font-size:2rem;margin:0;'>🛒 Cart.It</h1>" +
            "<p style='color:rgba(255,255,255,0.85);margin:8px 0 0;font-size:14px;'>Order Confirmation</p>" +
            "</div>" +

            // Body
            "<div style='padding:40px;'>" +
            "<h2 style='color:#0f172a;font-size:1.4rem;margin:0 0 8px;'>Hey " + name + "! 🎉</h2>" +
            "<p style='color:#64748b;font-size:15px;line-height:1.7;margin:0 0 28px;'>" +
            "Your order has been placed successfully! We're preparing it right now and will update you as it progresses.</p>" +

            // Order box
            "<div style='background:#f8fafc;border-radius:16px;padding:24px;margin-bottom:28px;border:1px solid #e2e8f0;'>" +
            "<div style='display:flex;justify-content:space-between;margin-bottom:12px;'>" +
            "<span style='color:#94a3b8;font-size:13px;font-weight:700;'>ORDER ID</span>" +
            "<span style='color:#6366f1;font-size:13px;font-weight:800;'>#ORD-" + orderId + "</span>" +
            "</div>" +
            "<div style='display:flex;justify-content:space-between;margin-bottom:12px;'>" +
            "<span style='color:#94a3b8;font-size:13px;font-weight:700;'>STATUS</span>" +
            "<span style='color:#f59e0b;font-size:13px;font-weight:800;background:#fffbeb;padding:3px 12px;border-radius:99px;'>⏳ Pending</span>" +
            "</div>" +
            "<div style='display:flex;justify-content:space-between;margin-bottom:12px;'>" +
            "<span style='color:#94a3b8;font-size:13px;font-weight:700;'>ITEMS</span>" +
            "<span style='color:#0f172a;font-size:13px;font-weight:700;max-width:280px;text-align:right;'>" + items + "</span>" +
            "</div>" +
            "<div style='display:flex;justify-content:space-between;margin-bottom:12px;'>" +
            "<span style='color:#94a3b8;font-size:13px;font-weight:700;'>ADDRESS</span>" +
            "<span style='color:#0f172a;font-size:13px;font-weight:700;max-width:280px;text-align:right;'>" + address + "</span>" +
            "</div>" +
            "<div style='display:flex;justify-content:space-between;margin-bottom:12px;'>" +
            "<span style='color:#94a3b8;font-size:13px;font-weight:700;'>PAYMENT</span>" +
            "<span style='color:#0f172a;font-size:13px;font-weight:700;'>" + payment + "</span>" +
            "</div>" +
            "<div style='display:flex;justify-content:space-between;padding-top:12px;border-top:1px solid #e2e8f0;'>" +
            "<span style='color:#94a3b8;font-size:13px;font-weight:700;'>TOTAL</span>" +
            "<span style='color:#0f172a;font-size:1.2rem;font-weight:900;'>₹" + (int)total + "</span>" +
            "</div>" +
            "</div>" +

            // What happens next
            "<div style='background:#eef2ff;border-radius:16px;padding:20px;margin-bottom:28px;'>" +
            "<p style='color:#6366f1;font-weight:800;font-size:13px;margin:0 0 12px;text-transform:uppercase;'>What happens next?</p>" +
            "<p style='color:#475569;font-size:13px;margin:0 0 8px;'>📦 We will process your order shortly.</p>" +
            "<p style='color:#475569;font-size:13px;margin:0 0 8px;'>🚚 You will receive an email when it's shipped.</p>" +
            "<p style='color:#475569;font-size:13px;margin:0;'>✅ Another email when it's delivered.</p>" +
            "</div>" +

            // CTA
            "<div style='text-align:center;margin-bottom:28px;'>" +
            "<a href='http://localhost:8080/StudentProject1/order_history.jsp' " +
            "style='display:inline-block;background:#6366f1;color:white;padding:14px 36px;" +
            "border-radius:14px;font-weight:800;font-size:15px;text-decoration:none;'>Track My Order</a>" +
            "</div>" +

            "<p style='text-align:center;color:#cbd5e1;font-size:12px;margin:0;'>Thank you for shopping with <strong>Cart.It</strong> 🛒</p>" +
            "</div></div></body></html>";

        EmailUtil.sendEmail(toEmail, subject, html);
    }
}