package servlet;

import java.io.IOException;
import java.util.List;
import java.util.Map;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

@WebServlet("/RemoveFromCartServlet")
public class RemoveFromCartServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    @Override
    @SuppressWarnings("unchecked")
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String itemId = request.getParameter("itemId");
        HttpSession session = request.getSession(false);

        if (session != null && itemId != null) {
            List<Map<String, String>> cart =
                (List<Map<String, String>>) session.getAttribute("cart");

            if (cart != null) {
                // Remove the first item whose id matches
                cart.removeIf(item -> itemId.equals(item.get("id")));
                session.setAttribute("cart", cart);
            }
        }

        // Redirect back to cart
        response.sendRedirect(request.getContextPath() + "/cart.jsp");
    }
}
