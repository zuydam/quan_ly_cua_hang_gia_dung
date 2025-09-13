<%@ page contentType="text/html; charset=UTF-8" %>
<%@ page import="java.util.List" %>
<%@ page import="dao.NewsDAO" %>
<%@ page import="model.News" %>
<%@ page import="java.text.SimpleDateFormat" %>
<%@ page import="dao.CartDAO" %>
<%@ page import="dao.FavoriteDAO" %>
<%
    NewsDAO newsDAO = new NewsDAO();
    List<News> newsList = newsDAO.getAllNews();
    SimpleDateFormat dateFormatter = new SimpleDateFormat("dd/MM/yyyy HH:mm");
    Object userIdObj = session.getAttribute("userId");
    String userIdStr = (userIdObj != null) ? userIdObj.toString() : "";
    Object usernameObj = session.getAttribute("username");
    String usernameStr = (usernameObj != null) ? usernameObj.toString() : "";
    String username = (String) session.getAttribute("username");
    int cartCount = 0;
    int favoriteCount = 0;
    if (userIdObj != null) {
        try {
            cartCount = new CartDAO().getCartItemCount(Integer.parseInt(userIdStr));
            favoriteCount = new FavoriteDAO().getFavoriteCount(Integer.parseInt(userIdStr));
        } catch (Exception e) { cartCount = 0; favoriteCount = 0; }
    }
