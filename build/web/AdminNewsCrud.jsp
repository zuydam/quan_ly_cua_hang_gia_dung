<%@ page import="java.util.List" %>
<%@ page import="dao.NewsDAO" %>
<%@ page import="model.News" %>
<%@ page import="java.text.SimpleDateFormat" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    NewsDAO dao = new NewsDAO();
    List<News> newsList = dao.getAllNews();
    News editingNews = null;
    String editIdParam = request.getParameter("editId");
    if (editIdParam != null) {
        try {
            int editId = Integer.parseInt(editIdParam);
            editingNews = dao.getNewsById(editId);
        } catch (Exception e) {
            e.printStackTrace();
        }
    }
    String currentUser = (String) session.getAttribute("username");
%>
<!DOCTYPE html>
<html>
<head>
    <title>Quản lý Tin tức</title>
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.css" rel="stylesheet">
    <script src="https://cdn.ckeditor.com/4.20.0/standard/ckeditor.js"></script>
    <style>
        body {
            background-color: #f0f2f5;
        }
        .card-header {
            background-color: #fff;
            border-bottom: 1px solid #dee2e6;
        }
        .news-thumbnail {
            width: 100px;
            height: 60px;
            object-fit: cover;
            border-radius: 4px;
        }
    </style>
</head>
<body class="py-4">

<div class="container-fluid">
    <div class="d-flex align-items-center mb-4">
         <a href="staff-dashboard.jsp#news" class="btn btn-outline-dark me-3" title="Quay lại Dashboard"><i class="bi bi-arrow-left"></i></a>
         <h2 class="mb-0">📰 Quản lý Tin Tức</h2>
    </div>

    <div class="row g-4">
        <div class="col-lg-5">
            <div class="card shadow-sm border-0">
                <div class="card-header py-3">
                    <h5 class="mb-0">
                        <%= editingNews != null ? "✏️ Chỉnh sửa Tin tức" : "➕ Thêm Tin tức mới" %>
                    </h5>
                </div>
                <div class="card-body">
                    <form action="AdminNewsServlet" method="post">
                        <input type="hidden" name="action" value="<%= editingNews != null ? "update" : "add" %>">
                        <% if (editingNews != null) { %>
                            <input type="hidden" name="id" value="<%= editingNews.getId() %>">
                        <% } %>
                        <div class="mb-3">
                            <label class="form-label">Tiêu đề:</label>
                            <input type="text" name="title" class="form-control" value="<%= editingNews != null ? editingNews.getTitle() : "" %>" required>
                        </div>
                        <div class="mb-3">
                            <label class="form-label">Ảnh (đường dẫn):</label>
                            <input type="text" name="image" class="form-control" value="<%= editingNews != null ? editingNews.getImage() : "" %>">
                        </div>
                        <div class="mb-3">
                            <label class="form-label">Nội dung:</label>
                            <textarea name="content" id="editor" rows="5" class="form-control"><%= editingNews != null ? editingNews.getContent() : "" %></textarea>
                            <script>CKEDITOR.replace('editor');</script>
                        </div>
                        <div class="mb-3">
                            <label class="form-label">Tác giả:</label>
                            <input type="text" class="form-control" value="<%= currentUser != null ? currentUser : (editingNews != null ? editingNews.getAuthor() : "") %>" readonly>
                        </div>
                        <div class="mb-3">
                            <label class="form-label">Trạng thái:</label>
                            <select name="status" class="form-select">
                                <option value="Đã đăng" <%= editingNews != null && "Đã đăng".equals(editingNews.getStatus()) ? "selected" : "" %>>Đã đăng</option>
                                <option value="Nháp" <%= editingNews != null && "Nháp".equals(editingNews.getStatus()) ? "selected" : "" %>>Nháp</option>
                                <option value="Hẹn giờ" <%= editingNews != null && "Hẹn giờ".equals(editingNews.getStatus()) ? "selected" : "" %>>Hẹn giờ</option>
                            </select>
                        </div>
                        <div class="mb-3">
                            <label class="form-label">Hẹn giờ đăng:</label>
                            <input type="datetime-local" name="scheduledAt" class="form-control" value="<%= editingNews != null && editingNews.getScheduledAt() != null ? new java.text.SimpleDateFormat("yyyy-MM-dd'T'HH:mm").format(editingNews.getScheduledAt()) : "" %>">
                        </div>
                        <button type="submit" class="btn btn-<%= editingNews != null ? "primary" : "success" %>">
                            <i class="bi bi-<%= editingNews != null ? "check-circle" : "plus-circle" %>"></i>
                            <%= editingNews != null ? " Cập nhật" : " Thêm mới" %>
                        </button>
                        <% if (editingNews != null) { %>
                            <a href="AdminNewsCrud.jsp" class="btn btn-secondary">Hủy</a>
                        <% } %>
                    </form>
                </div>
            </div>
        </div>

        <div class="col-lg-7">
            <div class="card shadow-sm border-0">
                 <div class="card-header py-3">
                    <h5 class="mb-0">Danh sách tin tức</h5>
                </div>
                <div class="card-body">
                    <div class="table-responsive">
                        <table class="table table-hover align-middle">
                            <thead class="table-light">
                            <tr>
                                <th>ID</th>
                                <th>Ảnh</th>
                                <th>Tiêu đề</th>
                                <th>Tác giả</th>
                                <th>Hẹn giờ đăng</th>
                                <th>Trạng thái</th>
                                <th>Ngày tạo</th>
                                <th class="text-center">Hành động</th>
                            </tr>
                            </thead>
                            <tbody>
                            <% for (News n : newsList) { %>
                                <tr>
                                    <td><%= n.getId() %></td>
                                    <td>
                                        <img src="<%= n.getImage() %>" alt="Ảnh" class="news-thumbnail" onerror="this.src='https://placehold.co/100x60?text=No+Image'">
                                    </td>
                                    <td><%= n.getTitle() %></td>
                                    <td><%= n.getAuthor() %></td>
                                    <td><%= n.getScheduledAt() != null ? new java.text.SimpleDateFormat("dd/MM/yyyy HH:mm").format(n.getScheduledAt()) : "" %></td>
                                    <td>
                                        <% String st = n.getStatus(); String badge = "bg-secondary";
                                           if ("Đã đăng".equals(st)) badge = "bg-success";
                                           else if ("Nháp".equals(st)) badge = "bg-warning text-dark";
                                           else if ("Hẹn giờ".equals(st)) badge = "bg-info text-dark"; %>
                                        <span class="badge <%= badge %>"><%= st %></span>
                                    </td>
                                    <%-- SỬA LỖI TẠI ĐÂY: Hiển thị trực tiếp, không định dạng lại --%>
                                    <td><%= n.getCreatedAt() %></td>
                                    <td class="text-center">
                                        <a href="AdminNewsCrud.jsp?editId=<%= n.getId() %>" class="btn btn-warning btn-sm" title="Sửa">
                                            <i class="bi bi-pencil-fill"></i>
                                        </a>
                                        <form action="AdminNewsServlet" method="post" class="d-inline">
                                            <input type="hidden" name="action" value="delete">
                                            <input type="hidden" name="id" value="<%= n.getId() %>">
                                            <button type="submit" class="btn btn-danger btn-sm" onclick="return confirm('Bạn có chắc chắn muốn xoá bài viết này?');" title="Xóa">
                                                <i class="bi bi-trash-fill"></i>
                                            </button>
                                        </form>
                                    </td>
                                </tr>
                            <% } %>
                            </tbody>
                        </table>
                    </div>
                </div>
            </div>
        </div>
    </div>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>