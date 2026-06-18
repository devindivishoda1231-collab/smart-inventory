<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.sql.*, model.DBConnection, java.util.*" %>
<%
    // session එක පරීක්ෂා කර login නැත්නම් index.jsp වෙත යවයි
    if(session.getAttribute("user") == null){
        response.sendRedirect("index.jsp");
        return; 
    }
    
    String userRole = (session.getAttribute("role") != null) ? (String) session.getAttribute("role") : "staff";

    
    if("staff".equals(userRole)){
        response.sendRedirect("pos_sales.jsp");
        return;
    }
%>
<%
    
    Connection conn = DBConnection.getConnection();
    double todaySales = 0.0;
    double monthlySales = 0.0;
    String topProduct = "N/A";
    
    Statement st1 = conn.createStatement();
    ResultSet rs1 = st1.executeQuery("SELECT SUM(total_price) FROM sales_records WHERE DATE(sale_date) = CURDATE()");
    if (rs1.next()) todaySales = rs1.getDouble(1);

    Statement st2 = conn.createStatement();
    ResultSet rs2 = st2.executeQuery("SELECT SUM(total_price) FROM sales_records WHERE MONTH(sale_date) = MONTH(CURDATE())");
    if (rs2.next()) monthlySales = rs2.getDouble(1);

    Statement st3 = conn.createStatement();
    ResultSet rs3 = st3.executeQuery("SELECT p.product_name FROM products p JOIN sales_records s ON p.id = s.product_id GROUP BY p.id ORDER BY SUM(s.quantity_sold) DESC LIMIT 1");
    if (rs3.next()) topProduct = rs3.getString(1);

    Statement stToday = conn.createStatement();
    ResultSet rsToday = stToday.executeQuery("SELECT p.product_name, s.quantity_sold, s.sale_date FROM sales_records s JOIN products p ON s.product_id = p.id WHERE DATE(s.sale_date) = CURDATE() ORDER BY s.sale_date DESC");
    
    Statement stMonthly = conn.createStatement();
    ResultSet rsMonthly = stMonthly.executeQuery("SELECT p.product_name, s.quantity_sold, s.sale_date FROM sales_records s JOIN products p ON s.product_id = p.id WHERE MONTH(s.sale_date) = MONTH(CURDATE()) ORDER BY s.sale_date DESC");
