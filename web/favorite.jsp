<%@ page import="dao.FavoriteDAO, dao.ProductDAO, dao.CategoryDAO, model.Category" %>
<%@ page import="java.util.List" %>
<%@ page import="model.Product" %>
<%@ page import="java.util.Base64" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.text.NumberFormat, java.util.Locale" %>
<%-- ProductImageDAO removed --%>
<%@ page import="model.ProductImage" %>
<%@ page import="dao.ProductImageDAO" %>
<%!
    // JSP Declaration - Helper method để định dạng tiền tệ Việt Nam
    public String formatCurrency(double amount) {
        try {
            return NumberFormat.getCurrencyInstance(new Locale("vi", "VN")).format(amount);
        } catch (Exception e) {
            // Fallback nếu có lỗi
            return String.valueOf((long)amount) + " ₫";
        }
    }
%>
<%
    Integer userId = (Integer) session.getAttribute("userId");
    String username = (String) session.getAttribute("username");
    if (userId == null) {
        response.sendRedirect("login.jsp");
        return;
    }
    FavoriteDAO favDAO = new FavoriteDAO();
    ProductDAO productDAO = new ProductDAO();
    ProductImageDAO imageDAO = new ProductImageDAO();
    List<Product> favoriteProducts = favDAO.getFavoritesByUser(userId);
    CategoryDAO categoryDAO = new CategoryDAO();
    List<Category> categoryList = categoryDAO.getActiveCategories();
    Object userIdObj = session.getAttribute("userId");
    String userIdStr = (userIdObj != null) ? userIdObj.toString() : "";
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
    <title>Sản phẩm yêu thích - DKShop</title>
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

        /* === FAVORITE SECTION === */
        .favorite-section {
            padding: 3rem 0;
        }

        .page-header {
            background: linear-gradient(135deg, var(--accent-color), #dc2626);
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

        .favorite-card {
            background: var(--bg-white);
            border: none;
            border-radius: var(--border-radius);
            box-shadow: var(--shadow-sm);
            transition: var(--transition);
            overflow: hidden;
            height: 100%;
            position: relative;
        }

        .favorite-card:hover {
            transform: translateY(-8px);
            box-shadow: var(--shadow-lg);
        }

        .favorite-card .card-img-top {
            width: 100%;
            height: 280px;
            object-fit: cover;
            transition: var(--transition);
        }

        .favorite-card:hover .card-img-top {
            transform: scale(1.05);
        }

        .favorite-badge {
            position: absolute;
            top: 1rem;
            left: 1rem;
            background: var(--accent-color);
            color: white;
            padding: 0.25rem 0.75rem;
            border-radius: 20px;
            font-size: 0.75rem;
            font-weight: 600;
            z-index: 2;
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
            z-index: 2;
        }

        .favorite-card:hover .card-actions {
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

        .favorite-card .card-body {
            padding: 1.5rem;
        }

        .favorite-card .card-title {
            font-weight: 600;
            font-size: 1rem;
            margin-bottom: 0.5rem;
            color: var(--text-dark);
            line-height: 1.4;
        }

        .favorite-card .card-title a {
            text-decoration: none;
            color: inherit;
        }

        .favorite-card .card-price {
            font-weight: 700;
            font-size: 1.25rem;
            color: var(--primary-color);
            margin-bottom: 1rem;
        }

        .favorite-card .card-text {
            color: var(--text-light);
            font-size: 0.9rem;
            margin-bottom: 1rem;
        }

        .empty-favorite {
            text-align: center;
            padding: 4rem 2rem;
            background: var(--bg-white);
            border-radius: var(--border-radius);
            box-shadow: var(--shadow-sm);
        }

        .empty-favorite-icon {
            font-size: 4rem;
            color: var(--accent-color);
            margin-bottom: 1.5rem;
        }

        .empty-favorite h3 {
            color: var(--text-dark);
            margin-bottom: 1rem;
        }

        .empty-favorite p {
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

        .btn-outline-danger {
            border: 2px solid var(--accent-color);
            color: var(--accent-color);
            border-radius: 25px;
            padding: 0.75rem 1.5rem;
            font-weight: 600;
            transition: var(--transition);
        }

        .btn-outline-danger:hover {
            background: var(--accent-color);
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
            .favorite-card .card-img-top {
                height: 220px;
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

        .favorite-card {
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
                        <li class="nav-item">
                            <a class="nav-link" href="about.jsp">Giới thiệu</a>
                        </li>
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
                    <h1 class="page-title">❤️ Sản phẩm yêu thích</h1>
                    <p class="page-subtitle">Quản lý và khám phá những sản phẩm bạn đã yêu thích</p>
                </div>
            </div>
    </div>
    </section>

    <section class="favorite-section">
        <div class="container">
    <% if (favoriteProducts != null && !favoriteProducts.isEmpty()) { %>
        <div class="row row-cols-1 row-cols-md-2 row-cols-lg-4 g-4">
            <% for (Product product : favoriteProducts) {
                List<ProductImage> images = imageDAO.getImagesByProductId(product.getId());
            %>
            <div class="col">
                        <div class="favorite-card">
                            <div class="favorite-badge">
                                <i class="bi bi-heart-fill me-1"></i>Yêu thích
                            </div>
                            
                    <a href="product-detail.jsp?id=<%= product.getId() %>" class="text-decoration-none">
                        <% if (images != null && !images.isEmpty()) { %>
                                    <img src="<%= images.get(0).getImageUrl() %>" class="card-img-top" alt="<%= product.getName() %>">
                        <% } else { %>
                                    <img src="Anh/no-image.png" class="card-img-top" alt="No image">
                        <% } %>
                    </a>
                            
                            <div class="card-actions">
                                <a href="product-detail.jsp?id=<%= product.getId() %>" class="btn btn-primary" data-bs-toggle="tooltip" title="Xem chi tiết">
                                    <i class="bi bi-eye"></i>
                                </a>
                                <button type="button" class="btn btn-success" onclick="addToCartFromFavorite(<%= product.getId() %>)" data-bs-toggle="tooltip" title="Thêm vào giỏ hàng">
                                <i class="bi bi-cart-plus"></i>
                            </button>
                                <form action="FavoriteServlet" method="get" class="d-inline" onsubmit="return confirm('Bạn có chắc muốn xoá khỏi yêu thích?');">
                                <input type="hidden" name="action" value="remove">
                                <input type="hidden" name="id" value="<%= product.getId() %>">
                                    <button type="submit" class="btn btn-danger" data-bs-toggle="tooltip" title="Bỏ yêu thích">
                                        <i class="bi bi-heartbreak"></i>
                                    </button>
                            </form>
                            </div>
                            
                            <div class="card-body">
                                <h6 class="card-title">
                                    <a href="product-detail.jsp?id=<%= product.getId() %>"><%= product.getName() %></a>
                                </h6>
                                <p class="card-price"><%= formatCurrency(product.getPrice()) %></p>
                            </div>
                        </div>
                    </div>
                    <% } %>
                </div>
            <% } else { %>
                <div class="empty-favorite">
                    <div class="empty-favorite-icon">
                        <i class="bi bi-heartbreak"></i>
                    </div>
                    <h3>Bạn chưa có sản phẩm yêu thích nào</h3>
                    <p>Hãy khám phá các sản phẩm tuyệt vời và thêm chúng vào danh sách yêu thích của bạn!</p>
                    <a href="index.jsp" class="btn btn-primary btn-lg">
                        <i class="bi bi-shop me-2"></i>Bắt đầu mua sắm
                    </a>
            </div>
            <% } %>
        </div>
    </section>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
<script>
document.addEventListener('DOMContentLoaded', function() {
  var tooltipTriggerList = [].slice.call(document.querySelectorAll('[data-bs-toggle="tooltip"]'));
  tooltipTriggerList.forEach(function (tooltipTriggerEl) {
    new bootstrap.Tooltip(tooltipTriggerEl);
  });
});

// Hàm thêm vào giỏ hàng từ trang yêu thích
function addToCartFromFavorite(productId) {
    // Hiển thị modal chọn số lượng
    const modal = document.createElement('div');
    modal.className = 'modal fade';
    modal.id = 'quantityModal';
    modal.innerHTML = `
        <div class="modal-dialog modal-sm">
            <div class="modal-content">
                <div class="modal-header">
                    <h5 class="modal-title">Chọn số lượng</h5>
                    <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
                </div>
                <div class="modal-body">
                    <div class="quantity-control d-flex align-items-center justify-content-center">
                        <div class="input-group input-group-sm" style="max-width: 150px;">
                            <button type="button" class="btn btn-outline-secondary" onclick="updateModalQuantity(-1)">
                                <i class="bi bi-dash"></i>
                            </button>
                            <input type="number" id="modalQuantity" class="form-control text-center quantity-input" 
                                   value="1" min="1" max="999" onchange="validateModalQuantity()">
                            <button type="button" class="btn btn-outline-secondary" onclick="updateModalQuantity(1)">
                                <i class="bi bi-plus"></i>
                            </button>
                        </div>
                    </div>
                </div>
                <div class="modal-footer">
                    <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Hủy</button>
                    <button type="button" class="btn btn-success" onclick="confirmAddToCart(${productId})">
                        <i class="bi bi-cart-plus"></i> Thêm vào giỏ hàng
                    </button>
                </div>
            </div>
        </div>
    `;
    
    document.body.appendChild(modal);
    const bsModal = new bootstrap.Modal(modal);
    bsModal.show();
    
            modal.addEventListener('hidden.bs.modal', function() {
        modal.remove();
    });
}

function updateModalQuantity(change) {
            const input = document.getElementById('modalQuantity');
            let newQuantity = parseInt(input.value) + change;
            if (newQuantity < 1) newQuantity = 1;
            if (newQuantity > 999) newQuantity = 999;
            input.value = newQuantity;
        }

function validateModalQuantity() {
            const input = document.getElementById('modalQuantity');
            let value = parseInt(input.value);
            if (isNaN(value) || value < 1) input.value = 1;
            if (value > 999) input.value = 999;
        }

function confirmAddToCart(productId) {
            const quantity = document.getElementById('modalQuantity').value;
            
            fetch('CartServlet', {
                method: 'POST',
                headers: {
                    'Content-Type': 'application/x-www-form-urlencoded',
                },
                body: 'action=add&id=' + productId + '&quantity=' + quantity
            })
            .then(response => response.json())
    .then(data => {
                if (data.success) {
        // Đóng modal
        const modal = bootstrap.Modal.getInstance(document.getElementById('quantityModal'));
        modal.hide();
        
        // Hiển thị thông báo thành công
        showNotification('Đã thêm sản phẩm vào giỏ hàng!', 'success');
                } else {
                    showNotification(data.message || 'Có lỗi xảy ra!', 'error');
                }
    })
    .catch(error => {
                console.error('Error:', error);
                showNotification('Có lỗi xảy ra khi thêm vào giỏ hàng!', 'error');
            });
        }

function showNotification(message, type) {
            const alert = document.createElement('div');
            alert.className = 'alert alert-' + (type == 'error' ? 'danger' : 'success') + ' position-fixed top-0 end-0 m-3';
            alert.style.zIndex = '9999';
            alert.innerHTML = `
                <i class="bi bi-${type == 'error' ? 'exclamation-triangle' : 'check-circle'} me-2"></i>
                ${message}
            `;
            document.body.appendChild(alert);
            
            setTimeout(function() {
                alert.remove();
            }, 3000);
        }
    </script>
    
<jsp:include page="/WEB-INF/chat-widget.jsp">
    <jsp:param name="userId" value="<%= userIdStr %>" />
        <jsp:param name="username" value="<%= username %>" />
</jsp:include>
    
    <script>
        window.contextPath = '<%= request.getContextPath() %>';
    </script>
<script src="javascript/ai-widget.js"></script>
</body>
</html>


