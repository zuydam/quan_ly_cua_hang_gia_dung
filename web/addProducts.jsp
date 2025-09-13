<%-- 
    Document   : addProducts
    Created on : 14 thg 3, 2025, 17:30:11
    Author     : khanh
--%>

<%@ page contentType="text/html; charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <title>Thêm Sản Phẩm</title>
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css">
</head>
<body>
<div class="container mt-4">
    <h2>Thêm Sản Phẩm</h2>
    <form action="ProductServlet" method="post">
        <input type="hidden" name="action" value="add">
        <div class="mb-3">
            <label class="form-label">Tên sản phẩm</label>
            <input type="text" name="name" class="form-control" required>
        </div>
        <div class="mb-3">
            <label class="form-label">Giá</label>
            <input type="number" name="price" class="form-control" required>
        </div>
        <div class="mb-3">
            <label class="form-label">Mô tả</label>
            <textarea name="description" class="form-control"></textarea>
        </div>
        <div class="mb-3">
            <label class="form-label">Số lượng</label>
            <input type="number" name="stock" class="form-control" required>
        </div>
        <div class="mb-3">
            <label class="form-label">Ảnh chính (URL)</label>
            <input type="url" name="imageUrl" class="form-control" placeholder="https://example.com/image.jpg">
        </div>
        <div class="mb-3">
            <label class="form-label">Danh mục</label>
            <input type="text" name="category" class="form-control" required>
        </div>
        <button type="submit" class="btn btn-success">Thêm sản phẩm</button>
    </form>
</div>
</body>
</html>