%>
<!DOCTYPE html>
<html>
<head>
    <meta http-equiv="Cache-Control" content="no-cache, no-store, must-revalidate" />
    <meta http-equiv="Pragma" content="no-cache" />
    <meta http-equiv="Expires" content="0" />
    
    <title>Inventory Pro | Overview</title>
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@300;400;600&display=swap" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.10.0/font/bootstrap-icons.css">
    <script src="https://cdn.jsdelivr.net/npm/chart.js"></script>
    <style>
        body { font-family: 'Poppins', sans-serif; background: #f8fafc; display: flex; }
        .sidebar { width: 260px; background: #0f172a; color: white; height: 100vh; position: fixed; padding: 25px; display: flex; flex-direction: column; }
        .sidebar h2 { color: #38bdf8; margin-bottom: 40px; font-weight: 600; font-size: 22px; }
        .nav-links { flex-grow: 1; }
        .nav-links a { color: #cbd5e1; display: block; padding: 12px; text-decoration: none; border-radius: 8px; transition: 0.3s; margin-bottom: 5px; }
        .nav-links a:hover, .nav-links a.active { background: #1e293b; color: white; }
        .main-content { margin-left: 260px; padding: 30px; width: 100%; }
        #live-clock { color: #64748b; font-size: 0.9rem; margin-top: 5px; }
        .card { border: none; border-radius: 12px; box-shadow: 0 2px 10px rgba(0,0,0,0.05); padding: 15px; min-height: 90px; }
        .card-title { font-size: 0.7rem; text-transform: uppercase; color: #64748b; font-weight: 700; margin-bottom: 2px; }
        .card-value { font-size: 1.2rem !important; font-weight: 700; color: #1e293b; }
        .card-low-stock { border: 2px solid #ef4444; background: #fff5f5; }
        .card-low-stock .card-value { color: #ef4444; }
        .table-container { background: white;margin-top: 50px; padding: 25px; border-radius: 15px; box-shadow: 0 4px 15px rgba(0,0,0,0.05); }
        .btn-logout { background: #ef4444; color: white; border: none; padding: 12px; border-radius: 8px; font-weight: 600; text-align: center; text-decoration: none; }
        .ai-card { background: linear-gradient(135deg, #6366f1, #3b82f6); color: white; }
        .ai-card .card-title, .ai-card .card-value { color: white !important; }
        .product-card { cursor: pointer; background: #ffffff; border-radius: 15px; padding: 15px 10px; transition: all 0.3s ease; border: 1px solid #e2e8f0; box-shadow: 0 5px 10px rgba(0,0,0,0.02); text-align: center; }
        .product-card:hover { transform: translateY(-5px); border-color: #38bdf8; }
        .alert-item { border-radius: 10px; margin-bottom: 10px; transition: 0.3s; }
        .alert-item:hover { transform: scale(1.01); }
      
    
    .product-grid {
        display: grid;
        grid-template-columns: repeat(auto-fill, minmax(160px, 1fr));
        gap: 15px;
        margin-top: 20px;
    }

    .product-card {
        background: #ffffff;
        border-radius: 12px;
        padding: 15px;
        border: 1px solid #e2e8f0;
        text-align: center;
        cursor: pointer;
        transition: all 0.3s ease;
        box-shadow: 0 2px 5px rgba(0,0,0,0.05);
    }

    .product-card:hover {
        transform: translateY(-5px);
        box-shadow: 0 8px 15px rgba(0,0,0,0.1);
        border-color: #38bdf8;
    }

    .product-card i { font-size: 1.8rem; color: #38bdf8; }
    .product-card h6 { margin-top: 10px; font-weight: 600; color: #1e293b; }
    .product-card small { color: #64748b; }

    </style>
</head>
<body onload="updateTime()">
    <div class="sidebar">
        <h2>Inventory Pro</h2>
        <div class="nav-links">
            <a href="#" class="active">Inventory Overview</a>
            <a href="products.jsp">Product Management</a>
            <a href="pos_sales.jsp">Point of Sale</a>
            <a href="reports.jsp">Sales Reports</a>
        </div>
        <a href="LogoutServlet" class="btn-logout">Logout</a>
    </div>

    <div class="main-content">
        <div class="d-flex justify-content-between align-items-center mb-4">
            <div><h1 class="fw-bold text-dark">Inventory Overview</h1><p id="live-clock"></p></div>
            <button class="btn btn-dark px-4" onclick="window.print()">Print Report</button>
        </div>
        
        <% 
            Statement stItem = conn.createStatement();
            ResultSet rsItems = stItem.executeQuery("SELECT SUM(quantity) FROM products");
            int totalItems = rsItems.next() ? rsItems.getInt(1) : 0;
            Statement stLow = conn.createStatement();
            ResultSet rsLow = stLow.executeQuery("SELECT COUNT(*) FROM products WHERE quantity < 5");
            int lowStock = rsLow.next() ? rsLow.getInt(1) : 0;
        %>

        <div class="row g-3 mb-4">
            <div class="col-md-3"><div class="card"><div class="card-title">Total Items</div><div class="card-value"><%= totalItems %></div></div></div>
            <div class="col-md-3" style="cursor:pointer" data-bs-toggle="modal" data-bs-target="#todayModal"><div class="card"><div class="card-title">Today's Sales</div><div class="card-value">LKR <%= String.format("%,.2f", todaySales) %></div></div></div>
            <div class="col-md-3" style="cursor:pointer" data-bs-toggle="modal" data-bs-target="#monthlyModal"><div class="card"><div class="card-title">Monthly Sales</div><div class="card-value">LKR <%= String.format("%,.2f", monthlySales) %></div></div></div>
            <div class="col-md-3"><div class="card card-low-stock"><div class="card-title">Low Stock Alerts</div><div class="card-value"><%= lowStock %> Items</div></div></div>
            <div class="col-md-3"><div class="card ai-card"><div class="card-title">Top Product</div><div class="card-value" style="font-size: 1.1rem !important;"><%= topProduct %></div></div></div>
        </div>

        <div class="row">
            <div class="col-md-6">
                <div class="table-container mb-4">
                    <h4>Sales Trend Analysis (Last 7 Days)</h4>
                    <canvas id="salesChart" style="max-height: 250px;"></canvas>
                </div>
            </div>
            <div class="col-md-6">
                <div class="table-container mb-4">
                    <h4>Product Stock Distribution</h4>
                    <canvas id="productPieChart" style="max-height: 250px;"></canvas>
                </div>
            </div>
        </div>

        <% 
           List<String> dates = new ArrayList<>();
           List<Double> totals = new ArrayList<>();
           Statement stChart = conn.createStatement();
           ResultSet rsChart = stChart.executeQuery("SELECT DATE(sale_date) as date, SUM(total_price) as daily_total FROM sales_records WHERE sale_date >= DATE_SUB(CURDATE(), INTERVAL 7 DAY) GROUP BY DATE(sale_date) ORDER BY date ASC");
           while(rsChart.next()){
               dates.add(rsChart.getString("date"));
               totals.add(rsChart.getDouble("daily_total"));
           }

           List<String> productNames = new ArrayList<>();
           List<Integer> productQuantities = new ArrayList<>();
           Statement stPie = conn.createStatement();
           ResultSet rsPie = stPie.executeQuery("SELECT product_name, SUM(quantity) as total_qty FROM products GROUP BY product_name");
           while(rsPie.next()){
               productNames.add(rsPie.getString("product_name"));
               productQuantities.add(rsPie.getInt("total_qty"));
           }
        %>
        <script>
            // Sales Chart
            const ctx = document.getElementById('salesChart').getContext('2d');
            new Chart(ctx, { type: 'line', data: { labels: [ <% for(String d : dates) { %> "<%= d %>", <% } %> ], datasets: [{ label: 'Daily Sales (LKR)', data: [ <% for(Double t : totals) { %> <%= t %>, <% } %> ], borderColor: '#3b82f6', backgroundColor: 'rgba(59, 130, 246, 0.1)', fill: true, tension: 0.3 }] }, options: { responsive: true, maintainAspectRatio: false } });

            // Pie Chart
            const pieCtx = document.getElementById('productPieChart').getContext('2d');
            new Chart(pieCtx, {
                type: 'bar',
                data: {
                    labels: [ <% for(String name : productNames) { %> "<%= name %>", <% } %> ],
                    datasets: [{
                        data: [ <% for(Integer qty : productQuantities) { %> <%= qty %>, <% } %> ],
                        backgroundColor: ['#3b82f6', '#10b981', '#f59e0b', '#ef4444', '#8b5cf6', '#ec4899']
                    }]
                },
                options: { 
                    responsive: true, 
                    maintainAspectRatio: false,
                    plugins: {
                        legend: {
                            display: false // Legend (නාමාවලිය) ඉවත් කරන ලදී
                        }
                    }
                }
            });
        </script>
        <div class="row g-3">
    <%
        
        Statement stCat = conn.createStatement();
        ResultSet rsCat = stCat.executeQuery("SELECT product_name, SUM(quantity) as total_stock FROM products GROUP BY product_name");
        while(rsCat.next()){
            String pName = rsCat.getString("product_name");
            int totalStock = rsCat.getInt("total_stock");
            
            String modalId = "viewModal" + Math.abs(pName.hashCode());
    %>
    <div class="col-6 col-md-3 col-lg-2">
        <div class="product-card" data-bs-toggle="modal" data-bs-target="#<%= modalId %>">
            <i class="bi bi-box-seam" style="font-size: 1.5rem; color: #38bdf8;"></i>
            <h6 class="mt-2 text-capitalize"><%= pName %></h6>
            <small class="text-muted">Stock: <%= totalStock %></small>
        </div>
    </div>

    <div class="modal fade" id="<%= modalId %>" tabindex="-1">
        <div class="modal-dialog">
            <div class="modal-content">
                <div class="modal-header">
                    <h5 class="modal-title text-capitalize"><%= pName %> - Details</h5>
                    <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
                </div>
                <div class="modal-body">
                    <table class="table">
                        <thead><tr><th>Variant</th><th>Stock</th><th>Price</th></tr></thead>
                        <tbody>
                            <%
                                Statement stDet = conn.createStatement();
                                ResultSet rsDet = stDet.executeQuery("SELECT variant, quantity, selling_price FROM products WHERE product_name = '"+pName+"'");
                                while(rsDet.next()){
                            %>
                            <tr>
                                <td><%= rsDet.getString("variant") %></td>
                                <td><%= rsDet.getInt("quantity") %></td>
                                <td>LKR <%= rsDet.getDouble("selling_price") %></td>
                            </tr>
                            <% } rsDet.close(); stDet.close(); %>
                        </tbody>
                    </table>
                </div>
            </div>
        </div>
    </div>
    <% } rsCat.close(); stCat.close(); %>
</div>

        <div class="table-container mb-4">
            <h4 class="mb-4"><i class="bi bi-robot text-primary"></i> Advanced Stock Status Alerts</h4>
            <div class="list-group">
                <%
                    Statement stPred = conn.createStatement();
                    ResultSet rsPred = stPred.executeQuery("SELECT product_name, variant, SUM(quantity) as total_stock FROM products GROUP BY product_name, variant");
                    boolean foundAlert = false;
                    
                    while(rsPred.next()){
                        String pName = rsPred.getString("product_name");
                        String variant = rsPred.getString("variant");
                        int totalStock = rsPred.getInt("total_stock");
                        
                        Statement stSales = conn.createStatement();
                        ResultSet rsSales = stSales.executeQuery("SELECT SUM(s.quantity_sold) FROM sales_records s JOIN products p ON s.product_id = p.id WHERE p.product_name = '"+pName+"' AND p.variant = '"+variant+"' AND s.sale_date >= DATE_SUB(CURDATE(), INTERVAL 7 DAY)");
                        
                        if(rsSales.next()){
                            double totalSold = rsSales.getInt(1);
                            double dailyRate = totalSold / 7.0;
                            
                            if(dailyRate > 0) {
                                int daysRemaining = (int) (totalStock / dailyRate);
                                if(daysRemaining < 7) { 
                                    foundAlert = true; %>
                                    <div class="list-group-item alert-item d-flex justify-content-between align-items-center border-warning">
                                        <div>
                                            <i class="bi bi-lightning-fill text-warning me-2"></i>
                                            <strong><%= pName %></strong> <span class="badge bg-secondary"><%= variant %></span>
                                            <div class="small text-muted">High demand! Expected to finish in <strong><%= daysRemaining %></strong> days.</div>
                                        </div>
                                        <span class="badge bg-warning text-dark fs-6"><%= totalStock %> left</span>
                                    </div>
                <%              } else if (totalStock < 5) {
                                    foundAlert = true; %>
                                    <div class="list-group-item alert-item d-flex justify-content-between align-items-center border-danger">
                                        <div>
                                            <i class="bi bi-exclamation-octagon-fill text-danger me-2"></i>
                                            <strong><%= pName %></strong> <span class="badge bg-secondary"><%= variant %></span>
                                            <div class="small text-muted">Low stock! Please restock immediately.</div>
                                        </div>
                                        <span class="badge bg-danger fs-6"><%= totalStock %> left</span>
                                    </div>
                <%              }
                            } else if (totalStock < 5) {
                                foundAlert = true; %>
                                <div class="list-group-item alert-item d-flex justify-content-between align-items-center border-danger">
                                    <div>
                                        <i class="bi bi-exclamation-octagon-fill text-danger me-2"></i>
                                        <strong><%= pName %></strong> <span class="badge bg-secondary"><%= variant %></span>
                                        <div class="small text-muted">Low stock! Please restock immediately.</div>
                                    </div>
                                    <span class="badge bg-danger fs-6"><%= totalStock %> left</span>
                                </div>
                <%          }
                        }
                    }
                    if(!foundAlert) { out.println("<p class='text-success text-center fw-bold mt-3'><i class='bi bi-check-circle'></i> All stock levels are optimal.</p>"); }
                %>
            </div>
        </div>

        <div class="modal fade" id="todayModal" tabindex="-1"><div class="modal-dialog modal-lg"><div class="modal-content"><div class="modal-header"><h5>Today's Sales</h5></div><div class="modal-body"><table class="table"><thead><tr><th>Product</th><th>Qty</th><th>Time</th></tr></thead><tbody><% while(rsToday.next()){ %><tr><td><%= rsToday.getString("product_name") %></td><td><%= rsToday.getInt("quantity_sold") %></td><td><%= rsToday.getTimestamp("sale_date") %></td></tr><% } %></tbody></table></div></div></div></div>
        <div class="modal fade" id="monthlyModal" tabindex="-1"><div class="modal-dialog modal-lg"><div class="modal-content"><div class="modal-header"><h5>Monthly Sales</h5></div><div class="modal-body"><table class="table"><thead><tr><th>Product</th><th>Qty</th><th>Time</th></tr></thead><tbody><% while(rsMonthly.next()){ %><tr><td><%= rsMonthly.getString("product_name") %></td><td><%= rsMonthly.getInt("quantity_sold") %></td><td><%= rsMonthly.getTimestamp("sale_date") %></td></tr><% } %></tbody></table></div></div></div></div>

    </div>
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
    <script> function updateTime() { const now = new Date(); document.getElementById('live-clock').innerText = now.toLocaleString(); } setInterval(updateTime, 1000); </script>
</body>
</html>