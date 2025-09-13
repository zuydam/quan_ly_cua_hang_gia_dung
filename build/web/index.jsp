<%@page import="dao.NewsDAO"%>
<%@page import="model.News"%>
<%@ page contentType="text/html; charset=UTF-8" %>
<%@ page import="java.util.List" %>
<%@ page import="dao.ProductDAO" %>
<%@ page import="model.Product" %>
<%@ page import="java.util.Base64" %>
<%@ page import="java.util.ArrayList" %>
<%@ page import="jakarta.servlet.http.HttpSession" %>
<%@ page import="java.text.NumberFormat, java.util.Locale" %>
<%@ page import="dao.CategoryDAO" %>
<%@ page import="model.Category" %>
<%-- ProductImageDAO removed --%>
<%@ page import="model.ProductImage" %>
<%
    // Lấy dữ liệu từ session và DAO
    HttpSession sessionUser = request.getSession();
    String username = (String) sessionUser.getAttribute("username");

    ProductDAO productDAO = new ProductDAO();
    List<Product> productList = productDAO.getAllProducts();

    NewsDAO newsDAO = new NewsDAO();
    List<News> newsList = newsDAO.getPublishedNews();

    // Lấy danh sách danh mục sản phẩm (chỉ active cho user)
    CategoryDAO categoryDAO = new CategoryDAO();
    List<Category> categoryList = categoryDAO.getActiveCategories();

    Locale localeVN = new Locale("vi", "VN");
    NumberFormat currencyFormatter = NumberFormat.getCurrencyInstance(localeVN);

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
    <title>DKShop - Không Gian Của Bạn</title>

    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css" rel="stylesheet">
    <link href="css/chat-widget.css" rel="stylesheet">

    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@300;400;500;600;700&display=swap" rel="stylesheet">
    <link href="https://fonts.googleapis.com/css2?family=Montserrat:wght@700;900&display=swap" rel="stylesheet">
    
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
            font-family: 'Montserrat', 'Poppins', Arial, Helvetica, sans-serif;
            background-color: var(--bg-light);
            color: var(--text-dark);
            line-height: 1.6;
        }
        *, *::before, *::after, h1, h2, h3, h4, h5, h6, p, a, span, button, input, select, textarea, .navbar, .nav-link, .btn, .form-control, .dropdown-item, .badge, .card, .card-title, .card-body, .card-text, .category-card, .feature-card, .product-card, .news-card, .footer-newsletter, footer {
            font-family: 'Montserrat', 'Poppins', Arial, Helvetica, sans-serif !important;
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

        /* === HERO SECTION === */
        .hero-section {
            background: linear-gradient(135deg, rgba(37, 99, 235, 0.9), rgba(245, 158, 11, 0.8)), url('Anh/anh-mo-ta.png');
            background-size: cover;
            background-position: center;
            background-attachment: fixed;
            min-height: 90vh;
            display: flex;
            align-items: center;
            position: relative;
            overflow: hidden;
        }

        .hero-section::before {
            content: '';
            position: absolute;
            top: 0;
            left: 0;
            right: 0;
            bottom: 0;
            background: url('data:image/svg+xml,<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 100 100"><defs><pattern id="grain" width="100" height="100" patternUnits="userSpaceOnUse"><circle cx="50" cy="50" r="1" fill="white" opacity="0.1"/></pattern></defs><rect width="100" height="100" fill="url(%23grain)"/></svg>');
        }

        .hero-content {
            position: relative;
            z-index: 2;
            text-align: center;
            color: white;
        }

        .hero-section h1 {
            font-family: 'Montserrat', Arial, Helvetica, sans-serif;
            font-size: clamp(2.5rem, 7vw, 4.2rem);
            font-weight: 900;
            margin-bottom: 1.5rem;
            color: #fff;
            text-shadow: 0 4px 16px rgba(0,0,0,0.35);
            letter-spacing: 2px;
            animation: fadeInUp 1s ease-out;
            text-align: center;
            background: none;
            border: none;
            box-shadow: none;
            padding: 0;
            border-radius: 0;
            display: block;
        }

        .hero-section p {
            font-family: 'Montserrat', Arial, Helvetica, sans-serif;
            font-size: 1.18rem;
            max-width: 800px;
            margin: 0 auto 2rem;
            color: #f8fafc;
            text-shadow: 0 2px 16px rgba(0,0,0,0.25);
            font-weight: 500;
            opacity: 0.99;
            border-radius: 18px;
            padding: 1rem 1.5rem;
            background: rgba(30,41,59,0.22);
            border: 2px solid rgba(255,255,255,0.10);
            box-shadow: 0 2px 16px rgba(37,99,235,0.10);
            animation: fadeInUp 1s ease-out 0.2s both;
            text-align: center;
        }

        .hero-btn {
            display: inline-flex;
            align-items: center;
            gap: 0.5rem;
            padding: 1rem 2rem;
            background: linear-gradient(135deg, var(--secondary-color), #f97316);
            border: none;
            border-radius: 50px;
            color: white;
            font-weight: 600;
            text-decoration: none;
            transition: var(--transition);
            box-shadow: var(--shadow-lg);
            animation: fadeInUp 1s ease-out 0.4s both;
        }

        .hero-btn:hover {
            transform: translateY(-3px);
            box-shadow: 0 20px 25px -5px rgba(0, 0, 0, 0.3);
            color: white;
        }

        /* === FEATURES SECTION === */
        .features-section {
            padding: 5rem 0;
            background: var(--bg-white);
        }

        .feature-card {
            text-align: center;
            padding: 2rem 1rem;
            border-radius: var(--border-radius);
            transition: var(--transition);
            height: 100%;
        }

        .feature-card:hover {
            transform: translateY(-10px);
        }

        .feature-icon {
            width: 80px;
            height: 80px;
            background: linear-gradient(135deg, var(--primary-color), var(--secondary-color));
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
            margin: 0 auto 1.5rem;
            color: white;
            font-size: 2rem;
            box-shadow: var(--shadow-md);
        }

        .feature-card h5 {
            font-weight: 700;
            margin-bottom: 1rem;
            color: var(--text-dark);
        }

        .feature-card p {
            color: var(--text-light);
            margin: 0;
        }

        /* === PRODUCT CARDS === */
        .product-card {
            border: none;
            border-radius: var(--border-radius);
            box-shadow: var(--shadow-sm);
            transition: var(--transition);
            overflow: hidden;
            background: var(--bg-white);
            height: 100%;
        }

        .product-card:hover {
            transform: translateY(-8px);
            box-shadow: var(--shadow-lg);
        }

        .product-card-img-container {
            position: relative;
            overflow: hidden;
        }

        .product-card .card-img-top {
            width: 100%;
            height: 280px;
            object-fit: cover;
            transition: var(--transition);
        }

        .product-card:hover .card-img-top {
            transform: scale(1.05);
        }

        .product-badge {
            position: absolute;
            top: 1rem;
            left: 1rem;
            background: var(--accent-color);
            color: white;
            padding: 0.25rem 0.75rem;
            border-radius: 20px;
            font-size: 0.75rem;
            font-weight: 600;
        }

        .card-actions {
            position: absolute;
            bottom: 1rem;
            right: 1rem;
            display: flex;
            gap: 0.5rem;
            opacity: 0;
            transform: translateY(10px);
            transition: var(--transition);
        }

        .product-card:hover .card-actions {
            opacity: 1;
            transform: translateY(0);
        }

        .card-actions .btn {
            width: 40px;
            height: 40px;
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
            border: none;
            box-shadow: var(--shadow-md);
            transition: var(--transition);
        }

        .card-actions .btn:hover {
            transform: scale(1.1);
        }

        .product-card .card-body {
            padding: 1.5rem;
        }

        .product-card .card-title {
            font-weight: 600;
            font-size: 1rem;
            margin-bottom: 0.5rem;
            color: var(--text-dark);
            line-height: 1.4;
        }

        .product-card .card-title a {
            text-decoration: none;
            color: inherit;
        }

        .product-card .card-price {
            font-weight: 700;
            font-size: 1.25rem;
            color: var(--primary-color);
            margin-bottom: 1rem;
        }

        .product-card .card-text {
            color: var(--text-light);
            font-size: 0.9rem;
            margin-bottom: 1rem;
        }

        /* === CATEGORY SECTION === */
        .category-section {
            padding: 5rem 0;
            background: var(--bg-light);
        }

        .category-card {
            background: var(--bg-white);
            border-radius: var(--border-radius);
            padding: 2rem;
            text-align: center;
            box-shadow: var(--shadow-sm);
            transition: var(--transition);
            text-decoration: none;
            color: var(--text-dark);
            display: block;
            height: 100%;
        }

        .category-card:hover {
            transform: translateY(-5px);
            box-shadow: var(--shadow-md);
            color: var(--text-dark);
        }

        /* === NEWS SECTION === */
        .news-section {
            padding: 5rem 0;
            background: var(--bg-white);
        }

        .news-card {
            border: none;
            border-radius: var(--border-radius);
            box-shadow: var(--shadow-sm);
            overflow: hidden;
            transition: var(--transition);
            height: 100%;
        }

        .news-card:hover {
            transform: translateY(-5px);
            box-shadow: var(--shadow-md);
        }

        .news-card img {
            height: 200px;
            object-fit: cover;
            transition: var(--transition);
        }

        .news-card:hover img {
            transform: scale(1.05);
        }

        .news-date {
            color: var(--accent-color);
            font-weight: 600;
            font-size: 0.875rem;
        }

        /* === FOOTER === */
        footer {
            background: linear-gradient(135deg, var(--text-dark), #374151);
            color: #d1d5db;
            padding: 3rem 0 1rem;
        }

        footer h5 {
            color: white;
            font-weight: 700;
            margin-bottom: 1.5rem;
        }

        footer a {
            color: #d1d5db;
            text-decoration: none;
            transition: var(--transition);
            display: block;
            margin-bottom: 0.5rem;
        }

        footer a:hover {
            color: white;
            transform: translateX(5px);
        }

        .footer-newsletter {
            background: rgba(255, 255, 255, 0.1);
            border-radius: var(--border-radius);
            padding: 1.5rem;
            margin-bottom: 2rem;
        }

        .footer-newsletter .form-control {
            background: rgba(255, 255, 255, 0.1);
            border: 1px solid rgba(255, 255, 255, 0.2);
            color: white;
            border-radius: 25px;
        }

        .footer-newsletter .form-control::placeholder {
            color: rgba(255, 255, 255, 0.7);
        }

        .footer-newsletter .btn {
            border-radius: 25px;
            background: var(--primary-color);
            border: none;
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

        @keyframes slideInLeft {
            from {
                opacity: 0;
                transform: translateX(-30px);
            }
            to {
                opacity: 1;
                transform: translateX(0);
            }
        }

        /* === RESPONSIVE === */
        @media (max-width: 768px) {
            .hero-section {
                min-height: 50vh;
                padding: 2rem 0 1rem 0;
            }
            .hero-section h1 {
                font-size: 2rem;
            }
            .hero-section p {
                font-size: 1rem;
                padding: 0 0.5rem;
            }
            .hero-btn {
                width: 100%;
                font-size: 1rem;
                padding: 0.75rem 1rem;
            }
            .features-section {
                padding: 2rem 0;
            }
            .feature-card {
                margin-bottom: 1.5rem;
                padding: 1.25rem 0.5rem;
            }
            .feature-icon {
                width: 56px;
                height: 56px;
                font-size: 1.5rem;
            }
            .product-card .card-img-top {
                height: 140px;
            }
            .product-card .card-body {
                padding: 1rem 0.5rem;
            }
            .category-section {
                padding: 2rem 0;
            }
            .category-card {
                padding: 1rem 0.5rem;
            }
            .news-section {
                padding: 2rem 0;
            }
            .news-card img {
                height: 120px;
            }
            footer {
                padding: 2rem 0 1rem;
            }
            .footer-newsletter {
                padding: 1rem;
            }
            .navbar .navbar-brand {
                font-size: 1.25rem;
            }
            .navbar .action-icons a {
                width: 32px;
                height: 32px;
                font-size: 1.1rem;
            }
            .navbar .search-form {
                max-width: 100%;
            }
        }
        @media (max-width: 576px) {
            .section-title {
                font-size: 1.5rem;
            }
            .section-subtitle {
                font-size: 0.95rem;
            }
            .product-card .card-title {
                font-size: 0.95rem;
            }
            .product-card .card-price {
                font-size: 1.05rem;
            }
            .category-card h5 {
                font-size: 1rem;
            }
            .news-card img {
                height: 80px;
            }
            .footer-newsletter {
                margin-bottom: 1rem;
            }
        }

        /* === UTILITY CLASSES === */
        .section-title {
            font-size: 2.5rem;
            font-weight: 800;
            text-align: center;
            margin-bottom: 3rem;
            background: linear-gradient(135deg, var(--primary-color), var(--secondary-color));
            -webkit-background-clip: text;
            -webkit-text-fill-color: transparent;
            background-clip: text;
        }

        .section-subtitle {
            text-align: center;
            color: var(--text-light);
            font-size: 1.1rem;
            margin-bottom: 4rem;
            max-width: 600px;
            margin-left: auto;
            margin-right: auto;
        }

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
                            <a class="nav-link active" href="index.jsp">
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
                            <a class="nav-link" href="news-user.jsp">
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

    <section class="hero-section">
        <div class="container">
            <div class="hero-content">
                <h1>Hồn Việt Trong Nhà Việt</h1>
                <p>“Hồn Việt Trong Nhà Việt” không chỉ là tên gọi – đó là sứ mệnh của chúng tôi: mang những món đồ gia dụng thân quen, tiện ích và đậm chất Việt đến từng căn bếp, từng mái ấm. Từ chiếc nồi đất, cái rổ tre, đến bộ ấm chén hay nồi chiên hiện đại – tất cả đều chứa đựng hơi thở truyền thống, hòa quyện cùng tiện nghi của cuộc sống hôm nay.</p>
                <a href="#featured-products" class="hero-btn">
                    <i class="bi bi-arrow-right"></i>
                    Khám Phá Ngay
                </a>
            </div>
        </div>
    </section>

    <section class="features-section">
        <div class="container">
            <div class="row row-cols-2 row-cols-md-4 text-center">
                <div class="col-lg-3 col-md-6 mb-4">
                    <div class="feature-card">
                        <div class="feature-icon">
                            <i class="bi bi-gem"></i>
                        </div>
                        <h5>Chất Lượng Cao</h5>
                        <p>Sản phẩm được tuyển chọn kỹ lưỡng từ những thương hiệu uy tín hàng đầu.</p>
                    </div>
                </div>
                <div class="col-lg-3 col-md-6 mb-4">
                    <div class="feature-card">
                        <div class="feature-icon">
                            <i class="bi bi-truck"></i>
                        </div>
                        <h5>Giao Hàng Nhanh</h5>
                        <p>Vận chuyển toàn quốc với thời gian giao hàng nhanh chóng, đúng hẹn.</p>
                    </div>
                </div>
                <div class="col-lg-3 col-md-6 mb-4">
                    <div class="feature-card">
                        <div class="feature-icon">
                            <i class="bi bi-headset"></i>
                        </div>
                        <h5>Hỗ Trợ 24/7</h5>
                        <p>Đội ngũ tư vấn chuyên nghiệp sẵn sàng hỗ trợ mọi lúc, mọi nơi.</p>
                    </div>
                </div>
                <div class="col-lg-3 col-md-6 mb-4">
                    <div class="feature-card">
                        <div class="feature-icon">
                            <i class="bi bi-arrow-repeat"></i>
                        </div>
                        <h5>Đổi Trả Dễ Dàng</h5>
                        <p>Chính sách đổi trả linh hoạt trong 30 ngày với điều kiện đơn giản.</p>
                    </div>
                </div>
            </div>
        </div>
    </section>

<%-- PHẦN SẢN PHẨM NỔI BẬT --%>
<section id="featured-products" class="py-5" style="background: var(--bg-white);">
    <div class="container">
        <h2 class="section-title">HÀNG MỚI VỀ</h2>
        <p class="section-subtitle">Khám phá những sản phẩm mới nhất với thiết kế độc đáo và chất lượng cao cấp</p>
        
        <div class="row row-cols-2 row-cols-md-3 row-cols-lg-4 g-4">
            <% int count = 0;
               for (Product product : productList) {
                   if (count >= 8) break;
            %>
            <div class="col">
                <div class="product-card">
                    <div class="product-card-img-container">
                        <%
                            dao.ProductImageDAO imageDAO = new dao.ProductImageDAO();
                            model.ProductImage mainImage = imageDAO.getMainImage(product.getId());
                            String imageUrl = mainImage != null ? mainImage.getImageUrl() : "Anh/no-image.png";
                        %>
                        <a href="product-detail.jsp?id=<%= product.getId() %>">
                            <img src="<%= imageUrl %>" class="card-img-top" alt="<%= product.getName() %>">
                        </a>
                        <div class="product-badge">Mới</div>
                        <div class="card-actions">
                            <form action="CartServlet" method="get" class="d-inline">
                                <input type="hidden" name="action" value="add">
                                <input type="hidden" name="id" value="<%= product.getId() %>">
                                <input type="hidden" name="quantity" value="1">
                                <button type="submit" class="btn btn-primary" data-bs-toggle="tooltip" title="Thêm vào giỏ">
                                    <i class="bi bi-cart-plus"></i>
                                </button>
                            </form>
                            <form action="FavoriteServlet" method="get" class="d-inline">
                                <input type="hidden" name="action" value="add">
                                <input type="hidden" name="id" value="<%= product.getId() %>">
                                <button type="submit" class="btn btn-danger" data-bs-toggle="tooltip" title="Yêu thích">
                                    <i class="bi bi-heart"></i>
                                </button>
                            </form>
                        </div>
                    </div>
                    <div class="card-body">
                        <h6 class="card-title">
                            <a href="product-detail.jsp?id=<%= product.getId() %>"><%= product.getName() %></a>
                        </h6>
                        <p class="card-price"><%= currencyFormatter.format(product.getPrice()) %></p>
                    </div>
                </div>
            </div>
            <% count++; } %>
        </div>
        
        <div class="text-center mt-5">
            <a href="products.jsp" class="btn btn-primary btn-lg">
                <i class="bi bi-arrow-right me-2"></i>Xem Tất Cả Sản Phẩm
            </a>
        </div>
    </div>
</section>

<%-- PHẦN DANH MỤC NỔI BẬT --%>
<section class="category-section">
    <div class="container">
        <h2 class="section-title">DANH MỤC NỔI BẬT</h2>
        <p class="section-subtitle">Khám phá đa dạng các danh mục sản phẩm phù hợp với mọi nhu cầu và sở thích</p>
        
        <div class="row g-4">
            <% for (Category cat : categoryList) { %>
                <div class="col-lg-3 col-md-4 col-6">
                    <a href="products.jsp?category=<%=cat.getId()%>" class="category-card">
                        <div class="feature-icon mb-3">
                            <i class="bi bi-tag"></i>
                        </div>
                        <h5 class="mb-0"><%=cat.getName()%></h5>
                    </a>
                </div>
            <% } %>
        </div>
    </div>
</section>

    <section class="py-5" style="background: var(--bg-light);">
        <div class="container">
            <h2 class="section-title">Sản Phẩm Mới Nhất</h2>
            <p class="section-subtitle">Cập nhật liên tục những sản phẩm mới với thiết kế hiện đại và chất lượng cao</p>
            
            <div class="row row-cols-1 row-cols-md-2 row-cols-lg-4 g-4">
                <% for (Product product : productList) { %>
                    <div class="col">
                        <div class="product-card">
                            <div class="product-card-img-container">
                                <%
                                    dao.ProductImageDAO imageDAO = new dao.ProductImageDAO();
                                    model.ProductImage mainImage = imageDAO.getMainImage(product.getId());
                                    String imageUrl = mainImage != null ? mainImage.getImageUrl() : "Anh/no-image.png";
                                %>
                                <a href="product-detail.jsp?id=<%= product.getId() %>">
                                    <img src="<%= imageUrl %>" class="card-img-top" alt="<%= product.getName() %>">
                                </a>
                                <div class="card-actions">
                                    <form action="CartServlet" method="get" class="d-inline">
                                        <input type="hidden" name="action" value="add">
                                        <input type="hidden" name="id" value="<%= product.getId() %>">
                                        <input type="hidden" name="quantity" value="1">
                                        <button type="submit" class="btn btn-primary" data-bs-toggle="tooltip" title="Thêm vào giỏ">
                                            <i class="bi bi-cart-plus"></i>
                                        </button>
                                    </form>
                                    <form action="FavoriteServlet" method="get" class="d-inline">
                                        <input type="hidden" name="action" value="add">
                                        <input type="hidden" name="id" value="<%= product.getId() %>">
                                        <button type="submit" class="btn btn-danger" data-bs-toggle="tooltip" title="Yêu thích">
                                            <i class="bi bi-heart"></i>
                                        </button>
                                    </form>
                                </div>
                            </div>
                            <div class="card-body">
                                <h5 class="card-title">
                                    <a href="product-detail.jsp?id=<%= product.getId() %>"><%= product.getName() %></a>
                                </h5>
                                <p class="card-price"><%= currencyFormatter.format(product.getPrice()) %></p>
                            </div>
                        </div>
                    </div>
                <% } %>
            </div>
        </div>
    </section>

    <section class="news-section">
        <div class="container">
            <h2 class="section-title">Tin Tức & Xu Hướng</h2>
            <p class="section-subtitle">Cập nhật những tin tức mới nhất về thời trang và xu hướng mới</p>
            
            <div class="row g-4">
                <% if (newsList != null && !newsList.isEmpty()) { %>
                    <div class="col-lg-7 col-12 mb-4 mb-lg-0">
                        <% News mainNews = newsList.get(0); %>
                        <div class="news-card">
                            <div class="row g-0">
                                <div class="col-md-6">
                                    <img src="<%= mainNews.getImagePath() %>" class="img-fluid" style="height: 100%; object-fit: cover; min-height: 300px;" alt="<%= mainNews.getTitle() %>">
                                </div>
                                <div class="col-md-6">
                                    <div class="card-body d-flex flex-column justify-content-between h-100">
                                        <div>
                                            <div class="news-date mb-2">
                                                <i class="bi bi-calendar3 me-1"></i>
                                                <%= mainNews.getCreatedAt() != null ? mainNews.getCreatedAt().toString().substring(0, 10) : "" %>
                                            </div>
                                            <h5 class="card-title mb-3"><%= mainNews.getTitle() %></h5>
                                            <p class="card-text">
                                                <%= mainNews.getContent() != null ? mainNews.getContent().substring(0, Math.min(150, mainNews.getContent().length())) + (mainNews.getContent().length() > 150 ? "..." : "") : "" %>
                                            </p>
                                        </div>
                                        <a href="news-details.jsp?id=<%= mainNews.getId() %>" class="btn btn-primary mt-3">
                                            <i class="bi bi-arrow-right me-2"></i>Đọc thêm
                                        </a>
                                    </div>
                                </div>
                            </div>
                        </div>
                    </div>
                    <div class="col-lg-5 col-12">
                        <div class="row g-3">
                            <% for (int i = 1; i < Math.min(newsList.size(), 4); i++) { News news = newsList.get(i); %>
                            <div class="col-12">
                                <a href="news-details.jsp?id=<%= news.getId() %>" class="news-card d-block">
                                    <div class="row g-0">
                                        <div class="col-4">
                                            <img src="<%= news.getImagePath() %>" class="img-fluid" style="height: 100px; object-fit: cover;" alt="<%= news.getTitle() %>">
                                        </div>
                                        <div class="col-8">
                                            <div class="card-body">
                                                <div class="news-date small mb-1">
                                                    <%= news.getCreatedAt() != null ? news.getCreatedAt().toString().substring(0, 10) : "" %>
                                                </div>
                                                <h6 class="card-title mb-1"><%= news.getTitle() %></h6>
                                                <p class="card-text small text-muted">
                                                    <%= news.getContent() != null ? news.getContent().substring(0, Math.min(80, news.getContent().length())) + (news.getContent().length() > 80 ? "..." : "") : "" %>
                                                </p>
                                            </div>
                                        </div>
                                    </div>
                                </a>
                            </div>
                            <% } %>
                        </div>
                        <div class="text-center mt-4">
                            <a href="news-user.jsp" class="btn btn-outline-primary">
                                <i class="bi bi-newspaper me-2"></i>Xem Tất Cả Tin Tức
                            </a>
                        </div>
                    </div>
                <% } %>
            </div>
        </div>
    </section>

    <footer>
        <div class="container">
            <div class="row gy-4">
                <div class="col-lg-4 col-md-6 col-12 mb-4">
                    <h5>DKShop</h5>
                    <p class="mb-3">Chạm vào truyền thống, sống trọn hiện đại.</p>
                    
                    <div class="footer-newsletter">
                        <h6 class="mb-3">Đăng ký nhận tin tức</h6>
                        <p class="small mb-3">Nhận thông báo về sản phẩm mới và ưu đãi đặc biệt</p>
                        <form class="d-flex gap-2">
                            <input type="email" class="form-control" placeholder="Email của bạn">
                            <button class="btn btn-primary">
                                <i class="bi bi-send"></i>
                            </button>
                        </form>
                    </div>
                </div>
                
                <div class="col-lg-2 col-md-6 col-12 mb-4">
                    <h5>Về chúng tôi</h5>
                    <ul class="list-unstyled">
                        <li><a href="about.jsp"><i class="bi bi-info-circle me-2"></i>Giới thiệu</a></li>
                        <li><a href="new-user.jsp"><i class="bi bi-newspaper me-2"></i>Tin tức</a></li>
                        <li><a href="#"><i class="bi bi-shop me-2"></i>Hệ thống cửa hàng</a></li>
                        <li><a href="#"><i class="bi bi-award me-2"></i>Thành tích</a></li>
                    </ul>
                </div>
                
                <div class="col-lg-3 col-md-6 col-12 mb-4">
                    <h5>Hỗ trợ khách hàng</h5>
                    <ul class="list-unstyled">
                        <li><a href="#"><i class="bi bi-arrow-repeat me-2"></i>Chính sách đổi trả</a></li>
                        <li><a href="#"><i class="bi bi-search me-2"></i>Tra cứu đơn hàng</a></li>
                        <li><a href="#"><i class="bi bi-rulers me-2"></i>Hướng dẫn chọn size</a></li>
                        <li><a href="#"><i class="bi bi-truck me-2"></i>Giao hàng & Vận chuyển</a></li>
                        <li><a href="#"><i class="bi bi-shield-check me-2"></i>Bảo mật thông tin</a></li>
                    </ul>
                </div>
                
                <div class="col-lg-3 col-md-6 col-12 mb-4">
                    <h5>Liên hệ</h5>
                    <ul class="list-unstyled">
                        <li><a href="#"><i class="bi bi-geo-alt me-2"></i>68 Nguyễn Chí Thanh - Phường Láng - Hà Nội</a></li>
                        <li><a href="tel:0123456789"><i class="bi bi-telephone me-2"></i>0123 456 789</a></li>
                        <li><a href="mailto:info@dkshop.com"><i class="bi bi-envelope me-2"></i>info@dkshop.com</a></li>
                    </ul>
                    
                    <div class="mt-3">
                        <h6 class="mb-2">Theo dõi chúng tôi</h6>
                        <div class="d-flex gap-2">
                            <a href="#" class="action-icons">
                                <i class="bi bi-facebook"></i>
                            </a>
                            <a href="#" class="action-icons">
                                <i class="bi bi-instagram"></i>
                            </a>
                            <a href="#" class="action-icons">
                                <i class="bi bi-youtube"></i>
                            </a>
                            <a href="#" class="action-icons">
                                <i class="bi bi-tiktok"></i>
                            </a>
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
    <script src="javascript/script.js"></script>
    <script>
      window.contextPath = '<%= request.getContextPath() %>';
    </script>
    <script src="javascript/ai-widget.js"></script>
    
    <%-- Include Chat Widget --%>
    <jsp:include page="/WEB-INF/chat-widget.jsp">
        <jsp:param name="userId" value="<%= userIdStr %>" />
        <jsp:param name="username" value="<%= usernameStr %>" />
    </jsp:include>
    <script>
    document.addEventListener('DOMContentLoaded', function() {
      var tooltipTriggerList = [].slice.call(document.querySelectorAll('[data-bs-toggle="tooltip"]'));
      tooltipTriggerList.forEach(function (tooltipTriggerEl) {
        new bootstrap.Tooltip(tooltipTriggerEl);
      });

      // Xử lý thêm vào yêu thích bằng AJAX
      document.querySelectorAll('.product-card .card-actions form[action="FavoriteServlet"]').forEach(function(form) {
        form.addEventListener('submit', function(e) {
          e.preventDefault();
          var btn = form.querySelector('button');
          var icon = btn.querySelector('i');
          var formData = new FormData(form);
          fetch('FavoriteServlet?' + new URLSearchParams(formData), {
            method: 'GET',
            headers: { 'X-Requested-With': 'XMLHttpRequest' }
          })
          .then(res => res.json())
          .then(data => {
            showFavNotification(data.message, data.status ? 'success' : 'warning');
            if (data.status) {
              // Đổi icon sang fill
              if (icon) {
                icon.classList.remove('bi-heart');
                icon.classList.add('bi-heart-fill');
              }
              btn.disabled = true;
            }
          })
          .catch(() => {
            showFavNotification('Có lỗi xảy ra, vui lòng thử lại!', 'danger');
          });
        });
      });

      // Hàm hiển thị thông báo yêu thích
      function showFavNotification(message, type) {
        var alert = document.createElement('div');
        alert.className = 'alert alert-' + (type || 'info') + ' position-fixed top-0 end-0 m-3';
        alert.style.zIndex = 9999;
        alert.innerText = message;
        document.body.appendChild(alert);
        setTimeout(function() {
          alert.remove();
        }, 2000);
      }
    });
    </script>
</body>
</html>
