<%@ page import="java.util.*, model.Order, model.OrderDetail, java.text.NumberFormat, java.util.Locale, java.text.SimpleDateFormat, dao.CategoryDAO, model.Category" %>
<%@ page import="model.ProductImage" %>
<%-- ProductImageDAO removed --%>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    // Lấy danh sách đơn hàng từ request attribute do Servlet gửi qua
    List<Order> orderList = (List<Order>) request.getAttribute("orders");
    if (orderList == null) {
        // Nếu không có dữ liệu từ servlet, tự động gọi UserOrdersServlet
        response.sendRedirect("UserOrdersServlet");
        return;
    }
    
    // Tạo các đối tượng định dạng
    Locale localeVN = new Locale("vi", "VN");
    NumberFormat currencyFormatter = NumberFormat.getCurrencyInstance(localeVN);
    SimpleDateFormat dateFormatter = new SimpleDateFormat("dd/MM/yyyy HH:mm");
    String username = (String) session.getAttribute("username");
    CategoryDAO categoryDAO = new CategoryDAO();
    List<Category> categoryList = categoryDAO.getAllCategories();
    dao.ProductImageDAO imageDAO = new dao.ProductImageDAO();
    Object userIdObj = session.getAttribute("userId");
    String userIdStr = (userIdObj != null) ? userIdObj.toString() : "";
    Object usernameObj = session.getAttribute("username");
    String usernameStr = (usernameObj != null) ? usernameObj.toString() : "";
    int cartCount = 0;
    int favoriteCount = 0;
    if (userIdObj != null) {
        try {
            cartCount = new dao.CartDAO().getCartItemCount(Integer.parseInt(userIdStr));
            favoriteCount = new dao.FavoriteDAO().getFavoriteCount(Integer.parseInt(userIdStr));
        } catch (Exception e) { cartCount = 0; favoriteCount = 0; }
    }
