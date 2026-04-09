package servlet;

import java.io.IOException;
import java.sql.*;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

@WebServlet("/RegisterServlet")
public class RegisterServlet extends HttpServlet {
	// RegisterServlet.java ke andar doPost method:
	protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
	    String name = request.getParameter("name");
	    String email = request.getParameter("email");
	    String pass = request.getParameter("password");

	    try {
	        Class.forName("com.mysql.cj.jdbc.Driver");
	        Connection conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/StudentProject1", "root", "jiya@123");

	        // IMPORTANT: Table columns must be (full_name, email, password)
	        String sql = "INSERT INTO users (full_name, email, password) VALUES (?, ?, ?)";
	        PreparedStatement ps = conn.prepareStatement(sql);
	        ps.setString(1, name);
	        ps.setString(2, email);
	        ps.setString(3, pass);

	        int row = ps.executeUpdate();
	        if (row > 0) {
	            // Success! Redirect to login page
	            response.sendRedirect("login.jsp?signup=success");
	        }
	        conn.close();
	    } catch (Exception e) {
	        e.printStackTrace();
	    }
	}
}