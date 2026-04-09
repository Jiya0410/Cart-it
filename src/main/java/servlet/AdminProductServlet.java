package servlet;

import java.io.IOException;
import java.sql.*;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

@WebServlet("/AdminProductServlet")
public class AdminProductServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;
    private static final String DB_URL  = "jdbc:mysql://localhost:3306/studentproject1?useUnicode=true&characterEncoding=UTF-8";
    private static final String DB_USER = "root";
    private static final String DB_PASS = "jiya@123";

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse res)
            throws ServletException, IOException {

        // Admin session guard
        HttpSession session = req.getSession(false);
        if (session == null || session.getAttribute("adminEmail") == null) {
            res.sendRedirect("admin_login.jsp");
            return;
        }

        String action  = req.getParameter("action");
        String redirect = req.getContextPath() + "/admin_dashboard.jsp";
        if (action == null) { res.sendRedirect(redirect + "?err=No+action"); return; }

        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            Connection con = DriverManager.getConnection(DB_URL, DB_USER, DB_PASS);

            switch (action) {

                /* ── STATIONERY ─────────────────────────────────────── */
                case "add_stationery": {
                    PreparedStatement ps = con.prepareStatement(
                        "INSERT INTO stationery_items(item_name,price,category,rating,image_url) VALUES(?,?,?,?,?)");
                    ps.setString(1, safe(req, "item_name"));
                    ps.setInt(2,    safeInt(req, "price"));
                    ps.setString(3, safe(req, "category"));
                    ps.setDouble(4, safeDbl(req, "rating"));
                    ps.setString(5, safe(req, "image_url"));
                    ps.executeUpdate();
                    res.sendRedirect(redirect + "?tab=stationery&msg=Item+added!");
                    break;
                }
                case "delete_stationery": {
                    PreparedStatement ps = con.prepareStatement("DELETE FROM stationery_items WHERE id=?");
                    ps.setInt(1, safeInt(req, "id"));
                    ps.executeUpdate();
                    res.sendRedirect(redirect + "?tab=stationery&msg=Item+deleted");
                    break;
                }

                /* ── DAILY NEEDS ─────────────────────────────────────── */
                case "add_daily": {
                    PreparedStatement ps = con.prepareStatement(
                        "INSERT INTO daily_needs(item_name,price,category,image_url) VALUES(?,?,?,?)");
                    ps.setString(1, safe(req, "item_name"));
                    ps.setInt(2,    safeInt(req, "price"));
                    ps.setString(3, safe(req, "category"));
                    ps.setString(4, safe(req, "image_url"));
                    ps.executeUpdate();
                    res.sendRedirect(redirect + "?tab=daily&msg=Item+added!");
                    break;
                }
                case "delete_daily": {
                    PreparedStatement ps = con.prepareStatement("DELETE FROM daily_needs WHERE id=?");
                    ps.setInt(1, safeInt(req, "id"));
                    ps.executeUpdate();
                    res.sendRedirect(redirect + "?tab=daily&msg=Item+deleted");
                    break;
                }

                /* ── CUSTOM BOXES ────────────────────────────────────── */
                case "add_box": {
                    PreparedStatement ps = con.prepareStatement(
                        "INSERT INTO custom_boxes(box_name,price,tag_name,image_url) VALUES(?,?,?,?)");
                    ps.setString(1, safe(req, "box_name"));
                    ps.setInt(2,    safeInt(req, "price"));
                    ps.setString(3, safe(req, "tag_name"));
                    ps.setString(4, safe(req, "image_url"));
                    ps.executeUpdate();
                    res.sendRedirect(redirect + "?tab=boxes&msg=Box+added!");
                    break;
                }
                case "delete_box": {
                    PreparedStatement ps = con.prepareStatement("DELETE FROM custom_boxes WHERE id=?");
                    ps.setInt(1, safeInt(req, "id"));
                    ps.executeUpdate();
                    res.sendRedirect(redirect + "?tab=boxes&msg=Box+deleted");
                    break;
                }

                /* ── PG STAYS ────────────────────────────────────────── */
                case "add_pg": {
                    PreparedStatement ps = con.prepareStatement(
                        "INSERT INTO pg_stays(title,price,location,image_path) VALUES(?,?,?,?)");
                    ps.setString(1, safe(req, "name"));
                    ps.setInt(2,    safeInt(req, "price"));
                    ps.setString(3, safe(req, "location"));
                    ps.setString(4, safe(req, "image_path"));
                    ps.executeUpdate();
                    res.sendRedirect(redirect + "?tab=pg&msg=PG+added!");
                    break;
                }
                case "delete_pg": {
                    PreparedStatement ps = con.prepareStatement("DELETE FROM pg_stays WHERE id=?");
                    ps.setInt(1, safeInt(req, "id"));
                    ps.executeUpdate();
                    res.sendRedirect(redirect + "?tab=pg&msg=PG+deleted");
                    break;
                }

                default:
                    res.sendRedirect(redirect + "?err=Unknown+action:+" + action);
            }

            con.close();

        } catch (Exception e) {
            e.printStackTrace();
            try {
                res.sendRedirect(redirect + "?err=" +
                    java.net.URLEncoder.encode("DB Error: " + e.getMessage(), "UTF-8"));
            } catch (Exception ex) { ex.printStackTrace(); }
        }
    }

    // ── Helpers ─────────────────────────────────────────────────────────────
    private String safe(HttpServletRequest req, String key) {
        String v = req.getParameter(key);
        return (v != null) ? v.trim() : "";
    }
    private int safeInt(HttpServletRequest req, String key) {
        try { return Integer.parseInt(safe(req, key)); } catch (Exception e) { return 0; }
    }
    private double safeDbl(HttpServletRequest req, String key) {
        try { return Double.parseDouble(safe(req, key)); } catch (Exception e) { return 0.0; }
    }
}
