package servlet; 

import java.io.*;
import java.sql.*;
import javax.servlet.*;
import javax.servlet.http.*;
import javax.servlet.annotation.WebServlet;
import model.DBConnection;

@WebServlet("/ProcessSaleServlet")
public class ProcessSaleServlet extends HttpServlet {

    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        
        // Login පරීක්ෂාව
        HttpSession session = request.getSession();
        if(session.getAttribute("user") == null) {
            response.sendRedirect("login.jsp");
            return;
        }

        // Retrieve data from POS form
        try {
            int productId = Integer.parseInt(request.getParameter("productId"));
            String pName = request.getParameter("pName"); 
            int qty = Integer.parseInt(request.getParameter("qty"));
            double total = Double.parseDouble(request.getParameter("total_price"));

            String invoiceId = "INV-" + System.currentTimeMillis();

            Connection conn = DBConnection.getConnection();
            conn.setAutoCommit(false); // Start Transaction

            // 1. Insert into sales_records
            String sqlSale = "INSERT INTO sales_records (product_id, quantity_sold, total_price, invoice_number, sale_date) VALUES (?, ?, ?, ?, NOW())";
            PreparedStatement ps1 = conn.prepareStatement(sqlSale);
            ps1.setInt(1, productId);
            ps1.setInt(2, qty);
            ps1.setDouble(3, total);
            ps1.setString(4, invoiceId);
            ps1.executeUpdate();

            // 2. Update stock in products table
            String sqlUpdate = "UPDATE products SET quantity = quantity - ? WHERE id = ?";
            PreparedStatement ps2 = conn.prepareStatement(sqlUpdate);
            ps2.setInt(1, qty);
            ps2.setInt(2, productId);
            ps2.executeUpdate();

            conn.commit(); 
            conn.close();

            // 3. Set attributes for invoice.jsp
            request.setAttribute("invoiceId", invoiceId);
            request.setAttribute("pName", pName);
            request.setAttribute("qty", qty);
            request.setAttribute("total", total);

            RequestDispatcher rd = request.getRequestDispatcher("invoice.jsp");
            rd.forward(request, response);

        } catch (Exception e) {
            e.printStackTrace();
            response.getWriter().println("Error processing sale: " + e.getMessage());
        }
    }
}