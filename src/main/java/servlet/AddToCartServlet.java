package servlet;

import java.io.IOException;
import java.io.PrintWriter;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

/**
 * AddToCartServlet — Cart.It
 *
 * FIX SUMMARY vs original:
 *  1. Validates all three required parameters before touching the session.
 *  2. Returns JSON (not plain text) so the JS caller can read the new
 *     cart count and update the navbar badge without a page reload.
 *  3. Sets proper Content-Type so fetch() doesn't treat the body as HTML.
 *  4. Sends a 400 Bad Request with an error JSON on bad input instead of
 *     silently adding a null item to the cart.
 *  5. Handles the unchecked cast with @SuppressWarnings so the compiler
 *     doesn't emit a warning on every build.
 */
@WebServlet("/AddToCartServlet")
public class AddToCartServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    @Override
    @SuppressWarnings("unchecked")   // safe: we always put List<Map<String,String>> into session
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        // ── 1. Read & validate parameters ───────────────────────────────────
        String id    = request.getParameter("productId");
        String name  = request.getParameter("productName");
        String price = request.getParameter("productPrice");

        // Set response type FIRST — before any write
        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");
        PrintWriter out = response.getWriter();

        if (id == null || id.trim().isEmpty() ||
            name == null || name.trim().isEmpty() ||
            price == null || price.trim().isEmpty()) {

            response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
            out.write("{\"success\":false,\"message\":\"Missing product parameters\",\"cartCount\":0}");
            return;
        }

        // ── 2. Get or create the cart in the session ─────────────────────────
        HttpSession session = request.getSession(true); // true = create if absent

        List<Map<String, String>> cart =
                (List<Map<String, String>>) session.getAttribute("cart");

        if (cart == null) {
            cart = new ArrayList<>();
        }

        // ── 3. Build the item map ────────────────────────────────────────────
        Map<String, String> item = new HashMap<>();
        item.put("id",    id.trim());
        item.put("name",  name.trim());
        item.put("price", price.trim());

        // ── 4. Add and persist ───────────────────────────────────────────────
        cart.add(item);
        session.setAttribute("cart", cart);

        // ── 5. Return JSON with the new count so JS can update the badge ─────
        int cartCount = cart.size();
        response.setStatus(HttpServletResponse.SC_OK);
        out.write("{\"success\":true,\"message\":\"Item added\",\"cartCount\":" + cartCount + "}");
    }
}
