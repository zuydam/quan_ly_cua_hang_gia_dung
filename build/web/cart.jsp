<%@ page import="java.util.*, model.CartItem, java.text.NumberFormat, java.util.Locale" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="dao.CategoryDAO" %>
<%@ page import="dao.CartDAO" %>
<%@ page import="dao.ColorDAO" %>
<%-- ProductVariantDAO removed --%>
<%@ page import="model.Category" %>
<%@ page import="model.ProductImage" %>
<%@ page import="model.Color" %>
<%@ page import="dao.ProductImageDAO" %>
<%-- ProductVariant removed --%>
<%@ page import="dao.VoucherDAO" %>
<%@ page import="model.Voucher" %>
<%@ taglib prefix="t" tagdir="/WEB-INF/tags" %>
<%
    // Lấy user ID từ session
    Integer userId = (Integer) session.getAttribute("userId");
    
    // Lấy giỏ hàng từ session hoặc database
    List<CartItem> cart;
    if (userId != null) {
        // Nếu đã đăng nhập, lấy từ database
        CartDAO cartDAO = new CartDAO();
        cart = cartDAO.getCartByUserId(userId);
    } else {
        // Nếu chưa đăng nhập, lấy từ session
        cart = (List<CartItem>) session.getAttribute("cart");
        if (cart == null) {
            cart = new ArrayList<>();
        }
    }

    // Tạo đối tượng định dạng tiền tệ
    Locale localeVN = new Locale("vi", "VN");
    NumberFormat currencyFormatter = NumberFormat.getCurrencyInstance(localeVN);

    // Khởi tạo các DAO cần thiết cho toàn bộ JSP
    CategoryDAO categoryDAO = new CategoryDAO();
    ColorDAO colorDAO = new ColorDAO();
    VoucherDAO voucherDAO = new VoucherDAO();

    // Tính tổng tiền
    double total = 0;
    for (CartItem item : cart) {
        double unitPrice = item.getProduct().getPrice();
        double lineTotal = unitPrice * item.getQuantity();
        total += lineTotal;
    }

    String username = (String) session.getAttribute("username");
    List<Category> categoryList = categoryDAO.getActiveCategories();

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

    List<Voucher> availableVouchers = voucherDAO.getAllVouchers();
    String selectedDiscountCode = request.getParameter("discountCode");
    if (selectedDiscountCode == null) {
        selectedDiscountCode = (String) session.getAttribute("discountCode");
    }
    String receiverName = "";
    String phone = "";
    String address = "";
    if (userId != null) {
        dao.UserDAO userDAO = new dao.UserDAO();
        model.User user = userDAO.getUserById(userId);
        if (user != null) {
            receiverName = (user.getFullName() != null && !user.getFullName().isEmpty()) ? user.getFullName() : (user.getUsername() != null ? user.getUsername() : "");
            phone = user.getPhone() != null ? user.getPhone() : "";
            address = user.getAddress() != null ? user.getAddress() : "";
        }
    }

    double modalTotalAmount = total * 1.1;
    if (selectedDiscountCode != null && !selectedDiscountCode.isEmpty()) {
        Voucher selectedVoucher = voucherDAO.getVoucherByCode(selectedDiscountCode);
        double voucherDiscount = 0;
        if (selectedVoucher != null && "active".equals(selectedVoucher.getStatus()) && selectedVoucher.getQuantity() > 0) {
            if (total >= selectedVoucher.getMinOrderValue().doubleValue()) {
                if ("percent".equals(selectedVoucher.getDiscountType())) {
                    voucherDiscount = total * selectedVoucher.getDiscountValue().doubleValue() / 100.0;
                    if (selectedVoucher.getMaxDiscountValue() != null && voucherDiscount > selectedVoucher.getMaxDiscountValue().doubleValue()) {
                        voucherDiscount = selectedVoucher.getMaxDiscountValue().doubleValue();
                    }
                } else if ("fixed".equals(selectedVoucher.getDiscountType())) {
                    voucherDiscount = selectedVoucher.getDiscountValue().doubleValue();
                    if (selectedVoucher.getMaxDiscountValue() != null && voucherDiscount > selectedVoucher.getMaxDiscountValue().doubleValue()) {
                        voucherDiscount = selectedVoucher.getMaxDiscountValue().doubleValue();
                    }
                }
                if (voucherDiscount > total) voucherDiscount = total;
            }
        }
        modalTotalAmount = modalTotalAmount - voucherDiscount;
        if (modalTotalAmount < 0) modalTotalAmount = 0;
    }
%>

