<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="dao.OrderDAO, java.util.*, model.OrderDetail, model.Order" %>
<%
    String searchId = request.getParameter("orderId");
    OrderDAO orderDAO = new OrderDAO();
    Order order = null;
    List<OrderDetail> orderDetails = new ArrayList<>();

    if (searchId != null && !searchId.isEmpty()) {
        try {
            int orderId = Integer.parseInt(searchId);
            order = orderDAO.getOrderById(orderId);
            if (order != null) {
                orderDetails = orderDAO.getOrderDetails(orderId);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
    }
%>

<!DOCTYPE html>
<html>
<head>
    <title>Tra cứu đơn hàng</title>
    <meta charset="UTF-8">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css" rel="stylesheet"/>
</head>
<body>
<div class="container mt-5">
    <h2 class="mb-4 text-center">🔍 Tra cứu đơn hàng</h2>

    <form class="row g-3 mb-4" method="get">
        <div class="col-auto">
            <input type="text" name="orderId" class="form-control" placeholder="Nhập mã đơn hàng..." required>
        </div>
        <div class="col-auto">
            <button type="submit" class="btn btn-primary">Xem trạng thái</button>
        </div>
    </form>

    <% if (order != null) { %>
        <div class="card shadow-sm p-4">
            <h4>🧾 Đơn hàng #<%= order.getId() %></h4>
            <p><strong>Ngày đặt:</strong> <%= order.getOrderDate() %></p>
            <p><strong>Trạng thái:</strong> 
                <span class="badge bg-info text-dark"><%= order.getStatus() %></span>
            </p>
            <p><strong>Thanh toán:</strong> <%= order.getPaymentMethod() %> 
                - <span class="text-success"><%= order.getPaymentStatus() %></span>
            </p>

            <hr>
            <h5>Sản phẩm:</h5>
            <ul class="list-group">
                <% for (OrderDetail od : orderDetails) { %>
                    <li class="list-group-item d-flex justify-content-between align-items-center">
                        <%= od.getProductName() %> (x<%= od.getQuantity() %>)
                        <span><%= od.getPrice() * od.getQuantity() %> VNĐ</span>
                    </li>
                <% } %>
            </ul>
            <div class="mt-3 text-end">
                <strong>Tổng cộng:</strong> <%= order.getTotalPrice() %> VNĐ
            </div>
        </div>
    <% } else if (searchId != null) { %>
        <div class="alert alert-danger mt-3">Không tìm thấy đơn hàng với mã <strong>#<%= searchId %></strong>.</div>
    <% } %>
</div>
</body>
</html>
