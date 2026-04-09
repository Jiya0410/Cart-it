package servlet;

import java.io.IOException;
import java.sql.*;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

@WebServlet("/UpdateProfileServlet")
public class UpdateProfileServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String newName    = request.getParameter("newName");
        String newPhone   = request.getParameter("newPhone");
        String newAddress = request.getParameter("newAddress");

        HttpSession session = request.getSession();
        String userEmail = (String) session.getAttribute("userEmail");

        if (userEmail == null) {
            response.sendRedirect("login.jsp");
            return;
        }

        Connection conn = null;
        PreparedStatement ps = null;

        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            conn = DriverManager.getConnection(
                "jdbc:mysql://localhost:3306/StudentProject1", "root", "jiya@123");

            // FIX: column is full_name not name
            String sql = "UPDATE users SET full_name=?, phone=?, address=? WHERE email=?";
            ps = conn.prepareStatement(sql);
            ps.setString(1, newName);
            ps.setString(2, newPhone);
            ps.setString(3, newAddress);
            ps.setString(4, userEmail);
            int rowsUpdated = ps.executeUpdate();

            if (rowsUpdated > 0) {
                session.setAttribute("userName", newName);
                response.sendRedirect("user_profile.jsp?status=success");
            } else {
                response.sendRedirect("user_profile.jsp?status=fail");
            }

        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect("user_profile.jsp?status=error");
        } finally {
            try { if (ps   != null) ps.close();   } catch (Exception ignored) {}
            try { if (conn != null) conn.close(); } catch (Exception ignored) {}
        }
    }
}