%>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Đơn hàng của bạn</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.css" rel="stylesheet">
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@300;400;500;600;700&display=swap" rel="stylesheet">
    <link href="css/chat-widget.css" rel="stylesheet">
    <style>
        :root {
            --primary-color: #2563eb;
            --secondary-color: #f59e0b;
            --accent-color: #ef4444;
            --text-dark: #1f2937;
            --text-light: #6b7280;
            --bg-light: #f8fafc;
            --bg-white: #ffffff;
            --shadow-sm: 0 1px 2px 0 rgb(0 0 0 / 0.05);
            --shadow-md: 0 4px 6px -1px rgb(0 0 0 / 0.1);
            --shadow-lg: 0 10px 15px -3px rgb(0 0 0 / 0.1);
            --border-radius: 12px;
            --transition: all 0.3s cubic-bezier(0.4, 0, 0.2, 1);
        }
        body {
            font-family: 'Poppins', -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, sans-serif;
            background-color: var(--bg-light);
            color: var(--text-dark);
            line-height: 1.6;
        }
        .navbar {
            background: rgba(255, 255, 255, 0.95);
            backdrop-filter: blur(20px);
            border-bottom: 1px solid rgba(0, 0, 0, 0.05);
            padding: 1rem 0;
            transition: var(--transition);
        }
        .navbar-brand {
            font-weight: 800;
            font-size: 1.75rem;
            background: linear-gradient(135deg, var(--primary-color), var(--secondary-color));
            -webkit-background-clip: text;
            -webkit-text-fill-color: transparent;
            background-clip: text;
        }
        .nav-link {
            font-weight: 500;
            color: var(--text-dark) !important;
            position: relative;
            padding: 0.5rem 1rem !important;
            transition: var(--transition);
        }
        .nav-link:hover, .nav-link.active {
            color: var(--primary-color) !important;
        }
        .nav-link::after {
            content: '';
            position: absolute;
            bottom: 0;
            left: 50%;
            width: 0;
            height: 2px;
            background: var(--primary-color);
            transition: var(--transition);
            transform: translateX(-50%);
        }
        .nav-link:hover::after, .nav-link.active::after {
            width: 80%;
        }
        .order-card {
            border: none;
            border-radius: var(--border-radius);
            box-shadow: var(--shadow-sm);
            transition: var(--transition);
            background: var(--bg-white);
        }
        .order-card:hover {
            transform: translateY(-5px);
            box-shadow: var(--shadow-lg);
        }
        .order-card .card-header {
            background: var(--bg-white);
            border-bottom: 1px solid #f3f4f6;
            border-radius: var(--border-radius) var(--border-radius) 0 0;
        }
        .order-card .card-footer {
            background: var(--bg-white);
            border-top: 1px solid #f3f4f6;
            border-radius: 0 0 var(--border-radius) var(--border-radius);
        }
        .badge {
            font-size: 0.95em;
            border-radius: 20px;
            padding: 0.5em 1em;
        }
        .order-card .px-3.pt-1.pb-2 {
            padding-top: 0.5rem !important;
            padding-bottom: 0.5rem !important;
        }
        .order-card .card-body {
            padding: 1.5rem;
        }
        .order-card .row.align-items-center {
            margin-bottom: 0.5rem;
        }
        .order-card .fw-medium {
            font-weight: 600;
        }
        .order-card .bg-light {
            background: var(--bg-light) !important;
        }
        .order-card .bg-white {
            background: var(--bg-white) !important;
        }
        .order-card img {
            width: 80px;
            height: 80px;
            object-fit: cover;
            border-radius: 8px;
            border: 2px solid #e5e7eb;
            transition: var(--transition);
        }
        .order-card img:hover {
            transform: scale(1.05);
        }
        .order-card .d-flex.align-items-center.p-2.bg-light.rounded {
            margin-bottom: 0.5rem;
        }
        .order-card .btn {
            border-radius: 25px;
            font-weight: 600;
            transition: var(--transition);
        }
        .order-card .btn-outline-primary {
            border: 2px solid var(--primary-color);
            color: var(--primary-color);
        }
        .order-card .btn-outline-primary:hover {
            background: var(--primary-color);
            color: white;
        }
        .order-card .btn-outline-dark {
            border: 2px solid var(--text-dark);
            color: var(--text-dark);
        }
        .order-card .btn-outline-dark:hover {
            background: var(--text-dark);
            color: white;
        }
        .nav-pills .nav-link.active {
            background: linear-gradient(135deg, var(--primary-color), var(--secondary-color));
            color: #fff !important;
            font-weight: 700;
        }
        .nav-pills .nav-link {
            color: var(--text-dark);
            border-radius: 25px;
            margin-right: 0.5rem;
            transition: var(--transition);
        }
        .empty-order {
            text-align: center;
            padding: 4rem 2rem;
            background: var(--bg-white);
            border-radius: var(--border-radius);
            box-shadow: var(--shadow-sm);
        }
        .empty-order i {
            font-size: 4rem;
            color: var(--text-light);
            margin-bottom: 1.5rem;
        }
        .empty-order h4 {
            color: var(--text-dark);
            margin-bottom: 1rem;
        }
        .empty-order p {
            color: var(--text-light);
            margin-bottom: 2rem;
        }
        /* === ĐỒNG BỘ HIỂN THỊ BADGE GIỎ HÀNG/YÊU THÍCH === */
        .action-icons a {
            display: inline-flex;
            align-items: center;
            justify-content: center;
            width: 40px;
            height: 40px;
            border-radius: 50%;
            color: var(--text-dark);
            text-decoration: none;
            transition: var(--transition);
            position: relative;
        }
        .action-icons a:hover {
            background: var(--primary-color);
            color: white;
            transform: translateY(-2px);
        }
        .action-icons .badge {
            position: absolute;
            top: -5px;
            right: -5px;
            background: var(--accent-color);
            color: white;
            border-radius: 50%;
            width: 18px;
            height: 18px;
            font-size: 0.7rem;
            display: flex;
            align-items: center;
            justify-content: center;
            padding: 0;
        }
        @media (max-width: 768px) {
            .order-card .card-body {
                padding: 1rem;
            }
            .order-card img {
                width: 60px;
                height: 60px;
            }
        }
    </style>