<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Giỏ hàng - DKShop</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.css" rel="stylesheet">
    <link href="css/chat-widget.css" rel="stylesheet">
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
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

        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }

        body {
            font-family: 'Poppins', -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, sans-serif;
            background-color: var(--bg-light);
            color: var(--text-dark);
            line-height: 1.6;
        }

        /* === NAVBAR === */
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

        .search-form {
            position: relative;
            max-width: 300px;
        }

        .search-form .form-control {
            border-radius: 25px;
            border: 2px solid #e5e7eb;
            padding: 0.5rem 1rem 0.5rem 2.5rem;
            transition: var(--transition);
        }

        .search-form .form-control:focus {
            border-color: var(--primary-color);
            box-shadow: 0 0 0 3px rgba(37, 99, 235, 0.1);
        }

        .search-form .btn {
            position: absolute;
            left: 0.5rem;
            top: 50%;
            transform: translateY(-50%);
            background: none;
            border: none;
            color: var(--text-light);
        }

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
        }

        /* === CART SECTION === */
        .cart-section {
            padding: 3rem 0;
        }

        .page-header {
            background: linear-gradient(135deg, var(--primary-color), var(--secondary-color));
            color: white;
            padding: 2rem 0;
            margin-bottom: 3rem;
        }

        .page-title {
            font-size: 2.5rem;
            font-weight: 800;
            margin-bottom: 0.5rem;
        }

        .page-subtitle {
            font-size: 1.1rem;
            opacity: 0.9;
        }

        .cart-item-card {
            background: var(--bg-white);
            border-radius: var(--border-radius);
            box-shadow: var(--shadow-sm);
            padding: 1.5rem;
            margin-bottom: 1.5rem;
            transition: var(--transition);
            border: 1px solid rgba(0, 0, 0, 0.05);
        }

        .cart-item-card:hover {
            box-shadow: var(--shadow-md);
            transform: translateY(-2px);
        }

        .cart-item-image {
            width: 120px;
            height: 120px;
            object-fit: cover;
            border-radius: var(--border-radius);
            border: 2px solid #e5e7eb;
            transition: var(--transition);
        }

        .cart-item-image:hover {
            transform: scale(1.05);
        }

        .cart-item-details h5 {
            font-weight: 600;
            color: var(--text-dark);
            margin-bottom: 0.5rem;
        }

        .cart-item-price {
            font-weight: 700;
            font-size: 1.25rem;
            color: var(--primary-color);
            margin-bottom: 1rem;
        }

        .quantity-control {
            max-width: 150px;
        }

        .quantity-input {
            text-align: center;
            font-weight: 600;
            border: 2px solid #e5e7eb;
            border-radius: 25px;
            padding: 0.5rem;
            transition: var(--transition);
        }

        .quantity-input:focus {
            border-color: var(--primary-color);
            box-shadow: 0 0 0 3px rgba(37, 99, 235, 0.1);
        }

        .quantity-btn {
            width: 35px;
            height: 35px;
            border-radius: 50%;
            border: 2px solid #e5e7eb;
            background: var(--bg-white);
            color: var(--text-dark);
            display: flex;
            align-items: center;
            justify-content: center;
            transition: var(--transition);
            margin: 0 0.25rem;
        }

        .quantity-btn:hover:not(:disabled) {
            background: var(--primary-color);
            color: white;
            border-color: var(--primary-color);
            transform: scale(1.1);
        }

        .quantity-btn:disabled {
            opacity: 0.5;
            cursor: not-allowed;
        }

        .stock-info {
            font-size: 0.875rem;
            padding: 0.5rem 1rem;
            border-radius: 20px;
            font-weight: 500;
            margin-top: 0.5rem;
        }

        .stock-warning {
            background: #fef3c7;
            color: #92400e;
        }

        .stock-success {
            background: #d1fae5;
            color: #065f46;
        }

        .stock-out {
            background: #fee2e2;
            color: #991b1b;
        }

        .order-summary {
            background: var(--bg-white);
            border-radius: var(--border-radius);
            box-shadow: var(--shadow-md);
            padding: 2rem;
            position: sticky;
            top: 2rem;
        }

        .summary-title {
            font-size: 1.5rem;
            font-weight: 700;
            color: var(--text-dark);
            margin-bottom: 1.5rem;
            padding-bottom: 1rem;
            border-bottom: 2px solid #e5e7eb;
        }

        .summary-item {
            display: flex;
            justify-content: space-between;
            align-items: center;
            padding: 0.75rem 0;
            border-bottom: 1px solid #f3f4f6;
        }

        .summary-item:last-child {
            border-bottom: none;
            font-weight: 700;
            font-size: 1.25rem;
            color: var(--primary-color);
        }

        .empty-cart {
            text-align: center;
            padding: 4rem 2rem;
            background: var(--bg-white);
            border-radius: var(--border-radius);
            box-shadow: var(--shadow-sm);
        }

        .empty-cart-icon {
            font-size: 4rem;
            color: var(--text-light);
            margin-bottom: 1.5rem;
        }

        .empty-cart h3 {
            color: var(--text-dark);
            margin-bottom: 1rem;
        }

        .empty-cart p {
            color: var(--text-light);
            margin-bottom: 2rem;
        }

        /* === BUTTONS === */
        .btn-primary {
            background: linear-gradient(135deg, var(--primary-color), #1d4ed8);
            border: none;
            border-radius: 25px;
            padding: 0.75rem 1.5rem;
            font-weight: 600;
            transition: var(--transition);
        }

        .btn-primary:hover {
            transform: translateY(-2px);
            box-shadow: var(--shadow-md);
        }

        .btn-danger {
            background: linear-gradient(135deg, var(--accent-color), #dc2626);
            border: none;
            border-radius: 25px;
            padding: 0.75rem 1.5rem;
            font-weight: 600;
            transition: var(--transition);
        }

        .btn-danger:hover {
            transform: translateY(-2px);
            box-shadow: var(--shadow-md);
        }

        .btn-outline-primary {
            border: 2px solid var(--primary-color);
            color: var(--primary-color);
            border-radius: 25px;
            padding: 0.75rem 1.5rem;
            font-weight: 600;
            transition: var(--transition);
        }

        .btn-outline-primary:hover {
            background: var(--primary-color);
            color: white;
            transform: translateY(-2px);
        }

        /* === MODAL === */
        .modal-content {
            border-radius: var(--border-radius);
            border: none;
            box-shadow: var(--shadow-lg);
        }

        .modal-header {
            border-bottom: 1px solid #e5e7eb;
            padding: 1.5rem;
        }

        .modal-body {
            padding: 1.5rem;
        }

        .modal-footer {
            border-top: 1px solid #e5e7eb;
            padding: 1.5rem;
        }

        /* === RESPONSIVE === */
        @media (max-width: 768px) {
            .cart-item-card {
                padding: 1rem;
            }
            
            .cart-item-image {
                width: 80px;
                height: 80px;
            }
            
            .order-summary {
                position: static;
                margin-top: 2rem;
            }
            
            .page-title {
                font-size: 2rem;
            }
        }

        /* === ANIMATIONS === */
        @keyframes fadeInUp {
            from {
                opacity: 0;
                transform: translateY(30px);
            }
            to {
                opacity: 1;
                transform: translateY(0);
            }
        }

        .cart-item-card {
            animation: fadeInUp 0.6s ease-out;
        }
    </style>
</head>
<body>

    <header>
        <nav class="navbar navbar-expand-lg sticky-top">
            <div class="container">
                <a class="navbar-brand" href="index.jsp">
                    <i class="bi bi-shop me-2"></i>DKShop
                </a>
                
                <button class="navbar-toggler border-0" type="button" data-bs-toggle="collapse" data-bs-target="#navbarNav">
                    <span class="navbar-toggler-icon"></span>
                </button>
                
                <div class="collapse navbar-collapse" id="navbarNav">
                    <ul class="navbar-nav mx-auto">
                        <li class="nav-item">
                            <a class="nav-link" href="index.jsp">
                                <i class="bi bi-house me-1"></i>Trang Chủ
                            </a>
                        </li>
                        <li class="nav-item dropdown">
                            <a class="nav-link dropdown-toggle" href="#" id="navbarDropdown" role="button" data-bs-toggle="dropdown">
                                <i class="bi bi-grid me-1"></i>Sản Phẩm
                            </a>
                            <ul class="dropdown-menu shadow-lg border-0" aria-labelledby="navbarDropdown">
                                <% if (categoryList != null && !categoryList.isEmpty()) { %>
                                    <% for (Category cat : categoryList) { %>
                                        <li>
                                            <a class="dropdown-item py-2" href="products.jsp?category=<%=cat.getId()%>">
                                                <i class="bi bi-tag me-2"></i><%=cat.getName()%>
                                            </a>
                                        </li>
                                    <% } %>
                                <% } else { %>
                                    <li><span class="dropdown-item-text text-muted">Không có danh mục</span></li>
                                <% } %>
                            </ul>
                        </li>
                        <li class="nav-item"><a class="nav-link" href="about.jsp">Giới thiệu</a></li>
                        <li class="nav-item">
                            <a class="nav-link" href="#">
                                <i class="bi bi-newspaper me-1"></i>Tin Tức
                            </a>
                        </li>
                        <li class="nav-item">
                            <a class="nav-link" href="#">
                                <i class="bi bi-telephone me-1"></i>Liên Hệ
                            </a>
                        </li>
                    </ul>
                    
                    <div class="d-flex align-items-center gap-3">
                        <form action="search.jsp" method="get" class="search-form me-3">
                            <button type="submit" class="btn">
                                <i class="bi bi-search"></i>
                            </button>
                            <input class="form-control" type="search" name="query" placeholder="Tìm kiếm sản phẩm..." aria-label="Search">
                        </form>
                        
                        <div class="action-icons d-flex align-items-center gap-2">
                            <a href="cart.jsp" data-bs-toggle="tooltip" title="Giỏ hàng">
                                <i class="bi bi-cart3"></i>
                                <span class="badge"><%= cartCount %></span>
                            </a>
                            <a href="favorite.jsp" data-bs-toggle="tooltip" title="Yêu thích">
                                <i class="bi bi-heart"></i>
                                <span class="badge"><%= favoriteCount %></span>
                            </a>
                            
                            <% if (username != null) { %>
                                <a href="userOrders.jsp" data-bs-toggle="tooltip" title="Đơn hàng của tôi">
                                    <i class="bi bi-bag-check"></i>
                                </a>
                                <div class="dropdown">
                                    <a href="#" class="dropdown-toggle" id="userDropdown" role="button" data-bs-toggle="dropdown">
                                        <i class="bi bi-person-circle"></i>
                                    </a>
                                    <ul class="dropdown-menu dropdown-menu-end shadow-lg border-0" aria-labelledby="userDropdown">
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
                                <a href="login.jsp" data-bs-toggle="tooltip" title="Đăng nhập">
                                    <i class="bi bi-person-circle"></i>
                                </a>
                            <% } %>
                        </div>
                    </div>
                </div>
            </div>
        </nav>
    </header>

    <section class="page-header">
        <div class="container">
            <div class="d-flex align-items-center">
                <a href="index.jsp" class="btn btn-outline-light me-3">
                    <i class="bi bi-arrow-left"></i>
                </a>
                <div>
                    <h1 class="page-title">🛒 Giỏ hàng của bạn</h1>
                    <p class="page-subtitle">Quản lý sản phẩm trong giỏ hàng và tiến hành thanh toán</p>
    </div>
            </div>
        </div>
    </section>

    <section class="cart-section">
        <div class="container">
    <% if (cart.isEmpty()) { %>
                <div class="empty-cart">
                    <div class="empty-cart-icon">
                        <i class="bi bi-cart-x"></i>
                    </div>
                    <h3>Giỏ hàng trống</h3>
                    <p>Bạn chưa có sản phẩm nào trong giỏ hàng. Hãy khám phá các sản phẩm tuyệt vời của chúng tôi!</p>
                    <a href="index.jsp" class="btn btn-primary btn-lg">
                        <i class="bi bi-shop me-2"></i>Tiếp tục mua sắm
                    </a>
        </div>
    <% } else { %>
                <div class="row">
            <div class="col-lg-8">
                        <div class="cart-items">
                            <!-- Checkbox chọn tất cả -->
                            <div class="cart-item-card mb-3">
                                <div class="row align-items-center">
                                    <div class="col-md-1">
                                        <div class="form-check">
                                            <input class="form-check-input" type="checkbox" id="selectAll" onchange="toggleSelectAll()">
                                            <label class="form-check-label" for="selectAll">
                                                <strong>Chọn tất cả</strong>
                                            </label>
                                        </div>
                                    </div>
                                    <div class="col-md-11">
                                        <button type="button" class="btn btn-outline-danger btn-sm" onclick="removeSelectedItems()">
                                            <i class="bi bi-trash me-2"></i>Xóa sản phẩm đã chọn
                                        </button>
                                    </div>
                                </div>
                            </div>
                            
                            <% for (CartItem item : cart) { %>
                                <div class="cart-item-card">
                                    <div class="row align-items-center">
                                        <div class="col-md-1">
                                            <div class="form-check">
                                                                                            <input class="form-check-input item-checkbox" type="checkbox" 
                                                   id="item<%= item.getProduct().getId() %>" 
                                                   value="<%= item.getProduct().getId() %>"
                                                   onchange="console.log('Checkbox changed for product:', this.value); updateSelectedItems();">
                                                <label class="form-check-label" for="item<%= item.getProduct().getId() %>"></label>
                                            </div>
                                        </div>
                                        <div class="col-md-2 col-4">
                                            <%
                                                dao.ProductImageDAO imageDAO = new dao.ProductImageDAO();
                                                model.ProductImage mainImage = imageDAO.getMainImage(item.getProduct().getId());
                                                String imageUrl = mainImage != null ? mainImage.getImageUrl() : "Anh/no-image.png";
                                            %>
                                            <img src="<%= imageUrl %>" alt="<%= item.getProduct().getName() %>" class="cart-item-image">
                                        </div>
                                        <div class="col-md-3 col-8">
                                            <div class="cart-item-details">
                                                <h5><%= item.getProduct().getName() %></h5>
                                                <p class="cart-item-price"><%= currencyFormatter.format(item.getProduct().getPrice()) %></p>
                                            </div>
                                        </div>
                                        <div class="col-md-3 col-6">
                                            <div class="quantity-control d-flex align-items-center justify-content-center">
                                                <button class="quantity-btn" onclick="updateQuantity(<%= item.getProduct().getId() %>, -1)" 
                                                        <%= item.getQuantity() <= 1 ? "disabled" : "" %>>
                                                    <i class="bi bi-dash"></i>
                                                </button>
                                                <input type="number" class="form-control quantity-input mx-2" 
                                                       value="<%= item.getQuantity() %>" min="1" max="999" 
                                                       onchange="updateQuantityDirect(<%= item.getProduct().getId() %>, this.value)">
                                                <button class="quantity-btn" onclick="updateQuantity(<%= item.getProduct().getId() %>, 1)">
                                                    <i class="bi bi-plus"></i>
                                                </button>
                                            </div>
                                        </div>
                                        <div class="col-md-2 col-6 text-center">
                                            <p class="fw-bold text-primary" data-line-total="<%= item.getProduct().getId() %>">
                                                <%= currencyFormatter.format(item.getProduct().getPrice() * item.getQuantity()) %>
                                            </p>
                                        </div>
                                        <div class="col-md-1 col-12 text-center">
                                            <form action="CartServlet" method="get" class="d-inline">
                                                <input type="hidden" name="action" value="remove">
                                                <input type="hidden" name="id" value="<%= item.getProduct().getId() %>">
                                                <button type="submit" class="btn btn-outline-danger btn-sm" 
                                                        onclick="return confirm('Bạn có chắc muốn xóa sản phẩm này?')">
                                                    <i class="bi bi-trash"></i>
                                                </button>
                                            </form>
                                        </div>
                                    </div>
                                </div>
                            <% } %>
                </div>
            </div>

            <div class="col-lg-4">
                        <div class="order-summary">
                            <h3 class="summary-title">
                                <i class="bi bi-receipt me-2"></i>Tổng đơn hàng
                            </h3>
                            
                            <div class="summary-item">
                                <span>Tạm tính:</span>
                                <span id="cart-subtotal"><%= currencyFormatter.format(total) %></span>
                            </div>
                            <div class="summary-item">
                                <span>Sản phẩm đã chọn:</span>
                                <span id="selected-count">0</span>
                            </div>
                            <div class="summary-item">
                                <span>Phí vận chuyển:</span>
                                <span>Miễn phí</span>
                            </div>
                            <div class="summary-item">
                                <span>Thuế VAT:</span>
                                <span id="cart-vat"><%= currencyFormatter.format(total * 0.1) %></span>
                            </div>
                            <div class="summary-item">
                                <label for="voucherSelect" class="form-label">Chọn voucher:</label>
                                <div class="input-group mb-2">
                                    <select id="voucherSelect" name="discountCode" class="form-select">
                                        <option value="">-- Không áp dụng --</option>
                                        <% for (Voucher v : availableVouchers) {
                                            if ("active".equals(v.getStatus()) && v.getQuantity() > 0 && (v.getStartDate() == null || v.getStartDate().before(new java.util.Date())) && (v.getEndDate() == null || v.getEndDate().after(new java.util.Date()))) { %>
                                        <option value="<%= v.getCode() %>" 
                                                data-discount-type="<%= v.getDiscountType() %>"
                                                data-discount-value="<%= v.getDiscountValue() %>"
                                                data-max-discount="<%= v.getMaxDiscountValue() != null ? v.getMaxDiscountValue() : "" %>"
                                                data-min-order="<%= v.getMinOrderValue() %>"
                                                <%= request.getParameter("discountCode") != null && request.getParameter("discountCode").equals(v.getCode()) ? "selected" : "" %>>
                                            <%= v.getCode() %> - <%= v.getDescription() %> (<%= "percent".equals(v.getDiscountType()) ? (v.getDiscountValue() + "%") : currencyFormatter.format(v.getDiscountValue()) %>)
                                        </option>
                                    <% }} %>
                                    </select>
                                    <button id="applyVoucherBtn" type="button" class="btn btn-outline-primary btn-sm">Áp dụng</button>
                                </div>
                            </div>
                            <%
                                // Tính giảm giá tạm tính nếu có mã voucher
                                double voucherDiscount = 0;
                                String discountCode = request.getParameter("discountCode");
                                if (discountCode != null && !discountCode.isEmpty()) {
                                    Voucher selectedVoucher = voucherDAO.getVoucherByCode(discountCode);
                                    if (selectedVoucher != null && "active".equals(selectedVoucher.getStatus()) && selectedVoucher.getQuantity() > 0) {
                                        if (total >= selectedVoucher.getMinOrderValue().doubleValue()) {
                                            if ("percent".equals(selectedVoucher.getDiscountType())) {
                                                voucherDiscount = total * selectedVoucher.getDiscountValue().doubleValue() / 100.0;
                                                if (selectedVoucher.getMaxDiscountValue() != null && voucherDiscount > selectedVoucher.getMaxDiscountValue().doubleValue()) {
                                                    voucherDiscount = selectedVoucher.getMaxDiscountValue().doubleValue();
                                                }
                                            } else if ("fixed".equals(selectedVoucher.getDiscountType())) {
                                                voucherDiscount = selectedVoucher.getDiscountValue().doubleValue();
                                                if (selectedVoucher.getMaxDiscountValue() != null && voucherDiscount > selectedVoucher.getMaxDiscountValue().doubleValue()) {
                                                    voucherDiscount = selectedVoucher.getMaxDiscountValue().doubleValue();
                                                }
                                            }
                                            if (voucherDiscount > total) voucherDiscount = total;
                                        }
                                    }
                                }
                            %>
                            <% if (voucherDiscount > 0) { %>
                            <div id="voucher-discount-row" class="summary-item text-success" style="display:block;">
                                <span>Giảm giá voucher:</span>
                                <span id="cart-voucher">-<%= currencyFormatter.format(voucherDiscount) %></span>
                            </div>
                            <% } %>
                        <% if (voucherDiscount <= 0) { %>
                            <div id="voucher-discount-row" class="summary-item text-success" style="display:none;">
                                <span>Giảm giá voucher:</span>
                                <span id="cart-voucher"></span>
                            </div>
                        <% } %>
                            <div class="summary-item">
                                <span>Tổng cộng sau giảm:</span>
                                <span id="cart-total" class="fw-bold text-primary"><%= currencyFormatter.format((total * 1.1) - voucherDiscount) %></span>
                            </div>
                            
                            <!-- Nút mở modal checkout -->
                            <button type="button" class="btn btn-primary w-100 mb-3" id="checkoutBtn" 
                                    data-bs-toggle="modal" data-bs-target="#checkoutModal" disabled>
                                <i class="bi bi-credit-card me-2"></i>Tiến hành thanh toán
                            </button>
                            

                            <a href="index.jsp" class="btn btn-outline-primary w-100">
                                <i class="bi bi-arrow-left me-2"></i>Tiếp tục mua sắm
                            </a>
                </div>
            </div>
        </div>
    <% } %>
</div>
    </section>

    <!-- Modal Checkout -->
<div class="modal fade" id="checkoutModal" tabindex="-1" aria-labelledby="checkoutModalLabel" aria-hidden="true">
      <div class="modal-dialog modal-lg modal-dialog-centered">
        <div class="modal-content">
            <div class="modal-header">
            <h5 class="modal-title" id="checkoutModalLabel">Xác nhận đặt hàng</h5>
            <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
            </div>
          <form action="CheckoutServlet" method="post">
            <div class="modal-body">
              <div class="row mb-4">
                <div class="col-md-7">
                  <h6>Thông tin sản phẩm</h6>
                  <table class="table table-bordered" id="checkoutTable">
                    <thead>
                      <tr>
                        <th>Sản phẩm</th>
                        <th>Số lượng</th>
                        <th>Đơn giá</th>
                        <th>Thành tiền</th>
                      </tr>
                    </thead>
                    <tbody id="checkoutTableBody">
                      <% for (CartItem item : cart) { %>
                      <tr data-product-id="<%= item.getProduct().getId() %>" style="display: none;">
                        <td>
                          <div class="d-flex align-items-center">
                            <%
                            ProductImageDAO imageDAO = new ProductImageDAO();
                            ProductImage mainImage = imageDAO.getMainImage(item.getProduct().getId());
                            String imageUrl = mainImage != null ? mainImage.getImageUrl() : "Anh/no-image.png";
                            %>
                            <img src="<%= imageUrl %>" 
                                 alt="<%= item.getProduct().getName() %>" 
                                 class="me-2" 
                                 style="width: 40px; height: 40px; object-fit: cover; border-radius: 4px;">
                            <div>
                              <strong><%= item.getProduct().getName() %></strong>
                              <% if (item.getProduct().getBrandName() != null) { %>
                                <br><small class="text-muted"><%= item.getProduct().getBrandName() %></small>
                              <% } %>
                            </div>
                          </div>
                        </td>
                        <td class="text-center"><%= item.getQuantity() %></td>
                        <td class="text-end"><%= currencyFormatter.format(item.getProduct().getPrice()) %></td>
                        <td class="text-end fw-bold"><%= currencyFormatter.format(item.getProduct().getPrice() * item.getQuantity()) %></td>
                      </tr>
                      <% } %>
                    </tbody>
                  </table>
                  <div class="mb-3">
                    <label for="modalDiscountCode" class="form-label">Chọn voucher:</label>
                    <select id="modalDiscountCode" name="discountCode" class="form-select">
                      <option value="">-- Không áp dụng --</option>
                      <% for (Voucher v : availableVouchers) {
                        if ("active".equals(v.getStatus()) && v.getQuantity() > 0 && (v.getStartDate() == null || v.getStartDate().before(new java.util.Date())) && (v.getEndDate() == null || v.getEndDate().after(new java.util.Date()))) { %>
                      <option value="<%= v.getCode() %>" <%= selectedDiscountCode != null && selectedDiscountCode.equals(v.getCode()) ? "selected" : "" %>>
                        <%= v.getCode() %> - <%= v.getDescription() %> (<%= "percent".equals(v.getDiscountType()) ? (v.getDiscountValue() + "%") : currencyFormatter.format(v.getDiscountValue()) %>)
                      </option>
                      <% }} %>
                    </select>
                </div>
                  <div class="mb-3">
                    <label class="form-label">Ghi chú cho đơn hàng:</label>
                    <textarea name="note" class="form-control" rows="2"></textarea>
            </div>
            </div>
                <div class="col-md-5">
                  <h6>Thông tin nhận hàng</h6>
                  <div class="mb-3">
                    <label class="form-label">Họ tên người nhận:</label>
                    <input type="text" name="receiverName" class="form-control" value="<%= receiverName %>" required>
    </div>
                  <div class="mb-3">
                    <label class="form-label">Số điện thoại:</label>
                    <input type="text" name="phone" class="form-control" value="<%= phone %>" required>
</div>
                  <div class="mb-3">
                    <label class="form-label">Địa chỉ nhận hàng:</label>
                    <input type="text" name="address" class="form-control" value="<%= address %>" required>
            </div>
                  <div class="mb-3">
                    <label class="form-label">Phương thức thanh toán:</label>
                    <div class="form-check">
                      <input class="form-check-input" type="radio" name="paymentMethod" id="cod" value="COD" checked>
                      <label class="form-check-label" for="cod">Thanh toán khi nhận hàng (COD)</label>
            </div>
                    <div class="form-check">
                      <input class="form-check-input" type="radio" name="paymentMethod" id="bank" value="BANK">
                      <label class="form-check-label" for="bank">Chuyển khoản ngân hàng</label>
            </div>
            </div>
                  <div class="mb-3">
                    <label class="form-label">Tổng cộng (đã gồm VAT):</label>
                    <div class="h5 text-primary"><%= currencyFormatter.format(total * 1.1) %></div>
        </div>
                  <input type="hidden" name="totalAmount" value="<%= modalTotalAmount %>">
    </div>
              </div>
            </div>
            <div class="modal-footer">
              <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Hủy</button>
              <button type="submit" class="btn btn-success">Xác nhận đặt hàng</button>
            </div>
          </form>
        </div>
      </div>
    </div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
<script>
        // Hàm cập nhật số lượng sản phẩm
        function updateQuantity(productId, change) {
            const input = document.querySelector('input[onchange*="' + productId + '"]');
            let newQuantity = parseInt(input.value) + change;
            
            if (newQuantity < 1) newQuantity = 1;
            if (newQuantity > 999) newQuantity = 999;
            
            input.value = newQuantity;
            updateQuantityDirect(productId, newQuantity);
        }

        // Hàm cập nhật số lượng trực tiếp
        function updateQuantityDirect(productId, quantity) {
    fetch('CartServlet', {
        method: 'POST',
                headers: {
                    'Content-Type': 'application/x-www-form-urlencoded',
                    'X-Requested-With': 'XMLHttpRequest'
                },
                body: 'action=update&id=' + productId + '&quantity=' + quantity
            })
            .then(response => {
                const contentType = response.headers.get('content-type') || '';
                if (contentType.includes('application/json')) {
                    return response.json();
                } else {
                    throw new Error('Server trả về dữ liệu không phải JSON');
                }
            })
    .then(data => {
                console.log('Response data:', data); // Debug log
                if (data.success) {
                    // Cập nhật tổng tiền động, không reload trang
                    if (data.subtotalFormatted) {
                        document.getElementById('cart-subtotal').innerText = data.subtotalFormatted;
                    }
                    if (data.vatFormatted) {
                        document.getElementById('cart-vat').innerText = data.vatFormatted;
                    }
                    if (document.getElementById('voucher-discount-row')) {
                        if (data.voucherDiscountFormatted && data.voucherDiscountFormatted !== '₫0' && data.voucherDiscountFormatted !== '0 ₫' && data.voucherDiscountFormatted !== '0 VND' && data.voucherDiscountFormatted !== '₫0.00') {
                            document.getElementById('voucher-discount-row').style.display = 'block';
                            document.getElementById('cart-voucher').innerText = '-' + data.voucherDiscountFormatted;
                        } else {
                            document.getElementById('voucher-discount-row').style.display = 'none';
                            document.getElementById('cart-voucher').innerText = '';
                        }
                    }
                    if (data.totalFormatted) {
                        document.getElementById('cart-total').innerText = data.totalFormatted;
                    }
                    // Nếu muốn cập nhật lại giá từng sản phẩm, có thể thêm đoạn này
                    if (data.lineTotals) {
                        for (const [productId, lineTotal] of Object.entries(data.lineTotals)) {
                            const priceElem = document.querySelector('[data-line-total="' + productId + '"]');
                            if (priceElem) priceElem.innerText = lineTotal;
                        }
                    }
                } else {
                    console.error('Server error:', data.message); // Debug log
                    alert(data.message || 'Có lỗi xảy ra khi cập nhật số lượng!');
                }
    })
    .catch(error => {
                console.error('Error:', error);
                alert('Có lỗi xảy ra khi cập nhật số lượng!');
            });
        }

        // Khởi tạo tooltips
        document.addEventListener('DOMContentLoaded', function() {
            var tooltipTriggerList = [].slice.call(document.querySelectorAll('[data-bs-toggle="tooltip"]'));
            tooltipTriggerList.forEach(function (tooltipTriggerEl) {
                new bootstrap.Tooltip(tooltipTriggerEl);
            });
        });

        // Hàm chọn tất cả sản phẩm
        function toggleSelectAll() {
            const selectAllCheckbox = document.getElementById('selectAll');
            const itemCheckboxes = document.querySelectorAll('.item-checkbox');
            
            itemCheckboxes.forEach(checkbox => {
                checkbox.checked = selectAllCheckbox.checked;
            });
            
            updateSelectedItems();
        }

        // Hàm cập nhật số sản phẩm đã chọn
        function updateSelectedItems() {
            const itemCheckboxes = document.querySelectorAll('.item-checkbox');
            const selectAllCheckbox = document.getElementById('selectAll');
            const selectedCount = document.getElementById('selected-count');
            const checkoutBtn = document.getElementById('checkoutBtn');
            
            console.log('Found itemCheckboxes:', itemCheckboxes.length); // Debug
            console.log('All line total elements:', document.querySelectorAll('[data-line-total]')); // Debug
            
            // Debug: Kiểm tra giá trị data-line-total của từng element
            document.querySelectorAll('[data-line-total]').forEach((el, index) => {
                console.log(`Line total element ${index}:`, el.getAttribute('data-line-total'), el.innerText);
            });
            
            let selectedItems = 0;
            let totalSelected = 0;
            
            itemCheckboxes.forEach((checkbox, index) => {
                console.log(`Checkbox ${index}:`, checkbox.value, checkbox.checked); // Debug
                if (checkbox.checked) {
                    selectedItems++;
                    // Tính tổng tiền của sản phẩm được chọn
                    const productId = checkbox.value;
                    console.log('Looking for element with data-line-total:', productId); // Debug
                    
                    // Thử cách khác để tìm element
                    let lineTotalElement = document.querySelector(`[data-line-total="${productId}"]`);
                    console.log('First attempt result:', lineTotalElement); // Debug
                    
                    if (!lineTotalElement) {
                        // Thử tìm bằng cách khác
                        const allLineTotalElements = document.querySelectorAll('[data-line-total]');
                        console.log('All line total elements:', allLineTotalElements); // Debug
                        
                        lineTotalElement = Array.from(allLineTotalElements).find(el => {
                            const attrValue = el.getAttribute('data-line-total');
                            console.log('Comparing:', attrValue, 'with:', productId, 'type:', typeof attrValue, typeof productId); // Debug
                            return attrValue === productId;
                        });
                        console.log('Second attempt result:', lineTotalElement); // Debug
                    }
                    
                    console.log('Found lineTotalElement:', lineTotalElement); // Debug
                    if (lineTotalElement) {
                        const lineTotalText = lineTotalElement.innerText;
                        console.log('Product ID:', productId, 'Line total text:', lineTotalText); // Debug
                        // Parse số tiền từ format "1.000.000 ₫" hoặc "1,000,000 ₫"
                        const cleanText = lineTotalText.replace(/[^\d,.]/g, '').replace(/\./g, '').replace(/,/g, '');
                        const lineTotal = parseFloat(cleanText);
                        console.log('Clean text:', cleanText, 'Parsed total:', lineTotal); // Debug
                        if (!isNaN(lineTotal)) {
                            totalSelected += lineTotal;
                            console.log('Added to total:', lineTotal, 'New total:', totalSelected); // Debug
                        }
                    }
                }
            });
            
            // Cập nhật checkbox "Chọn tất cả"
            selectAllCheckbox.checked = selectedItems === itemCheckboxes.length;
            selectAllCheckbox.indeterminate = selectedItems > 0 && selectedItems < itemCheckboxes.length;
            
            // Cập nhật số lượng sản phẩm đã chọn
            selectedCount.innerText = selectedItems;
            
            // Bật/tắt nút thanh toán
            checkoutBtn.disabled = selectedItems === 0;
            
            // Cập nhật tổng tiền dựa trên sản phẩm được chọn
            updateSelectedTotal(totalSelected);
            
            // Cập nhật tổng tiền trong modal nếu modal đang mở
            if (document.getElementById('checkoutModal').classList.contains('show')) {
                updateModalTotal();
            }
            
            // Không tự động áp dụng voucher khi thay đổi sản phẩm được chọn
            // Voucher chỉ được áp dụng khi bấm nút "Áp dụng"
        }

        // Hàm cập nhật tổng tiền dựa trên sản phẩm được chọn
        function updateSelectedTotal(selectedTotal) {
            console.log('updateSelectedTotal called with:', selectedTotal); // Debug
            const subtotalElement = document.getElementById('cart-subtotal');
            const vatElement = document.getElementById('cart-vat');
            const totalElement = document.getElementById('cart-total');
            const voucherDiscountRow = document.getElementById('voucher-discount-row');
            const cartVoucherElement = document.getElementById('cart-voucher');
            
            console.log('Elements found:', {subtotalElement, vatElement, totalElement}); // Debug
            
            if (subtotalElement && vatElement && totalElement) {
                const vat = selectedTotal * 0.1;
                
                // Không tự động tính voucher discount khi thay đổi sản phẩm được chọn
                // Voucher chỉ được tính khi bấm nút "Áp dụng"
                let voucherDiscount = 0;
                
                const total = selectedTotal + vat - voucherDiscount;
                
                // Format tiền tệ
                const formatter = new Intl.NumberFormat('vi-VN', {
                    style: 'currency',
                    currency: 'VND'
                });
                
                subtotalElement.innerText = formatter.format(selectedTotal);
                vatElement.innerText = formatter.format(vat);
                
                // Cập nhật voucher discount row
                if (voucherDiscount > 0 && voucherDiscountRow && cartVoucherElement) {
                    voucherDiscountRow.style.display = 'block';
                    cartVoucherElement.innerText = '-' + formatter.format(voucherDiscount);
                } else if (voucherDiscountRow) {
                    voucherDiscountRow.style.display = 'none';
                }
                
                totalElement.innerText = formatter.format(total);
                
                console.log('Updated totals:', {
                    subtotal: formatter.format(selectedTotal),
                    vat: formatter.format(vat),
                    total: formatter.format(total)
                }); // Debug
            }
        }

        // Hàm hiển thị thông báo
        function showNotification(message, type = 'info') {
            console.log('showNotification called with:', {message, type, messageLength: message.length}); // Debug
            // Tạo notification element
            const notification = document.createElement('div');
            notification.className = `notification notification-${type}`;
            // Tạo title dựa trên type
            let title = 'ℹ️ Thông báo';
            if (type === 'success') {
                title = '✅ Thành công';
            } else if (type === 'error') {
                title = '❌ Lỗi';
            }
            console.log('Created title:', title, 'Title length:', title.length); // Debug
            
            // Tạo HTML đơn giản hơn
            const notificationHTML = '<div style="display: flex; justify-content: space-between; align-items: flex-start; gap: 15px;">' +
                '<div style="flex: 1; min-width: 0;">' +
                '<div style="color: white; font-weight: bold; font-size: 14px;">' + title + '</div>' +
                '<div style="color: white; font-size: 13px; margin-top: 5px; white-space: pre-line;">' + message + '</div>' +
                '</div>' +
                '<button onclick="this.parentElement.parentElement.remove()" style="color: white; background: none; border: none; font-size: 18px; cursor: pointer; flex-shrink: 0;">&times;</button>' +
                '</div>';
            
            console.log('Notification HTML:', notificationHTML); // Debug
            console.log('Message length:', message.length); // Debug
            console.log('Title length:', title.length); // Debug
            console.log('Message content:', message); // Debug
            console.log('Title content:', title); // Debug
            notification.innerHTML = notificationHTML;
            
            // Thêm CSS styles
            notification.style.cssText = `
                position: fixed;
                top: 20px;
                right: 20px;
                z-index: 9999;
                padding: 15px 20px;
                border-radius: 8px;
                color: white;
                font-weight: 500;
                box-shadow: 0 4px 12px rgba(0,0,0,0.15);
                max-width: 450px;
                min-width: 300px;
                word-wrap: break-word;
                animation: slideIn 0.3s ease-out;
                font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, sans-serif;
            `;
            
            // Màu sắc theo loại thông báo
            if (type === 'success') {
                notification.style.backgroundColor = '#28a745';
            } else if (type === 'error') {
                notification.style.backgroundColor = '#dc3545';
            } else if (type === 'info') {
                notification.style.backgroundColor = '#17a2b8';
            }
            
            // Thêm vào body
            document.body.appendChild(notification);
            
            // Test đã hoàn thành - notification system hoạt động tốt
            
            // Tự động xóa sau 5 giây
            setTimeout(() => {
                if (notification.parentElement) {
                    notification.style.animation = 'slideOut 0.3s ease-in';
                    setTimeout(() => {
                        if (notification.parentElement) {
                            notification.remove();
                        }
                    }, 300);
                }
            }, 5000);
            
            // Thêm CSS animations
            if (!document.getElementById('notification-styles')) {
                const style = document.createElement('style');
                style.id = 'notification-styles';
                style.textContent = `
                    @keyframes slideIn {
                        from {
                            transform: translateX(100%);
                            opacity: 0;
                        }
                        to {
                            transform: translateX(0);
                            opacity: 1;
                        }
                    }
                    @keyframes slideOut {
                        from {
                            transform: translateX(0);
                            opacity: 1;
                        }
                        to {
                            transform: translateX(100%);
                            opacity: 0;
                        }
                    }
                    .notification-content {
                        display: flex;
                        justify-content: space-between;
                        align-items: flex-start;
                        gap: 15px;
                    }
                    .notification-message {
                        flex: 1;
                        min-width: 0;
                    }
                    .notification-title {
                        font-weight: 600;
                        font-size: 14px;
                        margin-bottom: 5px;
                        opacity: 0.9;
                        color: white;
                        display: block;
                    }
                    .notification-text {
                        font-size: 13px;
                        line-height: 1.4;
                        white-space: pre-line;
                        word-wrap: break-word;
                        color: white;
                        display: block;
                        margin-top: 2px;
                    }
                    .notification-close {
                        background: none;
                        border: none;
                        color: white;
                        font-size: 18px;
                        cursor: pointer;
                        margin-left: 10px;
                        padding: 0;
                        line-height: 1;
                        flex-shrink: 0;
                    }
                    .notification-close:hover {
                        opacity: 0.8;
                    }
                `;
                document.head.appendChild(style);
            }
        }

        // Hàm reset hiển thị voucher
        function resetVoucherDisplay() {
            const voucherDiscountRow = document.getElementById('voucher-discount-row');
            const cartVoucherElement = document.getElementById('cart-voucher');
            const totalElement = document.getElementById('cart-total');
            const subtotalElement = document.getElementById('cart-subtotal');
            const vatElement = document.getElementById('cart-vat');
            
            if (voucherDiscountRow) {
                voucherDiscountRow.style.display = 'none';
            }
            
            if (subtotalElement && vatElement && totalElement) {
                const subtotalText = subtotalElement.innerText;
                const cleanSubtotalText = subtotalText.replace(/[^\d,.]/g, '').replace(/\./g, '').replace(/,/g, '');
                const subtotal = parseFloat(cleanSubtotalText);
                const vat = subtotal * 0.1;
                const total = subtotal + vat;
                
                const formatter = new Intl.NumberFormat('vi-VN', {
                    style: 'currency',
                    currency: 'VND'
                });
                
                vatElement.innerText = formatter.format(vat);
                totalElement.innerText = formatter.format(total);
            }
        }

        // Hàm kiểm tra tính hợp lệ và áp dụng voucher
        function validateAndApplyVoucher() {
            console.log('validateAndApplyVoucher called'); // Debug
            const voucherSelect = document.getElementById('voucherSelect');
            const subtotalElement = document.getElementById('cart-subtotal');
            
            if (!voucherSelect) {
                showNotification('Không thể tìm thấy dropdown voucher!', 'error');
                return;
            }
            
            // Xử lý trường hợp "Không áp dụng"
            if (!voucherSelect.value) {
                resetVoucherDisplay();
                showNotification('Đã bỏ áp dụng voucher!', 'info');
                return;
            }
            
            if (!subtotalElement) {
                showNotification('Không thể tìm thấy thông tin tổng tiền!', 'error');
                return;
            }
            
            // Lấy thông tin voucher từ data attributes
            const selectedOption = voucherSelect.options[voucherSelect.selectedIndex];
            const voucherCodeValue = selectedOption.value;
            console.log('Voucher code from value:', voucherCodeValue); // Debug
            const discountType = selectedOption.getAttribute('data-discount-type');
            const discountValue = parseFloat(selectedOption.getAttribute('data-discount-value'));
            const maxDiscount = selectedOption.getAttribute('data-max-discount');
            const minOrder = parseFloat(selectedOption.getAttribute('data-min-order'));
            
            // Lấy tổng tiền hiện tại
            const subtotalText = subtotalElement.innerText;
            const cleanSubtotalText = subtotalText.replace(/[^\d,.]/g, '').replace(/\./g, '').replace(/,/g, '');
            const subtotal = parseFloat(cleanSubtotalText);
            
            console.log('Validating voucher:', {
                voucherCode: voucherCodeValue, discountType, discountValue, maxDiscount, minOrder, subtotal
            }); // Debug
            
            // Kiểm tra điều kiện tối thiểu
            if (subtotal < minOrder) {
                const formatter = new Intl.NumberFormat('vi-VN', {
                    style: 'currency',
                    currency: 'VND'
                });
                showNotification(`Voucher ${voucherCodeValue} yêu cầu đơn hàng tối thiểu ${formatter.format(minOrder)}. Hiện tại: ${formatter.format(subtotal)}`, 'error');
                return;
            }
            
            // Kiểm tra có sản phẩm được chọn không
            const selectedCheckboxes = document.querySelectorAll('.item-checkbox:checked');
            if (selectedCheckboxes.length === 0) {
                showNotification('Vui lòng chọn ít nhất một sản phẩm để áp dụng voucher!', 'error');
                return;
            }
            
            // Nếu tất cả điều kiện hợp lệ, áp dụng voucher
            console.log('Voucher validation passed, applying voucher...'); // Debug
            applyVoucherToSelectedItems();
            
            // Hiển thị thông báo thành công trong 5 giây
            console.log('Selected option text:', selectedOption.text); // Debug
            console.log('Selected option value:', selectedOption.value); // Debug
            const voucherDescription = selectedOption.text.split(' - ')[1]?.split(' (')[0] || selectedOption.value;
            console.log('Voucher description:', voucherDescription); // Debug
            const finalVoucherCode = voucherCodeValue || 'Unknown';
            console.log('Final voucher code:', finalVoucherCode, 'Length:', finalVoucherCode.length); // Debug
            const successMessage = 'Đã áp dụng voucher ' + finalVoucherCode + ' thành công!\n' + voucherDescription;
            console.log('Success message:', successMessage); // Debug
            console.log('About to call showNotification with message length:', successMessage.length); // Debug
            showNotification(successMessage, 'success');
        }

        // Hàm áp dụng voucher cho sản phẩm được chọn
        function applyVoucherToSelectedItems() {
            console.log('applyVoucherToSelectedItems called'); // Debug
            const voucherSelect = document.getElementById('voucherSelect');
            const subtotalElement = document.getElementById('cart-subtotal');
            const totalElement = document.getElementById('cart-total');
            const voucherDiscountRow = document.getElementById('voucher-discount-row');
            const cartVoucherElement = document.getElementById('cart-voucher');
            
            console.log('Voucher elements:', {voucherSelect, subtotalElement, totalElement, voucherDiscountRow, cartVoucherElement}); // Debug
            
            if (!voucherSelect || !voucherSelect.value || !subtotalElement || !totalElement) {
                console.log('Missing required elements, returning early'); // Debug
                return;
            }
            
            // Lấy tổng tiền hiện tại từ subtotal
            const subtotalText = subtotalElement.innerText;
            console.log('Subtotal text:', subtotalText); // Debug
            // Parse số tiền từ format "1.000.000 ₫"
            const cleanSubtotalText = subtotalText.replace(/[^\d,.]/g, '').replace(/\./g, '').replace(/,/g, '');
            const subtotal = parseFloat(cleanSubtotalText);
            console.log('Parsed subtotal:', subtotal); // Debug
            
            // Tính VAT
            const vat = subtotal * 0.1;
            console.log('Calculated VAT:', vat); // Debug
            
            // Tính voucher discount
            let voucherDiscount = 0;
            const selectedOption = voucherSelect.options[voucherSelect.selectedIndex];
            const discountType = selectedOption.getAttribute('data-discount-type');
            const discountValue = parseFloat(selectedOption.getAttribute('data-discount-value'));
            const maxDiscount = selectedOption.getAttribute('data-max-discount');
            const minOrder = parseFloat(selectedOption.getAttribute('data-min-order'));
            
            console.log('Voucher data in applyVoucherToSelectedItems:', {discountType, discountValue, maxDiscount, minOrder, subtotal}); // Debug
            
            // Kiểm tra điều kiện áp dụng voucher
            if (subtotal >= minOrder) {
                if (discountType === 'percent') {
                    voucherDiscount = subtotal * discountValue / 100;
                    // Áp dụng max discount nếu có
                    if (maxDiscount && maxDiscount !== '') {
                        const maxDiscountValue = parseFloat(maxDiscount);
                        if (voucherDiscount > maxDiscountValue) {
                            voucherDiscount = maxDiscountValue;
                        }
                    }
                    console.log('Percent voucher:', discountValue + '%', 'Discount:', voucherDiscount); // Debug
                } else if (discountType === 'fixed') {
                    voucherDiscount = discountValue;
                    // Áp dụng max discount nếu có
                    if (maxDiscount && maxDiscount !== '') {
                        const maxDiscountValue = parseFloat(maxDiscount);
                        if (voucherDiscount > maxDiscountValue) {
                            voucherDiscount = maxDiscountValue;
                        }
                    }
                    console.log('Fixed voucher amount:', voucherDiscount); // Debug
                }
                
                // Đảm bảo voucher discount không vượt quá subtotal
                if (voucherDiscount > subtotal) {
                    voucherDiscount = subtotal;
                }
            }
            
            const total = subtotal + vat - voucherDiscount;
            
            // Format tiền tệ
            const formatter = new Intl.NumberFormat('vi-VN', {
                style: 'currency',
                currency: 'VND'
            });
            
            // Cập nhật voucher discount row
            if (voucherDiscount > 0 && voucherDiscountRow && cartVoucherElement) {
                voucherDiscountRow.style.display = 'block';
                cartVoucherElement.innerText = '-' + formatter.format(voucherDiscount);
            } else if (voucherDiscountRow) {
                voucherDiscountRow.style.display = 'none';
            }
            
            totalElement.innerText = formatter.format(total);
        }

        // Hàm xóa sản phẩm đã chọn
        function removeSelectedItems() {
            const selectedCheckboxes = document.querySelectorAll('.item-checkbox:checked');
            
            if (selectedCheckboxes.length === 0) {
                alert('Vui lòng chọn sản phẩm cần xóa!');
                return;
            }
            
            if (!confirm(`Bạn có chắc muốn xóa ${selectedCheckboxes.length} sản phẩm đã chọn?`)) {
                return;
            }
            
            const productIds = Array.from(selectedCheckboxes).map(checkbox => checkbox.value);
            
            // Gửi request xóa sản phẩm
            fetch('CartServlet', {
                method: 'POST',
                headers: {
                    'Content-Type': 'application/x-www-form-urlencoded',
                    'X-Requested-With': 'XMLHttpRequest'
                },
                body: 'action=removeMultiple&ids=' + productIds.join(',')
            })
            .then(response => response.json())
            .then(data => {
                if (data.success) {
                    // Reload trang để cập nhật giỏ hàng
                    location.reload();
                } else {
                    alert(data.message || 'Có lỗi xảy ra khi xóa sản phẩm!');
                }
            })
            .catch(error => {
                console.error('Error:', error);
                alert('Có lỗi xảy ra khi xóa sản phẩm!');
            });
        }

    // Xử lý áp dụng voucher động và khởi tạo trạng thái ban đầu
    document.addEventListener('DOMContentLoaded', function() {
        var applyVoucherBtn = document.getElementById('applyVoucherBtn');
        var voucherSelect = document.getElementById('voucherSelect');
        
        if (applyVoucherBtn) {
            applyVoucherBtn.addEventListener('click', function() {
                validateAndApplyVoucher();
            });
        }
        
        if (voucherSelect) {
            voucherSelect.addEventListener('change', function() {
                // Khi thay đổi voucher, chỉ reset trạng thái, không áp dụng ngay
                resetVoucherDisplay();
            });
        }
        
        // Khởi tạo trạng thái ban đầu - tất cả checkbox unchecked, tổng tiền = 0
        console.log('Initializing cart state...'); // Debug
        updateSelectedItems();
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
<script>
document.addEventListener('DOMContentLoaded', function() {
    // Khi mở modal checkout, tự động chọn voucher đã chọn ngoài trang
    var checkoutModal = document.getElementById('checkoutModal');
    if (checkoutModal) {
        checkoutModal.addEventListener('show.bs.modal', function () {
            // Lấy voucher đã chọn ngoài trang
            var outsideVoucher = document.getElementById('voucherSelect');
            var modalVoucher = document.getElementById('modalDiscountCode');
            if (outsideVoucher && modalVoucher) {
                modalVoucher.value = outsideVoucher.value;
            }
            
            // Đảm bảo có ít nhất một sản phẩm được chọn
            const allCheckboxes = document.querySelectorAll('.item-checkbox');
            const checkedCheckboxes = document.querySelectorAll('.item-checkbox:checked');
            
            // Nếu không có sản phẩm nào được chọn, tự động chọn tất cả
            if (checkedCheckboxes.length === 0 && allCheckboxes.length > 0) {
                allCheckboxes.forEach(checkbox => {
                    checkbox.checked = true;
                });
                updateSelectedItems(); // Cập nhật UI
            }
            
            // Cập nhật bảng sản phẩm trong modal
            updateCheckoutTable();
            
            // Cập nhật tổng tiền trong modal
            updateModalTotal();
        });
    }
    

});

        // Hàm cập nhật bảng sản phẩm trong modal checkout
        function updateCheckoutTable() {
            const selectedCheckboxes = document.querySelectorAll('.item-checkbox:checked');
            const tableBody = document.getElementById('checkoutTableBody');
            
            if (!tableBody) {
                return;
            }
            
            const rows = tableBody.querySelectorAll('tr');
            
            // Ẩn tất cả các hàng trước
            rows.forEach(row => {
                row.style.display = 'none';
            });
            
            // Xóa thông báo "không có sản phẩm" nếu có
            const existingNoItemsRow = tableBody.querySelector('tr td[colspan="4"]');
            if (existingNoItemsRow) {
                existingNoItemsRow.parentElement.remove();
            }
            
            // Hiển thị chỉ các sản phẩm được chọn
            let shownCount = 0;
            selectedCheckboxes.forEach(checkbox => {
                const productId = checkbox.value;
                
                // Tìm row tương ứng với product ID bằng nhiều cách
                let row = tableBody.querySelector(`tr[data-product-id="${productId}"]`);
                
                // Nếu không tìm thấy, thử tìm bằng regex
                if (!row) {
                    rows.forEach(r => {
                        const htmlString = r.outerHTML;
                        const match = htmlString.match(/data-product-id="([^"]+)"/);
                        if (match && match[1] === productId) {
                            row = r;
                        }
                    });
                }
                
                if (row) {
                    row.style.display = 'table-row';
                    shownCount++;
                }
            });
            
            // Nếu không có sản phẩm nào được chọn, hiển thị thông báo
            if (selectedCheckboxes.length === 0 || shownCount === 0) {
                const noItemsRow = document.createElement('tr');
                noItemsRow.innerHTML = '<td colspan="4" class="text-center text-muted">Không có sản phẩm nào được chọn</td>';
                tableBody.appendChild(noItemsRow);
            }
        }

                // Hàm cập nhật tổng tiền trong modal
        function updateModalTotal() {
            const selectedCheckboxes = document.querySelectorAll('.item-checkbox:checked');
            let selectedTotal = 0;
            
            selectedCheckboxes.forEach(checkbox => {
                const productId = checkbox.value;
                
                // Tìm row trong modal
                const tableBody = document.getElementById('checkoutTableBody');
                let row = null;
                
                if (tableBody) {
                    const rows = tableBody.querySelectorAll('tr');
                    rows.forEach(r => {
                        const htmlString = r.outerHTML;
                        const match = htmlString.match(/data-product-id="([^"]+)"/);
                        if (match && match[1] === productId) {
                            row = r;
                        }
                    });
                }
                
                if (row) {
                    // Lấy giá trị từ cột "Thành tiền" trong modal
                    const totalCell = row.querySelector('td:last-child');
                    if (totalCell) {
                        const lineTotalText = totalCell.innerText;
                        const cleanText = lineTotalText.replace(/[^\d,.]/g, '').replace(/\./g, '').replace(/,/g, '');
                        const lineTotal = parseFloat(cleanText);
                        
                        if (!isNaN(lineTotal)) {
                            selectedTotal += lineTotal;
                        }
                    }
                }
            });
            
            // Tính VAT và tổng cộng
            const vat = selectedTotal * 0.1;
            const total = selectedTotal + vat;
            
            // Format tiền tệ
            const formatter = new Intl.NumberFormat('vi-VN', {
                style: 'currency',
                currency: 'VND'
            });
            
            // Cập nhật hiển thị tổng tiền trong modal
            const modalTotalElement = document.querySelector('#checkoutModal .h5.text-primary');
            if (modalTotalElement) {
                const formattedTotal = formatter.format(total);
                modalTotalElement.innerText = formattedTotal;
            }
            
            // Cập nhật hidden input cho totalAmount
            const totalAmountInput = document.querySelector('input[name="totalAmount"]');
            if (totalAmountInput) {
                totalAmountInput.value = total;
            }
        }
</script>
</body>
</html>

