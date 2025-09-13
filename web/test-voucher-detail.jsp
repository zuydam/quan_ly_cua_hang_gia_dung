<%@ page import="java.util.*, dao.OrderDAO" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>

<!DOCTYPE html>
<html>
<head>
    <title>Test Voucher Detail</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
</head>
<body>
    <div class="container mt-5">
        <h1>Test Voucher từ CSDL</h1>
        
        <%
            OrderDAO orderDAO = new OrderDAO();
            
            // Test với order ID = 15
            int orderId = 15;
            Map<String, Object> voucherData = orderDAO.getVoucherInfoByOrderId(orderId);
            
            out.println("<div class='card'>");
            out.println("<div class='card-header'>");
            out.println("<h2>Order ID: " + orderId + "</h2>");
            out.println("</div>");
            out.println("<div class='card-body'>");
            
            if (voucherData != null) {
                out.println("<div class='alert alert-success'>");
                out.println("<h4>✅ Voucher found:</h4>");
                out.println("<ul class='list-unstyled'>");
                out.println("<li><strong>Code:</strong> " + voucherData.get("code") + "</li>");
                out.println("<li><strong>Description:</strong> " + voucherData.get("description") + "</li>");
                out.println("<li><strong>Discount Type:</strong> " + voucherData.get("discountType") + "</li>");
                out.println("<li><strong>Discount Value:</strong> " + voucherData.get("discountValue") + "</li>");
                out.println("<li><strong>Min Order Value:</strong> " + voucherData.get("minOrderValue") + "</li>");
                out.println("<li><strong>Max Discount Value:</strong> " + voucherData.get("maxDiscountValue") + "</li>");
                out.println("<li><strong>Used At:</strong> " + voucherData.get("usedAt") + "</li>");
                out.println("</ul>");
                out.println("</div>");
            } else {
                out.println("<div class='alert alert-warning'>");
                out.println("<h4>⚠️ No voucher found for this order</h4>");
                out.println("<p>This order doesn't have any voucher applied.</p>");
                out.println("</div>");
            }
            
            out.println("</div>");
            out.println("</div>");
            
            // Test với các order khác
            out.println("<div class='card mt-4'>");
            out.println("<div class='card-header'>");
            out.println("<h3>Orders with Vouchers:</h3>");
            out.println("</div>");
            out.println("<div class='card-body'>");
            
            boolean foundAny = false;
            for (int i = 1; i <= 20; i++) {
                Map<String, Object> testVoucher = orderDAO.getVoucherInfoByOrderId(i);
                if (testVoucher != null) {
                    foundAny = true;
                    out.println("<div class='alert alert-info'>");
                    out.println("<strong>Order " + i + "</strong> has voucher: <strong>" + testVoucher.get("code") + "</strong>");
                    out.println("</div>");
                }
            }
            
            if (!foundAny) {
                out.println("<div class='alert alert-secondary'>");
                out.println("No orders with vouchers found in the range 1-20.");
                out.println("</div>");
            }
            
            out.println("</div>");
            out.println("</div>");
        %>
        
        <div class="mt-4">
            <a href="orderDetail.jsp?id=15" class="btn btn-primary">Xem chi tiết đơn hàng 15</a>
            <a href="index.jsp" class="btn btn-secondary">Về trang chủ</a>
        </div>
    </div>
</body>
</html> 