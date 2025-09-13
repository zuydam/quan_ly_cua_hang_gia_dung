<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Quản lý bán hàng</title>
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css">
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
    <script src="https://cdn.jsdelivr.net/npm/chart.js"></script>
    <style>
        body {
            display: flex;
            height: 100vh;
            margin: 0;
            background-color: #f8f9fa;
        }
        .sidebar {
            width: 250px;
            background-color: #343a40;
            color: white;
            position: fixed;
            top: 0;
            left: 0;
            bottom: 0;
            padding-top: 20px;
            display: flex;
            flex-direction: column;
            align-items: center;
        }
        .sidebar a {
            color: white;
            padding: 12px;
            display: block;
            text-decoration: none;
            width: 100%;
            text-align: center;
        }
        .sidebar a:hover, .sidebar a.active {
            background-color: #495057;
        }
        .main-content {
            margin-left: 250px;
            width: calc(100% - 250px);
            display: flex;
            flex-direction: column;
            height: 100vh;
        }
        .header {
            background-color: #007bff;
            color: white;
            padding: 15px 30px;
            display: flex;
            justify-content: space-between;
            align-items: center;
            height: 60px;
        }
        .content {
            flex-grow: 1;
            padding: 20px;
            overflow-y: auto;
        }
    </style>
</head>
<body>
    <!-- Sidebar -->
    <div class="sidebar">
        <h4>Quản lý</h4>
        <!-- Home -->
        <a href="#" class="active" onclick="loadPage('home_admin.jsp', event)">Home</a>
        <!-- Quản lý báo cáo -->
        <a href="#" onclick="loadPage('ReportServlet', event)">Quản lý báo cáo</a>
        <!-- Quản lý tài khoản -->
        <a href="#" onclick="loadPage('AdminUserServlet', event)">Quản lý tài khoản</a>
        <!-- Quản lý sản phẩm -->
        <a href="#" onclick="loadPage('ProductServlet', event)">Quản lý sản phẩm</a>
    </div>

    <!-- Main Content -->
    <div class="main-content">
        <div class="header">
            <div>
                <img src="logo.png" alt="Logo" height="40"> <strong>Tên cửa hàng</strong>
            </div>
            <div>
                <a href="staff-dashboard.jsp" class="btn btn-light">Trang nhân viên</a>
                <a href="store.jsp" class="btn btn-light">Trang thương mại</a>
                <span class="ms-3">Xin chào, <%= session.getAttribute("username") %>!</span>
            </div>
        </div>

        <div class="content" id="mainContent">
            <h3>Chào mừng đến với hệ thống quản lý!</h3>
            <p>Chọn chức năng từ menu bên trái để bắt đầu.</p>
        </div>
    </div>

    <script>
        function loadPage(page, event) {
            event.preventDefault();
            fetch(page)
                .then(response => response.text())
                .then(html => {
                    // Chèn nội dung vào #mainContent
                    document.getElementById('mainContent').innerHTML = html;

                    // Nếu partial có hàm initCharts(), gọi để khởi tạo biểu đồ
                    if (typeof initCharts === 'function') {
                        initCharts();
                    }
                })
                .catch(error => console.error('Lỗi tải trang:', error));
            
            // Đổi trạng thái link active
            document.querySelectorAll('.sidebar a').forEach(link => link.classList.remove('active'));
            event.target.classList.add('active');
        }
    </script>
</body>
</html>
