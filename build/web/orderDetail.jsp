<%@ page import="java.util.*, model.Order, model.OrderDetail, java.text.NumberFormat, java.util.Locale, java.text.SimpleDateFormat, dao.CategoryDAO, model.Category" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="dao.OrderDAO" %>
<%@ page import="model.ProductImage" %>
<%-- ProductImageDAO removed --%>

<%! 
    // Hàm chuyển đổi trạng thái đơn hàng sang tiếng Việt
    String getStatusVN(String status) {
        if (status == null) return "Không xác định";
        switch (status.toLowerCase()) {
            case "pending": return "Đang xử lý";
            case "shipped": return "Đang giao";
            case "delivered": return "Đã giao";
            case "cancelled": return "Đã hủy";
            case "confirmed": return "Chờ xác nhận";
            case "completed": return "Đã hoàn thành";
            default: return status;
        }
    }
    
    // Hàm chuyển đổi trạng thái giao hàng sang tiếng Việt
    String getShipmentStatusVN(String status) {
        if (status == null) return "Chờ giao hàng";
        switch (status.toLowerCase()) {
            case "pending": return "Chờ giao hàng";
            case "shipped": return "Đã gửi";
            case "delivered": return "Đã giao";
            case "failed": return "Giao hàng thất bại";
            default: return status;
        }
    }
    
    // Hàm chuyển đổi trạng thái thanh toán sang tiếng Việt
    String getPaymentStatusVN(String status) {
        if (status == null) return "Chưa thanh toán";
        switch (status.toLowerCase()) {
            case "pending": return "Chờ thanh toán";
            case "completed": return "Đã thanh toán";
            case "failed": return "Thanh toán thất bại";
            case "cancelled": return "Đã hủy thanh toán";
            default: return status;
        }
    }
    
    // Hàm chuyển đổi phương thức thanh toán sang tiếng Việt
    String getPaymentMethodVN(String method) {
        if (method == null) return "Chưa xác định";
        switch (method.toUpperCase()) {
            case "COD": return "Thanh toán khi nhận hàng";
            case "BANK": return "Chuyển khoản ngân hàng";
            case "CASH": return "Tiền mặt";
            case "CARD": return "Thẻ tín dụng/ghi nợ";
            default: return method;
        }
    }
%>
<%
    int orderId = Integer.parseInt(request.getParameter("id"));
    OrderDAO dao = new OrderDAO();
    Order order = dao.getOrderById(orderId);

    if (order == null) {
        out.println("<div class='alert alert-danger'>Không tìm thấy đơn hàng.</div>");
        return;
    }

    List<OrderDetail> details = order.getOrderDetails();
    Locale localeVN = new Locale("vi", "VN");
    NumberFormat currencyFormatter = NumberFormat.getCurrencyInstance(localeVN);
    SimpleDateFormat dateFormatter = new SimpleDateFormat("dd/MM/yyyy HH:mm");
    String username = (String) session.getAttribute("username");
    CategoryDAO categoryDAO = new CategoryDAO();
    List<Category> categoryList = categoryDAO.getAllCategories();
    dao.ProductImageDAO imageDAO = new dao.ProductImageDAO();
    
    // Lấy thông tin voucher từ voucher_usage
    dao.OrderDAO orderDAO = new dao.OrderDAO();
    Map<String, Object> voucherData = orderDAO.getVoucherInfoByOrderId(order.getId());
    
    // Tính tổng tiền từ chi tiết sản phẩm
    double total = 0; 
    for (OrderDetail detail : details) { 
        double subtotal = detail.getPrice() * detail.getQuantity();
        total += subtotal;
    }
%>

