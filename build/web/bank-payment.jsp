<%@ page import="java.net.URLEncoder" %>
<%@ page import="java.text.NumberFormat, java.util.Locale" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    int orderId = (Integer) request.getAttribute("orderId");
    double finalTotal = (Double) request.getAttribute("finalTotal");
    String bankAccount = "0334495106"; 
    String bankCode = "BIDV"; 
    String accountName = "DKShop"; 
    String qrContent = "Thanh toan don hang #" + orderId;
    String amount = String.valueOf((int)finalTotal);
    String qrApi = "https://img.vietqr.io/image/" + bankCode + "-" + bankAccount + "-compact2.png?amount=" + amount + "&addInfo=" + URLEncoder.encode(qrContent, "UTF-8") + "&accountName=" + URLEncoder.encode(accountName, "UTF-8");
    Locale localeVN = new Locale("vi", "VN");
    NumberFormat currencyFormatter = NumberFormat.getCurrencyInstance(localeVN);
%>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <title>Thanh toán chuyển khoản</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
</head>
<body>
<div class="container mt-5">
    <div class="alert alert-info mt-4 text-center">
        <h4>Qúet mã QR để chuyển khoản</h4>
        <img src="<%= qrApi %>" alt="QR chuyển khoản" style="max-width:300px;">
        <p class="mt-3">Nội dung chuyển khoản: <b><%= qrContent %></b></p>
        <p>Số tiền: <b><%= currencyFormatter.format(finalTotal) %></b></p>
        <p>Chủ tài khoản: <b><%= accountName %></b> - <b><%= bankAccount %></b> (<%= bankCode %>)</p>
        <div class="alert alert-warning mt-3">Vui lòng chuyển khoản đúng nội dung và số tiền để hệ thống xác nhận đơn hàng nhanh chóng!</div>
        <a href="index.jsp" class="btn btn-primary mt-3">Về trang chủ</a>
    </div>
</div>
</body>
</html> 