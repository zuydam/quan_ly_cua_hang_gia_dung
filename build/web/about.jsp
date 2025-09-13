<%@ page contentType="text/html; charset=UTF-8" %>
<%@ page import="dao.CartDAO" %>
<%@ page import="dao.FavoriteDAO" %>
<%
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
    <title>Giới thiệu - DKShop</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@400;600;700&display=swap" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css" rel="stylesheet">
    <link href="css/chat-widget.css" rel="stylesheet">
    <style>
        body { font-family: 'Poppins', sans-serif; background: #f8fafc; }
        .about-hero { background: linear-gradient(135deg, #2563eb, #f59e0b); color: #fff; padding: 3rem 0; border-radius: 0 0 40px 40px; }
        .about-hero h1 { font-weight: 700; font-size: 2.5rem; }
        .about-section { background: #fff; border-radius: 20px; box-shadow: 0 4px 24px rgba(0,0,0,0.06); padding: 2.5rem; margin-top: -60px; }
        .about-img { border-radius: 20px; box-shadow: 0 2px 12px rgba(0,0,0,0.08); }
        .about-values { margin-top: 2rem; }
        .about-values h4 { font-weight: 600; color: #2563eb; }
        .about-values ul { list-style: none; padding: 0; }
        .about-values li { margin-bottom: 0.75rem; font-size: 1.1rem; }
        .about-contact { margin-top: 2.5rem; }
        .about-contact h5 { color: #f59e0b; font-weight: 600; }
        .about-contact a { color: #2563eb; text-decoration: none; }
        .about-contact a:hover { text-decoration: underline; }
        .action-icons {
            display: flex;
            align-items: center;
            gap: 2.2rem; /* khoảng cách hợp lý giữa các icon */
        }
        .action-icons a {
            display: inline-flex;
            align-items: center;
            justify-content: center;
            width: 36px;
            height: 36px;
            border-radius: 50%;
            color: var(--primary-color);
            text-decoration: none;
            transition: var(--transition);
            position: relative;
            font-size: 1.35rem;
        }
        .action-icons a:hover {
            background: var(--primary-color);
            color: white;
            transform: translateY(-2px);
        }
        .action-icons .badge {
            position: absolute;
            top: -10px;
            left: 20px;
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
            padding: 0 4px;
        }
        @media (max-width: 768px) {
            .about-section {
                padding: 2rem 0.7rem;
                margin-top: -20px;
                border-radius: 14px;
                font-size: 1.13rem;
            }
            .about-hero {
                padding: 2.2rem 0 1.5rem 0;
                border-radius: 0 0 18px 18px;
            }
            .about-hero h1 {
                font-size: 2.1rem;
                font-weight: 800;
            }
            .about-hero .lead {
                font-size: 1.15rem;
            }
            .about-img {
                max-width: 90vw;
                width: 180px;
                margin: 0 auto 1.5rem auto;
                display: block;
            }
            .about-section .row.align-items-center {
                flex-direction: column;
                text-align: center;
            }
            .about-section h2 {
                font-size: 1.25rem;
                margin-bottom: 1rem;
            }
            .about-values {
                margin-top: 1.5rem;
            }
            .about-values h4 {
                font-size: 1.15rem;
                margin-bottom: 0.7rem;
            }
            .about-values li {
                font-size: 1.08rem;
                margin-bottom: 0.5rem;
            }
            .about-contact {
                margin-top: 2rem;
                text-align: center;
            }
            .about-contact h5 {
                font-size: 1.12rem;
                margin-bottom: 0.5rem;
            }
            .about-contact p, .about-contact a {
                font-size: 1.08rem;
            }
        }
    </style>
</head>
<body>
    <nav class="navbar navbar-expand-lg sticky-top" style="background: rgba(255,255,255,0.95); backdrop-filter: blur(20px); border-bottom: 1px solid rgba(0,0,0,0.05); padding: 1rem 0;">
        <div class="container">
            <a class="navbar-brand fw-bold" href="index.jsp" style="font-weight:800; font-size:1.75rem; background:linear-gradient(135deg,#2563eb,#f59e0b);-webkit-background-clip:text;-webkit-text-fill-color:transparent;background-clip:text;">DKShop</a>
            <button class="navbar-toggler border-0" type="button" data-bs-toggle="collapse" data-bs-target="#navbarNav">
                <span class="navbar-toggler-icon"></span>
            </button>
            <div class="collapse navbar-collapse" id="navbarNav">
                <ul class="navbar-nav mx-auto">
                    <li class="nav-item"><a class="nav-link" href="index.jsp"><i class="bi bi-house me-1"></i>Trang Chủ</a></li>
                    <li class="nav-item"><a class="nav-link active" href="about.jsp">Giới thiệu</a></li>
                    <li class="nav-item"><a class="nav-link" href="products.jsp">Sản phẩm</a></li>
                    <li class="nav-item"><a class="nav-link" href="news-user.jsp"><i class="bi bi-newspaper me-1"></i>Tin Tức</a></li>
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
    <div class="about-hero text-center">
        <h1>Về DKShop</h1>
        <p class="lead mt-3">Điểm đến hàng đầu cho phong cách sống hiện đại và tiện nghi</p>
    </div>
    <div class="container about-section mt-4">
        <div class="row align-items-center">
            <div class="col-md-6 mb-4 mb-md-0">
                <img src="Anh/logo1.png" alt="DKShop Store" class="img-fluid about-img">
            </div>
            <div class="col-md-6">
                <h2 class="mb-3">Chúng tôi là ai?</h2>
                <p>DKShop là hệ thống bán lẻ các sản phẩm gia dụng, điện máy, công nghệ và thời trang hàng đầu Việt Nam. Chúng tôi cam kết mang đến cho khách hàng những sản phẩm chất lượng, giá cả hợp lý cùng dịch vụ tận tâm.</p>
                <div class="about-values">
                    <h4>Giá trị cốt lõi</h4>
                    <ul>
                        <li>✔️ Sản phẩm chính hãng, bảo hành minh bạch</li>
                        <li>✔️ Đội ngũ tư vấn chuyên nghiệp, tận tình</li>
                        <li>✔️ Giao hàng nhanh chóng, toàn quốc</li>
                        <li>✔️ Đổi trả linh hoạt, bảo vệ quyền lợi khách hàng</li>
                        <li>✔️ Luôn cập nhật xu hướng mới nhất</li>
                    </ul>
                </div>
            </div>
        </div>
        <div class="row about-contact mt-5">
            <div class="col-md-6">
                <h5>Sứ mệnh</h5>
                <p>Chúng tôi mong muốn trở thành người bạn đồng hành tin cậy của mọi gia đình Việt, giúp cuộc sống tiện nghi và hiện đại hơn mỗi ngày.</p>
            </div>
            <div class="col-md-6">
                <h5>Liên hệ</h5>
                <p><i class="bi bi-geo-alt"></i> 68 Nguyễn Chí Thanh - Phường Láng - Hà Nội</p>
                <p><i class="bi bi-telephone"></i> 0123 456 789</p>
                <p><i class="bi bi-envelope"></i> <a href="mailto:support@dkshop.vn">support@dkshop.vn</a></p>
                <p><i class="bi bi-globe"></i> <a href="index.jsp">www.dkshop.vn</a></p>
            </div>
        </div>
    </div>
    <script src="javascript/ai-widget.js"></script>
    <%-- Include Chat Widget --%>
    <jsp:include page="/WEB-INF/chat-widget.jsp">
        <jsp:param name="userId" value="<%= userIdStr %>" />
        <jsp:param name="username" value="<%= usernameStr %>" />
    </jsp:include>
</body>
</html>
