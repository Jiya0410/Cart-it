package servlet;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;
import java.util.List;
import javax.servlet.ServletException;
import javax.servlet.ServletRequest;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

@WebServlet("/GetProductsServlet")
public class GetProductsServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        List<Product> products = new ArrayList<>();
        
        try (Connection con = DBConnection.getConnection()) {
            String query = "SELECT * FROM products"; 
            PreparedStatement ps = con.prepareStatement(query);
            ResultSet rs = ps.executeQuery();

         // Replace your while loop with this "Safe" version
            while (rs.next()) {
                Product p = new Product();
                p.setId(rs.getInt("id"));
                p.setName(rs.getString("name"));
                p.setPrice(rs.getDouble("price"));
                
                // SAFE STOCK CHECK
                int stockValue = 0;
                try {
                    stockValue = rs.getInt("stock");
                } catch (Exception e) {
                    // If 'stock' column is missing, it stays 0 instead of crashing
                    stockValue = 0; 
                }
                p.setStock(stockValue);

                // SAFE IMAGE CHECK
                String img = "";
                try {
                    img = rs.getString("image");
                } catch (Exception e) {
                    img = "default.png";
                }
                p.setImage(img);
                
                products.add(p);
            }
            // CRITICAL: This sends the list to the JSP
            request.setAttribute("productList", products);
            request.setAttribute("isLoggedIn", true); // ya false
            ServletRequest session = null;
			request.setAttribute("isLoggedIn", session.getAttribute("user") != null);
            request.getRequestDispatcher("admin_dashboard.jsp").forward(request, response);
           
            
        } catch (Exception e) {
            e.printStackTrace();
            response.getWriter().println("Database Error: " + e.getMessage());
        }
    }

    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        doGet(request, response);
    }
}