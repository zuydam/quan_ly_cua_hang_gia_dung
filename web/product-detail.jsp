<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.util.*" %>
<%@ page import="model.*" %>
<%@ page import="dao.*" %>
<%@ page import="com.google.gson.Gson" %>
<%
    Object userIdObj = session.getAttribute("userId");
    String userIdStr = (userIdObj != null) ? userIdObj.toString() : "";
    Object usernameObj = session.getAttribute("username");
    String usernameStr = (usernameObj != null) ? usernameObj.toString() : "";
%>

<%
    // --- Lấy dữ liệu sản phẩm ---
    Product product = null;
    String idParam = request.getParameter("id");

    if (idParam != null && idParam.matches("\\d+")) {
        int productId = Integer.parseInt(idParam);
        product = new ProductDAO().getProductById(productId);
    }

    // --- Lấy dữ liệu người dùng và yêu thích ---
    HttpSession sessionUser = request.getSession();
    String username = (String) sessionUser.getAttribute("username");
    Integer userId = (Integer) sessionUser.getAttribute("userId");
    boolean isFavorited = false;
    if (userId != null && product != null) {
        isFavorited = new FavoriteDAO().isFavorite(userId, product.getId());
    }

    // --- Lấy sản phẩm liên quan ---
    List<Product> relatedProducts = new ArrayList<>();
    if (product != null) {
        List<Product> allProducts = new ProductDAO().getAllProducts();
        for (Product p : allProducts) {
            if (p.getId() != product.getId() && p.getCategory().equals(product.getCategory())) {
                relatedProducts.add(p);
            }
            if (relatedProducts.size() >= 4) break;
        }
    }

    CategoryDAO categoryDAO = new CategoryDAO();
    List<Category> categoryList = categoryDAO.getActiveCategories();

    List<ProductImage> imageList = new ArrayList<>();
    if (product != null) {
        imageList = new ProductImageDAO().getImagesByProductId(product.getId());
    }

    dao.ColorDAO colorDAO = new dao.ColorDAO();
    java.util.List<model.Color> colorList = colorDAO.getAllColors();
    
    // --- Lấy dữ liệu đánh giá ---
    List<Review> reviewList = new ArrayList<>();
    Review userReview = null;
    double averageRating = 0.0;
    int reviewCount = 0;
    
    if (product != null) {
        ReviewDAO reviewDAO = new ReviewDAO();
        reviewList = reviewDAO.getReviewsByProductId(product.getId());
        averageRating = reviewDAO.getAverageRating(product.getId());
        reviewCount = reviewDAO.getReviewCount(product.getId());
        
        if (userId != null) {
            userReview = reviewDAO.getUserReviewForProduct(userId, product.getId());
        }
    }
%>

<%!
    // Format currency function
    public String formatCurrency(double amount) {
        return String.format("%,.0f VNĐ", amount);
    }
%>

