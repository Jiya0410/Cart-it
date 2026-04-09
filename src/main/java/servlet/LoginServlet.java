package servlet;

import java.io.IOException;
import java.io.PrintWriter;
import java.sql.*;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

@WebServlet("/LoginServlet")
public class LoginServlet extends HttpServlet {
	// Inside your LoginServlet's doPost method:
	protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
		// Inside your LoginServlet's doPost method
		String email = request.getParameter("email");
		String pass = request.getParameter("password");

		try {
		    Class.forName("com.mysql.cj.jdbc.Driver");
		    Connection conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/StudentProject1", "root", "jiya@123");

		    // Use a prepared statement to prevent SQL injection
		    String sql = "SELECT * FROM users WHERE email = ? AND password = ?";
		    PreparedStatement ps = conn.prepareStatement(sql);
		    ps.setString(1, email);
		    ps.setString(2, pass);

		    ResultSet rs = ps.executeQuery();

		 // Inside doPost after running the query
		    if (rs.next()) {
		        HttpSession session = request.getSession();
		        
		        // This MUST match the 'full_name' column from your DESC users output
		        session.setAttribute("userName", rs.getString("full_name")); 
		        session.setAttribute("userEmail", rs.getString("email"));
		        
		        // Redirect to home page
		        response.sendRedirect("indexx.jsp");
		    } else {
		        // This triggers the red error box you saw earlier
		        response.sendRedirect("login.jsp?error=invalid");
		    }
		    conn.close();
		} catch (Exception e) {
		    e.printStackTrace();
		}
	}
}