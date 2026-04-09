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
    protected void doPost(HttpServletRequest req, HttpServletResponse res)
            throws ServletException, IOException {

        // Admin session guard
        HttpSession session = req.getSession(false);
        if (session == null || session.getAttribute("adminEmail") == null) {
            res.sendRedirect("admin_login.jsp");
            return;
        }

        // NOTE: admin_dashboard.jsp sends "order_id" — kept consistent here
        String orderIdStr = req.getParameter("order_id");
        String status     = req.getParameter("status");
        String redirect   = req.getContextPath() + "/admin_dashboard.jsp";

        if (orderIdStr == null || status == null) {
            res.sendRedirect(redirect + "?tab=orders&err=Missing+params");
            return;
        }

        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            Connection con = DriverManager.getConnection(
                "jdbc:mysql://localhost:3306/studentproject1?useUnicode=true&characterEncoding=UTF-8",
                "root", "jiya@123");

            PreparedStatement ps = con.prepareStatement(
                "UPDATE orders SET status=? WHERE id=?");
            ps.setString(1, status.trim());
            ps.setInt(2,    Integer.parseInt(orderIdStr.trim()));
            ps.executeUpdate();
            con.close();

            res.sendRedirect(redirect + "?tab=orders&msg=Status+updated+to+" +
                java.net.URLEncoder.encode(status, "UTF-8"));

        } catch (Exception e) {
            e.printStackTrace();
            res.sendRedirect(redirect + "?tab=orders&err=" +
                java.net.URLEncoder.encode("Update failed: " + e.getMessage(), "UTF-8"));
        }
    }
}
