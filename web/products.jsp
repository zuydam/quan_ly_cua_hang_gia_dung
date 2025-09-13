<%@ page contentType="text/html; charset=UTF-8" %>
<%@ page import="java.util.List" %>
<%@ page import="dao.ProductDAO" %>
<%@ page import="dao.CategoryDAO" %>
<%@ page import="dao.ProductImageDAO" %>
<%@ page import="model.Product" %>
<%@ page import="model.Category" %>
<%@ page import="model.ProductImage" %>
<%@ page import="java.util.Base64" %>
<%@ page import="java.text.NumberFormat" %>
<%@ page import="java.util.Locale" %>
<%
    String categoryIdStr = request.getParameter("category");
    Integer categoryId = null;
    if (categoryIdStr != null && !categoryIdStr.isEmpty()) {
        try { categoryId = Integer.parseInt(categoryIdStr); } catch (Exception e) { categoryId = null; }
    }
    ProductDAO productDAO = new ProductDAO();
    List<Product> productList = (categoryId != null) ? productDAO.getProductsByCategory(categoryId) : productDAO.getAllProducts();
    CategoryDAO categoryDAO = new CategoryDAO();
    List<Category> categoryList = categoryDAO.getActiveCategories();
    ProductImageDAO productImageDAO = new ProductImageDAO();
    String username = (String) session.getAttribute("username");
    Category currentCategory = (categoryId != null) ? categoryDAO.getCategoryById(categoryId) : null;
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
    <title><%= currentCategory != null ? currentCategory.getName() : "Tất cả sản phẩm" %> - DKShop</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css" rel="stylesheet">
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
            width: 100%;
        }
        .hero-section {
            background: linear-gradient(135deg, var(--primary-color), var(--secondary-color));
            color: white;
            padding: 4rem 0;
            text-align: center;
        }
        .hero-title {
            font-size: 3rem;
            font-weight: 800;
            margin-bottom: 1rem;
        }
        .hero-subtitle {
            font-size: 1.25rem;
            opacity: 0.9;
            margin-bottom: 2rem;
        }
        .category-card {
            background: var(--bg-white);
            border-radius: var(--border-radius);
            padding: 2rem;
            text-align: center;
            box-shadow: var(--shadow-sm);
            transition: var(--transition);
            border: 2px solid transparent;
        }
        .category-card:hover {
            transform: translateY(-5px);
            box-shadow: var(--shadow-lg);
            border-color: var(--primary-color);
        }
        .category-icon {
            font-size: 3rem;
            color: var(--primary-color);
            margin-bottom: 1rem;
        }
        .product-card {
            background: var(--bg-white);
            border-radius: var(--border-radius);
            overflow: hidden;
            box-shadow: var(--shadow-sm);
            transition: var(--transition);
            height: 100%;
        }
        .product-card:hover {
            transform: translateY(-5px);
            box-shadow: var(--shadow-lg);
        }
        .product-image {
            width: 100%;
            height: 200px;
            object-fit: cover;
        }
        .product-info {
            padding: 1.5rem;
        }
        .product-title {
            font-weight: 600;
            margin-bottom: 0.5rem;
            color: var(--text-dark);
        }
        .product-price {
            font-size: 1.25rem;
            font-weight: 700;
            color: var(--accent-color);
            margin-bottom: 1rem;
        }
        .btn-primary {
            background: var(--primary-color);
            border: none;
            padding: 0.75rem 1.5rem;
            border-radius: var(--border-radius);
            font-weight: 600;
            transition: var(--transition);
        }
        .btn-primary:hover {
            background: #1d4ed8;
            transform: translateY(-2px);
        }
        .btn-outline-primary {
            border-color: var(--primary-color);
            color: var(--primary-color);
            padding: 0.75rem 1.5rem;
            border-radius: var(--border-radius);
            font-weight: 600;
            transition: var(--transition);
        }
        .btn-outline-primary:hover {
            background: var(--primary-color);
            border-color: var(--primary-color);
        }
        .section-title {
            font-size: 2.5rem;
            font-weight: 700;
            text-align: center;
            margin-bottom: 3rem;
            color: var(--text-dark);
        }
        .footer {
            background: var(--text-dark);
            color: white;
            padding: 3rem 0 1rem;
        }
        .footer h5 {
            color: var(--secondary-color);
            margin-bottom: 1rem;
        }
        .footer a {
            color: #9ca3af;
            text-decoration: none;
            transition: var(--transition);
        }
        .footer a:hover {
            color: white;
        }
        .badge {
            font-size: 0.75rem;
            padding: 0.5rem 0.75rem;
        }
        .category-filter {
            background: var(--bg-white);
            border-radius: var(--border-radius);
            padding: 1.5rem;
            margin-bottom: 2rem;
            box-shadow: var(--shadow-sm);
        }
        .category-filter h5 {
            color: var(--text-dark);
            margin-bottom: 1rem;
        }
        .category-link {
            display: block;
            padding: 0.75rem 1rem;
            color: var(--text-dark);
            text-decoration: none;
            border-radius: var(--border-radius);
            transition: var(--transition);
            margin-bottom: 0.5rem;
        }
        .category-link:hover, .category-link.active {
            background: var(--primary-color);
            color: white;
        }
        
        /* Search Styles */
        .search-container {
            margin-top: 2rem;
        }
        
        .search-box {
            background: rgba(255, 255, 255, 0.1);
            border-radius: var(--border-radius);
            padding: 1.5rem;
            backdrop-filter: blur(10px);
            border: 1px solid rgba(255, 255, 255, 0.2);
        }
        
        .search-box .input-group {
            box-shadow: var(--shadow-md);
            border-radius: var(--border-radius);
            overflow: hidden;
        }
        
        .search-box .input-group-text {
            border: none;
            background: white;
            color: var(--primary-color);
            border-radius: var(--border-radius) 0 0 var(--border-radius);
        }
        
        .search-box .form-control {
            border: none;
            padding: 1rem 1.5rem;
            font-size: 1rem;
            border-radius: 0;
        }
        
        .search-box .form-control:focus {
            box-shadow: none;
            border-color: transparent;
        }
        
        .search-box .btn {
            border-radius: 0 var(--border-radius) var(--border-radius) 0;
            border: none;
            background: white;
            color: var(--text-dark);
            padding: 1rem 1.5rem;
        }
        
        .search-box .btn:hover {
            background: var(--primary-color);
            color: white;
        }
        
        .advanced-filters {
            background: rgba(255, 255, 255, 0.1);
            border-radius: var(--border-radius);
            padding: 1.5rem;
            backdrop-filter: blur(10px);
            border: 1px solid rgba(255, 255, 255, 0.2);
        }
        
        .advanced-filters .form-control,
        .advanced-filters .form-select {
            border: none;
            border-radius: var(--border-radius);
            padding: 0.75rem 1rem;
            background: rgba(255, 255, 255, 0.9);
        }
        
        .advanced-filters .form-control:focus,
        .advanced-filters .form-select:focus {
            box-shadow: 0 0 0 0.2rem rgba(255, 255, 255, 0.25);
            border-color: transparent;
        }
        
        .advanced-filters .btn {
            border-radius: var(--border-radius);
            padding: 0.75rem 1.5rem;
            font-weight: 600;
        }
        
        /* Product filtering animation */
        .product-card {
            transition: all 0.3s ease;
        }
        
        .product-card.hidden {
            opacity: 0;
            transform: scale(0.8);
            pointer-events: none;
        }
        
        .product-card.visible {
            opacity: 1;
            transform: scale(1);
        }
        
        /* Search results counter */
        .search-results-info {
            background: var(--bg-white);
            border-radius: var(--border-radius);
            padding: 1rem 1.5rem;
            margin-bottom: 2rem;
            box-shadow: var(--shadow-sm);
            border-left: 4px solid var(--primary-color);
        }
        
        .search-results-info .badge {
            background: var(--primary-color);
            font-size: 0.875rem;
        }
        
        /* No results styling */
        .no-results {
            text-align: center;
            padding: 3rem 1rem;
            background: var(--bg-white);
            border-radius: var(--border-radius);
            box-shadow: var(--shadow-sm);
        }
        
        .no-results i {
            font-size: 4rem;
            color: var(--text-light);
            margin-bottom: 1rem;
        }
        
        .no-results h4 {
            color: var(--text-dark);
            margin-bottom: 1rem;
        }
        
        .no-results p {
            color: var(--text-light);
            margin-bottom: 2rem;
        }
    </style>
