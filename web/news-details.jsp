<%@ page import="dao.NewsDAO, model.News" %>
<%
    int id = Integer.parseInt(request.getParameter("id"));
    NewsDAO dao = new NewsDAO();
    News news = dao.getAllNews().stream().filter(n -> n.getId() == id).findFirst().orElse(null);
%>

<%@ page contentType="text/html;charset=UTF-8" %>
<html>
<head>
    <title><%= news != null ? news.getTitle() : "Không tìm thấy tin" %></title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css" rel="stylesheet">
</head>
<body class="container mt-5">
    <% if (news != null) { 
        String imagePath = news.getImagePath();
        boolean isExternal = imagePath != null && imagePath.startsWith("http");
    %>
        <h2><%= news.getTitle() %></h2>
        <img src="<%= isExternal ? imagePath : (request.getContextPath() + "/" + imagePath) %>" 
             class="img-fluid mb-3" style="max-height: 400px;">
        <p><%= news.getContent() %></p>
        <p><strong>Tác giả:</strong> <%= news.getAuthor() %></p>
        <p><strong>Trạng thái:</strong> <%= news.getStatus() %></p>
        <p><strong>Ngày đăng/hẹn đăng:</strong> <%= news.getScheduledAt() != null ? new java.text.SimpleDateFormat("dd/MM/yyyy HH:mm").format(news.getScheduledAt()) : (news.getCreatedAt() != null ? new java.text.SimpleDateFormat("dd/MM/yyyy HH:mm").format(news.getCreatedAt()) : "") %></p>
        <a href="news.jsp" class="btn btn-secondary">⬅ Quay lại</a>
    <% } else { %>
        <div class="alert alert-danger">Không tìm thấy bài viết.</div>
    <% } %>
</body>
</html>