</head>
<body>
<header>
    <nav class="navbar navbar-expand-lg sticky-top">
        <div class="container">
            <a class="navbar-brand" href="index.jsp">DKShop</a>
            <button class="navbar-toggler" type="button" data-bs-toggle="collapse" data-bs-target="#navbarNav" aria-controls="navbarNav" aria-expanded="false" aria-label="Toggle navigation">
                <span class="navbar-toggler-icon"></span>
            </button>
            <div class="collapse navbar-collapse" id="navbarNav">
                <ul class="navbar-nav mx-auto">
                    <li class="nav-item"><a class="nav-link" href="index.jsp">Trang Chủ</a></li>
                    <li class="nav-item"><a class="nav-link" href="about.jsp">Giới thiệu</a></li>
                    <li class="nav-item dropdown">
                        <a class="nav-link dropdown-toggle" href="#" id="navbarDropdown" role="button" data-bs-toggle="dropdown" aria-expanded="false">Sản Phẩm</a>
                        <ul class="dropdown-menu" aria-labelledby="navbarDropdown">
                            <% if (categoryList != null && !categoryList.isEmpty()) { %>
                                <% for (Category cat : categoryList) { %>
                                    <li><a class="dropdown-item" href="products.jsp?category=<%=cat.getId()%>"><%=cat.getName()%></a></li>
                                <% } %>
                            <% } else { %>
                                <li><span class="dropdown-item-text text-muted">Không có danh mục</span></li>
                            <% } %>
                        </ul>
                    </li>
                    <li class="nav-item"><a class="nav-link" href="#">Liên Hệ</a></li>
                </ul>
                <div class="d-flex align-items-center">
                    <form action="search.jsp" method="get" class="d-flex me-3">
                        <input class="form-control form-control-sm" type="search" name="query" placeholder="Tìm kiếm..." aria-label="Search">
                        <button class="btn btn-outline-secondary btn-sm" type="submit"><i class="bi bi-search"></i></button>
                    </form>
                    <div class="action-icons d-flex align-items-center gap-3">
                        <a href="cart.jsp" data-bs-toggle="tooltip" title="Giỏ hàng">
                            <i class="bi bi-cart3"></i>
                            <span class="badge"><%= cartCount %></span>
                        </a>
                        <a href="favorite.jsp" data-bs-toggle="tooltip" title="Yêu thích">
                            <i class="bi bi-heart"></i>
                            <span class="badge"><%= favoriteCount %></span>
                        </a>
                        <% if (username != null) { %>
                            <a href="userOrders.jsp" class="text-dark" data-bs-toggle="tooltip" title="Quản lý đơn hàng"><i class="bi bi-bag-check"></i></a>
                            <div class="dropdown">
                                <a href="#" class="dropdown-toggle" id="userDropdown" role="button" data-bs-toggle="dropdown">
                                    <i class="bi bi-person-circle"></i>
                                </a>
                                <ul class="dropdown-menu dropdown-menu-end shadow-lg border-0 rounded-4" aria-labelledby="userDropdown">
                                    <li>
                                        <span class="dropdown-item-text fw-bold text-primary">
                                            <i class="bi bi-person me-2"></i>Xin chào, <%= username %>
                                        </span>
                                    </li>
                                    <li><hr class="dropdown-divider"></li>
                                    <li>
                                        <a class="dropdown-item py-2" href="user-profile.jsp">
                                            <i class="bi bi-person-gear me-2"></i>Quản lý tài khoản
                                        </a>
                                    </li>
                                    <li>
                                        <a class="dropdown-item py-2" href="userOrders.jsp">
                                            <i class="bi bi-bag-check me-2"></i>Đơn hàng của tôi
                                        </a>
                                    </li>
                                    <li><hr class="dropdown-divider"></li>
                                    <li>
                                        <a class="dropdown-item py-2 text-danger" href="logout.jsp">
                                            <i class="bi bi-box-arrow-right me-2"></i>Đăng Xuất
                                        </a>
                                    </li>
                                </ul>
                            </div>
                        <% } else { %>
                            <a href="login.jsp" class="text-dark"><i class="bi bi-person-circle"></i></a>
                        <% } %>
                    </div>
                </div>
            </div>
        </div>
    </nav>
