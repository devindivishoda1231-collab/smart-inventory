<%@page contentType="text/html" pageEncoding="UTF-8" isELIgnored="false"%>
<%@page import="java.sql.*, model.DBConnection" %>
<%
    String id = request.getParameter("id");
    // ID එක නැත්නම් ප්‍රධාන පිටුවට යවන්න
    if(id == null || id.isEmpty()){
        response.sendRedirect("products.jsp");
        return;
    }

    Connection conn = null;
    PreparedStatement pst = null;
    ResultSet rs = null;

    try {
        conn = DBConnection.getConnection();
        String sql = "SELECT * FROM products WHERE id=?";
        pst = conn.prepareStatement(sql);
        pst.setString(1, id);
        rs = pst.executeQuery();

        if(!rs.next()){
            response.sendRedirect("products.jsp");
            return;
        }
%>
<!DOCTYPE html>
<html>
<head>
    <title>Update Product | Inventory Pro</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <style>
        body { background: #0f172a; height: 100vh; display: flex; align-items: center; justify-content: center; }
        .form-container { max-width: 450px; width: 90%; background: white; padding: 30px; border-radius: 20px; box-shadow: 0 10px 25px rgba(0,0,0,0.2); }
    </style>
</head>
<body>
    <div class="form-container">
        <h3 class="mb-4 fw-bold text-center">Update Product</h3>
        <form action="UpdateProductServlet" method="POST">
            <input type="hidden" name="id" value="<%= rs.getInt("id") %>">
            
            <div class="mb-3">
                <label class="form-label">Product Name</label>
                <input type="text" name="productName" class="form-control" value="<%= rs.getString("product_name") %>" required>
            </div>
            
            <div class="mb-3">
                <label class="form-label">Variant</label>
                <input type="text" name="variant" class="form-control" value="<%= rs.getString("variant") %>" required>
            </div>

            <div class="row">
                <div class="col-md-6 mb-3">
                    <label class="form-label">Cost Price</label>
                    <input type="number" name="cost_price" class="form-control" value="<%= rs.getDouble("cost_price") %>" step="0.01" required>
                </div>
                <div class="col-md-6 mb-3">
                    <label class="form-label">Selling Price</label>
                    <input type="number" name="selling_price" class="form-control" value="<%= rs.getDouble("selling_price") %>" step="0.01" required>
                </div>
            </div>
            
            <div class="mb-3">
                <label class="form-label">Quantity</label>
                <input type="number" name="quantity" class="form-control" value="<%= rs.getInt("quantity") %>" required>
            </div>
            
            <button type="submit" class="btn btn-primary w-100 py-2 fw-bold">Update Product</button>
            <a href="products.jsp" class="btn btn-outline-secondary w-100 mt-2">Cancel</a>
        </form>
    </div>
</body>
</html>
<%
    } catch(Exception e) {
        e.printStackTrace(); 
    } finally {
        if(rs != null) rs.close();
        if(pst != null) pst.close();
        if(conn != null) conn.close();
    }
%>