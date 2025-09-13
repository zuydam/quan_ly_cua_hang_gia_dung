<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="model.News" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <title>Quản lý tin tức</title>
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css">
    <!-- Tích hợp CKEditor phiên bản Full để có đầy đủ tính năng -->
    <script src="https://cdn.ckeditor.com/4.21.0/full/ckeditor.js"></script>
    <style>
        /* Reset cơ bản cho body */
        body {
            margin: 0;
            padding: 0;
            font-family: Arial, sans-serif;
            background-color: #f1f1f1;
        }
        /* Header trên cùng */
        .header {
            background-color: #343a40;
            color: #fff;
            padding: 10px 20px;
            display: flex;
            justify-content: space-between;
            align-items: center;
        }
        .header .logo {
            display: flex;
            align-items: center;
        }
        .header .logo img {
            width: 50px;
            height: auto;
            margin-right: 10px;
        }
        .header .site-info {
            font-size: 1.2em;
            font-weight: bold;
        }
        .header .user-info {
            font-size: 1em;
        }
        /* Layout chính: sidebar bên trái + nội dung chính */
        .container-layout {
            display: flex;
        }
        /* Sidebar */
        .sidebar {
            width: 220px;
            background-color: #fff;
            min-height: calc(100vh - 60px);
            border-right: 1px solid #ddd;
            padding: 20px;
        }
        .sidebar ul {
            list-style: none;
            padding: 0;
        }
        .sidebar ul li {
            margin-bottom: 15px;
        }
        .sidebar ul li a {
            text-decoration: none;
            color: #333;
            font-weight: bold;
            padding: 10px;
            display: block;
            border-radius: 4px;
        }
        .sidebar ul li a:hover {
            background-color: #e9ecef;
        }
        /* Nội dung chính */
        .main-content {
            flex: 1;
            padding: 20px;
            background-color: #fff;
        }
        .main-content h2 {
            margin-bottom: 20px;
        }
    </style>
</head>
<body>
    <!-- Header -->
    <div class="header">
        <div class="logo">
            <img src="logo.png" alt="Logo cửa hàng">
            <div class="site-info">Tên Cửa Hàng</div>
        </div>
        <div class="user-info">
            Web Thương Mại | Tài khoản: <strong>admin</strong>
        </div>
    </div>
    
    <div class="container-layout">
        <!-- Sidebar -->
        <div class="sidebar">
            <ul>
                <li><a href="ProductManagement.jsp">Quản lý sản phẩm</a></li>
                <li><a href="NewsServlet?action=list">Quản lý tin tức</a></li>
                <li><a href="ReviewManagement.jsp">Quản lý đánh giá</a></li>
            </ul>
        </div>
        <!-- Nội dung chính -->
        <div class="main-content">
            <h2><%=(request.getAttribute("news") == null ? "Thêm tin mới" : "Cập nhật tin tức") %></h2>
            <!-- Form tin tức -->
            <form action="AdminNewsServlet" method="post" enctype="multipart/form-data">
                <%
                    News news = (News) request.getAttribute("news");
                    if(news != null) {
                %>
                <input type="hidden" name="id" value="<%= news.getId() %>">
                <% } %>
                <div class="mb-3">
                    <label for="title" class="form-label">Tiêu đề</label>
                    <input type="text" class="form-control" name="title" id="title" 
                           value="<%= news != null ? news.getTitle() : "" %>" required>
                </div>
                <div class="mb-3">
                    <label for="content" class="form-label">Nội dung</label>
                    <textarea class="form-control" name="content" id="content" rows="10" required>
                        <%= news != null ? news.getContent() : "" %>
                    </textarea>
                </div>
                <div class="mb-3">
                    <label for="imageFile" class="form-label">Chọn ảnh hiển thị</label>
                    <input type="file" class="form-control" name="imageFile" id="imageFile">
                    <% if(news != null && news.getImage() != null && !news.getImage().isEmpty()) { %>
                        <img src="<%= news.getImage() %>" alt="Ảnh tin tức" class="img-thumbnail mt-2" style="max-width:200px;">
                    <% } %>
                </div>
                <div class="mb-3">
                    <label for="newsDate" class="form-label">Ngày xuất bản</label>
                    <input type="date" class="form-control" name="newsDate" id="newsDate" 
                           value="<%= news != null && news.getNewsDate() != null ? new java.text.SimpleDateFormat("yyyy-MM-dd").format(news.getNewsDate()) : "" %>" 
                           required>
                </div>
                <div class="mb-3">
                    <label class="form-label">Tác giả:</label>
                    <input type="text" class="form-control" value="<%= (String) session.getAttribute("username") != null ? (String) session.getAttribute("username") : (news != null ? news.getAuthor() : "") %>" readonly>
                </div>
                <button type="submit" class="btn btn-success">Lưu</button>
                <a href="AdminNewsServlet?action=list" class="btn btn-secondary">Hủy</a>
            </form>
        </div>
    </div>
    
    <!-- Khởi tạo CKEditor cho textarea "content" với thanh công cụ đầy đủ -->
    <script>
      CKEDITOR.replace('content', {
          toolbar: [
            { name: 'document', items: ['Source', '-', 'Save', 'NewPage', 'Preview', 'Print', '-', 'Templates'] },
            { name: 'clipboard', items: ['Cut', 'Copy', 'Paste', 'PasteText', 'PasteFromWord', '-', 'Undo', 'Redo'] },
            { name: 'editing', items: ['Find', 'Replace', '-', 'SelectAll', '-', 'Scayt'] },
            '/',
            { name: 'basicstyles', items: ['Bold', 'Italic', 'Underline', 'Strike', '-', 'RemoveFormat'] },
            { name: 'paragraph', items: ['NumberedList', 'BulletedList', '-', 'Outdent', 'Indent', '-', 'Blockquote'] },
            { name: 'links', items: ['Link', 'Unlink', 'Anchor'] },
            { name: 'insert', items: ['Image', 'Table', 'HorizontalRule', 'Smiley', 'SpecialChar', 'PageBreak', 'Iframe', 'Embed'] },
            '/',
            { name: 'styles', items: ['Styles', 'Format', 'Font', 'FontSize'] },
            { name: 'colors', items: ['TextColor', 'BGColor'] },
            { name: 'tools', items: ['Maximize', 'ShowBlocks'] },
            { name: 'about', items: ['About'] }
          ],
          extraPlugins: 'uploadimage,embed,autoembed,uploadfile',
          filebrowserUploadUrl: 'UploadServlet?type=image',
          filebrowserUploadMethod: 'form'
      });
    </script>
</body>
</html>
