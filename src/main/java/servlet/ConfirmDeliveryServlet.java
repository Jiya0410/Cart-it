package servlet;

import java.io.*;
import java.sql.*;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

@WebServlet("/ConfirmDeliveryServlet")
public class ConfirmDeliveryServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    // Simple token generator — same logic that was in DeliveryEmailServlet
    public static String generateToken(String orderId) {
        return Integer.toHexString(("cartit-secret-" + orderId).hashCode());
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse res)
            throws ServletException, IOException {

        String orderId   = req.getParameter("orderId");
        String token     = req.getParameter("token");
        String confirmed = req.getParameter("confirmed");

        res.setContentType("text/html;charset=UTF-8");
        PrintWriter out = res.getWriter();

        // Validate token
        if (orderId == null || token == null ||
            !token.equals(generateToken(orderId))) {
            showPage(out, "❌ Invalid Link",
                "This confirmation link is invalid or has expired.",
                "#ef4444", false);
            return;
        }

        boolean isYes    = "yes".equalsIgnoreCase(confirmed);
        String newStatus = isYes ? "Delivered" : "Issue Reported";

        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            Connection con = DriverManager.getConnection(
                "jdbc:mysql://localhost:3306/studentproject1?useUnicode=true&characterEncoding=UTF-8",
                "root", "jiya@123");

            PreparedStatement ps = con.prepareStatement(
                "UPDATE orders SET status=? WHERE id=? AND LOWER(status) IN ('shipped','processing')");
            ps.setString(1, newStatus);
            ps.setInt(2, Integer.parseInt(orderId.trim()));
            ps.executeUpdate();
            con.close();

            if (isYes) {
                showPage(out, "✅ Thank You!",
                    "We've confirmed delivery of Order #" + orderId +
                    ". Thank you for shopping with Cart.It!",
                    "#22c55e", true);
            } else {
                showPage(out, "📞 We're On It!",
                    "We've noted that Order #" + orderId +
                    " has not been received. Our team will contact you within 24 hours.",
                    "#f59e0b", true);
            }

        } catch (Exception e) {
            e.printStackTrace();
            showPage(out, "⚠️ Something Went Wrong",
                "Could not update your order. Please contact support with Order #" + orderId,
                "#ef4444", false);
        }
    }

    private void showPage(PrintWriter out, String title, String message,
                          String color, boolean success) {
        out.println("<!DOCTYPE html><html><head><meta charset='UTF-8'>");
        out.println("<meta name='viewport' content='width=device-width,initial-scale=1'>");
        out.println("<title>" + title + " | Cart.It</title>");
        out.println("<style>");
        out.println("*{box-sizing:border-box;margin:0;padding:0;}");
        out.println("body{font-family:Arial,sans-serif;background:#f1f5f9;min-height:100vh;display:flex;align-items:center;justify-content:center;padding:20px;}");
        out.println(".card{background:white;border-radius:24px;padding:48px 40px;max-width:480px;width:100%;text-align:center;box-shadow:0 8px 40px rgba(0,0,0,0.1);}");
        out.println(".icon{font-size:4rem;margin-bottom:20px;}");
        out.println("h1{font-size:1.8rem;font-weight:900;color:#0f172a;margin-bottom:14px;}");
        out.println("p{color:#64748b;line-height:1.7;font-size:1rem;margin-bottom:28px;}");
        out.println(".btn{display:inline-block;padding:14px 32px;border-radius:12px;font-weight:800;text-decoration:none;font-size:14px;background:" + color + ";color:white;}");
        out.println(".brand{display:flex;align-items:center;justify-content:center;gap:8px;margin-bottom:28px;}");
        out.println(".brand span{font-size:1.4rem;font-weight:900;color:#6366f1;}");
        out.println("</style></head><body>");
        out.println("<div class='card'>");
        out.println("<div class='brand'><span>Cart.It</span></div>");
        out.println("<div class='icon'>" + title.charAt(0) + "</div>");
        out.println("<h1>" + title.substring(title.indexOf(' ') + 1) + "</h1>");
        out.println("<p>" + message + "</p>");
        out.println("<a href='indexx.jsp' class='btn'>Back to Cart.It →</a>");
        out.println("</div></body></html>");
    }
}