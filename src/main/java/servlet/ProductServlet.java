package servlet;

import java.io.IOException;
import java.sql.*;
import javax.servlet.*;
import javax.servlet.http.*;

public class ProductServlet extends HttpServlet {

    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");

        StringBuilder sb = new StringBuilder("[");

        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            Connection conn = DriverManager.getConnection(
                "jdbc:mysql://localhost:3306/StudentProject1",
                "root",
                "jiya@123"
            );

            Statement st = conn.createStatement();
            ResultSet rs = st.executeQuery("SELECT * FROM stationery_items");

            while(rs.next()){
                sb.append("{");
                sb.append("\"id\":").append(rs.getInt("id")).append(",");
                sb.append("\"name\":\"").append(rs.getString("item_name").replace("\"","\\\"")).append("\",");
                sb.append("\"price\":").append(rs.getInt("price")).append(",");
                sb.append("\"image\":\"").append(rs.getString("image_url")).append("\",");
                sb.append("\"category\":\"").append(rs.getString("category")).append("\",");
                sb.append("\"rating\":").append(rs.getDouble("rating"));
                sb.append("},");
            }

            if(sb.length() > 1){
                sb.deleteCharAt(sb.length()-1);
            }

            sb.append("]");

            conn.close();

        } catch(Exception e){
            e.printStackTrace();
        }

        response.getWriter().print(sb.toString());
    }
}