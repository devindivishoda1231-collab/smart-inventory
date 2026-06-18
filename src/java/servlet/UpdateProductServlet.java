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

@WebServlet("/UpdateProductServlet")
public class UpdateProductServlet extends HttpServlet {
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        String id = request.getParameter("id");
        String name = request.getParameter("productName");
        String variant = request.getParameter("variant");
        String cost = request.getParameter("cost_price");
        String sell = request.getParameter("selling_price");
        String qty = request.getParameter("quantity");

        try {
            Connection conn = DBConnection.getConnection();
            String sql = "UPDATE products SET product_name=?, variant=?, cost_price=?, selling_price=?, quantity=? WHERE id=?";
            PreparedStatement ps = conn.prepareStatement(sql);
            
            ps.setString(1, name);
            ps.setString(2, variant);
            ps.setDouble(3, Double.parseDouble(cost));
            ps.setDouble(4, Double.parseDouble(sell));
            ps.setInt(5, Integer.parseInt(qty));
            ps.setInt(6, Integer.parseInt(id));
            
            ps.executeUpdate();
            conn.close();
            
            response.sendRedirect("products.jsp"); // යාවත්කාලීන කිරීමෙන් පසු ප්‍රධාන පිටුවට යවයි
            
        } catch (Exception e) {
            e.printStackTrace();
            response.getWriter().println("Error: " + e.getMessage());
        }
    }
}