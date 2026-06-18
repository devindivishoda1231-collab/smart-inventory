<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.sql.*, model.DBConnection, java.util.Date, java.text.SimpleDateFormat" %>
<%
    
    if(session.getAttribute("user") == null){
        response.sendRedirect("login.jsp");
        return; 
    }
%>
<!DOCTYPE html>
<html>
<head>
    <title>Smart POS | Inventory Pro</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@300;400;600&display=swap" rel="stylesheet">
    <style>
        body { background: #0f172a; font-family: 'Poppins', sans-serif; color: #e2e8f0; }
        .pos-container { max-width: 950px; margin: 40px auto; }
        .glass-card { background: rgba(30, 41, 59, 0.6); backdrop-filter: blur(20px); border: 1px solid rgba(255,255,255,0.1); border-radius: 28px; padding: 45px; box-shadow: 0 20px 40px rgba(0,0,0,0.4); }
        .header-box { border-bottom: 2px solid rgba(255,255,255,0.05); padding-bottom: 20px; margin-bottom: 30px; }
        .form-label { color: #94a3b8; font-size: 0.75rem; text-transform: uppercase; letter-spacing: 1px; font-weight: 600; }
        .form-control, .form-select { background: #0f172a !important; border: 2px solid #1e293b !important; color: #fff !important; border-radius: 14px; padding: 14px; }
        .form-control:focus { border-color: #4f46e5 !important; }
        .btn-process { background: linear-gradient(135deg, #4f46e5, #3b82f6); border: none; padding: 15px; border-radius: 16px; font-weight: 600; }
        .total-display { font-size: 1.5rem; font-weight: 700; color: #10b981; margin-top: 10px; }
    </style>
</head>
<body>
<div class="container pos-container">
    <div class="glass-card">
        <div class="header-box d-flex justify-content-between align-items-center">
            <div>
                <h3 class="text-white fw-bold">Smart Point of Sale</h3>
                <small class="text-secondary"><%= new SimpleDateFormat("dd MMMM yyyy").format(new Date()) %></small>
            </div>
            <div class="text-success fw-bold fs-4">POS Terminal</div>
        </div>
        
        <form id="posForm" action="ProcessSaleServlet" method="POST">
            <input type="hidden" name="total_price" id="totalPriceHidden" value="0.00">
            <input type="hidden" name="pName" id="pNameHidden"> 

            <div class="row g-4">
                <div class="col-md-6">
                    <label class="form-label">Select Product</label>
                    <select id="productSelect" class="form-select" onchange="loadVariants()" required>
                        <option value="">Choose item...</option>
                        <% 
                            Connection conn1 = DBConnection.getConnection();
                            Statement st1 = conn1.createStatement();
                            ResultSet rs1 = st1.executeQuery("SELECT DISTINCT product_name FROM products WHERE quantity > 0");
                            while(rs1.next()){ 
                        %>
                        <option value="<%= rs1.getString("product_name") %>"><%= rs1.getString("product_name") %></option>
                        <% } rs1.close(); st1.close(); conn1.close(); %>
                    </select>
                </div>

                <div class="col-md-6">
                    <label class="form-label">Select Variant</label>
                    <select name="productId" id="variantSelect" class="form-select" onchange="updateDetails()" required>
                        <option value="">Choose variant...</option>
                    </select>
                </div>

                <div class="col-md-4">
                    <label class="form-label">Unit Price (LKR)</label>
                    <input type="text" id="unitPrice" class="form-control" readonly>
                </div>
                <div class="col-md-4">
                    <label class="form-label">Current Stock</label>
                    <input type="text" id="availableStock" class="form-control" readonly>
                </div>
                <div class="col-md-4">
                    <label class="form-label">Quantity</label>
                    <input type="number" name="qty" id="buyQty" class="form-control" min="1" oninput="calculateTotal()" required>
                </div>
            </div>
            
            <div class="mt-4 text-center">
                <div class="form-label">Total Amount</div>
                <div id="totalDisplay" class="total-display">LKR 0.00</div>
            </div>

            <div class="row mt-5 g-3">
                <div class="col-md-6"><button type="button" class="btn btn-outline-danger w-100" onclick="window.location.href='dashboard.jsp'">Close Terminal</button></div>
                <div class="col-md-6"><button type="submit" class="btn btn-process w-100 text-white">Confirm & Print Sale</button></div>
            </div>
        </form>
    </div>
</div>

<script>
    const productData = [
        <% 
            Connection conn2 = DBConnection.getConnection();
            Statement st2 = conn2.createStatement();
            ResultSet rs2 = st2.executeQuery("SELECT * FROM products WHERE quantity > 0");
            while(rs2.next()){ 
        %>
        { id: <%= rs2.getInt("id") %>, name: "<%= rs2.getString("product_name") %>", variant: "<%= rs2.getString("variant") %>", price: <%= rs2.getDouble("selling_price") %>, stock: <%= rs2.getInt("quantity") %> },
        <% } rs2.close(); st2.close(); conn2.close(); %>
    ];

    function loadVariants() {
        const selectedProduct = document.getElementById('productSelect').value;
        const variantSelect = document.getElementById('variantSelect');
        variantSelect.innerHTML = '<option value="">Choose variant...</option>';
        productData.filter(p => p.name === selectedProduct).forEach(p => {
            let option = document.createElement('option');
            option.value = p.id;
            option.text = p.variant;
            option.setAttribute('data-price', p.price);
            option.setAttribute('data-stock', p.stock);
            variantSelect.appendChild(option);
        });
    }

    function updateDetails() {
        const variantSelect = document.getElementById('variantSelect');
        const selected = variantSelect.options[variantSelect.selectedIndex];
        if(selected.value) {
            document.getElementById('unitPrice').value = selected.getAttribute('data-price');
            document.getElementById('availableStock').value = selected.getAttribute('data-stock');
            document.getElementById('pNameHidden').value = document.getElementById('productSelect').value + " (" + selected.text + ")";
        }
    }

    function calculateTotal() {
        const qty = document.getElementById('buyQty').value;
        const price = document.getElementById('unitPrice').value;
        const total = qty * price;
        document.getElementById('totalDisplay').innerText = "LKR " + total.toFixed(2);
        document.getElementById('totalPriceHidden').value = total.toFixed(2);
    }
</script>
</body>
</html>