%>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <title>Tin tức - DKShop</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.css" rel="stylesheet">
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@400;600;700&display=swap" rel="stylesheet">
    <link href="css/chat-widget.css" rel="stylesheet">
    <style>
        body { font-family: 'Poppins', sans-serif; background: #f8fafc; }
        .news-card { border: none; border-radius: 18px; box-shadow: 0 4px 18px rgba(0,0,0,0.06); overflow: hidden; transition: box-shadow 0.3s; background: #fff; }
        .news-card:hover { box-shadow: 0 8px 32px rgba(0,0,0,0.12); }
        .news-img { width: 100%; height: 220px; object-fit: cover; }
        .news-title { font-weight: 600; font-size: 1.2rem; color: #2563eb; }
        .news-meta { font-size: 0.95rem; color: #6b7280; }
        .news-desc { color: #374151; margin-bottom: 0.5rem; }
        .news-link { color: #f59e0b; text-decoration: none; font-weight: 500; }
        .news-link:hover { text-decoration: underline; }
        .news-header { background: linear-gradient(135deg, #2563eb, #f59e0b); color: #fff; border-radius: 0 0 30px 30px; padding: 2.5rem 0 1.5rem 0; text-align: center; margin-bottom: 2rem; }
        .news-header h1 { font-weight: 700; font-size: 2.2rem; }
        .action-icons {
            display: flex;
            align-items: center;
            gap: 2.8rem; /* tăng khoảng cách hơn nữa */
        }
        .action-icons a {
            display: inline-flex;
            align-items: center;
            justify-content: center;
            width: 28px; /* nhỏ hơn */
            height: 28px;
            border-radius: 50%;
            color: var(--primary-color);
            text-decoration: none;
            transition: var(--transition);
            position: relative;
            font-size: 1.15rem; /* nhỏ hơn */
        }
        .action-icons a:hover {
            background: var(--primary-color);
            color: white;
            transform: translateY(-2px);
        }
        .action-icons .badge {
            position: absolute;
            top: -10px;
            left: 12px;
            background: var(--accent-color,#ef4444);
            color: white;
            border-radius: 50%;
            min-width: 20px;
            height: 20px;
            font-size: 0.95rem;
            display: flex;
            align-items: center;
            justify-content: center;
            font-weight: bold;
            z-index: 2;
            box-shadow: 0 2px 6px rgba(0,0,0,0.12);
        }
        @media (max-width: 768px) {
            .news-header {
                padding: 1.5rem 0 1rem 0;
                border-radius: 0 0 18px 18px;
                margin-bottom: 1.2rem;
            }
            .news-header h1 {
                font-size: 1.5rem;
            }
            .news-header .lead {
                font-size: 1.05rem;
            }
            .news-card {
                border-radius: 12px;
                box-shadow: 0 2px 10px rgba(0,0,0,0.08);
                margin-bottom: 1.2rem;
            }
            .news-img {
                height: 160px;
            }
            .news-title {
                font-size: 1.05rem;
            }
            .news-meta {
                font-size: 0.92rem;
            }
            .news-desc {
                font-size: 0.98rem;
            }
            .container {
                padding-left: 0.5rem;
                padding-right: 0.5rem;
            }
            .row.g-4 > [class^='col-'], .row.g-4 > [class*=' col-'] {
                flex: 0 0 100%;
                max-width: 100%;
            }
            .footer-newsletter, footer, .footer-newsletter .form-control, .footer-newsletter .btn {
                font-size: 1rem;
            }
            footer h5 {
                font-size: 1.1rem;
            }
            footer ul li, footer p, footer a {
                font-size: 0.98rem;
            }
            .footer-newsletter input[type="email"] {
                min-height: 40px;
            }
            .footer-newsletter button {
                min-height: 40px;
            }
        }
    </style>
</head>
<body>
    <!-- Menu -->
    <nav class="navbar navbar-expand-lg sticky-top" style="background: rgba(255,255,255,0.95); backdrop-filter: blur(20px); border-bottom: 1px solid rgba(0,0,0,0.05); padding: 1rem 0;">
        <div class="container">
            <a class="navbar-brand fw-bold" href="index.jsp" style="font-weight:800; font-size:1.75rem; background:linear-gradient(135deg,#2563eb,#f59e0b);-webkit-background-clip:text;-webkit-text-fill-color:transparent;background-clip:text;">DKShop</a>
            <button class="navbar-toggler border-0" type="button" data-bs-toggle="collapse" data-bs-target="#navbarNav">
                <span class="navbar-toggler-icon"></span>
            </button>
            <div class="collapse navbar-collapse" id="navbarNav">
                <ul class="navbar-nav mx-auto">
                    <li class="nav-item"><a class="nav-link" href="index.jsp"><i class="bi bi-house me-1"></i>Trang Chủ</a></li>
                    <li class="nav-item"><a class="nav-link" href="about.jsp">Giới thiệu</a></li>
                    <li class="nav-item"><a class="nav-link" href="products.jsp">Sản phẩm</a></li>
                    <li class="nav-item"><a class="nav-link active" href="news-user.jsp"><i class="bi bi-newspaper me-1"></i>Tin Tức</a></li>
                    <li class="nav-item"><a class="nav-link" href="#"><i class="bi bi-telephone me-1"></i>Liên Hệ</a></li>
                </ul>
                <div class="d-flex align-items-center gap-3">
                    <form action="search.jsp" method="get" class="search-form me-3" style="position:relative;max-width:300px;">
                        <button type="submit" class="btn" style="position:absolute;left:0.5rem;top:50%;transform:translateY(-50%);background:none;border:none;color:#6b7280;">
                            <i class="bi bi-search"></i>
                        </button>
                        <input class="form-control" type="search" name="query" placeholder="Tìm kiếm sản phẩm..." aria-label="Search" style="border-radius:25px;border:2px solid #e5e7eb;padding:0.5rem 1rem 0.5rem 2.5rem;">
                    </form>
                    <div class="action-icons d-flex align-items-center gap-2">
                        <a href="cart.jsp" data-bs-toggle="tooltip" title="Giỏ hàng" class="position-relative">
                            <i class="bi bi-cart3"></i>
                            <span class="badge position-absolute top-0 start-100 translate-middle bg-danger rounded-circle" style="font-size:1rem; min-width:24px; height:24px; display:flex; align-items:center; justify-content:center;"> <%= cartCount %> </span>
                        </a>
                        <a href="favorite.jsp" data-bs-toggle="tooltip" title="Yêu thích" class="position-relative">
                            <i class="bi bi-heart"></i>
                            <span class="badge position-absolute top-0 start-100 translate-middle bg-danger rounded-circle" style="font-size:1rem; min-width:24px; height:24px; display:flex; align-items:center; justify-content:center;"> <%= favoriteCount %> </span>
                        </a>
                        <% if (username != null) { %>
                            <a href="userOrders.jsp" data-bs-toggle="tooltip" title="Đơn hàng của tôi"><i class="bi bi-bag-check"></i></a>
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
                            <a href="login.jsp" data-bs-toggle="tooltip" title="Đăng nhập"><i class="bi bi-person-circle"></i></a>
                        <% } %>
                    </div>
                </div>
            </div>
        </div>
    </nav>
    <div class="news-header">
        <h1>Tin tức mới nhất</h1>
        <p class="lead mb-0">Cập nhật thông tin, xu hướng và ưu đãi mới nhất từ DKShop</p>
    </div>
    <div class="container mb-5">
        <div class="row g-4">
            <% if (newsList != null && !newsList.isEmpty()) { 
                for (News news : newsList) { %>
            <div class="col-md-6 col-lg-4">
                <div class="news-card h-100">
                    <img src="<%= news.getImagePath() != null && !news.getImagePath().isEmpty() ? news.getImagePath() : "Anh/no-image.png" %>" class="news-img" alt="<%= news.getTitle() %>">
                    <div class="p-3">
                        <div class="news-title mb-2"><%= news.getTitle() %></div>
                        <div class="news-meta mb-2"><i class="bi bi-calendar-event me-1"></i> <%= news.getCreatedAt() != null ? dateFormatter.format(news.getCreatedAt()) : "" %> | <i class="bi bi-person-circle me-1"></i> <%= news.getAuthor() %></div>
                        <div class="news-desc mb-2"><%= news.getContent() != null && news.getContent().length() > 100 ? news.getContent().substring(0, 100) + "..." : news.getContent() %></div>
                        <a href="news-details.jsp?id=<%= news.getId() %>" class="news-link">Xem chi tiết <i class="bi bi-arrow-right"></i></a>
                    </div>
                </div>
            </div>
            <% } } else { %>
            <div class="col-12 text-center">
                <div class="alert alert-info py-4">Chưa có tin tức nào được đăng.</div>
            </div>
            <% } %>
        </div>
    </div>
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
    <script src="javascript/ai-widget.js"></script>
    <jsp:include page="/WEB-INF/chat-widget.jsp">
        <jsp:param name="userId" value="<%= userIdStr %>" />
        <jsp:param name="username" value="<%= usernameStr %>" />
    </jsp:include>
</body>
</html> 