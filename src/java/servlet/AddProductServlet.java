package servlet;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import model.DBConnection;

@WebServlet("/AddProductServlet")
public class AddProductServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        
        String name = request.getParameter("productName");
        String variant = request.getParameter("variant");
        String costPriceStr = request.getParameter("cost_price");
        String sellingPriceStr = request.getParameter("selling_price");
        String qtyStr = request.getParameter("quantity");

        
        if (name != null && !name.isEmpty() && costPriceStr != null && sellingPriceStr != null && qtyStr != null) {
            try {
                Connection conn = DBConnection.getConnection();
                
                
                String sql = "INSERT INTO products(product_name, variant, cost_price, selling_price, quantity) VALUES(?,?,?,?,?)"; 
                PreparedStatement ps = conn.prepareStatement(sql);
                
                ps.setString(1, name);
                ps.setString(2, variant);
                ps.setDouble(3, Double.parseDouble(costPriceStr));
                ps.setDouble(4, Double.parseDouble(sellingPriceStr));
                ps.setInt(5, Integer.parseInt(qtyStr));
                
                
                ps.executeUpdate();
                
                
                if(conn != null) conn.close();
                response.sendRedirect("products.jsp"); 
                
            } catch (Exception e) {
                e.printStackTrace();
                response.sendRedirect("products.jsp?error=database_error");
            }
        } else {
            response.sendRedirect("products.jsp?error=invalid_data");
        }
    }
    
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        doPost(request, response);
    }
}