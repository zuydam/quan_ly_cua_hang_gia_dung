<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.time.LocalDateTime" %>
<%
    int orderId = (request.getAttribute("orderId") != null) 
                  ? (Integer) request.getAttribute("orderId") 
                  : -1;
%>

<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Đặt hàng thành công</title>
    <meta name="viewport" content="width=device-width, initial-scale=1">
    
    <!-- Bootstrap 5 CDN -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css" rel="stylesheet"/>
</head>
<body>
    <div class="container text-center mt-5">
        <div class="card shadow-lg p-4">
            <h1 class="text-success mb-3">🎉 Cảm ơn bạn đã đặt hàng!</h1>
            
            <% if (orderId != -1) { %>
                <p class="fs-5">Mã đơn hàng của bạn là: <strong>#<%= orderId %></strong></p>
            <% } else { %>
                <p class="text-danger">Không tìm thấy mã đơn hàng. Có thể đã xảy ra lỗi!</p>
            <% } %>

            <p>Chúng tôi sẽ liên hệ với bạn trong thời gian sớm nhất để xác nhận đơn hàng và tiến hành giao hàng.</p>
            <p class="text-muted">Thời gian: <%= LocalDateTime.now() %></p>

            <a href="index.jsp" class="btn btn-primary mt-4">🔙 Về trang chủ</a>
        </div>
    </div>

    <!-- Bootstrap JS -->
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>
