<%@page contentType="text/html" pageEncoding="UTF-8" isELIgnored="false"%>
<%
    // Security: Check if user is logged in
    if(session.getAttribute("user") == null){
        response.sendRedirect("login.jsp");
        return; 
    }
    
    // Retrieve Invoice ID from request (passed from ProcessSaleServlet)
    String invoiceId = (request.getAttribute("invoiceId") != null) ? request.getAttribute("invoiceId").toString() : "INV-000";
%>
<!DOCTYPE html>
<html>
<head>
    <title>Official Invoice | Inventory Pro</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <style>
        body { background-color: #f1f5f9; font-family: 'Poppins', sans-serif; }
        .invoice-box {
            max-width: 600px;
            margin: 40px auto;
            padding: 40px;
            border-radius: 15px;
            background-color: #fff;
            box-shadow: 0 10px 25px rgba(0,0,0,0.1);
        }
        .header { border-bottom: 2px solid #0f172a; padding-bottom: 15px; margin-bottom: 25px; }
        .total-section { font-size: 1.4rem; font-weight: 700; color: #1e293b; border-top: 2px solid #e2e8f0; padding-top: 10px; }
        
        /* Print Styles: Hide buttons and style for paper */
        @media print {
            .no-print { display: none !important; }
            body { background-color: white; }
            .invoice-box { box-shadow: none; border: 1px solid #eee; }
        }
    </style>
</head>
<body>

<div class="invoice-box">
    <div class="header text-center">
        <h2 class="fw-bold text-uppercase">Inventory Pro</h2>
        <p class="mb-0">No: 123, Main Street, Colombo 07.</p>
        <p class="mb-0">Phone: 011-2345678 | Email: info@inventorypro.lk</p>
    </div>

    <div class="d-flex justify-content-between mb-4">
        <div>
            <p class="mb-0"><strong>Invoice #:</strong> <%= invoiceId %></p>
            <p class="mb-0"><strong>Date:</strong> <%= new java.text.SimpleDateFormat("dd/MM/yyyy HH:mm").format(new java.util.Date()) %></p>
        </div>
        <div>
            <p class="mb-0"><strong>Status:</strong> <span class="badge bg-success">Paid</span></p>
        </div>
    </div>

    <table class="table table-hover">
        <thead class="table-dark">
            <tr>
                <th>Product Description</th>
                <th class="text-end">Qty</th>
                <th class="text-end">Total</th>
            </tr>
        </thead>
        <tbody>
            <tr>
                <td>${pName}</td>
                <td class="text-end">${qty}</td>
                <td class="text-end">LKR ${total}</td>
            </tr>
        </tbody>
    </table>

    <div class="text-end mt-4">
        <div class="total-section">
            Grand Total: LKR ${total}
        </div>
    </div>

    <div class="text-center mt-5">
        <p class="text-muted small"><em>Thank you for your business! Please keep this invoice for future reference.</em></p>
    </div>
</div>

<div class="text-center no-print mt-3 mb-5">
    <button onclick="window.print()" class="btn btn-primary px-4 shadow-sm">Print Invoice</button>
    <a href="pos_sales.jsp" class="btn btn-outline-dark px-4 shadow-sm">New Sale</a>
</div>

</body>
</html>