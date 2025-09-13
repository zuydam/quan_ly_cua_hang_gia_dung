<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.List"%>
<%@ page import="model.News"%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Danh sách tin tức</title>
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css">
</head>
<body>
    <div class="container mt-4">
        <h2>Danh sách tin tức</h2>
        <a href="news-user.jsp" class="btn btn-primary mb-3">Xem tất cả tin tức</a>
        <table class="table table-bordered">
            <thead>
                <tr>
                    <th>ID</th>
                    <th>Tiêu đề</th>
                    <th>Ngày xuất bản</th>
                    <th>Tác giả</th>
                    <th>Hẹn giờ đăng</th>
                    <th>Trạng thái</th>
                    <th>Hành động</th>
                </tr>
            </thead>
            <tbody>
                <%
                    List<News> newsList = (List<News>) request.getAttribute("newsList");
                    if(newsList != null){
                        for(News news : newsList){
                %>
                <tr>
                    <td><%= news.getId() %></td>
                    <td><%= news.getTitle() %></td>
                    <td><%= news.getCreatedAt() != null ? new java.text.SimpleDateFormat("dd/MM/yyyy HH:mm").format(news.getCreatedAt()) : "" %></td>
                    <td><%= news.getAuthor() %></td>
                    <td><%= news.getScheduledAt() != null ? new java.text.SimpleDateFormat("dd/MM/yyyy HH:mm").format(news.getScheduledAt()) : "" %></td>
                    <td>
                        <% String st = news.getStatus(); String badge = "bg-secondary";
                           if ("Đã đăng".equals(st)) badge = "bg-success";
                           else if ("Nháp".equals(st)) badge = "bg-warning text-dark";
                           else if ("Hẹn giờ".equals(st)) badge = "bg-info text-dark"; %>
                        <span class="badge <%= badge %>"><%= st %></span>
                    </td>
                    <td>
                        <a href="AdminNewsServlet?action=edit&id=<%= news.getId() %>" class="btn btn-warning btn-sm">Sửa</a>
                        <a href="AdminNewsServlet?action=delete&id=<%= news.getId() %>" class="btn btn-danger btn-sm" onclick="return confirm('Bạn có chắc muốn xóa tin này?');">Xóa</a>
                    </td>
                </tr>
                <%
                        }
                    }
                %>
            </tbody>
        </table>
    </div>
</body>
</html>
