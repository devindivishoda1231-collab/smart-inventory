<%@page contentType="application/vnd.ms-excel" pageEncoding="UTF-8"%>
<%@page import="java.sql.*, model.DBConnection" %>
<%
    response.setHeader("Content-Disposition", "attachment; filename=SalesReport.xls");
%>
<table border="1">
    <tr>
        <th>Sale ID</th>
        <th>Product Name</th>
        <th>Quantity</th>
        <th>Total</th>
        <th>Date</th>
    </tr>
    <% 
        Connection conn = DBConnection.getConnection();
        Statement st = conn.createStatement();
        ResultSet rs = st.executeQuery("SELECT s.*, p.product_name FROM sales_records s JOIN products p ON s.product_id = p.id");
        while(rs.next()){ 
    %>
    <tr>
        <td><%= rs.getInt("id") %></td>
        <td><%= rs.getString("product_name") %></td>
        <td><%= rs.getInt("quantity_sold") %></td>
        <td><%= rs.getDouble("total_price") %></td>
        <td><%= rs.getTimestamp("sale_date") %></td>
    </tr>
    <% } conn.close(); %>
</table>