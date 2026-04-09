package servlet;

import java.io.IOException;
import java.sql.*;
import java.util.*;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

@WebServlet("/PlaceOrderServlet")
public class PlaceOrderServlet extends HttpServlet {
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);

        if (session == null || session.getAttribute("userEmail") == null) {
            response.sendRedirect("login.jsp?error=session_expired");
            return;
        }

        String email   = (String) session.getAttribute("userEmail");
        String address = request.getParameter("address");

        // ── Build items string ──────────────────────────────────────────
        // For cart.jsp orders: read from session cart (form never sends items)
        // For tiffin orders:   cartData hidden input is sent — use that
        String cartData = request.getParameter("cartData");

        if (cartData == null || cartData.trim().isEmpty()) {
            // Build from session cart
            @SuppressWarnings("unchecked")
            List<Map<String, String>> cart =
                (List<Map<String, String>>) session.getAttribute("cart");

            if (cart != null && !cart.isEmpty()) {
                StringBuilder sb = new StringBuilder();
                int total = 0;
                for (Map<String, String> item : cart) {
                    String name  = item.get("name")  != null ? item.get("name")  : "Item";
                    String price = item.get("price") != null ? item.get("price") : "0";
                    sb.append(name).append(" (₹").append(price).append("), ");
                    try { total += Integer.parseInt(price.trim()); } catch (Exception ignored) {}
                }
                // Remove trailing comma
                if (sb.length() > 2) sb.setLength(sb.length() - 2);
                sb.append(" | Total: ₹").append(total);
                cartData = sb.toString();
            } else {
                cartData = "No items";
            }
        }

        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            Connection conn = DriverManager.getConnection(
                "jdbc:mysql://localhost:3306/StudentProject1", "root", "jiya@123");

            // order_date saved as NOW() so it always appears in order history
            String sql = "INSERT INTO orders (user_email, items, address, order_date) VALUES (?, ?, ?, NOW())";
            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setString(1, email);
            ps.setString(2, cartData);
            ps.setString(3, address);
            ps.executeUpdate();
            ps.close();
            conn.close();

            // ── Clear cart from session ─────────────────────────────────
            session.removeAttribute("cart");

            response.sendRedirect("order_success.jsp?id=" + System.currentTimeMillis() % 100000);

        } catch (Exception e) {
            e.printStackTrace();
            response.getWriter().println("Internal Server Error: " + e.getMessage());
        }
    }
}