<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Chi tiết đơn hàng #<%= order.getId() %></title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.css" rel="stylesheet">
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@300;400;500;600;700&display=swap" rel="stylesheet">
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
        .order-header {
            background: linear-gradient(135deg, var(--primary-color), var(--secondary-color));
            color: white;
            border-radius: var(--border-radius);
            box-shadow: var(--shadow-md);
        }
        .order-card, .card {
            border: none;
            border-radius: var(--border-radius);
            box-shadow: var(--shadow-sm);
            background: var(--bg-white);
        }
        .order-card:hover, .card:hover {
            transform: translateY(-5px);
            box-shadow: var(--shadow-lg);
        }
        .card-header {
            background: var(--bg-white);
            border-bottom: 1px solid #f3f4f6;
            border-radius: var(--border-radius) var(--border-radius) 0 0;
        }
        .card-footer {
            background: var(--bg-white);
            border-top: 1px solid #f3f4f6;
            border-radius: 0 0 var(--border-radius) var(--border-radius);
        }
        .badge {
            font-size: 0.95em;
            border-radius: 20px;
            padding: 0.5em 1em;
        }
        .table {
            background: var(--bg-white);
            border-radius: var(--border-radius);
            overflow: hidden;
        }
        .table thead {
            background: var(--bg-light);
        }
        .table th, .table td {
            vertical-align: middle;
        }
        .product-row:hover {
            background-color: var(--bg-light);
        }
        .bg-light {
            background: var(--bg-light) !important;
        }
        .bg-white {
            background: var(--bg-white) !important;
        }
        img[alt^="Sản phẩm"], img[alt^="No image"] {
            width: 80px;
            height: 80px;
            object-fit: cover;
            border-radius: 8px;
            border: 2px solid #e5e7eb;
            transition: var(--transition);
        }
        img[alt^="Sản phẩm"], img[alt^="No image"]:hover {
            transform: scale(1.05);
        }
        .btn {
            border-radius: 25px;
            font-weight: 600;
            transition: var(--transition);
        }
        .btn-outline-dark {
            border: 2px solid var(--text-dark);
            color: var(--text-dark);
        }
        .btn-outline-dark:hover {
            background: var(--text-dark);
            color: white;
        }
        .btn-secondary {
            background: linear-gradient(135deg, var(--secondary-color), #f59e0b);
            border: none;
            color: white;
        }
        .btn-secondary:hover {
            background: var(--primary-color);
            color: white;
        }
        .text-danger {
            color: var(--accent-color) !important;
        }
        .fw-bold {
            font-weight: 700 !important;
        }
        .fs-5 {
            font-size: 1.25rem !important;
        }
        .table-primary {
            background-color: #e3f2fd !important;
        }
        .text-success {
            color: #198754 !important;
        }
        .table tfoot tr:last-child {
            border-top: 2px solid #dee2e6;
        }
        @media (max-width: 768px) {
            img[alt^="Sản phẩm"], img[alt^="No image"] {
                width: 60px;
                height: 60px;
            }
            .order-header .card-body {
                padding: 1rem;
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
                        <a href="cart.jsp" class="text-dark" data-bs-toggle="tooltip" title="Giỏ hàng"><i class="bi bi-cart"></i></a>
                        <a href="favorite.jsp" class="text-dark" data-bs-toggle="tooltip" title="Yêu thích"><i class="bi bi-heart"></i></a>
                        <% if (username != null) { %>
                            <a href="userOrders.jsp" class="text-dark" data-bs-toggle="tooltip" title="Quản lý đơn hàng"><i class="bi bi-bag-check"></i></a>
                            <div class="dropdown">
                                <a href="#" class="text-dark dropdown-toggle" id="userDropdown" role="button" data-bs-toggle="dropdown" aria-expanded="false">
                                    <i class="bi bi-person-circle"></i>
                                </a>
                                <ul class="dropdown-menu dropdown-menu-end" aria-labelledby="userDropdown">
                                    <li><span class="dropdown-item-text">Xin chào, <%= username %></span></li>
                                    <li><a class="dropdown-item" href="userOrders.jsp">Đơn hàng của tôi</a></li>
                                    <li><hr class="dropdown-divider"></li>
                                    <li><a class="dropdown-item" href="logout.jsp">Đăng Xuất</a></li>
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
        <a href="userOrders.jsp" class="btn btn-outline-dark me-3" title="Quay lại danh sách đơn hàng"><i class="bi bi-arrow-left"></i></a>
        <h2 class="mb-0">🧾 Chi tiết đơn hàng</h2>
    </div>
    <!-- Đơn hàng chi tiết -->
    <div class="row justify-content-center">
        <div class="col-lg-10">
            <!-- Header -->
            <div class="card order-header mb-4">
                <div class="card-body">
                    <div class="d-flex justify-content-between align-items-center">
                        <div>
                            <h2 class="mb-1"><i class="bi bi-box-seam"></i> Đơn hàng #<%= order.getId() %></h2>
                            <p class="mb-0">Đặt hàng lúc: <%= dateFormatter.format(order.getOrderDate()) %></p>
                        </div>
                        <div class="text-end">
                            <span class="badge bg-primary fs-6"><%= getStatusVN(order.getStatus()) %></span>
                        </div>
                    </div>
                </div>
            </div>
            <!-- Thông tin đơn hàng -->
            <div class="card mb-4">
                <div class="card-header">
                    <h5 class="mb-0"><i class="bi bi-info-circle"></i> Thông tin đơn hàng</h5>
                </div>
                <div class="card-body">
                    <div class="row">
                        <div class="col-md-6">
                            <p><strong>Trạng thái đơn hàng:</strong> 
                                <span class="badge bg-primary"><%= getStatusVN(order.getStatus()) %></span>
                            </p>
                            <p><strong>Trạng thái giao hàng:</strong> 
                                <span class="badge bg-warning text-dark"><%= getShipmentStatusVN(order.getShipmentStatus()) %></span>
                            </p>
                        </div>
                        <div class="col-md-6">
                            <p><strong>Phương thức thanh toán:</strong> 
                                <span class="badge bg-secondary"><%= getPaymentMethodVN(order.getPaymentMethod()) %></span>
                            </p>
                            <p><strong>Trạng thái thanh toán:</strong> 
                                <span class="badge bg-success"><%= getPaymentStatusVN(order.getPaymentStatus()) %></span>
                            </p>
                        </div>
                    </div>
                </div>
            </div>
            <!-- Danh sách sản phẩm -->
            <div class="card">
                <div class="card-header">
                    <h5 class="mb-0"><i class="bi bi-cart-check"></i> Sản phẩm đã mua</h5>
                </div>
                <div class="card-body p-0">
                    <div class="table-responsive">
                        <table class="table table-hover mb-0">
                            <thead class="table-light">
                                <tr>
                                    <th class="ps-3">Sản phẩm</th>
                                    <th class="text-center">Số lượng</th>
                                    <th class="text-end">Đơn giá</th>
                                    <th class="text-end pe-3">Thành tiền</th>
                                </tr>
                            </thead>
                            <tbody>
                            <% for (OrderDetail detail : details) { 
                                double subtotal = detail.getPrice() * detail.getQuantity();
                                // Size functionality removed - database doesn't have size table
                                String sizeName = null;
                                // ProductImageDAO removed - using default image
                                model.ProductImage mainImage = imageDAO.getMainImage(detail.getProduct_id());
                                String imageUrl = mainImage != null ? mainImage.getImageUrl() : "Anh/no-image.png";
                            %>
                                <tr class="product-row">
                                    <td class="ps-3">
                                        <div class="d-flex align-items-center">
                                            <div class="bg-light rounded p-2 me-3">
                                                <img src="<%= imageUrl %>" alt="<%= detail.getProductName() %>" style="width: 80px; height: 80px; object-fit: cover; border-radius: 8px;">
                                            </div>
                                            <div>
                                                <strong><%= detail.getProductName() != null ? detail.getProductName() : ("Sản phẩm #" + detail.getProduct_id()) %></strong>
                                                <% if (sizeName != null) { %>
                                                    <div class="text-muted small">Size: <%= sizeName %></div>
                                                <% } %>
                                            </div>
                                        </div>
                                    </td>
                                    <td class="text-center">
                                        <span class="badge bg-secondary"><%= detail.getQuantity() %></span>
                                    </td>
                                    <td class="text-end"><%= currencyFormatter.format(detail.getPrice()) %></td>
                                    <td class="text-end pe-3 fw-bold"><%= currencyFormatter.format(subtotal) %></td>
                                </tr>
                            <% } %>
                            </tbody>
                            <tfoot class="table-light">
                                <tr>
                                    <td colspan="3" class="text-end">Tạm tính:</td>
                                    <td class="text-end pe-3"><%= currencyFormatter.format(total) %></td>
                                </tr>
                                <tr>
                                    <td colspan="3" class="text-end">Phí vận chuyển:</td>
                                    <td class="text-end pe-3">
                                        <% 
                                        double shippingFee = 30000.0; // Phí vận chuyển cố định
                                        if (total >= 500000) {
                                            shippingFee = 0.0; // Miễn phí vận chuyển cho đơn hàng >= 500k
                                        }
                                        %>
                                        <span class="<%= shippingFee == 0 ? "text-success" : "" %>">
                                            <%= shippingFee == 0 ? "Miễn phí" : currencyFormatter.format(shippingFee) %>
                                        </span>
                                    </td>
                                </tr>
                                <tr>
                                    <td colspan="3" class="text-end">Thuế VAT (10%):</td>
                                    <td class="text-end pe-3"><%= currencyFormatter.format(total * 0.1) %></td>
                                </tr>
                                <% 
                                // Tính voucher discount từ CSDL hoặc chênh lệch
                                double voucherDiscount = 0.0;
                                String voucherInfo = "";
                                
                                if (voucherData != null) {
                                    // Tính toán voucher discount dựa trên dữ liệu thực tế từ CSDL
                                    String discountType = (String) voucherData.get("discountType");
                                    Double discountValue = (Double) voucherData.get("discountValue");
                                    Double maxDiscountValue = (Double) voucherData.get("maxDiscountValue");
                                    
                                    if ("percent".equalsIgnoreCase(discountType)) {
                                        voucherDiscount = total * discountValue / 100.0;
                                        // Áp dụng giới hạn tối đa nếu có
                                        if (maxDiscountValue != null && voucherDiscount > maxDiscountValue) {
                                            voucherDiscount = maxDiscountValue;
                                        }
                                    } else if ("fixed".equalsIgnoreCase(discountType)) {
                                        voucherDiscount = discountValue;
                                        // Áp dụng giới hạn tối đa nếu có
                                        if (maxDiscountValue != null && voucherDiscount > maxDiscountValue) {
                                            voucherDiscount = maxDiscountValue;
                                        }
                                    }
                                    voucherInfo = (String) voucherData.get("code") + " - " + (String) voucherData.get("description");
                                } else {
                                    // Tính voucher từ chênh lệch giữa database và tính lại
                                    double calculatedTotal = total + (total * 0.1); // Tạm tính + VAT
                                    double difference = order.getTotalPrice() - calculatedTotal;
                                    if (difference > 0) {
                                        voucherDiscount = difference;
                                        voucherInfo = "Voucher tự động ";
                                    } else if (difference < 0) {
                                        // Nếu database ít hơn tính toán, có thể do voucher đã được áp dụng
                                        voucherDiscount = Math.abs(difference);
                                        voucherInfo = "Voucher đã áp dụng ";
                                    }
                                }
                                %>
                                <% if (voucherDiscount > 0) { %>
                                <tr>
                                    <td colspan="3" class="text-end">Giảm giá voucher:</td>
                                    <td class="text-end pe-3">
                                        <span class="text-success">-<%= currencyFormatter.format(voucherDiscount) %></span>
                                        <% if (!voucherInfo.isEmpty()) { %>
                                            <br><small class="text-muted"><%= voucherInfo %></small>
                                        <% } %>
                                    </td>
                                </tr>
                                <% } %>
                                <tr class="table-primary">
                                    <td colspan="3" class="text-end fw-bold fs-5">Tổng cộng:</td>
                                    <td class="text-end pe-3 fw-bold text-danger fs-5">
                                        <% 
                                        // Sử dụng voucherDiscount đã tính ở trên
                                        // Tính tổng cộng: Tạm tính + VAT - Voucher
                                        double finalTotal = total + (total * 0.1) - voucherDiscount;
                                        %>
                                        <%= currencyFormatter.format(finalTotal) %>
                                    </td>
                                </tr>
                            </tfoot>
                        </table>
                    </div>
                </div>
            </div>
            

            
            <!-- Nút quay lại -->
            <div class="text-center mt-4">
                <a href="userOrders.jsp" class="btn btn-secondary">
                    <i class="bi bi-arrow-left"></i> Quay lại danh sách đơn hàng
                </a>
            </div>
        </div>
    </div>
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
                    <li class="mb-2"><a href="about.jsp"><i class="bi bi-info-circle me-2"></i>Giới thiệu</a></li>
                    <li class="mb-2"><a href="news-list.jsp"><i class="bi bi-newspaper me-2"></i>Tin tức</a></li>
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
                    <li class="mb-2"><i class="bi bi-geo-alt me-2"></i> 68 Nguyễn Chí Thanh, Phường Láng, Hà Nội</li>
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
                <p class="mb-0 small">&copy; 2025 DKShop. Tất cả quyền được bảo lưu.</p>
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
});
</script>
</body>
</html>

