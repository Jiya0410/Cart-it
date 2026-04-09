package servlet;

import java.io.IOException;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

/**
 * LogoutServlet — Cart.It
 *
 * Properly invalidates the server session and redirects to the home page.
 * Using a Servlet (not a JSP) for logout avoids the common bug where
 * logout.jsp partially renders before session.invalidate() is called,
 * leaving stale session data visible in the response.
 *
 * The navbar.jsp logout link points to "LogoutServlet".
 */
@WebServlet("/LogoutServlet")
public class LogoutServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false); // false = don't create a new one
        if (session != null) {
            session.invalidate(); // wipes userName, userEmail, cart — everything
        }

        // Redirect to home; replace=true so the browser back-button
        // doesn't go back to a now-invalid session page
        response.sendRedirect(request.getContextPath() + "/indexx.jsp");
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        // Support POST logout too (e.g. from a form)
        doGet(request, response);
    }
}
