<%@page import="java.util.List"%>
<%@ page import="dao.OrderDAO, model.Order" %>
<%@ page import="dao.NewsDAO, model.News" %>
<%@ page import="dao.ReviewDAO, model.Review" %>
<%@ page import="dao.ChatRoomDAO, model.ChatRoom" %>
<%@ page import="dao.ChatMessageDAO, model.ChatMessage" %>
<%@ page import="model.OrderDetail" %>
<%@ page import="java.text.NumberFormat, java.util.Locale, java.text.SimpleDateFormat" %>
<%@ page import="dao.VoucherDAO" %>
<%@ page import="model.Voucher" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    // --- KHU VỰC LẤY DỮ LIỆU ---
    // Dữ liệu cho quản lý đơn hàng
    OrderDAO orderDAO = new OrderDAO();
    List<Order> orderList = orderDAO.getAllOrders();

    // Dữ liệu cho quản lý tin tức
    NewsDAO newsDAO = new NewsDAO();
    List<News> newsList = newsDAO.getAllNews();

    // Lấy tin tức cần sửa (nếu có) để điền vào form
    News editingNews = null;
    String editIdParam = request.getParameter("editId");
    if (editIdParam != null) {
        try {
            int editId = Integer.parseInt(editIdParam);
            editingNews = newsDAO.getNewsById(editId);
        } catch (Exception e) {
            e.printStackTrace();
        }
    }
    
    // --- KHU VỰC CÁC BỘ ĐỊNH DẠNG ---
    Locale localeVN = new Locale("vi", "VN");
    NumberFormat currencyFormatter = NumberFormat.getCurrencyInstance(localeVN);
    SimpleDateFormat dateFormatter = new SimpleDateFormat("dd/MM/yyyy HH:mm");
    dateFormatter.setTimeZone(java.util.TimeZone.getTimeZone("Asia/Ho_Chi_Minh"));

    // Lấy userId từ session (kiểu Integer)
    Integer userId = (Integer) session.getAttribute("userId");
    // Dữ liệu cho quản lý chat
    ChatRoomDAO chatRoomDAO = new ChatRoomDAO();
    ChatMessageDAO chatMessageDAO = new ChatMessageDAO();
    List<ChatRoom> chatRooms = null;
    try {
        // Lấy chat rooms được phân công cho employee hiện tại
        chatRooms = chatRoomDAO.getChatRoomsForEmployee(userId != null ? userId : 0);
    } catch (Exception e) {
        e.printStackTrace();
    }
    
    // Dữ liệu cho quản lý đánh giá
    ReviewDAO reviewDAO = new ReviewDAO();
    List<Review> reviewList = reviewDAO.getAllReviews();
    
    // Dữ liệu cho quản lý voucher
    VoucherDAO voucherDAO = new VoucherDAO();
    List<Voucher> voucherList = voucherDAO.getAllVouchers();
    
    // Dữ liệu cho quản lý chat
    // ChatRoomDAO chatRoomDAO = new ChatRoomDAO(); // Moved up
    // ChatMessageDAO chatMessageDAO = new ChatMessageDAO(); // Moved up
    // List<ChatRoom> chatRooms = null; // Moved up
    // try { // Moved up
    //     // Lấy chat rooms được phân công cho employee hiện tại
    //     Integer userId = (Integer) session.getAttribute("userId"); // Moved up
    //     chatRooms = chatRoomDAO.getChatRoomsForEmployee(userId != null ? userId : 0); // Moved up
    // } catch (Exception e) { // Moved up
    //     e.printStackTrace(); // Moved up
    // } // Moved up
%>

