<%-- 
    Document   : edit-product
    Created on : 17 thg 3, 2025, 00:26:13
    Author     : khanh
--%>

<%@ page import="model.Product" %>
<%@ page contentType="text/html; charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%
    Product product = (Product) request.getAttribute("product");
    if (product == null) {
        response.sendRedirect("ProductServlet");
        return;
    }
    dao.ColorDAO colorDAO = new dao.ColorDAO();
    java.util.List<model.Color> colorList = colorDAO.getAllColors();
    int sizeFieldIndex = 0;
%>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <title>Chỉnh sửa sản phẩm</title>
    <link href="${pageContext.request.contextPath}/css/style.css" rel="stylesheet" type="text/css"/>
    <style>
        .variant-section {
            margin: 20px 0;
            padding: 15px;
            border: 1px solid #ddd;
            border-radius: 5px;
        }
        .image-grid {
            display: grid;
            grid-template-columns: repeat(auto-fill, minmax(150px, 1fr));
            gap: 1rem;
            margin: 1rem 0;
        }
        .image-item {
            position: relative;
            border: 1px solid #ddd;
            padding: 5px;
            text-align: center;
        }
        .image-item img {
            max-width: 100%;
            height: auto;
        }
        .image-actions {
            margin-top: 5px;
            display: flex;
            justify-content: center;
            gap: 5px;
        }
        .upload-section {
            margin: 10px 0;
            padding: 10px;
            border: 2px dashed #ddd;
            text-align: center;
        }
        .main-badge {
            position: absolute;
            top: 5px;
            right: 5px;
            background-color: #4CAF50;
            color: white;
            padding: 2px 5px;
            border-radius: 3px;
            font-size: 0.8em;
        }
        .variant-images {
            margin-top: 10px;
        }
        .tab-container {
            margin: 20px 0;
        }
        .tab-buttons {
            margin-bottom: 10px;
        }
        .tab-button {
            padding: 10px 20px;
            margin-right: 5px;
            border: none;
            background: #f0f0f0;
            cursor: pointer;
        }
        .tab-button.active {
            background: #4CAF50;
            color: white;
        }
        .tab-content {
            display: none;
            padding: 15px;
            border: 1px solid #ddd;
        }
        .tab-content.active {
            display: block;
        }
    </style>
</head>
<body>
    <div class="container">
        <h1>Chỉnh sửa sản phẩm</h1>
        
        <div class="tab-container">
            <div class="tab-buttons">
                <button class="tab-button active" onclick="showTab('basic-info')">Thông tin cơ bản</button>
                <button class="tab-button" onclick="showTab('product-images')">Hình ảnh sản phẩm</button>
            </div>

            <div id="basic-info" class="tab-content active">
                <form action="ProductServlet" method="POST">
                    <input type="hidden" name="action" value="update">
                    <input type="hidden" name="id" value="${product.id}">
                    
                    <div class="form-group">
                        <label for="name">Tên sản phẩm:</label>
                        <input type="text" id="name" name="name" value="${product.name}" required>
                    </div>
                    
                    <div class="form-group">
                        <label for="price">Giá:</label>
                        <input type="number" id="price" name="price" value="${product.price}" required>
                    </div>
                    
                    <div class="form-group">
                        <label for="description">Mô tả:</label>
                        <textarea id="description" name="description" rows="4">${product.description}</textarea>
                    </div>
                    
                    <div class="form-group">
                        <label for="category">Danh mục:</label>
                        <select id="category" name="category_id">
                            <c:forEach items="${categories}" var="category">
                                <option value="${category.id}" ${category.id == product.categoryId ? 'selected' : ''}>
                                    ${category.name}
                                </option>
                            </c:forEach>
                        </select>
                    </div>
                    
                    <button type="submit" class="btn btn-primary">Lưu thay đổi</button>
                </form>
            </div>

            <div id="product-images" class="tab-content">
                <div class="upload-section">
                    <h3>Tải lên hình ảnh sản phẩm</h3>
                    <form id="productImageForm" enctype="multipart/form-data">
                        <input type="file" name="image" accept="image/*" multiple required>
                        <button type="submit">Tải lên</button>
                    </form>
                </div>

                <div class="image-grid" id="productImageGrid">
                    <c:forEach items="${productImages}" var="image">
                        <div class="image-item" data-id="${image.id}">
                            <c:if test="${image.main}">
                                <span class="main-badge">Ảnh chính</span>
                            </c:if>
                            <img src="${pageContext.request.contextPath}/ProductImageServlet?id=${image.id}" alt="Product image">
                            <div class="image-actions">
                                <button onclick="setMainProductImage(${image.id})" ${image.main ? 'disabled' : ''}>
                                    Đặt làm ảnh chính
                                </button>
                                <button onclick="deleteProductImage(${image.id})" class="delete-btn">Xóa</button>
                            </div>
                        </div>
                    </c:forEach>
                </div>
            </div>
        </div>
    </div>

    <script>
        // Tab switching
        function showTab(tabId) {
            document.querySelectorAll('.tab-content').forEach(tab => tab.classList.remove('active'));
            document.querySelectorAll('.tab-button').forEach(btn => btn.classList.remove('active'));
            document.getElementById(tabId).classList.add('active');
            document.querySelector(`button[onclick="showTab('${tabId}')"]`).classList.add('active');
        }

        // Product image handling
        document.getElementById('productImageForm').addEventListener('submit', async (e) => {
            e.preventDefault();
            const formData = new FormData(e.target);
            formData.append('productId', '${product.id}');
            
            try {
                const response = await fetch('${pageContext.request.contextPath}/ProductImageServlet', {
                    method: 'POST',
                    body: formData
                });
                
                if (response.ok) {
                    window.location.reload();
                } else {
                    alert('Upload failed');
                }
            } catch (error) {
                console.error('Error:', error);
                alert('Upload failed');
            }
        });

        async function setMainProductImage(imageId) {
            try {
                const response = await fetch('${pageContext.request.contextPath}/ProductImageServlet', {
                    method: 'POST',
                    headers: {
                        'Content-Type': 'application/x-www-form-urlencoded',
                    },
                    body: `action=setMain&imageId=${imageId}&productId=${product.id}`
                });
                
                if (response.ok) {
                    window.location.reload();
                } else {
                    alert('Failed to set main image');
                }
            } catch (error) {
                console.error('Error:', error);
                alert('Failed to set main image');
            }
        }

        async function deleteProductImage(imageId) {
            if (!confirm('Bạn có chắc chắn muốn xóa ảnh này?')) {
                return;
            }
            
            try {
                const response = await fetch(`${pageContext.request.contextPath}/ProductImageServlet?imageId=${imageId}`, {
                    method: 'DELETE'
                });
                
                if (response.ok) {
                    window.location.reload();
                } else {
                    alert('Failed to delete image');
                }
            } catch (error) {
                console.error('Error:', error);
                alert('Failed to delete image');
            }
        }
    </script>
</body>
</html>

