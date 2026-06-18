<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.sql.*, model.DBConnection" %>
<%
    if(session.getAttribute("user") == null){
        response.sendRedirect("login.jsp");
        return; 
    }
    String userRole = (session.getAttribute("role") != null) ? (String) session.getAttribute("role") : "staff";
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Manage Inventory | Pro</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@400;500;600&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.10.0/font/bootstrap-icons.css">
    
    <style>
        body { font-family: 'Poppins', sans-serif; background-color: #f4f7f6; color: #333; padding: 2rem; font-size: 0.9rem; }
        .main-card { background: #ffffff; border-radius: 15px; box-shadow: 0 5px 15px rgba(0,0,0,0.05); padding: 1.5rem; }
        
        .table { font-size: 0.85rem; } 
        .table thead { background: #f8f9fa; color: #6c757d; font-size: 0.75rem; letter-spacing: 0.5px; }
        .table td { padding: 0.75rem 1rem; vertical-align: middle; }
        
        .search-bar { border: 1px solid #e9ecef; border-radius: 8px; padding: 0.4rem 0.8rem; width: 250px; font-size: 0.85rem; }
        
        .btn-add { background: #4f46e5; color: white; border-radius: 8px; padding: 0.5rem 1.2rem; font-weight: 500; font-size: 0.85rem; }
        .btn-add:hover { background: #4338ca; color: white; }
        
        .badge-stock { padding: 0.3rem 0.6rem; border-radius: 6px; font-weight: 600; font-size: 0.75rem; }
        
        .modal-content { border-radius: 15px; border: none; }
        .form-control { border: 1px solid #e9ecef; border-radius: 8px; padding: 0.6rem; font-size: 0.85rem; }
    </style>
</head>
<body>

<div class="container main-card">
    <div class="d-flex justify-content-between align-items-center mb-4">
        <div>
            <h4 class="fw-bold mb-1">Inventory Overview</h4>
            <p class="text-muted small mb-0">Manage your stock items efficiently</p>
        </div>
        <div class="d-flex gap-2">
            <input type="text" id="searchInput" class="search-bar" placeholder="Search products..." onkeyup="filterTable()">
            <a href="dashboard.jsp" class="btn btn-outline-secondary btn-sm"><i class="bi bi-arrow-left"></i></a>
        </div>
    </div>

    <table class="table table-hover" id="productTable">
        <thead>
            <tr><th>ID</th><th>PRODUCT NAME</th><th>COST</th><th>PRICE</th><th>STOCK</th><th class="text-center">ACTION</th></tr>
        </thead>
        <tbody>
            <%
                Connection conn = null;
                try {
                    conn = DBConnection.getConnection();
                    ResultSet rs = conn.createStatement().executeQuery("SELECT * FROM products");
                    int i = 1;
                    while(rs.next()) {
                        int qty = rs.getInt("quantity");
            %>
            <tr>
                <td class="text-secondary">#<%= i++ %></td>
                <td class="fw-bold"><%= rs.getString("product_name") %> <span class="badge bg-light text-dark fw-normal"><%= rs.getString("variant") %></span></td>
                <td><%= "admin".equals(userRole) ? "LKR " + rs.getDouble("cost_price") : "---" %></td>
                <td class="text-success fw-bold">LKR <%= rs.getDouble("selling_price") %></td>
                <td><span class="badge-stock <%= qty < 5 ? "bg-danger text-white" : "bg-success text-white" %>"><%= qty %> units</span></td>
                <td class="text-center">
                    <a href="edit_product.jsp?id=<%= rs.getInt("id") %>" class="btn btn-sm btn-outline-primary me-1"><i class="bi bi-pencil"></i></a>
                    <a href="DeleteServlet?id=<%= rs.getInt("id") %>" class="btn btn-sm btn-outline-danger"><i class="bi bi-trash"></i></a>
                </td>
            </tr>
            <% } if(conn != null) conn.close(); } catch(Exception e) { out.println(e.getMessage()); } %>
        </tbody>
    </table>
</div>

<% if("admin".equals(userRole)) { %>
    <button class="btn btn-add" style="position: fixed; bottom: 40px; right: 40px; box-shadow: 0 5px 15px rgba(79, 70, 229, 0.3);" data-bs-toggle="modal" data-bs-target="#addProductModal">
        <i class="bi bi-plus-lg me-1"></i> Add New Product
    </button>
<% } %>

<!-- Modal -->
<div class="modal fade" id="addProductModal" tabindex="-1">
  <div class="modal-dialog modal-dialog-centered">
    <form action="AddProductServlet" method="POST" class="modal-content p-4">
      <h5 class="fw-bold mb-3">Add New Item</h5>
      <div class="mb-3"><input type="text" name="productName" placeholder="Product Name" class="form-control" required></div>
      <div class="mb-3"><input type="text" name="variant" placeholder="Variant" class="form-control" required></div>
      <div class="row">
        <div class="col"><input type="number" step="0.01" name="cost_price" placeholder="Cost" class="form-control" required></div>
        <div class="col"><input type="number" step="0.01" name="selling_price" placeholder="Price" class="form-control" required></div>
      </div>
      <div class="mt-3"><input type="number" name="quantity" placeholder="Quantity" class="form-control" required></div>
      <button type="submit" class="btn btn-add w-100 mt-4">Save Product</button>
    </form>
  </div>
</div>

<script>
function filterTable() {
    let filter = document.getElementById("searchInput").value.toUpperCase();
    let rows = document.querySelector("#productTable tbody").getElementsByTagName("tr");
    for (let row of rows) {
        let name = row.getElementsByTagName("td")[1].textContent;
        row.style.display = name.toUpperCase().includes(filter) ? "" : "none";
    }
}
</script>
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>