</head>
<body>
    <!-- Navigation -->
    <nav class="navbar navbar-expand-lg fixed-top">
        <div class="container">
            <a class="navbar-brand" href="index.jsp">DKShop</a>
            <button class="navbar-toggler" type="button" data-bs-toggle="collapse" data-bs-target="#navbarNav">
                <span class="navbar-toggler-icon"></span>
            </button>
            <div class="collapse navbar-collapse" id="navbarNav">
                <ul class="navbar-nav me-auto">
                    <li class="nav-item">
                        <a class="nav-link" href="index.jsp">Trang chủ</a>
                    </li>
                    <li class="nav-item">
                        <a class="nav-link active" href="products.jsp">Sản phẩm</a>
                    </li>
                    <li class="nav-item">
                        <a class="nav-link" href="about.jsp">Giới thiệu</a>
                    </li>
                </ul>
                <ul class="navbar-nav">
                    <% if (username != null) { %>
                        <li class="nav-item">
                            <a class="nav-link" href="cart.jsp">
                                <i class="bi bi-cart3"></i> Giỏ hàng
                                <% if (cartCount > 0) { %>
                                    <span class="badge bg-danger"><%= cartCount %></span>
                                <% } %>
                            </a>
                        </li>
                        <li class="nav-item">
                            <a class="nav-link" href="favorite.jsp">
                                <i class="bi bi-heart"></i> Yêu thích
                                <% if (favoriteCount > 0) { %>
                                    <span class="badge bg-danger"><%= favoriteCount %></span>
                                <% } %>
                            </a>
                        </li>
                        <li class="nav-item dropdown">
                            <a class="nav-link dropdown-toggle" href="#" role="button" data-bs-toggle="dropdown">
                                <i class="bi bi-person-circle"></i> <%= username %>
                            </a>
                            <ul class="dropdown-menu">
                                <li><a class="dropdown-item" href="user-profile.jsp">Hồ sơ</a></li>
                                <li><a class="dropdown-item" href="userOrders.jsp">Đơn hàng</a></li>
                                <li><hr class="dropdown-divider"></li>
                                <li><a class="dropdown-item" href="logout.jsp">Đăng xuất</a></li>
                            </ul>
                        </li>
                    <% } else { %>
                        <li class="nav-item">
                            <a class="nav-link" href="login.jsp">Đăng nhập</a>
                        </li>
                        <li class="nav-item">
                            <a class="nav-link" href="register.jsp">Đăng ký</a>
                        </li>
                    <% } %>
                </ul>
            </div>
        </div>
    </nav>

    <!-- Hero Section -->
    <section class="hero-section" style="margin-top: 80px;">
        <div class="container">
            <h1 class="hero-title">
                <%= currentCategory != null ? currentCategory.getName() : "Tất cả sản phẩm" %>
            </h1>
            <p class="hero-subtitle">
                <%= currentCategory != null ? "Khám phá các sản phẩm " + currentCategory.getName().toLowerCase() + " chất lượng cao" : "Khám phá bộ sưu tập sản phẩm đa dạng và chất lượng cao" %>
            </p>
            
            <!-- Advanced Search Section -->
            <div class="search-container mt-4">
                <div class="row justify-content-center">
                    <div class="col-lg-8">
                        <div class="search-box">
                            <div class="input-group">
                                <span class="input-group-text bg-white border-end-0">
                                    <i class="bi bi-search text-primary"></i>
                                </span>
                                <input type="text" id="productSearchInput" class="form-control border-start-0" 
                                       placeholder="Tìm kiếm sản phẩm theo tên, mô tả..." 
                                       style="border-left: none;">
                                <button class="btn btn-outline-secondary" type="button" id="advancedSearchToggle">
                                    <i class="bi bi-funnel"></i>
                                </button>
                            </div>
                            
                            <!-- Advanced Filters -->
                            <div class="advanced-filters mt-3" id="advancedFilters" style="display: none;">
                                <div class="row g-3">
                                    <div class="col-md-4">
                                        <label class="form-label text-white">Khoảng giá:</label>
                                        <div class="d-flex gap-2">
                                            <input type="number" id="minPrice" class="form-control" placeholder="Từ">
                                            <input type="number" id="maxPrice" class="form-control" placeholder="Đến">
                                        </div>
                                    </div>
                                    <div class="col-md-4">
                                        <label class="form-label text-white">Sắp xếp:</label>
                                        <select id="sortBy" class="form-select">
                                            <option value="">Mặc định</option>
                                            <option value="name-asc">Tên A-Z</option>
                                            <option value="name-desc">Tên Z-A</option>
                                            <option value="price-asc">Giá tăng dần</option>
                                            <option value="price-desc">Giá giảm dần</option>
                                        </select>
                                    </div>
                                    <div class="col-md-4">
                                        <label class="form-label text-white">Thương hiệu:</label>
                                        <select id="brandFilter" class="form-select">
                                            <option value="">Tất cả thương hiệu</option>
                                            <option value="Samsung">Samsung</option>
                                            <option value="LG">LG</option>
                                            <option value="Panasonic">Panasonic</option>
                                            <option value="Toshiba">Toshiba</option>
                                            <option value="Sharp">Sharp</option>
                                            <option value="Electrolux">Electrolux</option>
                                            <option value="Bosch">Bosch</option>
                                            <option value="Mitsubishi">Mitsubishi</option>
                                        </select>
                                    </div>
                                </div>
                                <div class="row mt-3">
                                    <div class="col-12 text-center">
                                        <button type="button" id="clearFilters" class="btn btn-outline-light me-2">
                                            <i class="bi bi-x-circle"></i> Xóa bộ lọc
                                        </button>
                                        <button type="button" id="applyFilters" class="btn btn-light">
                                            <i class="bi bi-check-circle"></i> Áp dụng
                                        </button>
                                    </div>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </section>

    <!-- Products Section -->
    <section class="py-5">
        <div class="container">
            <div class="row">
                <!-- Category Filter -->
                <div class="col-lg-3">
                    <div class="category-filter">
                        <h5><i class="bi bi-funnel"></i> Danh mục</h5>
                        <a href="products.jsp" class="category-link <%= currentCategory == null ? "active" : "" %>">
                            <i class="bi bi-grid"></i> Tất cả sản phẩm
                        </a>
                        <% for (Category category : categoryList) { %>
                            <a href="products.jsp?category=<%= category.getId() %>" 
                               class="category-link <%= (currentCategory != null && currentCategory.getId() == category.getId()) ? "active" : "" %>">
                                <i class="bi bi-tag"></i> <%= category.getName() %>
                            </a>
                        <% } %>
                    </div>
                </div>

                <!-- Products Grid -->
                <div class="col-lg-9">
                    <!-- Search Results Info -->
                    <div class="search-results-info" id="searchResultsInfo" style="display: none;">
                        <div class="d-flex justify-content-between align-items-center">
                            <div>
                                <span class="badge me-2">Kết quả tìm kiếm</span>
                                <span id="resultsCount">0</span> sản phẩm được tìm thấy
                            </div>
                            <button type="button" class="btn btn-sm btn-outline-primary" id="clearSearch">
                                <i class="bi bi-x-circle"></i> Xóa tìm kiếm
                            </button>
                        </div>
                    </div>
                    
                    <!-- No Results Message -->
                    <div class="no-results" id="noResultsMessage" style="display: none;">
                        <i class="bi bi-search"></i>
                        <h4>Không tìm thấy sản phẩm</h4>
                        <p>Không có sản phẩm nào phù hợp với tiêu chí tìm kiếm của bạn.</p>
                        <button type="button" class="btn btn-primary" id="clearSearchBtn">
                            <i class="bi bi-arrow-left"></i> Xem tất cả sản phẩm
                        </button>
                    </div>
                    
                    <div class="row" id="productsContainer">
                        <% if (productList.isEmpty()) { %>
                            <div class="col-12 text-center">
                                <div class="alert alert-info">
                                    <i class="bi bi-info-circle me-2"></i>
                                    Không có sản phẩm nào trong danh mục này.
                                </div>
                            </div>
                        <% } else { %>
                            <% for (Product product : productList) { %>
                                <div class="col-md-6 col-lg-4 mb-4">
                                    <div class="product-card">
                                                                                 <%
                                             model.ProductImage mainImage = productImageDAO.getMainImage(product.getId());
                                             String imageUrl = (mainImage != null && mainImage.getImageUrl() != null) ? mainImage.getImageUrl() : "Anh/no-image.png";
                                         %>
                                         <img src="<%= imageUrl %>" 
                                              class="product-image" alt="<%= product.getName() %>"
                                              onerror="this.src='Anh/no-image.png'">
                                        <div class="product-info">
                                            <h5 class="product-title"><%= product.getName() %></h5>
                                            <div class="product-price">
                                                <%= currencyFormatter.format(product.getPrice()) %>
                                            </div>
                                            <div class="d-flex gap-2">
                                                <a href="product-detail.jsp?id=<%= product.getId() %>" 
                                                   class="btn btn-outline-primary flex-fill">
                                                    <i class="bi bi-eye"></i> Xem chi tiết
                                                </a>
                                                <% if (username != null) { %>
                                                    <button class="btn btn-outline-danger" 
                                                            onclick="addToFavorite(<%= product.getId() %>)">
                                                        <i class="bi bi-heart"></i>
                                                    </button>
                                                <% } %>
                                            </div>
                                        </div>
                                    </div>
                                </div>
                            <% } %>
                        <% } %>
                    </div>
                </div>
            </div>
        </div>
    </section>

    <!-- Footer -->
    <footer class="footer">
        <div class="container">
            <div class="row">
                <div class="col-md-4">
                    <h5>DKShop</h5>
                    <p>Không gian của bạn - Nơi tìm kiếm những sản phẩm chất lượng cao với giá cả hợp lý.</p>
                </div>
                <div class="col-md-4">
                    <h5>Liên kết</h5>
                    <ul class="list-unstyled">
                        <li><a href="index.jsp">Trang chủ</a></li>
                        <li><a href="products.jsp">Sản phẩm</a></li>
                        <li><a href="about.jsp">Giới thiệu</a></li>
                    </ul>
                </div>
                <div class="col-md-4">
                    <h5>Liên hệ</h5>
                    <ul class="list-unstyled">
                        <li><i class="bi bi-geo-alt"></i> 123 Đường ABC, Quận XYZ, TP.HCM</li>
                        <li><i class="bi bi-telephone"></i> 0123 456 789</li>
                        <li><i class="bi bi-envelope"></i> info@dkshop.com</li>
                    </ul>
                </div>
            </div>
            <hr>
            <div class="text-center">
                <p>&copy; 2024 DKShop. Tất cả quyền được bảo lưu.</p>
            </div>
        </div>
    </footer>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
    <script>
        // Global variables for search functionality
        let allProducts = [];
        let filteredProducts = [];
        let searchTimeout;
        
        // Initialize search functionality
        document.addEventListener('DOMContentLoaded', function() {
            initializeSearch();
            loadAllProducts();
        });
        
        function initializeSearch() {
            // Search input functionality
            const searchInput = document.getElementById('productSearchInput');
            const advancedToggle = document.getElementById('advancedSearchToggle');
            const advancedFilters = document.getElementById('advancedFilters');
            const clearFilters = document.getElementById('clearFilters');
            const applyFilters = document.getElementById('applyFilters');
            const clearSearch = document.getElementById('clearSearch');
            const clearSearchBtn = document.getElementById('clearSearchBtn');
            
            // Toggle advanced filters
            advancedToggle.addEventListener('click', function() {
                const isVisible = advancedFilters.style.display !== 'none';
                advancedFilters.style.display = isVisible ? 'none' : 'block';
                this.innerHTML = isVisible ? '<i class="bi bi-funnel"></i>' : '<i class="bi bi-funnel-fill"></i>';
            });
            
            // Search input with debouncing
            searchInput.addEventListener('input', function() {
                clearTimeout(searchTimeout);
                searchTimeout = setTimeout(() => {
                    performSearch();
                }, 300);
            });
            
            // Clear filters
            clearFilters.addEventListener('click', function() {
                document.getElementById('minPrice').value = '';
                document.getElementById('maxPrice').value = '';
                document.getElementById('sortBy').value = '';
                document.getElementById('brandFilter').value = '';
                performSearch();
            });
            
            // Apply filters
            applyFilters.addEventListener('click', function() {
                performSearch();
            });
            
            // Clear search
            clearSearch.addEventListener('click', clearAllSearch);
            clearSearchBtn.addEventListener('click', clearAllSearch);
            
            // Keyboard shortcuts
            searchInput.addEventListener('keydown', function(e) {
                if (e.key === 'Escape') {
                    clearAllSearch();
                }
            });
        }
        
        function loadAllProducts() {
            // Get all product cards and store their data
            const productCards = document.querySelectorAll('.product-card');
            allProducts = Array.from(productCards).map(card => {
                const container = card.closest('.col-md-6');
                return {
                    element: container,
                    name: card.querySelector('.product-title').textContent.toLowerCase(),
                    price: parseFloat(card.querySelector('.product-price').textContent.replace(/[^\d]/g, '')),
                    brand: extractBrand(card.querySelector('.product-title').textContent),
                    originalDisplay: container.style.display
                };
            });
            filteredProducts = [...allProducts];
        }
        
        function extractBrand(productName) {
            const brands = ['Samsung', 'LG', 'Panasonic', 'Toshiba', 'Sharp', 'Electrolux', 'Bosch', 'Mitsubishi'];
            for (const brand of brands) {
                if (productName.toLowerCase().includes(brand.toLowerCase())) {
                    return brand;
                }
            }
            return '';
        }
        
        function performSearch() {
            const searchTerm = document.getElementById('productSearchInput').value.toLowerCase().trim();
            const minPrice = parseFloat(document.getElementById('minPrice').value) || 0;
            const maxPrice = parseFloat(document.getElementById('maxPrice').value) || Infinity;
            const sortBy = document.getElementById('sortBy').value;
            const brandFilter = document.getElementById('brandFilter').value.toLowerCase();
            
            // Filter products
            filteredProducts = allProducts.filter(product => {
                const matchesSearch = searchTerm === '' || product.name.includes(searchTerm);
                const matchesPrice = product.price >= minPrice && product.price <= maxPrice;
                const matchesBrand = brandFilter === '' || product.brand.toLowerCase() === brandFilter;
                
                return matchesSearch && matchesPrice && matchesBrand;
            });
            
            // Sort products
            if (sortBy) {
                sortProducts(filteredProducts, sortBy);
            }
            
            // Update display
            updateProductDisplay();
        }
        
        function sortProducts(products, sortBy) {
            switch (sortBy) {
                case 'name-asc':
                    products.sort((a, b) => a.name.localeCompare(b.name));
                    break;
                case 'name-desc':
                    products.sort((a, b) => b.name.localeCompare(a.name));
                    break;
                case 'price-asc':
                    products.sort((a, b) => a.price - b.price);
                    break;
                case 'price-desc':
                    products.sort((a, b) => b.price - a.price);
                    break;
            }
        }
        
        function updateProductDisplay() {
            const searchResultsInfo = document.getElementById('searchResultsInfo');
            const noResultsMessage = document.getElementById('noResultsMessage');
            const productsContainer = document.getElementById('productsContainer');
            const resultsCount = document.getElementById('resultsCount');
            
            // Hide all products first
            allProducts.forEach(product => {
                product.element.style.display = 'none';
                product.element.classList.add('hidden');
            });
            
            // Show filtered products with animation
            if (filteredProducts.length > 0) {
                filteredProducts.forEach((product, index) => {
                    setTimeout(() => {
                        product.element.style.display = '';
                        product.element.classList.remove('hidden');
                        product.element.classList.add('visible');
                    }, index * 50);
                });
                
                // Show search results info
                searchResultsInfo.style.display = 'block';
                resultsCount.textContent = filteredProducts.length;
                noResultsMessage.style.display = 'none';
            } else {
                // Show no results message
                searchResultsInfo.style.display = 'none';
                noResultsMessage.style.display = 'block';
            }
        }
        
        function clearAllSearch() {
            // Reset all inputs
            document.getElementById('productSearchInput').value = '';
            document.getElementById('minPrice').value = '';
            document.getElementById('maxPrice').value = '';
            document.getElementById('sortBy').value = '';
            document.getElementById('brandFilter').value = '';
            
            // Hide advanced filters
            document.getElementById('advancedFilters').style.display = 'none';
            document.getElementById('advancedSearchToggle').innerHTML = '<i class="bi bi-funnel"></i>';
            
            // Reset display
            filteredProducts = [...allProducts];
            updateProductDisplay();
            
            // Hide search info
            document.getElementById('searchResultsInfo').style.display = 'none';
            document.getElementById('noResultsMessage').style.display = 'none';
            
            // Show all products
            allProducts.forEach(product => {
                product.element.style.display = product.originalDisplay || '';
                product.element.classList.remove('hidden', 'visible');
            });
        }
        
        function addToFavorite(productId) {
            fetch('FavoriteServlet', {
                method: 'POST',
                headers: {
                    'Content-Type': 'application/x-www-form-urlencoded',
                },
                body: 'action=add&productId=' + productId
            })
            .then(response => {
                // Kiểm tra content-type để xác định response type
                const contentType = response.headers.get('content-type');
                if (contentType && contentType.includes('application/json')) {
                    return response.json();
                } else {
                    // Nếu không phải JSON, có thể là HTML error page
                    throw new Error('Server returned non-JSON response');
                }
            })
            .then(data => {
                if (data.success) {
                    alert('Đã thêm vào danh sách yêu thích!');
                    location.reload();
                } else {
                    alert('Có lỗi xảy ra: ' + (data.message || 'Không xác định'));
                }
            })
            .catch(error => {
                console.error('Error:', error);
                alert('Có lỗi xảy ra khi thêm vào yêu thích. Vui lòng thử lại sau.');
            });
        }
    </script>
</body>
</html> 