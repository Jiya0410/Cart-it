package servlet;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

@WebServlet("/ResetPasswordServlet")
public class ResetPasswordServlet extends HttpServlet {
    private static final long serialVersionUID = 1L; // Recommended to avoid Eclipse warnings

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        // 1. Get the new password from the form
        String newPassword = request.getParameter("newPassword");
        
        // 2. Get the email that was stored in the session by ForgotPasswordServlet
        HttpSession session = request.getSession();
        String email = (String) session.getAttribute("resetEmail");

        // 3. Security Check: If someone tries to access this page without going through "Forgot Password"
        if (email == null) {
            response.sendRedirect("login.jsp?error=invalid_session");
            return;
        }

        // 4. Update the password in the database
        try (Connection con = DBConnection.getConnection()) {
            
            String sql = "UPDATE students SET password=? WHERE email=?";
            PreparedStatement ps = con.prepareStatement(sql);
            ps.setString(1, newPassword);
            ps.setString(2, email);

            int rowsUpdated = ps.executeUpdate();

            if (rowsUpdated > 0) {
                // Success! Clear the session and send to login
                session.removeAttribute("resetEmail");
                response.sendRedirect("login.jsp?reset=success");
            } else {
                // If for some reason the update failed
                response.sendRedirect("reset_password.jsp?error=db_error");
            }

        } catch (Exception e) {
            e.printStackTrace();
            response.getWriter().println("System Error: " + e.getMessage());
        }
    }
}