<%@ page import="dao.OrderDAO, model.Order, java.util.List" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    OrderDAO orderDAO = new OrderDAO();
    List<Order> orderList = orderDAO.getAllOrders(); // hàm này bạn sẽ tạo ở DAO
%>

<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Admin - Quản lý đơn hàng</title>
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css"/>
</head>
<body>
<div class="container mt-5">
    <h2 class="mb-4">📦 Quản lý đơn hàng</h2>

    <table class="table table-bordered table-hover">
        <thead class="table-dark">
            <tr>
                <th>ID</th>
                <th>Khách hàng</th>
                <th>Tổng tiền</th>
                <th>Ngày đặt</th>
                <th>Trạng thái đơn</th>
                <th>Giao hàng</th>
                <th>Cập nhật</th>
            </tr>
        </thead>
        <tbody>
        <% for (Order o : orderList) { %>
            <tr>
                <td>#<%= o.getId() %></td>
                <td><%= o.getUserId() %></td>
                <td><%= o.getTotalPrice() %> VNĐ</td>
                <td><%= o.getOrderDate() %></td>

                <form action="UpdateOrderServlet" method="post">
                    <td>
                        <input type="hidden" name="orderId" value="<%= o.getId() %>">
                        <select name="orderStatus" class="form-select">
                            <option value="Pending" <%= o.getStatus().equals("Pending") ? "selected" : "" %>>Chờ xử lý</option>
                            <option value="Shipped" <%= o.getStatus().equals("Shipped") ? "selected" : "" %>>Đã gửi</option>
                            <option value="Delivered" <%= o.getStatus().equals("Delivered") ? "selected" : "" %>>Đã giao</option>
                        </select>
                    </td>

                    <td>
                        <select name="shipmentStatus" class="form-select">
                            <option value="Processing" <%= o.getShipmentStatus().equals("Processing") ? "selected" : "" %>>Đang xử lý</option>
                            <option value="Shipped" <%= o.getShipmentStatus().equals("Shipped") ? "selected" : "" %>>Đã gửi</option>
                            <option value="Delivered" <%= o.getShipmentStatus().equals("Delivered") ? "selected" : "" %>>Đã giao</option>
                        </select>
                    </td>

                    <td>
                        <button class="btn btn-primary btn-sm" type="submit">Lưu</button>
                    </td>
                </form>
            </tr>
        <% } %>
        </tbody>
    </table>
</div>
</body>
</html>
