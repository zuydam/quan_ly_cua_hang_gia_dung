<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.util.List" %>
<%@ page import="model.Product" %>
<%@ page import="model.Category" %>
<%@ page import="dao.CategoryDAO" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <title>Sản phẩm đã xóa</title>
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css">
</head>
<body>
<div class="container mt-4">
    <h2>Sản phẩm đã xóa mềm</h2>
    <a href="admin-layout.jsp" class="btn btn-secondary mb-3">Quay lại quản lý sản phẩm</a>
    <table class="table table-bordered">
        <thead>
            <tr>
                <th>ID</th>
                <th>Tên</th>
                <th>Giá</th>
                <th>Danh mục</th>
                <th>Ngày tạo</th>
                <th>Trạng thái</th>
                <th>Khôi phục</th>
            </tr>
        </thead>
        <tbody>
        <%
            List<Product> deletedList = (List<Product>) request.getAttribute("deletedProductList");
            CategoryDAO categoryDAO = new CategoryDAO();
            if (deletedList != null && !deletedList.isEmpty()) {
                for (Product p : deletedList) {
                    String categoryName = "";
                    if (p.getCategoryId() != null) {
                        Category cat = categoryDAO.getCategoryById(p.getCategoryId());
                        if (cat != null) categoryName = cat.getName();
                    }
        %>
            <tr>
                <td><%= p.getId() %></td>
                <td><%= p.getName() %></td>
                <td><%= p.getPrice() %></td>
                <td><%= categoryName %></td>
                <td><%= p.getCreatedAt() != null ? p.getCreatedAt().toString() : "" %></td>
                <td><%= p.getStatus() %></td>
                <td>
                    <a href="ProductServlet?action=restore&id=<%= p.getId() %>" class="btn btn-success btn-sm">Khôi phục</a>
                </td>
            </tr>
        <%
                }
            } else {
        %>
            <tr><td colspan="7" class="text-center">Không có sản phẩm nào đã xóa.</td></tr>
        <%
            }
        %>
        </tbody>
    </table>
</div>
</body>
</html> 