<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <title>Trang Nhân Viên - DK Store</title>
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.css" rel="stylesheet">
    <script src="https://cdn.ckeditor.com/4.16.2/standard/ckeditor.js"></script>
    <script>window.contextPath = '/FashionShop-main';</script>
    <style>
        :root { --sidebar-width: 250px; }
        body {
            display: flex;
            min-height: 100vh;
            margin: 0;
            font-family: 'Segoe UI', sans-serif;
            background-color: #f0f2f5;
        }
        .sidebar {
            width: var(--sidebar-width);
            background-color: #212529;
            color: white;
            position: fixed;
            height: 100%;
            padding-top: 20px;
            z-index: 1030;
            transition: transform 0.3s ease;
        }
        .sidebar .nav-link {
            color: #adb5bd;
            padding: 12px 25px;
            display: flex;
            align-items: center;
            font-weight: 500;
            border-left: 3px solid transparent;
            transition: all 0.3s ease;
        }
        .sidebar .nav-link i {
            margin-right: 15px;
            font-size: 1.2rem;
            width: 24px;
        }
        .sidebar .nav-link:hover {
            background-color: #343a40;
            color: #fff;
        }
        .sidebar .nav-link.active {
            background-color: #4facfe;
            color: #fff;
            font-weight: 600;
            border-left-color: #4facfe;
        }
        .main-content {
            margin-left: var(--sidebar-width);
            flex-grow: 1;
            padding: 20px;
            transition: margin-left 0.3s;
        }
        .main-header {
            background-color: #ffffff;
            padding: 15px 25px;
            border-radius: 10px;
            margin-bottom: 20px;
            box-shadow: 0 3px 15px rgba(0,0,0,0.06);
            position: sticky;
            top: 0;
            z-index: 1020;
            backdrop-filter: blur(10px);
            background: rgba(255, 255, 255, 0.95);
            border: 1px solid rgba(0,0,0,0.03);
        }
        .content-section { display: none; }
        .content-section.active { display: block; }
        
        /* Mobile menu toggle */
        .mobile-menu-toggle {
            display: none;
            background: none;
            border: none;
            color: #333;
            font-size: 1.5rem;
            padding: 8px;
            cursor: pointer;
            border-radius: 6px;
            transition: all 0.3s ease;
        }
        .mobile-menu-toggle:hover {
            background: #f8f9fa;
            color: #4facfe;
        }
        
        /* Header layout */
        .header-left {
            display: flex;
            align-items: center;
        }
        
        /* Search styles */
        .search-container {
            position: relative;
        }
        
        .search-container .input-group {
            box-shadow: 0 2px 8px rgba(0,0,0,0.1);
            border-radius: 25px;
            overflow: hidden;
        }
        
        .search-container .input-group-text {
            border: none;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: white;
            border-radius: 25px 0 0 25px;
        }
        
        .search-container .form-control {
            border: none;
            padding: 12px 20px;
            font-size: 14px;
            border-radius: 0 25px 25px 0;
        }
        
        .search-container .form-control:focus {
            box-shadow: none;
            border-color: transparent;
        }
        
        .search-container .form-control::placeholder {
            color: #6c757d;
            font-style: italic;
        }
        
        /* Search animation */
        .search-container .input-group:hover {
            transform: translateY(-1px);
            box-shadow: 0 4px 12px rgba(0,0,0,0.15);
            transition: all 0.3s ease;
        }
        
        /* No results styling */
        #noResultsMessage {
            background: linear-gradient(135deg, #f8f9fa 0%, #e9ecef 100%);
        }
        
        #noResultsMessage .bi-search {
            color: #6c757d;
            font-size: 3rem;
        }
            gap: 20px;
            flex: 1;
        }
        .header-center {
            display: flex;
            align-items: center;
            justify-content: center;
            flex: 1;
        }
        .header-right {
            display: flex;
            align-items: center;
            justify-content: flex-end;
            flex: 1;
        }
        .header-title {
            font-size: 1.3rem;
            font-weight: 600;
            color: #1a1a1a;
            margin: 0;
            letter-spacing: -0.3px;
        }
        .header-subtitle {
            font-size: 0.85rem;
            color: #6c757d;
            margin: 0;
            font-weight: 400;
        }
        .header-info {
            margin-left: 15px;
        }
        
        /* User menu */
        .user-menu {
            padding: 8px 12px;
            border-radius: 8px;
            transition: all 0.3s ease;
            border: 1px solid transparent;
        }
        .user-menu:hover {
            background: #f8f9fa;
            border-color: #e9ecef;
        }
        .user-avatar {
            width: 40px;
            height: 40px;
            background: linear-gradient(135deg, #4facfe 0%, #00f2fe 100%);
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
            color: white;
            font-size: 1.1rem;
            margin-right: 10px;
            box-shadow: 0 2px 6px rgba(79, 172, 254, 0.25);
        }
        .user-info {
            text-align: left;
        }
        .user-info strong {
            font-size: 0.9rem;
            color: #212529;
        }
        .user-info small {
            font-size: 0.75rem;
        }
        
        /* Button styles */
        .btn-primary {
            background: linear-gradient(135deg, #4facfe 0%, #00f2fe 100%);
            border: none;
            padding: 10px 20px;
            border-radius: 8px;
            font-weight: 500;
            font-size: 0.9rem;
            transition: all 0.3s ease;
            box-shadow: 0 2px 6px rgba(79, 172, 254, 0.15);
        }
        .btn-primary:hover {
            transform: translateY(-1px);
            box-shadow: 0 4px 15px rgba(79, 172, 254, 0.3);
        }
        
        /* Responsive Design - Large Tablets and Small Desktops */
        @media (max-width: 1024px) {
            .sidebar {
                width: 200px;
            }
            .main-content {
                margin-left: 200px;
            }
        }
        
        /* Responsive Design - Tablets */
        @media (max-width: 768px) {
            .sidebar {
                position: fixed;
                left: 0;
                top: 0;
                transform: translateX(-100%);
                z-index: 1050;
                width: 50%;
                min-width: 300px;
                max-width: 400px;
                height: 100vh;
            }
            .sidebar.show {
                transform: translateX(0);
            }
            .mobile-menu-toggle {
                display: block;
            }
            .main-content {
                margin-left: 0;
                width: 100%;
                padding: 15px;
            }
            .main-header {
                padding: 12px 18px;
            }
            .header-center {
                justify-content: center;
            }
            .header-title {
                font-size: 1.1rem;
            }
            .header-subtitle {
                font-size: 0.8rem;
            }
            .user-avatar {
                width: 35px;
                height: 35px;
                font-size: 1rem;
            }
        }
        
        /* Responsive Design - Mobile Phones */
        @media (max-width: 576px) {
            .sidebar {
                width: 60%;
                min-width: 280px;
                max-width: 350px;
                height: 100vh;
            }
            .sidebar .nav-link {
                padding: 12px 20px;
                font-size: 1rem;
            }
            .sidebar .nav-link i {
                font-size: 1.2rem;
                margin-right: 15px;
            }
            .sidebar .sidebar-header {
                padding: 15px 20px;
                margin-bottom: 20px;
            }
            .sidebar .sidebar-header strong {
                font-size: 1.3rem;
            }
            .main-header {
                padding: 10px 12px;
                flex-direction: row;
                gap: 0;
            }
            .header-left {
                flex: 1;
            }
            .header-center {
                flex: 1;
                justify-content: center;
            }
            .header-right {
                flex: 1;
                justify-content: flex-end;
            }
            .header-title {
                font-size: 1rem;
            }
            .header-subtitle {
                font-size: 0.75rem;
            }
            .user-avatar {
                width: 32px;
                height: 32px;
                font-size: 0.9rem;
                margin-right: 8px;
            }
            .user-info strong {
                font-size: 0.8rem;
            }
            .user-info small {
                font-size: 0.7rem;
            }
            .main-content {
                padding: 10px 8px;
            }
        }
        
        /* Responsive Design - Small Mobile Phones */
        @media (max-width: 375px) {
            .sidebar {
                width: 70%;
                min-width: 250px;
                max-width: 300px;
            }
            .sidebar .nav-link {
                padding: 10px 15px;
                font-size: 0.9rem;
            }
            .sidebar .nav-link i {
                font-size: 1.1rem;
                margin-right: 12px;
            }
            .sidebar .sidebar-header {
                padding: 12px 15px;
                margin-bottom: 15px;
            }
            .sidebar .sidebar-header strong {
                font-size: 1.1rem;
            }
            .main-content {
                padding: 8px 6px;
            }
        }
        
        /* Overlay for mobile sidebar */
        .sidebar-overlay {
            display: none;
            position: fixed;
            top: 0;
            left: 0;
            width: 100%;
            height: 100vh;
            background: rgba(0, 0, 0, 0.5);
            z-index: 1040;
            backdrop-filter: blur(1px);
        }
        .sidebar-overlay.show {
            display: block;
        }
        
        /* Header animations */
        .main-header {
            animation: slideDown 0.3s ease-out;
        }
        
        @keyframes slideDown {
            from {
                transform: translateY(-100%);
                opacity: 0;
            }
            to {
                transform: translateY(0);
                opacity: 1;
            }
        }
        
        /* Header shadow on scroll */
        .main-header.scrolled {
            box-shadow: 0 4px 20px rgba(0,0,0,0.15);
            background: rgba(255, 255, 255, 0.98);
        }
        
        /* Mobile table improvements */
        @media (max-width: 576px) {
            .table-responsive {
                border: 0;
            }
            .table-responsive .table {
                border: 0;
            }
            .table-responsive .table thead {
                display: none;
            }
            .table-responsive .table tbody,
            .table-responsive .table tr,
            .table-responsive .table td {
                display: block;
                width: 100%;
            }
            .table-responsive .table tr {
                margin-bottom: 15px;
                border: 1px solid #ddd;
                border-radius: 8px;
                padding: 10px;
                background: #fff;
            }
            .table-responsive .table td {
                border: none;
                position: relative;
                padding-left: 50%;
                text-align: left;
                padding-top: 8px;
                padding-bottom: 8px;
            }
            .table-responsive .table td:before {
                content: attr(data-label) ": ";
                position: absolute;
                left: 10px;
                width: 45%;
                font-weight: bold;
                color: #495057;
            }
            .table-responsive .table td.text-center {
                text-align: left;
            }
        }
        
        /* Improved modal responsiveness */
        @media (max-width: 768px) {
            .modal-dialog {
                max-width: 95%;
                margin: 10px auto;
            }
            .modal-body {
                padding: 15px;
            }
            .modal-footer {
                padding: 10px 15px;
            }
        }
        
        @media (max-width: 576px) {
            .modal-dialog {
                max-width: 98%;
                margin: 5px auto;
            }
            .modal-body {
                padding: 10px;
            }
            .modal-footer {
                padding: 8px 10px;
            }
        }
        
        /* Chat Styles */
        .chat-room-item {
            cursor: pointer;
            transition: background-color 0.3s ease;
        }
        
        .chat-room-item:hover {
            background-color: #f8f9fa;
        }
        
        .chat-room-item.active {
            background-color: #e3f2fd;
            border-left: 4px solid #2196f3;
        }
        
        .message {
            margin-bottom: 15px;
            display: flex;
            flex-direction: column;
        }
        
        .message.user {
            align-items: flex-end;
        }
        
        .message.employee {
            align-items: flex-start;
        }
        
        .message-bubble {
            max-width: 80%;
            padding: 12px 16px;
            border-radius: 18px;
            word-wrap: break-word;
        }
        
        .message.user .message-bubble {
            background: #e3f2fd;
            color: #333;
            border-bottom-right-radius: 5px;
        }
        
        .message.employee .message-bubble {
            background: #2196f3;
            color: white;
            border-bottom-left-radius: 5px;
        }
        
        .message-time {
            margin-top: 5px;
        }
        
        .message-sender {
            font-size: 0.8rem;
        }
        
        .message.user .message-sender {
            text-align: right;
        }
        
        .message.employee .message-sender {
            text-align: left;
        }
    </style>
</head>
<body>
<script>
    window.employeeId = <%= (userId != null ? userId : -1) %>;
    window.userRole = '<%= session.getAttribute("role") != null ? session.getAttribute("role") : "" %>';
</script>

<!-- Mobile sidebar overlay -->
<div class="sidebar-overlay" id="sidebarOverlay"></div>

<div class="sidebar" id="sidebarMenu">
    <div class="sidebar-header">
        <img src="Anh/logo1.png" alt="Logo" height="35" class="me-2">
        <strong class="fs-5">DK Store</strong>
    </div>
    <nav class="nav flex-column" id="sidebar-nav">
        <a class="nav-link" href="#home"><i class="bi bi-house-door-fill"></i> Trang chủ</a>
        <a class="nav-link" href="#orders"><i class="bi bi-box-seam-fill"></i> Quản lý đơn hàng</a>
        <a class="nav-link" href="#news"><i class="bi bi-newspaper"></i> Quản lý tin tức</a>
        <a class="nav-link" href="#reviews"><i class="bi bi-star-fill"></i> Quản lý đánh giá</a>
        <a class="nav-link" href="#chat"><i class="bi bi-chat-dots-fill"></i> Quản lý Chat</a>
        <a class="nav-link" href="#chat-history"><i class="bi bi-chat-history"></i> Lịch sử Chat AI</a>
        <a class="nav-link" href="#voucher"><i class="bi bi-ticket-perforated"></i> Quản lý voucher</a>
    </nav>
</div>

<div class="main-content">
    <header class="main-header">
        <div class="header-left">
            <button class="mobile-menu-toggle" id="mobileMenuToggle" type="button" title="Menu">
                <i class="bi bi-list"></i>
            </button>
            <div class="header-info">
                <h1 class="header-title">DK Store</h1>
                <p class="header-subtitle">Trang quản lý nhân viên</p>
            </div>
        </div>
        <div class="header-right">
            <a href="index.jsp" class="btn btn-primary me-3">
                <i class="bi bi-shop me-2"></i>
                <span class="d-none d-md-inline">Trang thương mại</span>
                <span class="d-md-none">Thương mại</span>
            </a>
            <div class="dropdown">
                <a href="#" class="d-flex align-items-center text-dark text-decoration-none dropdown-toggle user-menu" data-bs-toggle="dropdown" aria-expanded="false">
                    <div class="user-avatar">
                        <i class="bi bi-person-circle"></i>
                    </div>
                    <div class="user-info d-none d-sm-block">
                        <strong><%= session.getAttribute("username") != null ? session.getAttribute("username") : "Nhân viên" %></strong>
                        <small class="d-block text-muted">Nhân viên</small>
                    </div>
                </a>
                <ul class="dropdown-menu dropdown-menu-end shadow-lg" aria-labelledby="staffDropdown">
                    <li><a class="dropdown-item" href="employee-profile.jsp"><i class="bi bi-person-badge me-2"></i>Thông tin tài khoản</a></li>
                    <li><hr class="dropdown-divider"></li>
                    <li><a class="dropdown-item" href="logout.jsp"><i class="bi bi-box-arrow-right me-2"></i>Đăng xuất</a></li>
                </ul>
            </div>
        </div>
    </header>

    <div id="home" class="content-section">
        <div class="card border-0 shadow-sm">
            <div class="card-body p-4">
                <h2 class="card-title">Chào mừng đến trang Quản lý của Nhân viên</h2>
                <p class="card-text text-muted">Sử dụng thanh điều hướng bên trái để bắt đầu công việc. Bạn có thể quản lý đơn hàng và các bài viết tin tức tại đây.</p>
            </div>
        </div>
    </div>

    <div id="orders" class="content-section">
        <div class="card border-0 shadow-sm">
            <div class="card-header bg-white py-3">
                <div class="d-flex justify-content-between align-items-center">
                    <h4 class="mb-0">📦 Quản lý đơn hàng</h4>
                    <div class="search-container">
                        <div class="input-group" style="max-width: 300px;">
                            <span class="input-group-text bg-white border-end-0">
                                <i class="bi bi-search text-muted"></i>
                            </span>
                            <input type="text" id="orderSearchInput" class="form-control border-start-0" 
                                   placeholder="Tìm kiếm đơn hàng..." 
                                   style="border-left: none;">
                        </div>
                    </div>
                </div>
            </div>
            <div class="card-body">
                <div class="table-responsive">
                    <table class="table table-hover align-middle">
                        <thead class="table-light">
                            <tr>
                                <th>Mã Đơn</th>
                                <th>Khách hàng ID</th>
                                <th>Sản phẩm</th>
                                <th>Tổng tiền</th>
                                <th>Ngày đặt</th>
                                <th>Trạng thái</th>
                                <th class="text-center">Hành động</th>
                            </tr>
                        </thead>
                        <tbody>
                        <% for (Order o : orderList) {
                            String statusClass = "text-bg-secondary";
                            if ("Delivered".equalsIgnoreCase(o.getStatus()) || "Đã giao".equalsIgnoreCase(o.getStatus())) statusClass = "text-bg-success";
                            else if ("Shipped".equalsIgnoreCase(o.getStatus()) || "Đang giao".equalsIgnoreCase(o.getStatus())) statusClass = "text-bg-primary";
                            else if ("Pending".equalsIgnoreCase(o.getStatus()) || "Đang xử lý".equalsIgnoreCase(o.getStatus())) statusClass = "text-bg-warning text-dark";
                            else if ("Cancelled".equalsIgnoreCase(o.getStatus()) || "Đã hủy".equalsIgnoreCase(o.getStatus())) statusClass = "text-bg-danger";
                        %>
                            <tr>
                                <td data-label="Mã Đơn"><strong>#<%= o.getId() %></strong></td>
                                <td data-label="Khách hàng ID"><%= o.getUserId() %></td>
                                <td data-label="Sản phẩm">
                                    <% if (o.getOrderDetails() != null && !o.getOrderDetails().isEmpty()) { %>
                                        <div class="small">
                                            <% 
                                            for (int i = 0; i < o.getOrderDetails().size(); i++) { 
                                                OrderDetail detail = o.getOrderDetails().get(i);
                                                String productName = detail.getProductName();
                                                if (productName == null || productName.isEmpty()) {
                                                    productName = "Sản phẩm #" + detail.getProduct_id();
                                                }
                                            %>
                                                <div class="mb-1">
                                                    <strong><%= productName %></strong>
                                                    <span class="text-muted">x<%= detail.getQuantity() %></span>
                                                    <span class="text-primary">(<%= currencyFormatter.format(detail.getPrice()) %>)</span>
                                                </div>
                                            <% } %>
                                        </div>
                                    <% } else { %>
                                        <span class="text-muted">Không có sản phẩm</span>
                                    <% } %>
                                </td>
                                <td class="fw-bold text-danger" data-label="Tổng tiền"><%= currencyFormatter.format(o.getTotalPrice()) %></td>
                                <td data-label="Ngày đặt"><%= dateFormatter.format(o.getOrderDate()) %></td>
                                <td data-label="Trạng thái">
  <span class="badge bg-primary me-1">
    Đơn hàng: <%= 
      "pending".equals(o.getStatus()) ? "Đang xử lý" :
      "completed".equals(o.getStatus()) ? "Đã hoàn thành" :
      "cancelled".equals(o.getStatus()) ? "Đã hủy" :
      o.getStatus()
    %>
  </span>
  <span class="badge bg-secondary me-1">
    Thanh toán: <%= 
      "pending".equals(o.getPaymentStatus()) ? "Chờ thanh toán" :
      "completed".equals(o.getPaymentStatus()) ? "Đã thanh toán" :
      "failed".equals(o.getPaymentStatus()) ? "Thanh toán thất bại" :
      o.getPaymentStatus()
    %>
    (<%= 
      "COD".equalsIgnoreCase(o.getPaymentMethod()) ? "Thanh toán khi nhận hàng" :
      "BANK".equalsIgnoreCase(o.getPaymentMethod()) ? "Chuyển khoản ngân hàng" :
      (o.getPaymentMethod() == null || o.getPaymentMethod().trim().isEmpty() || "null".equalsIgnoreCase(o.getPaymentMethod())) ? "Chưa xác định" : o.getPaymentMethod()
    %>)
  </span>
  <span class="badge bg-info">
    Giao hàng: <%= 
      "pending".equals(o.getShipmentStatus()) ? "Chờ giao hàng" :
      "shipped".equals(o.getShipmentStatus()) ? "Đã gửi" :
      "delivered".equals(o.getShipmentStatus()) ? "Đã giao" :
      "failed".equals(o.getShipmentStatus()) ? "Giao hàng thất bại" :
      o.getShipmentStatus()
    %>
  </span>
</td>
                                <td class="text-center" data-label="Hành động">
                                    <a href="invoice.jsp?orderId=<%= o.getId() %>" target="_blank" class="btn btn-sm btn-outline-secondary" title="In hóa đơn"><i class="bi bi-printer"></i> In</a>
                                    <button class="btn btn-sm btn-outline-primary" data-bs-toggle="modal" data-bs-target="#updateStatusModal" data-order-id="<%= o.getId() %>" data-order-status="<%= o.getStatus() %>" data-payment-status="<%= o.getPaymentStatus() != null ? o.getPaymentStatus() : "" %>" data-shipment-status="<%= o.getShipmentStatus() != null ? o.getShipmentStatus() : "" %>" title="Cập nhật"><i class="bi bi-pencil-square"></i> Sửa</button>
                                </td>
                            </tr>
                        <% } %>
                        </tbody>
                    </table>
                </div>
            </div>
        </div>
    </div>

    <div id="news" class="content-section">
        <div class="row g-4">
            <div class="col-lg-5">
                <div class="card border-0 shadow-sm">
                    <div class="card-header bg-white py-3">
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
                                <input type="text" name="imagePath" class="form-control" id="newsImageInput" value="<%= editingNews != null ? editingNews.getImagePath() : "" %>">
                                <img id="newsImagePreview" src="<%= editingNews != null && editingNews.getImagePath() != null ? editingNews.getImagePath() : "" %>" style="max-width:120px;max-height:80px;display:<%= editingNews != null && editingNews.getImagePath() != null && !editingNews.getImagePath().isEmpty() ? "block" : "none" %>;margin-top:5px;">
                            </div>
                            <div class="mb-3">
                                <label class="form-label">Nội dung:</label>
                                <textarea name="content" id="news-editor" class="form-control" rows="5"><%= editingNews != null ? editingNews.getContent() : "" %></textarea>
                            </div>
                            <div class="mb-3">
                                <label class="form-label">Tác giả:</label>
                                <input type="text" class="form-control" value="<%= session.getAttribute("username") != null ? session.getAttribute("username") : (editingNews != null ? editingNews.getAuthor() : "") %>" readonly>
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
                                <a href="employee.jsp#news" class="btn btn-secondary">Hủy</a>
                            <% } %>
                        </form>
                    </div>
                </div>
            </div>
            <!-- Danh sách bài viết -->
            <div class="col-lg-7">
                <div class="card border-0 shadow-sm">
                    <div class="card-header bg-white py-3"><h5 class="mb-0">📰 Danh sách tin đã đăng</h5></div>
                    <div class="card-body"><div class="table-responsive">
                        <table class="table table-hover align-middle">
                            <thead class="table-light">
                                <tr>
                                    <th>Ảnh</th>
                                    <th>Tiêu đề</th>
                                    <th>Tác giả</th>
                                    <th>Hẹn giờ đăng</th>
                                    <th>Trạng thái</th>
                                    <th class="text-center">Hành động</th>
                                </tr>
                            </thead>
                            <tbody>
                                <% for (News n : newsList) { %>
                                <tr>
                                    <td>
                                        <% if (n.getImagePath() != null && !n.getImagePath().isEmpty()) { %>
                                            <img src="<%= n.getImagePath() %>" alt="Ảnh" style="width:60px;height:40px;object-fit:cover;border-radius:4px;">
                                        <% } else { %>
                                            <span class="text-muted">Không có</span>
                                        <% } %>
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
                                    <td class="text-center">
                                        <a href="employee.jsp?editId=<%= n.getId() %>#news" class="btn btn-warning btn-sm" title="Sửa" data-bs-toggle="tooltip"><i class="bi bi-pencil-fill"></i></a>
                                        <form action="AdminNewsServlet" method="post" class="d-inline">
                                            <input type="hidden" name="action" value="delete">
                                            <input type="hidden" name="id" value="<%= n.getId() %>">
                                            <button class="btn btn-danger btn-sm" onclick="return confirm('Xoá bài viết này?');" title="Xóa" data-bs-toggle="tooltip"><i class="bi bi-trash-fill"></i></button>
                                        </form>
                                    </td>
                                </tr>
                                <% } %>
                            </tbody>
                        </table>
                    </div></div>
                </div>
            </div>
        </div>
    </div>

    <div id="voucher" class="content-section">
        <div class="row g-4">
            <div class="col-12">
                <div class="card border-0 shadow-sm mb-4">
                    <div class="card-header bg-white py-3">
                        <h4 class="mb-0 text-primary">
                            <%= request.getAttribute("editMode") != null ? "✏️ Chỉnh sửa Voucher" : "➕ Thêm Voucher mới" %>
                        </h4>
                    </div>
                    <div class="card-body">
                        <form action="VoucherServlet" method="post" class="row g-3 align-items-end">
                            <input type="hidden" name="action" value="<%= request.getAttribute("editMode") != null ? "update" : "add" %>">
                            <% model.Voucher editingVoucher = (model.Voucher) request.getAttribute("voucher"); %>
                            <% if (editingVoucher != null) { %>
                                <input type="hidden" name="id" value="<%= editingVoucher.getId() %>">
                            <% } %>
                            <div class="col-md-3">
                                <label class="form-label">Mã voucher</label>
                                <input type="text" name="code" class="form-control" value="<%= editingVoucher != null ? editingVoucher.getCode() : "" %>" required>
                            </div>
                            <div class="col-md-3">
                                <label class="form-label">Mô tả</label>
                                <input type="text" name="description" class="form-control" value="<%= editingVoucher != null ? editingVoucher.getDescription() : "" %>">
                            </div>
                            <div class="col-md-2">
                                <label class="form-label">Loại giảm giá</label>
                                <select name="discountType" class="form-select">
                                    <option value="percent" <%= editingVoucher != null && "percent".equals(editingVoucher.getDiscountType()) ? "selected" : "" %>>%</option>
                                    <option value="fixed" <%= editingVoucher != null && "fixed".equals(editingVoucher.getDiscountType()) ? "selected" : "" %>>VNĐ</option>
                                </select>
                            </div>
                            <div class="col-md-2">
                                <label class="form-label">Giá trị giảm</label>
                                <input type="number" step="0.01" name="discountValue" class="form-control" value="<%= editingVoucher != null && editingVoucher.getDiscountValue() != null ? editingVoucher.getDiscountValue() : "" %>" required>
                            </div>
                            <div class="col-md-2">
                                <label class="form-label">Số lượng</label>
                                <input type="number" name="quantity" class="form-control" value="<%= editingVoucher != null ? editingVoucher.getQuantity() : 1 %>" required>
                            </div>
                            <div class="col-md-3">
                                <label class="form-label">Đơn tối thiểu</label>
                                <input type="number" step="0.01" name="minOrderValue" class="form-control" value="<%= editingVoucher != null && editingVoucher.getMinOrderValue() != null ? editingVoucher.getMinOrderValue() : "" %>" required>
                            </div>
                            <div class="col-md-3">
                                <label class="form-label">Giảm tối đa</label>
                                <input type="number" step="0.01" name="maxDiscountValue" class="form-control" value="<%= editingVoucher != null && editingVoucher.getMaxDiscountValue() != null ? editingVoucher.getMaxDiscountValue() : "" %>">
                            </div>
                            <div class="col-md-3">
                                <label class="form-label">Ngày bắt đầu</label>
                                <input type="datetime-local" name="startDate" class="form-control" value="<%= editingVoucher != null && editingVoucher.getStartDate() != null ? new java.text.SimpleDateFormat("yyyy-MM-dd'T'HH:mm").format(editingVoucher.getStartDate()) : "" %>">
                            </div>
                            <div class="col-md-3">
                                <label class="form-label">Ngày kết thúc</label>
                                <input type="datetime-local" name="endDate" class="form-control" value="<%= editingVoucher != null && editingVoucher.getEndDate() != null ? new java.text.SimpleDateFormat("yyyy-MM-dd'T'HH:mm").format(editingVoucher.getEndDate()) : "" %>">
                            </div>
                            <div class="col-md-2">
                                <label class="form-label">Trạng thái</label>
                                <select name="status" class="form-select">
                                    <option value="active" <%= editingVoucher != null && "active".equals(editingVoucher.getStatus()) ? "selected" : "" %>>Kích hoạt</option>
                                    <option value="inactive" <%= editingVoucher != null && "inactive".equals(editingVoucher.getStatus()) ? "selected" : "" %>>Ẩn</option>
                                    <option value="expired" <%= editingVoucher != null && "expired".equals(editingVoucher.getStatus()) ? "selected" : "" %>>Hết hạn</option>
                                </select>
                            </div>
                            <div class="col-md-12 text-end mt-2">
                                <button type="submit" class="btn btn-<%= editingVoucher != null ? "primary" : "success" %> px-4">
                                    <i class="bi bi-<%= editingVoucher != null ? "check-circle" : "plus-circle" %>"></i>
                                    <%= editingVoucher != null ? " Cập nhật" : " Thêm mới" %>
                                </button>
                                <% if (editingVoucher != null) { %>
                                    <a href="VoucherServlet?action=list#voucher" class="btn btn-secondary ms-2">Hủy</a>
                                <% } %>
                            </div>
                        </form>
                    </div>
                </div>
            </div>
            <div class="col-12">
                <div class="card border-0 shadow-sm">
                    <div class="card-header bg-white py-3">
                        <div class="d-flex justify-content-between align-items-center">
                            <h4 class="mb-0 text-primary">🎟️ Danh sách voucher</h4>
                            <div class="search-container">
                                <div class="input-group" style="max-width: 300px;">
                                    <span class="input-group-text bg-white border-end-0">
                                        <i class="bi bi-search text-muted"></i>
                                    </span>
                                    <input type="text" id="voucherSearchInput" class="form-control border-start-0" 
                                           placeholder="Tìm kiếm voucher..." 
                                           style="border-left: none;">
                                </div>
                            </div>
                        </div>
                    </div>
                    <div class="card-body"><div class="table-responsive">
                        <table class="table table-hover align-middle">
                            <thead class="table-light">
                                <tr>
                                    <th>Mã</th>
                                    <th>Mô tả</th>
                                    <th>Loại</th>
                                    <th>Giá trị</th>
                                    <th>Đơn tối thiểu</th>
                                    <th>Giảm tối đa</th>
                                    <th>Số lượng</th>
                                    <th>Bắt đầu</th>
                                    <th>Kết thúc</th>
                                    <th>Trạng thái</th>
                                    <th class="text-center">Hành động</th>
                                </tr>
                            </thead>
                            <tbody>
                                <% for (Voucher v : voucherList) { %>
                                <tr>
                                    <td><%= v.getCode() %></td>
                                    <td><%= v.getDescription() %></td>
                                    <td><%= "percent".equals(v.getDiscountType()) ? "%" : "VNĐ" %></td>
                                    <td><%= "percent".equals(v.getDiscountType()) ? (v.getDiscountValue() + "%") : currencyFormatter.format(v.getDiscountValue()) %></td>
                                    <td><%= currencyFormatter.format(v.getMinOrderValue()) %></td>
                                    <td><%= v.getMaxDiscountValue() != null ? currencyFormatter.format(v.getMaxDiscountValue()) : "-" %></td>
                                    <td><%= v.getQuantity() %></td>
                                    <td><%= v.getStartDate() != null ? new java.text.SimpleDateFormat("dd/MM/yyyy HH:mm").format(v.getStartDate()) : "" %></td>
                                    <td><%= v.getEndDate() != null ? new java.text.SimpleDateFormat("dd/MM/yyyy HH:mm").format(v.getEndDate()) : "" %></td>
                                    <td>
                                        <% String st = v.getStatus(); String badge = "bg-secondary";
                                           if ("active".equals(st)) badge = "bg-success";
                                           else if ("inactive".equals(st)) badge = "bg-warning text-dark";
                                           else if ("expired".equals(st)) badge = "bg-danger"; %>
                                        <span class="badge <%= badge %> fs-6 px-3 py-2"><%= st %></span>
                                    </td>
                                    <td class="text-center">
                                        <a href="VoucherServlet?action=edit&id=<%= v.getId() %>#voucher" class="btn btn-warning btn-sm me-1" title="Sửa" data-bs-toggle="tooltip"><i class="bi bi-pencil-fill"></i></a>
                                        <a href="VoucherServlet?action=delete&id=<%= v.getId() %>#voucher" class="btn btn-danger btn-sm" onclick="return confirm('Xoá voucher này?');" title="Xóa" data-bs-toggle="tooltip"><i class="bi bi-trash-fill"></i></a>
                                    </td>
                                </tr>
                                <% } %>
                            </tbody>
                        </table>
                    </div></div>
                </div>
            </div>
        </div>
    </div>
    
    <!-- Section Quản lý đánh giá -->
    <div id="reviews" class="content-section">
        <div class="card border-0 shadow-sm">
            <div class="card-header bg-white py-3">
                <div class="d-flex justify-content-between align-items-center">
                    <h4 class="mb-0">⭐ Quản lý đánh giá sản phẩm</h4>
                    <div class="search-container">
                        <div class="input-group" style="max-width: 300px;">
                            <span class="input-group-text bg-white border-end-0">
                                <i class="bi bi-search text-muted"></i>
                            </span>
                            <input type="text" id="reviewSearchInput" class="form-control border-start-0" 
                                   placeholder="Tìm kiếm đánh giá..." 
                                   style="border-left: none;">
                        </div>
                    </div>
                </div>
            </div>
            <div class="card-body">
                <div class="table-responsive">
                    <table class="table table-hover align-middle">
                        <thead class="table-light">
                            <tr>
                                <th>ID</th>
                                <th>Sản phẩm</th>
                                <th>Người dùng</th>
                                <th>Đánh giá</th>
                                <th>Nhận xét</th>
                                <th>Ngày đánh giá</th>
                                <th class="text-center">Hành động</th>
                            </tr>
                        </thead>
                        <tbody>
                            <% if (reviewList != null && !reviewList.isEmpty()) { %>
                                <% for (Review review : reviewList) { %>
                                    <tr>
                                        <td><strong>#<%= review.getId() %></strong></td>
                                        <td>
                                            <div class="d-flex align-items-center">
                                                <div>
                                                    <strong><%= review.getProductName() != null ? review.getProductName() : "Sản phẩm #" + review.getProductId() %></strong>
                                                    <br>
                                                    <small class="text-muted">ID: <%= review.getProductId() %></small>
                                                </div>
                                            </div>
                                        </td>
                                        <td>
                                            <strong><%= review.getUserName() != null ? review.getUserName() : "User #" + review.getUserId() %></strong>
                                            <br>
                                            <small class="text-muted">ID: <%= review.getUserId() %></small>
                                        </td>
                                        <td>
                                            <div class="rating-display">
                                                <% for (int i = 1; i <= 5; i++) { %>
                                                    <i class="bi bi-star<%= i <= review.getRating() ? "-fill" : "" %> text-warning"></i>
                                                <% } %>
                                                <span class="ms-2 fw-bold">(<%= review.getRating() %>/5)</span>
                                            </div>
                                        </td>
                                        <td>
                                            <div class="comment-text" style="max-width: 300px;">
                                                <% if (review.getComment() != null && !review.getComment().isEmpty()) { %>
                                                    <p class="mb-0"><%= review.getComment() %></p>
                                                <% } else { %>
                                                    <span class="text-muted">Không có nhận xét</span>
                                                <% } %>
                                            </div>
                                        </td>
                                        <td>
                                            <small><%= new java.text.SimpleDateFormat("dd/MM/yyyy HH:mm").format(review.getCreatedAt()) %></small>
                                        </td>
                                        <td class="text-center">
                                            <button class="btn btn-sm btn-outline-danger delete-review-btn" 
                                                    data-review-id="<%= review.getId() %>"
                                                    title="Xóa đánh giá" 
                                                    data-bs-toggle="tooltip">
                                                <i class="bi bi-trash-fill"></i>
                                            </button>
                                        </td>
                                    </tr>
                                <% } %>
                            <% } else { %>
                                <tr>
                                    <td colspan="7" class="text-center text-muted py-4">
                                        <i class="bi bi-inbox fs-1 d-block mb-2"></i>
                                        Chưa có đánh giá nào trong hệ thống
                                    </td>
                                </tr>
                            <% } %>
                        </tbody>
                    </table>
                </div>
            </div>
        </div>
    </div>
    
    <!-- Section Quản lý Chat -->
    <div id="chat" class="content-section">
        <div class="card border-0 shadow-sm">
            <div class="card-header bg-white py-3">
                <div class="d-flex justify-content-between align-items-center">
                    <h4 class="mb-0">💬 Quản lý Chat Hỗ trợ</h4>
                    <div class="search-container">
                        <div class="input-group" style="max-width: 300px;">
                            <span class="input-group-text bg-white border-end-0">
                                <i class="bi bi-search text-muted"></i>
                            </span>
                            <input type="text" id="chatSearchInput" class="form-control border-start-0" 
                                   placeholder="Tìm kiếm chat..." 
                                   style="border-left: none;">
                        </div>
                    </div>
                </div>
            </div>
            <div class="card-body">
                <ul class="nav nav-tabs" id="chatTab">
                    <li class="nav-item"><a class="nav-link active" href="#chat-rooms" data-bs-toggle="tab">Phòng chat</a></li>
                    <li class="nav-item"><a class="nav-link" href="#chat-sessions" data-bs-toggle="tab">Phiên chat</a></li>
                    <li class="nav-item"><a class="nav-link" href="#chat-notifications" data-bs-toggle="tab">Thông báo</a></li>
                    <li class="nav-item" id="settingsTab" style="display:none"><a class="nav-link" href="#chat-settings" data-bs-toggle="tab">Cài đặt</a></li>
                </ul>
                <div class="tab-content mt-3">
                    <div id="chat-rooms" class="tab-pane fade show active">
                        <!-- Giữ nguyên phần quản lý phòng chat cũ ở đây -->
                        <% if (chatRooms != null && !chatRooms.isEmpty()) { %>
                        <div class="row">
                            <!-- Danh sách chat rooms -->
                            <div class="col-md-4">
                                <div class="card border-0 shadow-sm">
                                    <div class="card-header bg-light">
                                        <h6 class="mb-0">Danh sách Chat Rooms</h6>
                                    </div>
                                    <div class="card-body p-0">
                                        <div class="list-group list-group-flush" id="chatRoomsList">
                                            <% for (ChatRoom room : chatRooms) { %>
                                                <div class="list-group-item list-group-item-action chat-room-item" 
                                                     data-room-id="<%= room.getId() %>" 
                                                     style="cursor: pointer;">
                                                    <div class="d-flex justify-content-between align-items-start">
                                                        <div class="flex-grow-1">
                                                            <h6 class="mb-1">
                                                                <%= (room.getUserName() != null && !room.getUserName().isEmpty()) ? room.getUserName() : ("User #" + room.getUserId()) %>
                                                            </h6>
                                                            <small class="text-muted">
                                                                <%= room.getLastMessage() != null ? room.getLastMessage() : "Chưa có tin nhắn" %>
                                                            </small>
                                                            <br>
                                                            <small class="text-muted">
                                                                <%= room.getCreatedAt() != null ? new java.text.SimpleDateFormat("dd/MM/yyyy HH:mm").format(room.getCreatedAt()) : "" %>
                                                            </small>
                                                        </div>
                                                        <div class="ms-2 d-flex flex-column align-items-end">
                                                            <span class="badge bg-<%= "active".equals(room.getStatus()) ? "success" : ("waiting".equals(room.getStatus()) ? "warning" : "secondary") %>">
                                                                <%= room.getStatus() %>
                                                            </span>
                                                            <% if (room.getUnreadCount() > 0) { %>
                                                                <span class="badge bg-danger ms-1"><%= room.getUnreadCount() %></span>
                                                            <% } %>
                                                            <% if (room.getEmployeeId() == null) { %>
                                                                <button class="btn btn-sm btn-primary mt-2 assign-chat-btn" data-room-id="<%= room.getId() %>">Nhận chat</button>
                                                            <% } %>
                                                        </div>
                                                    </div>
                                                </div>
                                            <% } %>
                                        </div>
                                    </div>
                                </div>
                            </div>
                            <!-- Chat area -->
                            <div class="col-md-8">
                                <div class="card border-0 shadow-sm">
                                    <div class="card-header bg-light d-flex justify-content-between align-items-center">
                                        <h6 class="mb-0" id="chatHeader">Chọn một chat room để bắt đầu</h6>
                                        <div>
                                            <button class="btn btn-sm btn-outline-danger" id="closeChatBtn" style="display: none;" onclick="closeChatRoom()">
                                                <i class="bi bi-x-circle"></i> Đóng chat
                                            </button>
                                        </div>
                                    </div>
                                    <div class="card-body p-0">
                                        <!-- Welcome message -->
                                        <div id="chatWelcome" class="text-center py-5">
                                            <i class="bi bi-chat-dots fs-1 text-muted"></i>
                                            <h5 class="mt-3 text-muted">Chọn một cuộc trò chuyện</h5>
                                            <p class="text-muted">Chọn một chat room từ danh sách bên trái để bắt đầu trò chuyện</p>
                                        </div>
                                        <!-- Chat messages area -->
                                        <div id="chatMessages" class="d-none" style="height: 400px; overflow-y: auto; padding: 15px; background-color: #f8f9fa;"></div>
                                        <!-- Chat input area -->
                                        <div id="chatInputArea" class="d-none p-3 border-top">
                                            <div class="d-flex gap-2">
                                                <input type="text" class="form-control" id="messageInput" placeholder="Nhập tin nhắn...">
                                                <button class="btn btn-primary" id="sendMessageBtn">
                                                    <i class="bi bi-send"></i>
                                                </button>
                                            </div>
                                        </div>
                                    </div>
                                </div>
                            </div>
                        </div>
                        <% } else { %>
                        <div class="text-center py-5">
                            <i class="bi bi-chat-dots fs-1 text-muted"></i>
                            <h5 class="mt-3 text-muted">Chưa có chat rooms nào</h5>
                            <p class="text-muted">Bạn chưa được phân công chat rooms nào hoặc chưa có người dùng nào bắt đầu chat</p>
                        </div>
                        <% } %>
                    </div>
                    <div id="chat-sessions" class="tab-pane fade">
                        <div id="sessionsContent">Đang tải...</div>
                    </div>
                    <div id="chat-notifications" class="tab-pane fade">
                        <div id="notificationsContent">Đang tải...</div>
                    </div>
                    <div id="chat-settings" class="tab-pane fade">
                        <div id="settingsContent">Đang tải...</div>
                    </div>
                </div>
            </div>
        </div>
    </div>
    
    <!-- Section Quản lý Lịch sử Chat AI -->
    <div id="chat-history" class="content-section">
        <div class="card border-0 shadow-sm">
            <div class="card-header bg-white py-3">
                <h4 class="mb-0">🤖 Lịch sử Chat AI</h4>
            </div>
            <div class="card-body">
                <div class="row mb-3">
                    <div class="col-md-6">
                        <h6>Thống kê</h6>
                        <div class="row">
                            <div class="col-6">
                                <div class="card bg-primary text-white">
                                    <div class="card-body text-center">
                                        <h5 id="totalChats">-</h5>
                                        <small>Tổng cuộc hội thoại</small>
                                    </div>
                                </div>
                            </div>
                            <div class="col-6">
                                <div class="card bg-success text-white">
                                    <div class="card-body text-center">
                                        <h5 id="todayChats">-</h5>
                                        <small>Hôm nay</small>
                                    </div>
                                </div>
                            </div>
                        </div>
                    </div>
                    <div class="col-md-6">
                        <h6>Quản lý</h6>
                        <button class="btn btn-danger btn-sm" onclick="clearOldHistory()">
                            <i class="bi bi-trash"></i> Xóa lịch sử cũ (>30 ngày)
                        </button>
                        <button class="btn btn-info btn-sm ms-2" onclick="refreshHistory()">
                            <i class="bi bi-arrow-clockwise"></i> Làm mới
                        </button>
                    </div>
                </div>
                
                <div id="chatHistoryContent">
                    <div class="text-center py-4">
                        <div class="spinner-border text-primary" role="status">
                            <span class="visually-hidden">Đang tải...</span>
                        </div>
                        <p class="mt-2">Đang tải lịch sử chat...</p>
                    </div>
                </div>
            </div>
        </div>
    </div>
</div>

<div class="modal fade" id="updateStatusModal" tabindex="-1" aria-hidden="true">
  <div class="modal-dialog">
    <div class="modal-content">
      <form action="UpdateOrderServlet" method="post" onsubmit="return confirmUpdateOrderStatus();">
        <div class="modal-header">
          <h5 class="modal-title">Cập nhật Trạng thái Đơn hàng</h5>
          <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
        </div>
        <div class="modal-body">
          <input type="hidden" name="orderId" id="update_orderId">
          <input type="hidden" name="section" id="update_section" value="orders">
          <div class="mb-3">
            <label for="update_orderStatus" class="form-label fw-bold">Trạng thái đơn hàng</label>
            <select name="orderStatus" id="update_orderStatus" class="form-select" required>
                <option value="" disabled>-- Chọn trạng thái --</option>
                <option value="pending">⏳ Đang xử lý</option>
                <option value="completed">✅ Đã hoàn thành</option>
                <option value="cancelled">❌ Đã hủy</option>
            </select>
          </div>
          <div class="mb-3">
            <label for="update_paymentStatus" class="form-label fw-bold">Trạng thái thanh toán</label>
            <select name="paymentStatus" id="update_paymentStatus" class="form-select" required>
                <option value="" disabled>-- Chọn trạng thái --</option>
                <option value="pending">⏳ Chờ thanh toán</option>
                <option value="completed">💵 Đã thanh toán</option>
                <option value="failed">❌ Thanh toán thất bại</option>
            </select>
          </div>
          <div class="mb-3">
            <label for="update_shipmentStatus" class="form-label fw-bold">Trạng thái giao hàng</label>
            <select name="shipmentStatus" id="update_shipmentStatus" class="form-select" required>
                <option value="" disabled>-- Chọn trạng thái --</option>
                <option value="pending">⏳ Chờ giao hàng</option>
                <option value="shipped">🚚 Đã gửi</option>
                <option value="delivered">✅ Đã giao</option>
                <option value="failed">❌ Giao hàng thất bại</option>
            </select>
          </div>
          <div class="mb-3" id="cancelNoteDiv" style="display:none;">
            <label for="cancelNote" class="form-label text-danger fw-bold">Lý do hủy đơn (bắt buộc):</label>
            <textarea name="cancelNote" id="cancelNote" class="form-control" rows="2" placeholder="Nhập lý do hủy đơn..."></textarea>
          </div>
        </div>
        <div class="modal-footer">
          <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Đóng</button>
          <button type="submit" class="btn btn-primary">Lưu thay đổi</button>
        </div>
      </form>
    </div>
  </div>
</div>
<script>
  document.addEventListener('DOMContentLoaded', function() {
    const statusSelect = document.getElementById('update_orderStatus');
    const cancelNoteDiv = document.getElementById('cancelNoteDiv');
    if (statusSelect) {
      statusSelect.addEventListener('change', function() {
        if (this.value === 'cancelled') {
          if (cancelNoteDiv) cancelNoteDiv.style.display = '';
        } else {
          if (cancelNoteDiv) cancelNoteDiv.style.display = 'none';
        }
      });
    }
  });
  function confirmUpdateOrderStatus() {
    const status = document.getElementById('update_orderStatus');
    if (status) {
      const statusValue = status.value;
      if (statusValue === 'cancelled') {
        const note = document.getElementById('cancelNote');
        if (note) {
          const noteValue = note.value.trim();
          if (!noteValue) {
            alert('Vui lòng nhập lý do hủy đơn!');
            note.focus();
            return false;
          }
        }
        return confirm('Bạn chắc chắn muốn hủy đơn hàng này?');
      }
    }
    return true;
  }
  document.addEventListener('DOMContentLoaded', function() {
    const updateStatusModal = document.getElementById('updateStatusModal');
    if (updateStatusModal) {
      updateStatusModal.addEventListener('show.bs.modal', function(event) {
        const button = event.relatedTarget;
        const orderId = button.getAttribute('data-order-id');
        const orderStatus = button.getAttribute('data-order-status');
        const paymentStatus = button.getAttribute('data-payment-status');
        const shipmentStatus = button.getAttribute('data-shipment-status');
        var orderIdInput = document.getElementById('update_orderId');
        var orderStatusSelect = document.getElementById('update_orderStatus');
        var paymentStatusSelect = document.getElementById('update_paymentStatus');
        var shipmentStatusSelect = document.getElementById('update_shipmentStatus');
        if (orderIdInput) orderIdInput.value = orderId;
        if (orderStatusSelect && orderStatus) orderStatusSelect.value = orderStatus;
        if (paymentStatusSelect && paymentStatus) paymentStatusSelect.value = paymentStatus;
        if (shipmentStatusSelect && shipmentStatus) shipmentStatusSelect.value = shipmentStatus;
        var sectionInput = document.getElementById('update_section');
        if (sectionInput) sectionInput.value = (window.location.hash ? window.location.hash.replace('#','') : 'orders');
      });
    }
  });
</script>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
<script>
    document.addEventListener("DOMContentLoaded", function () {
        // Hàm hiển thị section dựa trên URL fragment
        function showSection(id) {
            document.querySelectorAll('.content-section').forEach(s => s.classList.remove('active'));
            const section = document.getElementById(id);
            if (section) {
                section.classList.add('active');
            } else {
                document.getElementById('home').classList.add('active'); // Mặc định
            }
            // Cập nhật trạng thái active cho sidebar
            document.querySelectorAll('#sidebar-nav .nav-link').forEach(link => {
                link.classList.remove('active');
                if (link.getAttribute('href') === '#' + id) {
                    link.classList.add('active');
                }
            });
        }

        // Hàm xử lý điều hướng chính
        function handleNavigation() {
            const hash = window.location.hash;
            const urlParams = new URLSearchParams(window.location.search);
            if (urlParams.has('editId')) {
                showSection('news');
            } else if (hash) {
                showSection(hash.substring(1));
            } else {
                showSection('home');
            }
        }

        // Lắng nghe sự kiện click trên sidebar để thay đổi hash
        document.querySelectorAll('#sidebar-nav .nav-link').forEach(link => {
            link.addEventListener('click', function (e) {
                e.preventDefault();
                const sectionId = this.getAttribute('href');
                // Chỉ thay đổi hash, sự kiện 'hashchange' sẽ xử lý việc hiển thị
                if(window.location.hash !== sectionId) {
                    window.location.hash = sectionId;
                } else {
                    // Nếu hash không đổi, vẫn gọi showSection để đảm bảo active đúng
                    showSection(sectionId.substring(1));
                }
            });
        });

        // Xử lý khi hash thay đổi (do click, back/forward, hoặc gõ trực tiếp)
        window.addEventListener('hashchange', handleNavigation);
        
        // Xử lý khi tải trang lần đầu
        handleNavigation();
        
        // Khởi tạo CKEditor cho textarea duy nhất
        if (document.getElementById('news-editor')) CKEDITOR.replace('news-editor');

        // Preview ảnh khi nhập link
        var imgInput = document.getElementById('newsImageInput');
        var imgPreview = document.getElementById('newsImagePreview');
        if (imgInput && imgPreview) {
            imgInput.addEventListener('input', function() {
                var url = this.value;
                if (url) {
                    imgPreview.src = url;
                    imgPreview.style.display = 'block';
                } else {
                    imgPreview.style.display = 'none';
                }
            });
        }
        // Khởi tạo tooltip cho nút
        var tooltipTriggerList = [].slice.call(document.querySelectorAll('[data-bs-toggle="tooltip"]'));
        tooltipTriggerList.forEach(function (tooltipTriggerEl) {
            new bootstrap.Tooltip(tooltipTriggerEl);
        });
        
        // Event listeners for delete review buttons
        document.querySelectorAll('.delete-review-btn').forEach(function(btn) {
            btn.addEventListener('click', function() {
                const reviewId = this.getAttribute('data-review-id');
                deleteReview(reviewId);
            });
        });
        
        // Event listeners for chat room selection
        document.querySelectorAll('.chat-room-item').forEach(function(item) {
            item.addEventListener('click', function() {
                const roomId = this.getAttribute('data-room-id');
                selectChatRoom(roomId);
            });
        });
        
        // Event listeners for assign chat buttons
        document.querySelectorAll('.assign-chat-btn').forEach(function(btn) {
            btn.addEventListener('click', function(e) {
                e.stopPropagation();
                const roomId = this.getAttribute('data-room-id');
                assignChatRoom(roomId);
            });
        });
    });

    // JS để truyền dữ liệu vào Modal cập nhật đơn hàng
    function showUpdateStatusModal(orderId, currentStatus, currentShipmentStatus) {
        var orderIdInput = document.getElementById('update_orderId');
        if (orderIdInput) orderIdInput.value = orderId;
        var paymentStatusSelect = document.getElementById('update_paymentStatus');
        if (paymentStatusSelect && currentStatus) paymentStatusSelect.value = currentStatus;
        var shipmentStatusSelect = document.getElementById('update_shipmentStatus');
        if (shipmentStatusSelect && currentShipmentStatus) shipmentStatusSelect.value = currentShipmentStatus;
    }

    // Handle modal data from data attributes
    document.addEventListener('DOMContentLoaded', function() {
        const updateStatusModal = document.getElementById('updateStatusModal');
        if (updateStatusModal) {
            updateStatusModal.addEventListener('show.bs.modal', function(event) {
                const button = event.relatedTarget;
                const orderId = button.getAttribute('data-order-id');
                const status = button.getAttribute('data-status');
                const shipmentStatus = button.getAttribute('data-shipment-status');
                
                var orderIdInput = document.getElementById('update_orderId');
                if (orderIdInput) orderIdInput.value = orderId;
                var paymentStatusSelect = document.getElementById('update_paymentStatus');
                if (paymentStatusSelect && status) paymentStatusSelect.value = status;
                var shipmentStatusSelect = document.getElementById('update_shipmentStatus');
                if (shipmentStatusSelect && shipmentStatus) shipmentStatusSelect.value = shipmentStatus;
            });
        }
    });

    // Responsive sidebar toggle
    document.addEventListener('DOMContentLoaded', function() {
        var sidebar = document.getElementById('sidebarMenu');
        var toggleBtn = document.getElementById('sidebarToggle');
        function openSidebar() { if (sidebar) sidebar.classList.add('open'); }
        function closeSidebar() { if (sidebar) sidebar.classList.remove('open'); }
        if (toggleBtn) {
          toggleBtn.addEventListener('click', function(e) {
            e.stopPropagation();
            if (sidebar && sidebar.classList.contains('open')) closeSidebar();
            else openSidebar();
          });
        }
        // Đóng sidebar khi click ngoài
        document.addEventListener('click', function(e) {
            if (window.innerWidth <= 991 && sidebar && sidebar.classList.contains('open')) {
                if (!sidebar.contains(e.target) && e.target !== toggleBtn) closeSidebar();
            }
        });
        // Đóng sidebar khi chọn menu
        document.querySelectorAll('#sidebar-nav .nav-link').forEach(function(link) {
            link.addEventListener('click', function() {
                if (window.innerWidth <= 991) closeSidebar();
            });
        });
    });
    
    // JS để xóa đánh giá
    function deleteReview(reviewId) {
        if (confirm('Bạn có chắc muốn xóa đánh giá này? Hành động này không thể hoàn tác.')) {
            const formData = new FormData();
            formData.append('action', 'delete');
            formData.append('reviewId', reviewId);
            
            fetch('AdminReviewServlet', {
                method: 'POST',
                body: formData
            })
            .then(response => response.json())
            .then(data => {
                if (data.success) {
                    alert('Đánh giá đã được xóa thành công!');
                    location.reload();
                } else {
                    alert('Lỗi: ' + data.message);
                }
            })
            .catch(error => {
                console.error('Error:', error);
                alert('Có lỗi xảy ra khi xóa đánh giá');
            });
        }
    }
    
    // Chat Management Functions
    let currentChatRoomId = null;
    let chatPollingInterval = null;
    let loadedMessageIds = new Set(); // Track loaded message IDs
    
    // Select chat room
    function selectChatRoom(roomId) {
        console.log('Selecting chat room:', roomId);
        currentChatRoomId = roomId;
        
        // Clear loaded message IDs for new room
        loadedMessageIds.clear();
        
        // Update UI
        document.querySelectorAll('.chat-room-item').forEach(item => {
            item.classList.remove('active');
        });
        document.querySelector('[data-room-id="' + roomId + '"]').classList.add('active');
        
        // Show chat area
        document.getElementById('chatWelcome').classList.add('d-none');
        document.getElementById('chatMessages').classList.remove('d-none');
        document.getElementById('chatInputArea').classList.remove('d-none');
        document.getElementById('closeChatBtn').style.display = 'block';
        
        // Update header
        const roomElement = document.querySelector('[data-room-id="' + roomId + '"]');
        let userName = '';
        if (roomElement && roomElement.querySelector('h6')) {
            userName = roomElement.querySelector('h6').textContent || '';
        }
        document.getElementById('chatHeader').textContent = 'Chat với ' + userName;
        
        // Load messages
        loadChatMessages(roomId);
        
        // Start polling
        startChatPolling();
        
        // Mark as read
        markChatAsRead(roomId);
    }
    
    // Load chat messages
    function loadChatMessages(roomId) {
        console.log('Loading messages for room:', roomId);
        fetch(window.contextPath + '/admin-chat/messages?chatRoomId=' + roomId, {
            credentials: 'same-origin'
        })
        .then(response => {
            console.log('Messages response status:', response.status);
            if (!response.ok) {
                throw new Error('HTTP ' + response.status);
            }
            return response.json();
        })
        .then(messages => {
            console.log('CALL renderMessages from fetch, typeof:', typeof messages, 'isArray:', Array.isArray(messages), 'value:', messages);
            renderMessages(messages);
        })
        .catch(error => {
            console.error('Error loading messages:', error);
            alert('Lỗi tải tin nhắn: ' + error.message);
        });
    }
    
    // Render chat messages
    function renderMessages(messages) {
        if (!Array.isArray(messages)) return;
        let currentUserId = window.employeeId;
        let html = '';
        if (messages.length === 0) {
            html = '<div class="text-muted text-center py-4">Chưa có tin nhắn nào.</div>';
            document.getElementById('chatMessages').innerHTML = html;
            return;
        }
        messages.forEach((m, idx) => {
            console.log('DEBUG message', idx, m);
            console.log('DEBUG senderName:', m.senderName, typeof m.senderName);
            console.log('DEBUG content:', m.content, typeof m.content);
            console.log('DEBUG createdAt:', m.createdAt, typeof m.createdAt);
            console.log('DEBUG senderId:', m.senderId, typeof m.senderId);
            console.log('DEBUG currentUserId:', currentUserId, typeof currentUserId);
            console.log('DEBUG window.employeeId:', window.employeeId, typeof window.employeeId);
            
            let displaySenderName = (typeof m.senderName === 'string') ? m.senderName : '';
            let displayContent = (typeof m.content === 'string' && m.content.trim() !== '') ? m.content : '[Không có nội dung]';
            let displayCreatedAt = (typeof m.createdAt === 'string') ? m.createdAt : '';
            
            // So sánh senderId với employeeId để xác định tin nhắn của ai
            const isUser = String(m.senderId) === String(window.employeeId);
            console.log('DEBUG isUser:', isUser, 'senderId:', m.senderId, 'employeeId:', window.employeeId);
            
            const className = 'message ' + (isUser ? 'user' : 'employee');
            const msgHtml = '<div class="' + className + '">' +
                '<div class="message-sender"><b>' + displaySenderName + '</b></div>' +
                '<div class="message-bubble">' + displayContent + '</div>' +
                '<div class="message-time">' + displayCreatedAt + '</div>' +
                '</div>';
            console.log('DEBUG msgHtml:', msgHtml);
            console.log('DEBUG displayContent:', displayContent);
            html += msgHtml;
        });
        console.log('DEBUG Final HTML:', html);
        document.getElementById('chatMessages').innerHTML = html;
    }
    
    // Send message
    function sendMessage() {
        const input = document.getElementById('messageInput');
        const content = input.value.trim();
        
        if (!content || !currentChatRoomId) return;
        
        console.log('Sending message to room:', currentChatRoomId, 'Content:', content);
        
        // Disable input while sending
        input.disabled = true;
        const sendBtn = document.getElementById('sendMessageBtn');
        if (sendBtn) sendBtn.disabled = true;
        
        fetch(window.contextPath + '/admin-chat/send', {
            method: 'POST',
            headers: {
                'Content-Type': 'application/x-www-form-urlencoded',
            },
            body: 'chatRoomId=' + currentChatRoomId + '&content=' + encodeURIComponent(content),
            credentials: 'same-origin'
        })
        .then(response => {
            console.log('Send message response status:', response.status);
            if (!response.ok) {
                throw new Error('HTTP ' + response.status);
            }
            return response.json();
        })
        .then(message => {
            console.log('Message sent successfully:', message);
            addMessageToChat(message);
            if (input) input.value = '';
            input.focus(); // Focus back to input
        })
        .catch(error => {
            console.error('Error sending message:', error);
            alert('Không thể gửi tin nhắn: ' + error.message);
        })
        .finally(() => {
            // Re-enable input
            input.disabled = false;
            if (sendBtn) sendBtn.disabled = false;
        });
    }
    
    // Add message to chat
    function addMessageToChat(message) {
        console.log('addMessageToChat called with:', message);
        if (loadedMessageIds.has(message.id)) {
            console.log('Message already loaded, skipping:', message.id);
            return; // Message already loaded
        }
        
        const messagesContainer = document.getElementById('chatMessages');
        const isUser = String(message.senderId) === String(window.employeeId);
        
        // Xử lý dữ liệu tin nhắn an toàn
        let displaySenderName = (typeof message.senderName === 'string' && message.senderName.trim() !== '') ? message.senderName : (isUser ? 'Bạn' : 'Nhân viên');
        let displayContent = (typeof message.content === 'string' && message.content.trim() !== '') ? message.content : '[Không có nội dung]';
        let displayCreatedAt = (typeof message.createdAt === 'string' && message.createdAt.trim() !== '') ? message.createdAt : '';
        
        console.log('DEBUG addMessageToChat - displaySenderName:', displaySenderName);
        console.log('DEBUG addMessageToChat - displayContent:', displayContent);
        console.log('DEBUG addMessageToChat - displayCreatedAt:', displayCreatedAt);
        
        const html = '<div class="message ' + (isUser ? 'user' : 'employee') + '">' +
            '<div class="message-sender"><b>' + displaySenderName + '</b></div>' +
            '<div class="message-bubble">' + displayContent + '</div>' +
            '<div class="message-time">' + displayCreatedAt + '</div>' +
            '</div>';
        console.log('addMessageToChat HTML:', html);
        messagesContainer.insertAdjacentHTML('beforeend', html);
        loadedMessageIds.add(message.id);
        scrollToBottom();
    }
    
    // Mark chat as read
    function markChatAsRead(roomId) {
        fetch(window.contextPath + '/admin-chat/read', {
            method: 'POST',
            headers: {
                'Content-Type': 'application/x-www-form-urlencoded',
            },
            body: 'chatRoomId=' + roomId,
            credentials: 'same-origin'
        })
        .catch(error => {
            console.error('Error marking as read:', error);
        });
    }
    
    // Close chat room
    function closeChatRoom() {
        if (!currentChatRoomId) return;
        
        if (!confirm('Bạn có chắc muốn đóng cuộc trò chuyện này?')) return;
        
        fetch(window.contextPath + '/admin-chat/close?chatRoomId=' + currentChatRoomId, {
            credentials: 'same-origin'
        })
        .then(response => {
            if (response.ok) {
                // Remove from list
                document.querySelector('[data-room-id="' + currentChatRoomId + '"]').remove();
                
                // Reset chat area
                resetChatArea();
                
                // Reload page to refresh list
                location.reload();
            }
        })
        .catch(error => {
            console.error('Error closing chat:', error);
            alert('Không thể đóng chat. Vui lòng thử lại.');
        });
    }
    
    // Reset chat area
    function resetChatArea() {
        currentChatRoomId = null;
        document.getElementById('chatWelcome').classList.remove('d-none');
        document.getElementById('chatMessages').classList.add('d-none');
        document.getElementById('chatInputArea').classList.add('d-none');
        document.getElementById('closeChatBtn').style.display = 'none';
        document.getElementById('chatHeader').textContent = 'Chọn một chat room để bắt đầu';
        stopChatPolling();
    }
    
    // Start chat polling
    function startChatPolling() {
        stopChatPolling();
        chatPollingInterval = setInterval(() => {
            if (currentChatRoomId) {
                checkNewChatMessages();
            }
        }, 5000); // Tăng lên 5 giây để giảm spam
    }
    
    // Stop chat polling
    function stopChatPolling() {
        if (chatPollingInterval) {
            clearInterval(chatPollingInterval);
            chatPollingInterval = null;
        }
    }
    
    // Check for new messages
    function checkNewChatMessages() {
        if (!currentChatRoomId) return;
        
        fetch(window.contextPath + '/admin-chat/messages?chatRoomId=' + currentChatRoomId, {
            credentials: 'same-origin'
        })
        .then(response => response.json())
        .then(messages => {
            // Use loadedMessageIds instead of DOM elements for better performance
            const newMessages = messages.filter(msg => !loadedMessageIds.has(msg.id));
            
            if (newMessages.length > 0) {
                console.log('Found new messages:', newMessages);
                newMessages.forEach(message => {
                    console.log('Adding new message:', message);
                    addMessageToChat(message);
                });
            } else {
                console.log('No new messages found');
            }
        })
        .catch(error => {
            console.error('Error checking new messages:', error);
        });
    }
    
    // Scroll to bottom
    function scrollToBottom() {
        const messagesContainer = document.getElementById('chatMessages');
        messagesContainer.scrollTop = messagesContainer.scrollHeight;
    }
    
    // Escape HTML
    function escapeHtml(text) {
        const div = document.createElement('div');
        div.textContent = text;
        return div.innerHTML;
    }
    
    // Event listeners for chat
    document.addEventListener('DOMContentLoaded', function() {
        // Send message on Enter key
        const messageInput = document.getElementById('messageInput');
        if (messageInput) {
            messageInput.addEventListener('keypress', function(e) {
                if (e.key === 'Enter') {
                    sendMessage();
                }
            });
        }
        
        // Send message button
        const sendButton = document.getElementById('sendMessageBtn');
        if (sendButton) {
            sendButton.addEventListener('click', sendMessage);
        }
    });

    function assignChatRoom(chatRoomId) {
        // Debug: kiểm tra session
        console.log('Assigning chat room:', chatRoomId);
        console.log('Session userId:', '<%= session.getAttribute("userId") %>');
        console.log('Session username:', '<%= session.getAttribute("username") %>');
        console.log('Session role:', '<%= session.getAttribute("role") %>');
        console.log('Session currentUser:', '<%= session.getAttribute("currentUser") != null ? "EXISTS" : "NULL" %>');
        
        fetch(window.contextPath + '/chat-assign', {
            method: 'POST',
            headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
            body: 'chatRoomId=' + chatRoomId,
            credentials: 'same-origin'
        })
        .then(response => {
            console.log('Response status:', response.status);
            if (!response.ok) {
                throw new Error('HTTP ' + response.status);
            }
            return response.json();
        })
        .then(data => {
            console.log('Response data:', data);
            if (data.success) {
                alert('Nhận chat thành công!');
                location.reload();
            } else {
                alert('Không thể nhận chat: ' + (data.message || 'Lỗi không xác định'));
            }
        })
        .catch(error => {
            console.error('Error:', error);
            alert('Lỗi: ' + error.message);
        });
    }
    
    // Tích hợp tab quản lý chat mới
    document.addEventListener('DOMContentLoaded', function() {
        // Hiển thị tab settings nếu là admin/leader
        if (window.userRole === 'admin' || window.userRole === 'leader') {
            document.getElementById('settingsTab').style.display = '';
        }
        // Khi chuyển tab, load dữ liệu tương ứng
        document.querySelectorAll('#chatTab a').forEach(tab => {
            tab.addEventListener('shown.bs.tab', function(e) {
                loadTabData(this.getAttribute('href'));
            });
        });
        // Load dữ liệu tab đầu tiên
        loadTabData('#chat-rooms');
        
        // Load chat history khi chuyển tab
        if (window.location.hash === '#chat-history') {
            loadChatHistory();
        }
    });
    function loadTabData(tabId) {
        if (window.employeeId === null || typeof window.employeeId === 'undefined' || isNaN(window.employeeId)) {
            // Không gọi API nếu employeeId không hợp lệ
            if(tabId === '#chat-sessions') document.getElementById('sessionsContent').innerHTML = 'Không có dữ liệu nhân viên.';
            if(tabId === '#chat-notifications') document.getElementById('notificationsContent').innerHTML = 'Không có dữ liệu nhân viên.';
            return;
        }
        if (tabId === '#chat-sessions') {
            fetch(window.contextPath + '/chat/session?userId=' + window.employeeId)
                .then(res => res.json())
                .then(data => renderSessions(data));
        } else if (tabId === '#chat-notifications') {
            console.log('Gọi API notification với userId:', window.employeeId);
            fetch(window.contextPath + '/chat/notification?userId=' + window.employeeId)
                .then(res => res.json())
                .then(data => {
                    console.log('Notification API response:', data);
                    renderNotifications(data);
                });
        } else if (tabId === '#chat-settings') {
            fetch(window.contextPath + '/chat/settings')
                .then(res => res.json())
                .then(data => renderSettings(data));
        }
    }
    function renderSessions(sessions) {
        let html = '<ul class="list-group">';
        sessions.forEach(s => {
            html += `<li class="list-group-item">Phòng #${s.chatRoomId} - Trạng thái: ${s.status}</li>`;
        });
        html += '</ul>';
        document.getElementById('sessionsContent').innerHTML = html;
    }
    function renderNotifications(notifications) {
        let html = '';
        if (!notifications || notifications.length === 0) {
            html = '<div class="text-muted text-center py-4">Không có thông báo nào.</div>';
        } else {
            html = '<ul class="list-group">';
            notifications.forEach(n => {
                html += `<li class="list-group-item">
                <div><b>Loại:</b> ${n.notificationType}</div>
                <div><b>Phòng chat:</b> #${n.chatRoomId}</div>
                <div><b>Thời gian:</b> ${n.createdAt}</div>
            </li>`;
            });
            html += '</ul>';
        }
        document.getElementById('notificationsContent').innerHTML = html;
    }
    function renderSettings(settings) {
        let html = '<ul class="list-group">';
        settings.forEach(s => {
            html += `<li class="list-group-item">${s.settingKey}: ${s.settingValue}</li>`;
        });
        html += '</ul>';
        document.getElementById('settingsContent').innerHTML = html;
    }
    
    // Chat History Management Functions
    function loadChatHistory() {
        fetch(window.contextPath + '/ChatHistoryServlet?action=list')
            .then(response => response.json())
            .then(data => {
                if (data.success) {
                    renderChatHistory(data.data);
                    document.getElementById('totalChats').textContent = data.total;
                } else {
                    document.getElementById('chatHistoryContent').innerHTML = 
                        '<div class="text-center text-muted py-4">Lỗi tải dữ liệu</div>';
                }
            })
            .catch(error => {
                console.error('Error loading chat history:', error);
                document.getElementById('chatHistoryContent').innerHTML = 
                    '<div class="text-center text-muted py-4">Lỗi kết nối</div>';
            });
    }
    
    function renderChatHistory(historyList) {
        if (!historyList || historyList.length === 0) {
            document.getElementById('chatHistoryContent').innerHTML = 
                '<div class="text-center text-muted py-4">Chưa có lịch sử chat nào</div>';
            return;
        }
        
        let html = '';
        historyList.forEach(history => {
            const sessionId = history.sessionId || 'N/A';
            const userName = history.userName || 'User #' + history.userId;
            const createdAt = history.createdAt || '';
            
            html += `
                <div class="chat-history-item mb-3 p-3 border rounded">
                    <div class="d-flex justify-content-between align-items-start mb-2">
                        <small class="text-muted">
                            <strong>Session:</strong> ${sessionId} | 
                            <strong>Room:</strong> #${history.chatRoomId} | 
                            <strong>User:</strong> ${userName}
                        </small>
                        <small class="text-muted">${createdAt}</small>
                    </div>
                    <div class="user-message mb-2 p-2 bg-light rounded">
                        <strong><i class="bi bi-person"></i> Khách hàng:</strong><br>
                        ${history.userMessage || ''}
                    </div>
                    <div class="ai-response p-2 bg-primary text-white rounded">
                        <strong><i class="bi bi-robot"></i> AI Tư vấn:</strong><br>
                        ${history.aiResponse || ''}
                    </div>
                </div>
            `;
        });
        document.getElementById('chatHistoryContent').innerHTML = html;
    }
    
    function clearOldHistory() {
        if (confirm('Bạn có chắc muốn xóa lịch sử chat cũ hơn 30 ngày? Hành động này không thể hoàn tác.')) {
            fetch(window.contextPath + '/ChatHistoryServlet', {
                method: 'POST',
                headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
                body: 'action=clearOld&days=30'
            })
            .then(response => response.json())
            .then(data => {
                if (data.success) {
                    alert('Đã xóa ' + data.deletedCount + ' bản ghi cũ');
                    loadChatHistory();
                } else {
                    alert('Lỗi: ' + data.message);
                }
            })
            .catch(error => {
                console.error('Error:', error);
                alert('Có lỗi xảy ra khi xóa lịch sử');
            });
        }
    }
    
    function refreshHistory() {
        loadChatHistory();
    }
    
    // Mobile menu functionality
    document.addEventListener('DOMContentLoaded', function() {
        const mobileMenuToggle = document.getElementById('mobileMenuToggle');
        const sidebar = document.querySelector('.sidebar');
        const sidebarOverlay = document.getElementById('sidebarOverlay');
        const header = document.querySelector('.main-header');
        
        // Header scroll effect
        window.addEventListener('scroll', function() {
            if (window.scrollY > 10) {
                header.classList.add('scrolled');
            } else {
                header.classList.remove('scrolled');
            }
        });
        
        // Toggle mobile menu
        mobileMenuToggle.addEventListener('click', function() {
            sidebar.classList.toggle('show');
            sidebarOverlay.classList.toggle('show');
            document.body.style.overflow = sidebar.classList.contains('show') ? 'hidden' : '';
            
            // Add animation class for smooth transition
            if (sidebar.classList.contains('show')) {
                sidebar.style.transition = 'transform 0.3s ease-out';
            }
        });
        
        // Close mobile menu when clicking overlay
        sidebarOverlay.addEventListener('click', function() {
            sidebar.classList.remove('show');
            sidebarOverlay.classList.remove('show');
            document.body.style.overflow = '';
        });
        
        // Close mobile menu when clicking on sidebar links
        const sidebarLinks = sidebar.querySelectorAll('.nav-link');
        sidebarLinks.forEach(link => {
            link.addEventListener('click', function() {
                if (window.innerWidth <= 768) {
                    sidebar.classList.remove('show');
                    sidebarOverlay.classList.remove('show');
                    document.body.style.overflow = '';
                }
            });
        });
        
        // Handle window resize
        window.addEventListener('resize', function() {
            if (window.innerWidth > 768) {
                sidebar.classList.remove('show');
                sidebarOverlay.classList.remove('show');
                document.body.style.overflow = '';
            }
        });
        
        // Search functionality for orders
        const orderSearchInput = document.getElementById('orderSearchInput');
        if (orderSearchInput) {
            orderSearchInput.addEventListener('input', function() {
                const searchTerm = this.value.toLowerCase().trim();
                const orderRows = document.querySelectorAll('#orders tbody tr');
                
                orderRows.forEach(row => {
                    const orderId = row.querySelector('td[data-label="Mã Đơn"]')?.textContent.toLowerCase() || '';
                    const customerId = row.querySelector('td[data-label="Khách hàng ID"]')?.textContent.toLowerCase() || '';
                    const products = row.querySelector('td[data-label="Sản phẩm"]')?.textContent.toLowerCase() || '';
                    const total = row.querySelector('td[data-label="Tổng tiền"]')?.textContent.toLowerCase() || '';
                    const date = row.querySelector('td[data-label="Ngày đặt"]')?.textContent.toLowerCase() || '';
                    const status = row.querySelector('td[data-label="Trạng thái"]')?.textContent.toLowerCase() || '';
                    
                    const matches = orderId.includes(searchTerm) || 
                                   customerId.includes(searchTerm) || 
                                   products.includes(searchTerm) || 
                                   total.includes(searchTerm) || 
                                   date.includes(searchTerm) || 
                                   status.includes(searchTerm);
                    
                    if (matches) {
                        row.style.display = '';
                        row.classList.remove('d-none');
                    } else {
                        row.style.display = 'none';
                        row.classList.add('d-none');
                    }
                });
                
                // Show/hide "no results" message
                const visibleRows = document.querySelectorAll('#orders tbody tr:not(.d-none)');
                let noResultsMsg = document.getElementById('noResultsMessage');
                
                if (visibleRows.length === 0 && searchTerm !== '') {
                    if (!noResultsMsg) {
                        noResultsMsg = document.createElement('tr');
                        noResultsMsg.id = 'noResultsMessage';
                        noResultsMsg.innerHTML = `
                            <td colspan="7" class="text-center py-4 text-muted">
                                <i class="bi bi-search display-4"></i>
                                <p class="mt-2 mb-0">Không tìm thấy đơn hàng nào phù hợp với từ khóa: "<strong>${searchTerm}</strong>"</p>
                            </td>
                        `;
                        document.querySelector('#orders tbody').appendChild(noResultsMsg);
                    }
                } else if (noResultsMsg) {
                    noResultsMsg.remove();
                }
            });
            
            // Clear search when input is cleared
            orderSearchInput.addEventListener('keyup', function(e) {
                if (e.key === 'Escape') {
                    this.value = '';
                    this.dispatchEvent(new Event('input'));
                }
            });
        }
        
        // Search functionality for reviews
        const reviewSearchInput = document.getElementById('reviewSearchInput');
        if (reviewSearchInput) {
            reviewSearchInput.addEventListener('input', function() {
                const searchTerm = this.value.toLowerCase().trim();
                const reviewRows = document.querySelectorAll('#reviews tbody tr');
                
                reviewRows.forEach(row => {
                    const reviewId = row.querySelector('td:first-child')?.textContent.toLowerCase() || '';
                    const productName = row.querySelector('td:nth-child(2)')?.textContent.toLowerCase() || '';
                    const userName = row.querySelector('td:nth-child(3)')?.textContent.toLowerCase() || '';
                    const rating = row.querySelector('td:nth-child(4)')?.textContent.toLowerCase() || '';
                    const comment = row.querySelector('td:nth-child(5)')?.textContent.toLowerCase() || '';
                    const date = row.querySelector('td:nth-child(6)')?.textContent.toLowerCase() || '';
                    
                    const matches = reviewId.includes(searchTerm) || 
                                   productName.includes(searchTerm) || 
                                   userName.includes(searchTerm) || 
                                   rating.includes(searchTerm) || 
                                   comment.includes(searchTerm) || 
                                   date.includes(searchTerm);
                    
                    if (matches) {
                        row.style.display = '';
                        row.classList.remove('d-none');
                    } else {
                        row.style.display = 'none';
                        row.classList.add('d-none');
                    }
                });
                
                // Show/hide "no results" message
                const visibleRows = document.querySelectorAll('#reviews tbody tr:not(.d-none)');
                let noResultsMsg = document.getElementById('reviewNoResultsMessage');
                
                if (visibleRows.length === 0 && searchTerm !== '') {
                    if (!noResultsMsg) {
                        noResultsMsg = document.createElement('tr');
                        noResultsMsg.id = 'reviewNoResultsMessage';
                        noResultsMsg.innerHTML = `
                            <td colspan="7" class="text-center py-4 text-muted">
                                <i class="bi bi-search display-4"></i>
                                <p class="mt-2 mb-0">Không tìm thấy đánh giá nào phù hợp với từ khóa: "<strong>${searchTerm}</strong>"</p>
                            </td>
                        `;
                        document.querySelector('#reviews tbody').appendChild(noResultsMsg);
                    }
                } else if (noResultsMsg) {
                    noResultsMsg.remove();
                }
            });
            
            // Clear search when input is cleared
            reviewSearchInput.addEventListener('keyup', function(e) {
                if (e.key === 'Escape') {
                    this.value = '';
                    this.dispatchEvent(new Event('input'));
                }
            });
        }
        
        // Search functionality for chat
        const chatSearchInput = document.getElementById('chatSearchInput');
        if (chatSearchInput) {
            chatSearchInput.addEventListener('input', function() {
                const searchTerm = this.value.toLowerCase().trim();
                const chatElements = document.querySelectorAll('#chat .chat-room-item, #chat .chat-session-item, #chat .notification-item');
                
                chatElements.forEach(element => {
                    const text = element.textContent.toLowerCase();
                    const matches = text.includes(searchTerm);
                    
                    if (matches) {
                        element.style.display = '';
                        element.classList.remove('d-none');
                    } else {
                        element.style.display = 'none';
                        element.classList.add('d-none');
                    }
                });
                
                // Show/hide "no results" message for each tab
                const tabs = ['chat-rooms', 'chat-sessions', 'chat-notifications'];
                tabs.forEach(tabId => {
                    const tabContent = document.getElementById(tabId);
                    if (tabContent) {
                        const visibleElements = tabContent.querySelectorAll(':scope > *:not(.d-none)');
                        let noResultsMsg = document.getElementById(`chatNoResultsMessage_${tabId}`);
                        
                        if (visibleElements.length === 0 && searchTerm !== '') {
                            if (!noResultsMsg) {
                                noResultsMsg = document.createElement('div');
                                noResultsMsg.id = `chatNoResultsMessage_${tabId}`;
                                noResultsMsg.className = 'text-center py-4 text-muted';
                                noResultsMsg.innerHTML = `
                                    <i class="bi bi-search display-4"></i>
                                    <p class="mt-2 mb-0">Không tìm thấy kết quả nào phù hợp với từ khóa: "<strong>${searchTerm}</strong>"</p>
                                `;
                                tabContent.appendChild(noResultsMsg);
                            }
                        } else if (noResultsMsg) {
                            noResultsMsg.remove();
                        }
                    }
                });
            });
            
            // Clear search when input is cleared
            chatSearchInput.addEventListener('keyup', function(e) {
                if (e.key === 'Escape') {
                    this.value = '';
                    this.dispatchEvent(new Event('input'));
                }
            });
        }
        
        // Search functionality for vouchers
        const voucherSearchInput = document.getElementById('voucherSearchInput');
        if (voucherSearchInput) {
            voucherSearchInput.addEventListener('input', function() {
                const searchTerm = this.value.toLowerCase().trim();
                const voucherRows = document.querySelectorAll('#voucher tbody tr');
                
                voucherRows.forEach(row => {
                    const code = row.querySelector('td:nth-child(1)')?.textContent.toLowerCase() || '';
                    const description = row.querySelector('td:nth-child(2)')?.textContent.toLowerCase() || '';
                    const type = row.querySelector('td:nth-child(3)')?.textContent.toLowerCase() || '';
                    const value = row.querySelector('td:nth-child(4)')?.textContent.toLowerCase() || '';
                    const minOrder = row.querySelector('td:nth-child(5)')?.textContent.toLowerCase() || '';
                    const maxDiscount = row.querySelector('td:nth-child(6)')?.textContent.toLowerCase() || '';
                    const quantity = row.querySelector('td:nth-child(7)')?.textContent.toLowerCase() || '';
                    const startDate = row.querySelector('td:nth-child(8)')?.textContent.toLowerCase() || '';
                    const endDate = row.querySelector('td:nth-child(9)')?.textContent.toLowerCase() || '';
                    const status = row.querySelector('td:nth-child(10)')?.textContent.toLowerCase() || '';
                    
                    const matches = code.includes(searchTerm) || 
                                   description.includes(searchTerm) || 
                                   type.includes(searchTerm) || 
                                   value.includes(searchTerm) || 
                                   minOrder.includes(searchTerm) || 
                                   maxDiscount.includes(searchTerm) || 
                                   quantity.includes(searchTerm) || 
                                   startDate.includes(searchTerm) || 
                                   endDate.includes(searchTerm) || 
                                   status.includes(searchTerm);
                    
                    if (matches) {
                        row.style.display = '';
                        row.classList.remove('d-none');
                    } else {
                        row.style.display = 'none';
                        row.classList.add('d-none');
                    }
                });
                
                // Show/hide "no results" message
                const visibleRows = document.querySelectorAll('#voucher tbody tr:not(.d-none)');
                let noResultsMsg = document.getElementById('voucherNoResultsMessage');
                
                if (visibleRows.length === 0 && searchTerm !== '') {
                    if (!noResultsMsg) {
                        noResultsMsg = document.createElement('tr');
                        noResultsMsg.id = 'voucherNoResultsMessage';
                        noResultsMsg.innerHTML = `
                            <td colspan="11" class="text-center py-4 text-muted">
                                <i class="bi bi-search display-4"></i>
                                <p class="mt-2 mb-0">Không tìm thấy voucher nào phù hợp với từ khóa: "<strong>${searchTerm}</strong>"</p>
                            </td>
                        `;
                        document.querySelector('#voucher tbody').appendChild(noResultsMsg);
                    }
                } else if (noResultsMsg) {
                    noResultsMsg.remove();
                }
            });
            
            // Clear search when input is cleared
            voucherSearchInput.addEventListener('keyup', function(e) {
                if (e.key === 'Escape') {
                    this.value = '';
                    this.dispatchEvent(new Event('input'));
                }
            });
        }
        
        // Close mobile menu on escape key
        document.addEventListener('keydown', function(e) {
            if (e.key === 'Escape' && sidebar.classList.contains('show')) {
                sidebar.classList.remove('show');
                sidebarOverlay.classList.remove('show');
                document.body.style.overflow = '';
            }
        });
    });

</script>

</body>
</html>