</header>
<main class="container my-5">
    <div class="d-flex align-items-center mb-4">
        <a href="index.jsp" class="btn btn-outline-dark me-3" title="Quay lại trang chủ"><i class="bi bi-arrow-left"></i></a>
        <h2 class="mb-0">🧾 Đơn hàng của tôi</h2>
    </div>

    <% if (!orderList.isEmpty()) { %>
    <!-- Filter Tabs -->
    <ul class="nav nav-pills mb-4" id="orderStatusTabs">
      <li class="nav-item"><a class="nav-link active" href="#" data-status="all">Tất cả</a></li>
      <li class="nav-item"><a class="nav-link" href="#" data-status="Đang xử lý">Đang xử lý</a></li>
      <li class="nav-item"><a class="nav-link" href="#" data-status="Đang giao">Đang giao</a></li>
      <li class="nav-item"><a class="nav-link" href="#" data-status="Đã giao">Đã giao</a></li>
      <li class="nav-item"><a class="nav-link" href="#" data-status="Đã hủy">Đã hủy</a></li>
    </ul>
    <% } %>

    <% if (orderList.isEmpty()) { %>
        <div class="empty-order">
            <i class="bi bi-box-seam" style="font-size: 4rem; color: #6c757d;"></i>
            <h4 class="mt-3">Bạn chưa có đơn hàng nào</h4>
            <p class="text-muted">Tất cả đơn hàng bạn đã đặt sẽ được hiển thị ở đây.</p>
            <a href="index.jsp" class="btn btn-primary mt-3">Bắt đầu mua sắm</a>
        </div>
    <% } else { %>
        <div class="row row-cols-1 g-4">
            <% for (Order order : orderList) { 
                String statusClass = "text-bg-secondary";
                String statusDesc = "";
                if ("Đã giao".equalsIgnoreCase(order.getStatus())) { statusClass = "text-bg-success"; statusDesc = "Đơn hàng đã được giao thành công."; }
                else if ("Đang xử lý".equalsIgnoreCase(order.getStatus())) { statusClass = "text-bg-primary"; statusDesc = "Đơn hàng đang được xử lý."; }
                else if ("Đã hủy".equalsIgnoreCase(order.getStatus())) { statusClass = "text-bg-danger"; statusDesc = "Đơn hàng đã bị hủy."; }
                else if ("Đang giao".equalsIgnoreCase(order.getStatus())) { statusClass = "text-bg-warning"; statusDesc = "Đơn hàng đang được giao đến bạn."; }
                else if ("Chờ xác nhận".equalsIgnoreCase(order.getStatus())) { statusClass = "text-bg-info"; statusDesc = "Đơn hàng đang chờ xác nhận."; }
            %>
                <div class="col order-item" data-status="<%= order.getStatus() %>">
                    <div class="card h-100 order-card">
                        <div class="card-header bg-white d-flex justify-content-between align-items-center">
                            <h5 class="mb-0 fs-6">Mã đơn hàng: #<%= order.getId() %></h5>
                            <span class="badge <%= statusClass %>"><%= order.getStatus() %></span>
                        </div>
                        <div class="px-3 pt-1 pb-2"><small class="text-muted"><%= statusDesc %></small></div>
                        <div class="card-body">
                            <div class="row align-items-center">
                                <div class="col-md-6">
                                    <p class="mb-1"><i class="bi bi-calendar-event me-2"></i><strong>Ngày đặt:</strong> <%= dateFormatter.format(order.getOrderDate()) %></p>
                                </div>
                                <div class="col-md-6">
                                    <p class="mb-1"><i class="bi bi-cash-coin me-2"></i><strong>Tổng tiền:</strong> <span class="fw-bold text-danger"><%= currencyFormatter.format(order.getTotalPrice()) %></span></p>
                                </div>
                            </div>
                            
                            <!-- Hiển thị danh sách sản phẩm -->
                            <% if (order.getOrderDetails() != null && !order.getOrderDetails().isEmpty()) { %>
                                <div class="mt-3">
                                    <h6 class="text-muted mb-2"><i class="bi bi-box-seam me-1"></i>Sản phẩm đã mua:</h6>
                                    <div class="row">
                                        <% for (OrderDetail detail : order.getOrderDetails()) { 
                                            model.ProductImage mainImage = imageDAO.getMainImage(detail.getProduct_id());
                                            String imageUrl = mainImage != null ? mainImage.getImageUrl() : "Anh/no-image.png";
                                        %>
                                            <div class="col-md-6 mb-2">
                                                <div class="d-flex align-items-center p-2 bg-light rounded">
                                                    <div class="bg-white rounded p-1 me-2">
                                                        <img src="<%= imageUrl %>" alt="<%= detail.getProductName() %>" style="width: 80px; height: 80px; object-fit: cover; border-radius: 8px;">
                                                    </div>
                                                    <div class="flex-grow-1">
                                                        <div class="fw-medium"><%= detail.getProductName() != null ? detail.getProductName() : "Sản phẩm #" + detail.getProduct_id() %></div>
                                                        <small class="text-muted">
                                                            Số lượng: <span class="badge bg-secondary"><%= detail.getQuantity() %></span> | 
                                                            Giá: <span class="text-primary"><%= currencyFormatter.format(detail.getPrice()) %></span>
                                                        </small>
                                                    </div>
                                                </div>
                                            </div>
                                        <% } %>
                                    </div>
                                </div>
                            <% } else { %>
                                <div class="mt-3">
                                    <p class="text-muted mb-0"><i class="bi bi-exclamation-triangle me-1"></i>Không có thông tin sản phẩm</p>
                                </div>
                            <% } %>
                        </div>
                        <div class="card-footer text-end">
                            <a href="orderDetail.jsp?id=<%= order.getId() %>" class="btn btn-sm btn-outline-primary" data-bs-toggle="tooltip" title="Xem chi tiết đơn hàng">
                                <i class="bi bi-eye"></i> Xem chi tiết
                            </a>
                            <% if ("Pending".equalsIgnoreCase(order.getStatus()) || "Đang xử lý".equalsIgnoreCase(order.getStatus())) { %>
                                <form action="DeleteOrderServlet" method="post" class="d-inline" onsubmit="return confirm('Bạn có chắc muốn xóa đơn hàng này?');">
                                    <input type="hidden" name="orderId" value="<%= order.getId() %>">
                                    <button type="submit" class="btn btn-sm btn-danger ms-2" data-bs-toggle="tooltip" title="Xóa đơn hàng">
                                        <i class="bi bi-trash"></i> Xóa
                                    </button>
                                </form>
                            <% } %>
                        </div>
                    </div>
                </div>
            <% } %>
        </div>
    <% } %>
