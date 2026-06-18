<%
   
    if(session.getAttribute("user") == null){
        
        response.sendRedirect("login.jsp");
        return; 
    }
%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.sql.*, model.DBConnection" %>
<!DOCTYPE html>
<html>
<head>
    <title>Sales Reports | Inventory Pro</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdn.datatables.net/1.13.4/css/dataTables.bootstrap5.min.css">
    <style>
        body { background: #f8fafc; font-family: 'Poppins', sans-serif; }
        .main-container { background: white; padding: 30px; border-radius: 15px; box-shadow: 0 4px 15px rgba(0,0,0,0.05); }
        .table-responsive { overflow-x: auto; }
    </style>
</head>
<body>
<div class="container mt-5 main-container">
    <div class="d-flex justify-content-between align-items-center mb-4">
        <h3>📊 Sales Report History</h3>
        <div>
            <a href="dashboard.jsp" class="btn btn-secondary">Back to Dashboard</a>
            <a href="export_excel.jsp" class="btn btn-success">Export to Excel</a>
        </div>
    </div>
    
    <div class="table-responsive">
        <table id="salesTable" class="table table-hover table-bordered">
            <thead class="table-dark">
                <tr>
                    <th>Sale ID</th>
                    <th>Product Name</th>
                    <th>Quantity Sold</th>
                    <th>Total Price (LKR)</th>
                    <th>Date & Time</th>
                </tr>
            </thead>
            <tbody>
                <% 
                    Connection conn = DBConnection.getConnection();
                    Statement st = conn.createStatement();
                    ResultSet rs = st.executeQuery("SELECT s.*, p.product_name FROM sales_records s JOIN products p ON s.product_id = p.id ORDER BY s.sale_date DESC");
                    while(rs.next()){ 
                %>
                <tr>
                    <td>#<%= rs.getInt("id") %></td>
                    <td><span class="badge bg-primary"><%= rs.getString("product_name") %></span></td>
                    <td><%= rs.getInt("quantity_sold") %></td>
                    <td class="fw-bold text-success">LKR <%= String.format("%,.2f", rs.getDouble("total_price")) %></td>
                    <td><%= rs.getTimestamp("sale_date") %></td>
                </tr>
                <% } rs.close(); st.close(); conn.close(); %>
            </tbody>
        </table>
    </div>
</div>

<script src="https://code.jquery.com/jquery-3.6.0.min.js"></script>
<script src="https://cdn.datatables.net/1.13.4/js/jquery.dataTables.min.js"></script>
<script src="https://cdn.datatables.net/1.13.4/js/dataTables.bootstrap5.min.js"></script>
<script>
    $(document).ready(function() {
        $('#salesTable').DataTable({
            "order": [[ 4, "desc" ]],      
            "pageLength": 20,             
            "lengthMenu": [10, 20, 50, 100] 
        });
    });
</script>
</body>
</html>