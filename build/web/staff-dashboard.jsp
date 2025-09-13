<%@ page import="java.util.List" %>
<%@ page import="model.Product" %>
<%@ page contentType="text/html; charset=UTF-8" language="java" %>
<%@ page import="java.util.List" %>
<%@ page import="model.Product" %>
<%@ page import="dao.ProductDAO" %>
<%@ page import="java.util.Base64" %>

<%@ page contentType="text/html; charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <title>Staff Dashboard - Quản lý sản phẩm</title>
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css">
</head>
<body>
<div class="container mt-4">
    <h2 class="text-center">Quản lý Sản Phẩm</h2>
    <a href="addProducts.jsp" class="btn btn-primary mb-3">Thêm Sản Phẩm</a>
    <table class="table table-bordered">
        <thead class="table-dark">
            <tr>
                <th>ID</th>
                <th>Tên sản phẩm</th>
                <th>Giá</th>
                <th>Mô tả</th>
                <th>Số lượng</th>
                <th>Hình ảnh</th>
                <th>Danh mục</th>
                <th>Thao tác</th>
            </tr>
        </thead>
        <tbody>
            <%
                List<Product> productList = (List<Product>) request.getAttribute("products");
                if (productList != null && !productList.isEmpty()) {
                    for (Product product : productList) {
            %>
            <tr>
                <td><%= product.getId() %></td>
                <td><%= product.getName() %></td>
                <td><%= product.getPrice() %> VNĐ</td>
                <td><%= product.getDescription() %></td>
                <td><%= product.getStock() %></td>
                <td>
    <%
        String base64Image = "";
        if (product.getImage() != null) {
            base64Image = Base64.getEncoder().encodeToString(product.getImage());
        }
    %>
    <img src="data:image/jpeg;base64,<%= base64Image %>" width="80" alt="<%= product.getName() %>">
</td>

                <td><%= product.getCategory() %></td>
                <td>
                    <a href="ProductServlet?action=edit&id=<%= product.getId() %>" class="btn btn-warning btn-sm">Sửa</a>
                    <a href="ProductServlet?action=delete&id=<%= product.getId() %>" class="btn btn-danger btn-sm"
                       onclick="return confirm('Bạn có chắc chắn muốn xóa?');">Xóa</a>
                </td>
            </tr>
            <%      }
                } else { %>
                <tr>
                    <td colspan="8" class="text-center">Chưa có sản phẩm nào</td>
                </tr>
            <% } %>
        </tbody>
    </table>
</div>
</body>
</html>