</main>
<footer class="pt-5 pb-4 mt-5" style="background: linear-gradient(135deg, var(--text-dark), #374151); color: #d1d5db;">
    <div class="container text-md-start">
        <div class="row gy-4">
            <div class="col-lg-4 col-md-6">
                <h5 class="text-uppercase mb-4" style="color: white; font-weight: 700;">DKShop</h5>
                <p>Điểm đến hàng đầu cho phong cách thời trang hiện đại. Chúng tôi mang đến những sản phẩm chất lượng cao, bắt kịp xu hướng mới nhất.</p>
                 <p>Đăng ký để nhận tin tức và ưu đãi mới nhất!</p>
                 <form class="d-flex">
                    <input type="email" class="form-control" placeholder="Email của bạn">
                    <button class="btn btn-primary ms-2">Gửi</button>
                 </form>
            </div>
            <div class="col-lg-2 col-md-6">
                <h5 class="text-uppercase mb-4" style="color: white; font-weight: 700;">Về chúng tôi</h5>
                <ul class="list-unstyled">
                    <li class="mb-2"><a href="#"><i class="bi bi-info-circle me-2"></i>Giới thiệu</a></li>
                    <li class="mb-2"><a href="#"><i class="bi bi-newspaper me-2"></i>Tin tức</a></li>
                    <li class="mb-2"><a href="#"><i class="bi bi-shop me-2"></i>Hệ thống cửa hàng</a></li>
                    <li class="mb-2"><a href="#"><i class="bi bi-award me-2"></i>Thành tích</a></li>
                </ul>
            </div>
            <div class="col-lg-3 col-md-6">
                <h5 class="text-uppercase mb-4" style="color: white; font-weight: 700;">Hỗ trợ khách hàng</h5>
                 <ul class="list-unstyled">
                    <li class="mb-2"><a href="#"><i class="bi bi-arrow-repeat me-2"></i>Chính sách đổi trả</a></li>
                    <li class="mb-2"><a href="#"><i class="bi bi-search me-2"></i>Tra cứu đơn hàng</a></li>
                    <li class="mb-2"><a href="#"><i class="bi bi-rulers me-2"></i>Hướng dẫn chọn size</a></li>
                    <li class="mb-2"><a href="#"><i class="bi bi-truck me-2"></i>Giao hàng & Vận chuyển</a></li>
                    <li class="mb-2"><a href="#"><i class="bi bi-shield-check me-2"></i>Bảo mật thông tin</a></li>
                </ul>
            </div>
             <div class="col-lg-3 col-md-6">
                <h5 class="text-uppercase mb-4" style="color: white; font-weight: 700;">Liên hệ</h5>
                <ul class="list-unstyled">
                    <li class="mb-2"><i class="bi bi-geo-alt me-2"></i> 123 Đường Thời Trang, Quận 1, TP.HCM</li>
                    <li class="mb-2"><i class="bi bi-telephone me-2"></i> 0123 456 789</li>
                    <li class="mb-2"><i class="bi bi-envelope me-2"></i> support@dkshop.vn</li>
                </ul>
                <div class="mt-3">
                    <h6 class="mb-2">Theo dõi chúng tôi</h6>
                    <div class="d-flex gap-2">
                        <a href="#" class="action-icons"><i class="bi bi-facebook"></i></a>
                        <a href="#" class="action-icons"><i class="bi bi-instagram"></i></a>
                        <a href="#" class="action-icons"><i class="bi bi-youtube"></i></a>
                        <a href="#" class="action-icons"><i class="bi bi-tiktok"></i></a>
                    </div>
                </div>
            </div>
        </div>
        <hr class="my-4" style="border-color: rgba(255,255,255,0.1);">
        <div class="row align-items-center">
            <div class="col-md-6">
                <p class="mb-0 small">&copy; 2024 DKShop. Tất cả quyền được bảo lưu.</p>
            </div>
            <div class="col-md-6 text-md-end">
                <div class="d-flex gap-3 justify-content-md-end">
                    <a href="#" class="small">Điều khoản sử dụng</a>
                    <a href="#" class="small">Chính sách bảo mật</a>
                    <a href="#" class="small">Sitemap</a>
                </div>
            </div>
        </div>
    </div>
