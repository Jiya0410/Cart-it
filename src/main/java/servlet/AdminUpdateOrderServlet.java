package servlet;

import java.io.IOException;
import java.sql.*;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

@WebServlet("/AdminUpdateOrderServlet")
public class AdminUpdateOrderServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String adminEmail = (String) request.getSession(false).getAttribute("adminEmail");
        if (adminEmail == null) {
            response.sendRedirect("admin_login.jsp");
            return;
        }

        String orderId   = request.getParameter("order_id");
        String newStatus = request.getParameter("status");

        if (orderId == null || newStatus == null) {
            response.sendRedirect("admin_dashboard.jsp?tab=orders&err=Missing+parameters");
            return;
        }

        String customerEmail = "";
        String customerName  = "";
        String items         = "";
        double totalAmount   = 0;

        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            Connection conn = DriverManager.getConnection(
                "jdbc:mysql://localhost:3306/studentproject1?useUnicode=true&characterEncoding=UTF-8",
                "root", "jiya@123");

            // Fetch order details
            PreparedStatement fetch = conn.prepareStatement(
                "SELECT user_email, items, total_amount FROM orders WHERE id = ?");
            fetch.setInt(1, Integer.parseInt(orderId));
            ResultSet rs = fetch.executeQuery();
            if (rs.next()) {
                customerEmail = rs.getString("user_email");
                items         = rs.getString("items");
                totalAmount   = rs.getDouble("total_amount");
            }
            fetch.close();

            // Extract name from email
            if (customerEmail != null && customerEmail.contains("@")) {
                customerName = customerEmail.substring(0, customerEmail.indexOf("@"));
                customerName = customerName.substring(0,1).toUpperCase() + customerName.substring(1);
            }

            // Update status
            PreparedStatement update = conn.prepareStatement(
                "UPDATE orders SET status = ? WHERE id = ?");
            update.setString(1, newStatus);
            update.setInt(2, Integer.parseInt(orderId));
            update.executeUpdate();
            update.close();
            conn.close();

            // Send email
            if (customerEmail != null && !customerEmail.isEmpty()) {
                final String fe = customerEmail;
                final String fn = customerName;
                final String fi = items;
                final double ft = totalAmount;
                final String fs = newStatus;
                final String fo = orderId;

                new Thread(() -> {
                    sendStatusEmail(fe, fn, fo, fs, fi, ft);
                }).start();
            }

            response.sendRedirect("admin_dashboard.jsp?tab=orders&msg=Status+updated+to+" + newStatus);

        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect("admin_dashboard.jsp?tab=orders&err=Update+failed");
        }
    }

    private void sendStatusEmail(String toEmail, String name, String orderId,
                                  String status, String items, double total) {

        String subject = "";
        String color   = "";
        String emoji   = "";
        String message = "";
        String extraButtons = ""; // confirmation buttons for Shipped

        switch (status) {
            case "Shipped":
                subject = "🚚 Your Order #" + orderId + " is on the Way!";
                color   = "#3b82f6";
                emoji   = "🚚";
                message = "Great news! Your order is out for delivery and will reach you soon.";

                // Generate confirmation token
                String token = ConfirmDeliveryServlet.generateToken(orderId);
                String baseUrl = "http://localhost:8080/StudentProject1/ConfirmDeliveryServlet";

                String yesUrl = baseUrl + "?orderId=" + orderId +
                                "&token=" + token + "&confirmed=yes";
                String noUrl  = baseUrl + "?orderId=" + orderId +
                                "&token=" + token + "&confirmed=no";

                // YES / NO buttons
                extraButtons =
                    "<div style='margin:28px 0;padding:24px;background:#f0fdf4;border-radius:16px;border:1px solid #bbf7d0;'>" +
                    "<p style='color:#166534;font-weight:800;font-size:14px;margin:0 0 16px;text-align:center;'>Did you receive your order?</p>" +
                    "<div style='display:flex;gap:12px;justify-content:center;flex-wrap:wrap;'>" +

                    // YES button
                    "<a href='" + yesUrl + "' style='display:inline-block;padding:14px 32px;" +
                    "background:#22c55e;color:white;border-radius:12px;font-weight:800;" +
                    "font-size:15px;text-decoration:none;'>✅ Yes, I received it!</a>" +

                    // NO button
                    "<a href='" + noUrl + "' style='display:inline-block;padding:14px 32px;" +
                    "background:#ef4444;color:white;border-radius:12px;font-weight:800;" +
                    "font-size:15px;text-decoration:none;'>❌ Not Received</a>" +

                    "</div></div>";
                break;

            case "Delivered":
                subject = "✅ Your Order #" + orderId + " has been Delivered!";
                color   = "#22c55e";
                emoji   = "✅";
                message = "Your order has been successfully delivered. We hope you love your purchase!";
                break;

            case "Processing":
                subject = "⚙️ Your Order #" + orderId + " is being Processed";
                color   = "#f59e0b";
                emoji   = "⚙️";
                message = "We have received your order and it is currently being processed!";
                break;

            case "Cancelled":
                subject = "❌ Your Order #" + orderId + " has been Cancelled";
                color   = "#ef4444";
                emoji   = "❌";
                message = "Unfortunately your order has been cancelled. Contact us for any queries.";
                break;

            default:
                subject = "📦 Your Order #" + orderId + " Status Update";
                color   = "#6366f1";
                emoji   = "📦";
                message = "Your order status has been updated to: <strong>" + status + "</strong>.";
                break;
        }

        String html =
            "<!DOCTYPE html><html><body style='margin:0;padding:0;background:#f8fafc;font-family:Arial,sans-serif;'>" +
            "<div style='max-width:560px;margin:40px auto;background:white;border-radius:24px;overflow:hidden;box-shadow:0 4px 24px rgba(0,0,0,0.08);'>" +

            // Header
            "<div style='background:" + color + ";padding:36px 40px;text-align:center;'>" +
            "<h1 style='color:white;font-size:2rem;margin:0;'>" + emoji + " Cart.It</h1>" +
            "<p style='color:rgba(255,255,255,0.85);margin:8px 0 0;font-size:14px;'>Order Status Update</p>" +
            "</div>" +

            // Body
            "<div style='padding:40px;'>" +
            "<h2 style='color:#0f172a;font-size:1.4rem;margin:0 0 12px;'>Hi " + name + "! 👋</h2>" +
            "<p style='color:#64748b;font-size:15px;line-height:1.7;margin:0 0 28px;'>" + message + "</p>" +

            // Order info box
            "<div style='background:#f8fafc;border-radius:16px;padding:24px;margin-bottom:20px;border:1px solid #e2e8f0;'>" +
            "<div style='display:flex;justify-content:space-between;margin-bottom:12px;'>" +
            "<span style='color:#94a3b8;font-size:13px;font-weight:700;'>ORDER ID</span>" +
            "<span style='color:#0f172a;font-size:13px;font-weight:800;'>#ORD-" + orderId + "</span>" +
            "</div>" +
            "<div style='display:flex;justify-content:space-between;margin-bottom:12px;'>" +
            "<span style='color:#94a3b8;font-size:13px;font-weight:700;'>STATUS</span>" +
            "<span style='color:" + color + ";font-size:13px;font-weight:800;" +
            "background:" + color + "22;padding:3px 12px;border-radius:99px;'>" + status + "</span>" +
            "</div>" +
            "<div style='display:flex;justify-content:space-between;margin-bottom:12px;'>" +
            "<span style='color:#94a3b8;font-size:13px;font-weight:700;'>ITEMS</span>" +
            "<span style='color:#0f172a;font-size:13px;font-weight:700;max-width:280px;text-align:right;'>" + items + "</span>" +
            "</div>" +
            "<div style='display:flex;justify-content:space-between;padding-top:12px;border-top:1px solid #e2e8f0;'>" +
            "<span style='color:#94a3b8;font-size:13px;font-weight:700;'>TOTAL</span>" +
            "<span style='color:#0f172a;font-size:1.1rem;font-weight:900;'>₹" + (int)total + "</span>" +
            "</div>" +
            "</div>" +

            // YES/NO buttons (only for Shipped)
            extraButtons +

            // View orders button
            "<div style='text-align:center;margin-bottom:28px;'>" +
            "<a href='http://localhost:8080/StudentProject1/order_history.jsp' " +
            "style='display:inline-block;background:" + color + ";color:white;padding:14px 36px;" +
            "border-radius:14px;font-weight:800;font-size:15px;text-decoration:none;'>View My Orders</a>" +
            "</div>" +

            "<p style='text-align:center;color:#cbd5e1;font-size:12px;margin:0;'>" +
            "Thank you for shopping with <strong>Cart.It</strong> 🛒</p>" +
            "</div></div></body></html>";

        EmailUtil.sendEmail(toEmail, subject, html);
    }
}