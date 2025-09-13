<%@ page import="java.util.*, dao.OrderDAO" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>

<!DOCTYPE html>
<html>
<head>
    <title>Test Voucher</title>
</head>
<body>
    <h1>Test Voucher từ CSDL</h1>
    
    <%
        OrderDAO orderDAO = new OrderDAO();
        
        // Test với order ID = 15
        int orderId = 15;
        Map<String, Object> voucherData = orderDAO.getVoucherInfoByOrderId(orderId);
        
        out.println("<h2>Order ID: " + orderId + "</h2>");
        
        if (voucherData != null) {
            out.println("<p><strong>Voucher found:</strong></p>");
            out.println("<ul>");
            out.println("<li>Code: " + voucherData.get("code") + "</li>");
            out.println("<li>Description: " + voucherData.get("description") + "</li>");
            out.println("<li>Discount Type: " + voucherData.get("discountType") + "</li>");
            out.println("<li>Discount Value: " + voucherData.get("discountValue") + "</li>");
            out.println("<li>Used At: " + voucherData.get("usedAt") + "</li>");
            out.println("</ul>");
        } else {
            out.println("<p><strong>No voucher found for this order</strong></p>");
        }
        
        // Test với các order khác
        for (int i = 1; i <= 20; i++) {
            Map<String, Object> testVoucher = orderDAO.getVoucherInfoByOrderId(i);
            if (testVoucher != null) {
                out.println("<p>Order " + i + " has voucher: " + testVoucher.get("code") + "</p>");
            }
        }
    %>
    
    <p><a href="orderDetail.jsp?id=15">Xem chi tiết đơn hàng 15</a></p>
</body>
</html> 