<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <title><%= product != null ? product.getName() : "Chi tiết sản phẩm" %></title>
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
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
        .product-gallery .main-image {
            width: 100%;
            max-width: 420px;
            max-height: 520px;
            object-fit: cover;
            border-radius: var(--border-radius);
            box-shadow: var(--shadow-md);
            display: block;
            margin-left: auto;
            margin-right: auto;
        }
        .product-gallery {
            text-align: center;
        }
        .product-gallery .thumbnail-list {
            display: flex;
            gap: 1rem;
            margin-top: 1rem;
            justify-content: center;
        }
        .product-gallery .thumbnail {
            width: 80px;
            height: 80px;
            object-fit: cover;
            border-radius: 8px;
            border: 2px solid #e9ecef;
            box-shadow: var(--shadow-sm);
            transition: border-color .2s, box-shadow .2s, transform .2s;
            cursor: pointer;
            background: #fff;
        }
        .product-gallery .thumbnail.active, .product-gallery .thumbnail:hover {
            border-color: var(--primary-color);
            box-shadow: var(--shadow-md);
            transform: scale(1.07);
        }
        .product-title { font-weight: 700; font-size: 2.5rem; }
        .product-meta { color: var(--text-light); display: flex; flex-wrap: wrap; gap: 1.5rem; margin-bottom: 1rem; }
        .product-price { font-size: 2.5rem; color: var(--accent-color); font-weight: 700; }
        .nav-tabs .nav-link { color: var(--text-light); }
        .nav-tabs .nav-link.active { color: var(--primary-color); font-weight: 600; border-color: #dee2e6 #dee2e6 #fff; }
        .product-card { border: none; border-radius: var(--border-radius); box-shadow: var(--shadow-sm); transition: var(--transition); }
        .product-card:hover { transform: translateY(-5px); box-shadow: var(--shadow-lg); }
        .quantity-control { max-width: 150px; }
        .quantity-input { text-align: center; font-weight: 600; border-left: 0; border-right: 0; }
        .quantity-input:focus { box-shadow: none; border-color: var(--primary-color); }
        .input-group .btn { border-radius: 0; border-color: #dee2e6; min-width: 35px; height: 35px; display: flex; align-items: center; justify-content: center; }
        .input-group .btn:first-child { border-top-left-radius: 0.375rem; border-bottom-left-radius: 0.375rem; }
        .input-group .btn:last-child { border-top-right-radius: 0.375rem; border-bottom-right-radius: 0.375rem; }
        .input-group .btn:disabled { opacity: 0.5; cursor: not-allowed; }
        .input-group .btn:hover:not(:disabled) { background-color: var(--primary-color); color: #fff; }
        .input-group .btn:active { transform: scale(0.95); }
        .quantity-form .input-group { box-shadow: var(--shadow-sm); border-radius: 8px; overflow: hidden; }
        .quantity-form .form-control { border: none; background-color: #fff; }
        .stock-status { display: inline-block; padding: 8px 12px; border-radius: 12px; font-size: 0.875rem; font-weight: 600; text-transform: uppercase; letter-spacing: 0.5px; }
        .stock-status.available { background-color: #d1edff; color: #0c5460; }
        .stock-status.low { background-color: #fff3cd; color: #856404; }
        .stock-status.out { background-color: #f8d7da; color: #721c24; }
        .rating-input { display: flex; flex-direction: row-reverse; gap: 0.25rem; }
        .rating-input input[type="radio"] { display: none; }
        .rating-input .star-label { cursor: pointer; font-size: 1.5rem; color: #dee2e6; transition: color 0.2s ease; }
        .rating-input .star-label:hover, .rating-input .star-label:hover ~ .star-label, .rating-input input[type="radio"]:checked ~ .star-label { color: #ffc107; }
        .rating-input input[type="radio"]:checked ~ .star-label { color: #ffc107; }
        .review-item { transition: background-color 0.2s ease; }
        .review-item:hover { background-color: var(--bg-light); }
        
        /* Enhanced Review Styles */
        .review-container {
            max-height: 600px;
            overflow-y: auto;
        }
        .review-item {
            transition: var(--transition);
            border-radius: var(--border-radius);
        }
        .review-item:hover {
            transform: translateY(-2px);
            box-shadow: var(--shadow-md);
        }
        .rating {
            display: inline-flex;
            align-items: center;
        }
        .rating i {
            margin-right: 2px;
        }
        .user-info {
            margin-left: 10px;
        }
        .review-content {
            background-color: #f8f9fa;
            padding: 15px;
            border-radius: 8px;
            border-left: 4px solid var(--primary-color);
        }
        .review-actions {
            opacity: 0.7;
            transition: var(--transition);
        }
        .review-item:hover .review-actions {
            opacity: 1;
        }
        .review-actions .btn {
            padding: 0.25rem 0.5rem;
            font-size: 0.875rem;
        }
        
        .tab-content { background: var(--bg-white); border-radius: 0 0 var(--border-radius) var(--border-radius); box-shadow: var(--shadow-sm); }
        @media (max-width: 768px) {
            .product-title { font-size: 1.5rem; }
            .product-gallery .main-image { max-width: 100%; max-height: 300px; }
            .product-gallery .thumbnail { width: 60px; height: 60px; }
        }
    </style>
</head>
<body>

<nav class="navbar navbar-expand-lg navbar-light bg-white shadow-sm">
    <div class="container">
        <a class="navbar-brand fw-bold" href="index.jsp">DKShop</a>
        <button class="navbar-toggler" type="button" data-bs-toggle="collapse" data-bs-target="#navbarNav">
            <span class="navbar-toggler-icon"></span>
        </button>
        <div class="collapse navbar-collapse" id="navbarNav">
            <ul class="navbar-nav me-auto">
                <li class="nav-item"><a class="nav-link" href="index.jsp">Trang chủ</a></li>
                <li class="nav-item"><a class="nav-link" href="products.jsp">Sản phẩm</a></li>
                <li class="nav-item"><a class="nav-link" href="news-list.jsp">Tin tức</a></li>
            </ul>
            <ul class="navbar-nav">
                <% if (username != null) { %>
                    <li class="nav-item"><a class="nav-link" href="cart.jsp"><i class="bi bi-cart3"></i> Giỏ hàng</a></li>
                    <li class="nav-item"><a class="nav-link" href="user-profile.jsp"><i class="bi bi-person"></i> <%= username %></a></li>
                    <li class="nav-item"><a class="nav-link" href="LoginServlet?action=logout">Đăng xuất</a></li>
                <% } else { %>
                    <li class="nav-item"><a class="nav-link" href="login.jsp">Đăng nhập</a></li>
                    <li class="nav-item"><a class="nav-link" href="register.jsp">Đăng ký</a></li>
                <% } %>
            </ul>
        </div>
    </div>
</nav>

<main class="container my-5">
    <% if (product != null) { %>
        <div class="row">
            <div class="col-lg-6">
                <div class="product-gallery">
                    <% if (!imageList.isEmpty()) { %>
                        <img id="mainImage" src="<%= imageList.get(0).getImageUrl() %>" alt="<%= product.getName() %>" class="main-image">
                        <div class="thumbnail-list">
                            <% for (ProductImage image : imageList) { %>
                                <img src="<%= image.getImageUrl() %>" alt="<%= product.getName() %>" 
                                     class="thumbnail <%= image.isMain() ? "active" : "" %>"
                                     onclick="changeMainImage(this, '<%= image.getImageUrl() %>')">
                            <% } %>
                        </div>
                    <% } else { %>
                        <img src="Anh/no-image.png" alt="<%= product.getName() %>" class="main-image">
                    <% } %>
                </div>
            </div>
            
            <div class="col-lg-6">
                <h1 class="product-title mb-3"><%= product.getName() %></h1>
                
                <div class="product-meta">
                    <span><i class="bi bi-star-fill text-warning"></i> 
                        <%= String.format("%.1f", averageRating) %> (<%= reviewCount %> đánh giá)
                    </span>
                    <span>Đã bán: 1.2k+</span>
                    <span>Thương hiệu: <a href="#" class="text-decoration-none"><%= product.getBrandName() != null ? product.getBrandName() : "DKStore" %></a></span>
                </div>

                <h2 id="product-price" class="product-price mb-4"><%= formatCurrency(product.getPrice()) %></h2>
                
                <p class="lead text-muted"><%= product.getDescription() %></p>

                <div class="d-flex align-items-center gap-3 mb-3">
                    <label for="quantity" class="form-label mb-0 fw-bold">Số lượng:</label>
                    <div class="quantity-control d-flex align-items-center">
                        <div class="input-group input-group-sm" style="max-width: 150px;">
                            <button type="button" class="btn btn-outline-secondary" onclick="changeQuantity(-1)" id="minusBtn">
                                <i class="bi bi-dash"></i>
                            </button>
                            <input type="number" id="quantity" name="quantity" value="1" min="1" 
                                   class="form-control text-center quantity-input" 
                                   onchange="validateQuantity()" 
                                   onblur="validateQuantity()">
                            <button type="button" class="btn btn-outline-secondary" onclick="changeQuantity(1)" id="plusBtn">
                                <i class="bi bi-plus"></i>
                            </button>
                        </div>
                    </div>
                    <div id="stock-status" class="stock-status available">
                        <i class="bi bi-box-seam"></i> Còn hàng
                    </div>
                </div>
                
                <div class="d-grid gap-2 d-sm-flex">
                    <form id="addToCartForm" action="CartServlet" method="get" class="d-inline" onsubmit="return validateAddToCart();">
                        <input type="hidden" name="action" value="add">
                        <input type="hidden" name="id" value="<%= product.getId() %>">
                        <input type="hidden" name="quantity" id="cartQuantityInput" value="1">
                        <% boolean canBuy = "active".equals(product.getStatus()) && product.getStock() > 0; %>
                        <button type="submit" class="btn btn-primary btn-lg flex-grow-1" <%= canBuy ? "" : "disabled" %>><i class="bi bi-cart-plus-fill me-2"></i>Thêm vào giỏ hàng</button>
                    </form>
                    <form id="addToFavoriteForm" action="FavoriteServlet" method="get" class="d-inline">
                        <input type="hidden" name="action" value="add">
                        <input type="hidden" name="id" value="<%= product.getId() %>">
                        <button type="submit" class="btn btn-outline-danger btn-lg" title="<%= isFavorited ? "Bỏ yêu thích" : "Thêm vào yêu thích" %>"><i class="bi <%= isFavorited ? "bi-heart-fill" : "bi-heart" %>"></i></button>
                    </form>
                </div>
                <% if (!canBuy) { %>
                    <div class="alert alert-warning mt-3">Sản phẩm này hiện không thể mua (<%= product.getStatus().equals("inactive") ? "Ngừng bán" : "Hết hàng" %>).</div>
                <% } %>
            </div>
        </div>

        <div class="row mt-5">
            <div class="col-12">
                <ul class="nav nav-tabs" id="myTab" role="tablist">
                    <li class="nav-item" role="presentation"><button class="nav-link active" data-bs-toggle="tab" data-bs-target="#description-tab-pane" type="button">Mô tả sản phẩm</button></li>
                    <li class="nav-item" role="presentation"><button class="nav-link" data-bs-toggle="tab" data-bs-target="#info-tab-pane" type="button">Thông tin bổ sung</button></li>
                    <li class="nav-item" role="presentation"><button class="nav-link" data-bs-toggle="tab" data-bs-target="#reviews-tab-pane" type="button">Đánh giá (<%= reviewCount %>)</button></li>
                </ul>
                <div class="tab-content bg-white border border-top-0 p-4 rounded-bottom" id="myTabContent">
                    <div class="tab-pane fade show active" id="description-tab-pane"><p><%= product.getDescription() %></p></div>
                    <div class="tab-pane fade" id="info-tab-pane">
                        <p><strong>Danh mục:</strong> <%= product.getCategory() %></p>
                        <% if (product.getBrandName() != null) { %>
                            <p><strong>Thương hiệu:</strong> <%= product.getBrandName() %></p>
                        <% } %>
                        <% if (product.getMaterial() != null) { %>
                            <p><strong>Chất liệu:</strong> <%= product.getMaterial() %></p>
                        <% } %>
                        <% if (product.getOrigin() != null) { %>
                            <p><strong>Xuất xứ:</strong> <%= product.getOrigin() %></p>
                        <% } %>
                        <% if (product.getWarrantyMonths() != null) { %>
                            <p><strong>Bảo hành:</strong> <%= product.getWarrantyMonths() %> tháng</p>
                        <% } %>
                        <% if (product.getPower() != null) { %>
                            <p><strong>Công suất:</strong> <%= product.getPower() %></p>
                        <% } %>
                        <% if (product.getModel() != null) { %>
                            <p><strong>Model:</strong> <%= product.getModel() %></p>
                        <% } %>
                    </div>
                    <div class="tab-pane fade" id="reviews-tab-pane">
                        <!-- Form đánh giá -->
                        <% if (userId != null) { %>
                            <div class="review-form mb-4">
                                <h5>Viết đánh giá của bạn</h5>
                                <% if (userReview == null) { %>
                                    <form id="addReviewForm" method="post" enctype="application/x-www-form-urlencoded">
                                        <input type="hidden" name="productId" value="<%= product.getId() %>">
                                        <div class="mb-3">
                                            <label class="form-label">Đánh giá:</label>
                                            <div class="rating-input">
                                                <% for (int i = 5; i >= 1; i--) { %>
                                                    <input type="radio" name="rating" value="<%= i %>" id="star<%= i %>" required>
                                                    <label for="star<%= i %>" class="star-label"><i class="bi bi-star"></i></label>
                                                <% } %>
                                            </div>
                                        </div>
                                        <div class="mb-3">
                                            <label class="form-label">Nhận xét:</label>
                                            <textarea name="comment" class="form-control" rows="3" placeholder="Chia sẻ trải nghiệm của bạn về sản phẩm này..." required></textarea>
                                        </div>
                                        <button type="submit" class="btn btn-primary">Gửi đánh giá</button>
                                    </form>
                                <% } else { %>
                                    <div class="alert alert-info">
                                        <strong>Bạn đã đánh giá sản phẩm này:</strong>
                                        <div class="mt-2">
                                            <% for (int i = 1; i <= 5; i++) { %>
                                                <i class="bi bi-star<%= i <= userReview.getRating() ? "-fill" : "" %> text-warning"></i>
                                            <% } %>
                                            <span class="ms-2"><%= userReview.getComment() %></span>
                                        </div>
                                        <button class="btn btn-sm btn-outline-primary mt-2" onclick="editReview()">Chỉnh sửa</button>
                                    </div>
                                <% } %>
                            </div>
                        <% } else { %>
                            <div class="alert alert-warning">
                                <i class="bi bi-exclamation-triangle"></i> Vui lòng <a href="login.jsp">đăng nhập</a> để viết đánh giá.
                            </div>
                        <% } %>
                        
                        <!-- Danh sách đánh giá -->
                        <div class="reviews-list">
                            <div class="d-flex justify-content-between align-items-center mb-4">
                                <h5 class="mb-0">
                                    <i class="bi bi-star-fill text-warning me-2"></i>
                                    Đánh giá từ khách hàng 
                                    <% if (reviewCount > 0) { %>
                                        <span class="badge bg-primary ms-2"><%= reviewCount %> đánh giá</span>
                                    <% } %>
                                </h5>
                                <% if (averageRating > 0) { %>
                                    <div class="text-end">
                                        <div class="h4 mb-0 text-warning">
                                            <%= String.format("%.1f", averageRating) %>
                                            <i class="bi bi-star-fill"></i>
                                        </div>
                                        <small class="text-muted">Điểm trung bình</small>
                                    </div>
                                <% } %>
                            </div>
                            
                            <% if (reviewList != null && !reviewList.isEmpty()) { %>
                                <div class="review-container">
                                    <% for (Review review : reviewList) { %>
                                        <div class="review-item card mb-3 border-0 shadow-sm">
                                            <div class="card-body">
                                                <div class="d-flex justify-content-between align-items-start mb-3">
                                                    <div class="flex-grow-1">
                                                        <div class="d-flex align-items-center mb-2">
                                                            <div class="rating me-3">
                                                                <% for (int i = 1; i <= 5; i++) { %>
                                                                    <i class="bi bi-star<%= i <= review.getRating() ? "-fill" : "" %> text-warning fs-5"></i>
                                                                <% } %>
                                                                <span class="ms-2 fw-bold text-dark"><%= review.getRating() %>/5</span>
                                                            </div>
                                                            <div class="user-info">
                                                                <strong class="text-primary"><%= review.getUserName() %></strong>
                                                                <small class="text-muted d-block">
                                                                    <i class="bi bi-calendar3 me-1"></i>
                                                                    <%= new java.text.SimpleDateFormat("dd/MM/yyyy 'lúc' HH:mm").format(review.getCreatedAt()) %>
                                                                </small>
                                                            </div>
                                                        </div>
                                                    </div>
                                                    <% if (userId != null && userId == review.getUserId()) { %>
                                                        <div class="review-actions">
                                                            <button class="btn btn-sm btn-outline-warning me-1" onclick="editReview(<%= review.getId() %>)" title="Chỉnh sửa">
                                                                <i class="bi bi-pencil"></i>
                                                            </button>
                                                            <button class="btn btn-sm btn-outline-danger" onclick="deleteReview(<%= review.getId() %>)" title="Xóa">
                                                                <i class="bi bi-trash"></i>
                                                            </button>
                                                        </div>
                                                    <% } %>
                                                </div>
                                                <div class="review-content">
                                                    <p class="mb-0 text-dark" style="line-height: 1.6;">
                                                        <i class="bi bi-chat-quote text-muted me-2"></i>
                                                        <%= review.getComment() %>
                                                    </p>
                                                </div>
                                            </div>
                                        </div>
                                    <% } %>
                                </div>
                            <% } else { %>
                                <div class="text-center py-5">
                                    <i class="bi bi-star text-muted" style="font-size: 3rem;"></i>
                                    <h6 class="text-muted mt-3">Chưa có đánh giá nào cho sản phẩm này</h6>
                                    <p class="text-muted">Hãy là người đầu tiên đánh giá sản phẩm này!</p>
                                </div>
                            <% } %>
                        </div>
                    </div>
                </div>
            </div>
        </div>

        <% if (!relatedProducts.isEmpty()) { %>
            <h3 class="mt-5 mb-4">Sản phẩm liên quan</h3>
            <div class="row row-cols-2 row-cols-md-4 g-4">
            <% for (Product p : relatedProducts) { %>
                <div class="col"><div class="card product-card h-100"><a href="product-detail.jsp?id=<%=p.getId()%>" class="text-decoration-none">
                    <%
                    dao.ProductImageDAO imageDAO = new dao.ProductImageDAO();
                    model.ProductImage mainImage = imageDAO.getMainImage(p.getId());
                    String imageUrl = mainImage != null ? mainImage.getImageUrl() : "Anh/no-image.png";
                    %>
                    <img src="<%= imageUrl %>" class="card-img-top" alt="<%=p.getName()%>" style="height: 250px; object-fit: cover;"
                         onerror="this.style.display='none'; this.nextElementSibling.style.display='block';">
                    <span style="display:none; color:red;">Sản phẩm này chưa có ảnh!</span>
                    <div class="card-body text-center"><h6 class="card-title text-dark"><%=p.getName()%></h6><p class="card-text text-danger fw-bold"><%=formatCurrency(p.getPrice())%></p></div>
                </a></div></div>
            <% } %>
            </div>
        <% } %>
    <% } else { %>
        <div class="alert alert-danger text-center">
            <h4><i class="bi bi-exclamation-triangle-fill"></i> Không tìm thấy sản phẩm</h4>
            <p>Sản phẩm bạn đang tìm kiếm không tồn tại hoặc đã bị xóa. Vui lòng quay lại trang chủ.</p>
            <a href="index.jsp" class="btn btn-primary">Về Trang chủ</a>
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
                    <li class="mb-2"><i class="bi bi-geo-alt me-2"></i> 68 Nguyễn Chí Thanh - Phường Láng - Hà Nội</li>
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

<%-- Include Chat Widget --%>
<jsp:include page="/WEB-INF/chat-widget.jsp">
    <jsp:param name="userId" value="<%= userIdStr %>" />
    <jsp:param name="username" value="<%= usernameStr %>" />
</jsp:include>

<script>
let updateQuantityButtons, updateStockStatus;
document.addEventListener("DOMContentLoaded", function() {
    const quantityInput = document.getElementById('quantity');
    const minusBtn = document.getElementById('minusBtn');
    const plusBtn = document.getElementById('plusBtn');
    const stockStatus = document.getElementById('stock-status');
    if (quantityInput && minusBtn && plusBtn) {
        const maxStock = <%= product != null ? product.getStock() : 0 %>;
        
        updateQuantityButtons = function() {
            const currentValue = parseInt(quantityInput.value);
            minusBtn.disabled = currentValue <= 1;
            plusBtn.disabled = currentValue >= maxStock;
        };
        
        updateStockStatus = function() {
            const currentValue = parseInt(quantityInput.value);
            if (maxStock === 0) {
                stockStatus.className = 'stock-status out';
                stockStatus.innerHTML = '<i class="bi bi-x-circle"></i> Hết hàng';
            } else if (currentValue > maxStock) {
                stockStatus.className = 'stock-status low';
                stockStatus.innerHTML = '<i class="bi bi-exclamation-triangle"></i> Chỉ còn ' + maxStock;
            } else {
                stockStatus.className = 'stock-status available';
                stockStatus.innerHTML = '<i class="bi bi-box-seam"></i> Còn hàng';
            }
        };
        
        quantityInput.addEventListener('change', function() {
            let value = parseInt(this.value);
            if (isNaN(value) || value < 1) {
                value = 1;
            } else if (value > maxStock) {
                value = maxStock;
            }
            this.value = value;
            updateQuantityButtons();
            updateStockStatus();
        });
        
        updateQuantityButtons();
        updateStockStatus();
    }
});

function changeQuantity(delta) {
    const input = document.getElementById('quantity');
    let value = parseInt(input.value);
    if (isNaN(value)) value = 1;
    const maxStock = parseInt(input.getAttribute('max')) || 9999;
    let newValue = value + delta;
    if (newValue < 1) newValue = 1;
    if (newValue > maxStock) newValue = maxStock;
        input.value = newValue;
    if (typeof updateQuantityButtons === 'function') updateQuantityButtons();
    if (typeof updateStockStatus === 'function') updateStockStatus();
}

function validateQuantity() {
    const input = document.getElementById('quantity');
    let value = parseInt(input.value);
    if (isNaN(value) || value < 1) {
        input.value = 1;
    }
    // KHÔNG gọi lại input.dispatchEvent(new Event('change')) để tránh lặp vô hạn
}

// Review functionality
document.addEventListener('DOMContentLoaded', function() {
    const addReviewForm = document.getElementById('addReviewForm');
    if (addReviewForm) {
        addReviewForm.addEventListener('submit', function(e) {
            e.preventDefault();
            addReview();
        });
    }
});

function addReview() {
    const form = document.getElementById('addReviewForm');
    const formData = new FormData(form);
    const params = new URLSearchParams();
    
    // Chuyển FormData thành URLSearchParams
    for (let [key, value] of formData.entries()) {
        params.append(key, value);
    }
    params.append('action', 'add');
    
    fetch('review', {
        method: 'POST',
        headers: {
            'Content-Type': 'application/x-www-form-urlencoded',
        },
        body: params
    })
    .then(response => response.json())
    .then(data => {
        if (data.success) {
            alert(data.message);
            location.reload();
        } else {
            alert('Lỗi: ' + data.message);
        }
    })
    .catch(error => {
        console.error('Error:', error);
        alert('Có lỗi xảy ra khi gửi đánh giá');
    });
}

function editReview(reviewId) {
    const newRating = prompt('Nhập đánh giá mới (1-5):');
    if (newRating === null) return;
    
    const rating = parseInt(newRating);
    if (isNaN(rating) || rating < 1 || rating > 5) {
        alert('Đánh giá phải từ 1 đến 5');
        return;
    }
    
    const comment = prompt('Nhập nhận xét mới:');
    if (comment === null) return;
    
    const params = new URLSearchParams();
    params.append('action', 'update');
    params.append('reviewId', reviewId);
    params.append('rating', rating);
    params.append('comment', comment);
    
    fetch('review', {
        method: 'POST',
        headers: {
            'Content-Type': 'application/x-www-form-urlencoded',
        },
        body: params
    })
    .then(response => response.json())
    .then(data => {
        if (data.success) {
            alert(data.message);
            location.reload();
        } else {
            alert('Lỗi: ' + data.message);
        }
    })
    .catch(error => {
        console.error('Error:', error);
        alert('Có lỗi xảy ra khi cập nhật đánh giá');
    });
}

function deleteReview(reviewId) {
    if (!confirm('Bạn có chắc muốn xóa đánh giá này?')) return;
    
    const params = new URLSearchParams();
    params.append('action', 'delete');
    params.append('reviewId', reviewId);
    
    fetch('review', {
        method: 'POST',
        headers: {
            'Content-Type': 'application/x-www-form-urlencoded',
        },
        body: params
    })
    .then(response => response.json())
    .then(data => {
        if (data.success) {
            alert(data.message);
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

function validateAddToCart() {
    const quantityInput = document.getElementById('quantity');
    const cartQuantityInput = document.getElementById('cartQuantityInput');
    const maxStock = parseInt(quantityInput.getAttribute('max')) || <%= product != null ? product.getStock() : 0 %>;
    let value = parseInt(quantityInput.value);
    if (isNaN(value) || value < 1) value = 1;
    if (value > maxStock) {
        alert('Số lượng vượt quá tồn kho!');
        return false;
    }
    cartQuantityInput.value = value;
    return true;
}

function changeMainImage(thumbnail, imageUrl) {
    // Update the main image src
    var mainImage = document.getElementById('mainImage');
    if (mainImage) {
        mainImage.src = imageUrl;
    }
    // Remove 'active' class from all thumbnails
    var thumbnails = document.querySelectorAll('.product-gallery .thumbnail');
    thumbnails.forEach(function(thumb) {
        thumb.classList.remove('active');
    });
    // Add 'active' class to the clicked thumbnail
    if (thumbnail) {
        thumbnail.classList.add('active');
    }
}
</script>
<script>
  window.contextPath = '<%= request.getContextPath() %>';
</script>
<script src="javascript/ai-widget.js"></script>
</body>
</html>