</footer>
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
<script>
document.addEventListener('DOMContentLoaded', function() {
  var tooltipTriggerList = [].slice.call(document.querySelectorAll('[data-bs-toggle="tooltip"]'));
  tooltipTriggerList.forEach(function (tooltipTriggerEl) {
    new bootstrap.Tooltip(tooltipTriggerEl);
  });

  // Filter orders by status
  const tabs = document.querySelectorAll('#orderStatusTabs .nav-link');
  const orderItems = document.querySelectorAll('.order-item');
  tabs.forEach(tab => {
    tab.addEventListener('click', function(e) {
      e.preventDefault();
      tabs.forEach(t => t.classList.remove('active'));
      tab.classList.add('active');
      const status = tab.getAttribute('data-status');
      orderItems.forEach(item => {
        if (status === 'all' || item.getAttribute('data-status') === status) {
          item.style.display = '';
        } else {
          item.style.display = 'none';
        }
      });
    });
  });
});
</script>
<jsp:include page="/WEB-INF/chat-widget.jsp">
    <jsp:param name="userId" value="<%= userIdStr %>" />
    <jsp:param name="username" value="<%= usernameStr %>" />
</jsp:include>
<script>
  window.contextPath = '<%= request.getContextPath() %>';
</script>
<script src="javascript/ai-widget.js"></script>
</body>
</html>
