<%@page import="model.Product"%>
<%@page import="java.util.Base64"%>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@page import="java.util.ArrayList"%>
<%@ page import="java.util.List" %>
<%@ page import="model.User" %>
<%@ page import="model.Category" %>
<%@ page import="model.Brand" %>
<%@ page import="java.text.NumberFormat" %>
<%@ page import="java.util.Locale" %>
<%@ page import="com.google.gson.Gson" %>
<%@ page import="java.util.Map" %>
<%@ page import="java.util.HashMap" %>


<%!
    // JSP Declaration - Helper method để định dạng tiền tệ Việt Nam
    public String formatCurrency(double amount) {
        try {
            long longAmount = Math.round(amount);
            String numberStr = String.valueOf(longAmount);
            StringBuilder formatted = new StringBuilder();
            int count = 0;
            for (int i = numberStr.length() - 1; i >= 0; i--) {
                if (count > 0 && count % 3 == 0) {
                    formatted.insert(0, ".");
                }
                formatted.insert(0, numberStr.charAt(i));
                count++;
            }
            return formatted.toString() + " ₫";
        } catch (Exception e) {
            return String.valueOf((long)amount) + " ₫";
        }
    }
    
    // JSP Declaration - Helper method để hiển thị trạng thái tồn kho
    public String getStockStatus(int stock) {
        if (stock <= 0) {
            return "<span class='badge text-bg-danger'>Hết hàng</span>";
        } else if (stock <= 10) {
            return "<span class='badge text-bg-warning'>Sắp hết</span>";
        } else {
            return "<span class='badge text-bg-success'>Còn hàng</span>";
        }
    }
%>
<%
    String view = (String) request.getAttribute("view");
    if (view == null) view = "home";
    String errorMessage = (String) request.getAttribute("errorMessage");
    String successMessage = (String) request.getAttribute("successMessage");
    List<Category> categoryList = (List<Category>) request.getAttribute("categoryList");
    if (categoryList == null) categoryList = new ArrayList<>();
    List<Brand> brandList = (List<Brand>) request.getAttribute("brandList");
    if (brandList == null) brandList = new ArrayList<>();
    List<Product> productList = (List<Product>) request.getAttribute("products");
    if (productList == null) productList = new ArrayList<>();
    List<User> userList = (List<User>) request.getAttribute("userList");
    if (userList == null) userList = new ArrayList<>();
%>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <title>Trang Quản Trị - DK Store</title>
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.css" rel="stylesheet">
    <script src="https://code.jquery.com/jquery-3.6.0.min.js"></script>
    <script src="https://cdn.jsdelivr.net/npm/chart.js"></script>
        <style>
            body, html {
                height: 100%;
                margin: 0;
                padding: 0;
                overflow-x: hidden;
            }
            body {
                display: flex;
                min-height: 100vh;
                background: #f0f2f5;
            }
            .sidebar {
                width: 220px;
                min-width: 220px;
                max-width: 220px;
                background: #212529;
                height: 100vh;
                overflow-y: auto;
                display: flex;
                flex-direction: column;
                transition: transform 0.3s ease;
                z-index: 1000;
            }
            .sidebar .sidebar-header { 
                padding: 0 25px; 
                margin-bottom: 20px; 
                display: flex; 
                align-items: center; 
                color: #fff; 
            }
            .sidebar .nav-link { 
                color: #adb5bd; 
                padding: 12px 25px; 
                display: flex; 
                align-items: center; 
                font-weight: 500; 
                border-left: 3px solid transparent; 
                transition: background-color 0.2s, color 0.2s; 
            }
            .sidebar .nav-link i { 
                font-size: 1.2rem; 
                margin-right: 15px; 
                width: 20px; 
                text-align: center; 
            }
            .sidebar .nav-link:hover { 
                background-color: #343a40; 
                color: #fff; 
            }
            .sidebar .nav-link.active { 
                background-color: #4facfe; 
                color: #fff; 
                border-left-color: #4facfe; 
                font-weight: 600; 
            }
            .main-content {
                flex: 1;
                min-width: 0;
                overflow-x: auto;
                background: #f0f2f5;
                min-height: 100vh;
                box-sizing: border-box;
                padding: 0;
            }
            .main-header {
                background: #fff;
                padding: 15px 25px;
                border-radius: 0;
                margin-bottom: 0;
                box-shadow: 0 2px 10px rgba(0,0,0,0.1);
                border-bottom: 1px solid #e9ecef;
                display: flex;
                justify-content: space-between;
                align-items: center;
                position: sticky;
                top: 0;
                z-index: 1030;
                backdrop-filter: blur(10px);
                background: rgba(255, 255, 255, 0.95);
            }
            .mobile-menu-toggle {
                display: none;
                background: none;
                border: none;
                color: #333;
                font-size: 1.5rem;
                padding: 8px;
            }
            
            /* Search Styles */
            .search-section {
                background: #fff;
                border-radius: 12px;
                box-shadow: 0 2px 10px rgba(0,0,0,0.1);
            }
            
            .search-section .card {
                border: none;
                box-shadow: none;
            }
            
            .search-section .input-group-text {
                border: none;
                background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
                color: white;
                border-radius: 8px 0 0 8px;
            }
            
            .search-section .form-control,
            .search-section .form-select {
                border: 1px solid #e9ecef;
                border-radius: 8px;
                padding: 0.75rem 1rem;
                font-size: 0.9rem;
                transition: all 0.3s ease;
            }
            
            .search-section .form-control:focus,
            .search-section .form-select:focus {
                border-color: #667eea;
                box-shadow: 0 0 0 0.2rem rgba(102, 126, 234, 0.25);
            }
            
            .search-section .btn {
                border-radius: 8px;
                padding: 0.75rem 1rem;
                font-weight: 600;
                transition: all 0.3s ease;
            }
            
            .search-section .btn:hover {
                transform: translateY(-1px);
                box-shadow: 0 4px 12px rgba(0,0,0,0.15);
            }
            
            .advanced-filters {
                background: linear-gradient(135deg, #f8f9fa 0%, #e9ecef 100%);
                border-radius: 12px;
                padding: 1.5rem;
                border: 1px solid #dee2e6;
            }
            
            .advanced-filters .form-label {
                font-weight: 600;
                color: #495057;
                margin-bottom: 0.5rem;
            }
            
            .search-results-info {
                background: linear-gradient(135deg, #e3f2fd 0%, #bbdefb 100%);
                border-radius: 8px;
                padding: 1rem 1.5rem;
                border-left: 4px solid #2196f3;
            }
            
            .search-results-info .badge {
                background: #2196f3;
                font-size: 0.875rem;
            }
            
            /* Product filtering animation */
            .product-table tbody tr {
                transition: all 0.3s ease;
            }
            
            .product-table tbody tr.hidden {
                opacity: 0;
                transform: scale(0.95);
                pointer-events: none;
            }
            
            .product-table tbody tr.visible {
                opacity: 1;
                transform: scale(1);
            }
            
            /* No results styling */
            .no-results {
                text-align: center;
                padding: 3rem 1rem;
                background: #fff;
                border-radius: 12px;
                box-shadow: 0 2px 10px rgba(0,0,0,0.1);
                margin-top: 2rem;
            }
            
            .no-results i {
                font-size: 4rem;
                color: #6c757d;
                margin-bottom: 1rem;
            }
            
            .no-results h4 {
                color: #495057;
                margin-bottom: 1rem;
            }
            
            .no-results p {
                color: #6c757d;
                margin-bottom: 2rem;
            }
                cursor: pointer;
                border-radius: 6px;
                transition: all 0.3s ease;
            }
            .mobile-menu-toggle:hover {
                background: #f8f9fa;
                color: #4facfe;
            }
            .header-left {
                display: flex;
                align-items: center;
                gap: 15px;
            }
            .header-right {
                display: flex;
                align-items: center;
                gap: 15px;
            }
            .header-title {
                font-size: 1.25rem;
                font-weight: 600;
                color: #212529;
                margin: 0;
            }
            .header-subtitle {
                font-size: 0.875rem;
                color: #6c757d;
                margin: 0;
            }
            .header-info {
                margin-left: 10px;
            }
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
                font-size: 1.2rem;
                margin-right: 10px;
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
            .btn-primary {
                background: linear-gradient(135deg, #4facfe 0%, #00f2fe 100%);
                border: none;
                padding: 8px 16px;
                border-radius: 8px;
                font-weight: 500;
                transition: all 0.3s ease;
            }
            .btn-primary:hover {
                transform: translateY(-1px);
                box-shadow: 0 4px 12px rgba(79, 172, 254, 0.4);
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
            
            /* Smooth scroll behavior */
            html {
                scroll-behavior: smooth;
            }
            
            /* Header shadow on scroll */
            .main-header.scrolled {
                box-shadow: 0 4px 20px rgba(0,0,0,0.15);
                background: rgba(255, 255, 255, 0.98);
            }
            .content-card {
                background: #fff;
                border-radius: 0;
                box-shadow: none;
                padding: 20px 24px 10px 24px;
                margin-bottom: 0;
                border-bottom: 1.5px solid #e9ecef;
            }
            .content-card:last-child {
                border-bottom: none;
            }
            .table-responsive {
                width: 100%;
                overflow-x: auto;
            }
            .table {
                margin-bottom: 0;
            }
            .row, .col, .d-flex, h2, h3, h4, h5, h6 {
                margin-bottom: 0 !important;
                margin-top: 0 !important;
            }
            .pb-2, .pt-2 {
                padding-bottom: 8px !important;
                padding-top: 8px !important;
            }
            .mb-4, .mt-4, .mb-3, .mt-3, .g-4, .g-3 {
                margin-bottom: 0 !important;
                margin-top: 0 !important;
            }
            .stat-card { 
                padding: 16px; 
                border-radius: 8px; 
                transition: transform 0.2s, box-shadow 0.2s; 
            }
            .stat-card:hover { 
                transform: translateY(-2px); 
                box-shadow: 0 4px 8px rgba(0,0,0,.12); 
            }
            .stat-card .stat-icon { 
                font-size: 3rem; 
                opacity: 0.6; 
            }
            .chart-container { 
                position: relative; 
                height: 300px; 
                width: 100%; 
            }
            .chart-card { 
                background: #fff; 
                border-radius: 0; 
                padding: 16px; 
                box-shadow: none; 
                border-bottom: 1px solid #e9ecef; 
                border-top: 1px solid #e9ecef; 
                margin-bottom: 0; 
            }
            .chart-card:last-child { 
                border-bottom: none; 
            }
            .chart-header { 
                margin-bottom: 12px; 
                text-align: center; 
            }
            .chart-title { 
                font-size: 1.1rem; 
                font-weight: 600; 
                color: #212529; 
                margin-bottom: 5px; 
            }
            .chart-subtitle { 
                font-size: 0.875rem; 
                color: #6c757d; 
                margin: 0; 
            }
            .spinning { 
                animation: spin 1s linear infinite; 
            }
            @keyframes spin { 
                from { transform: rotate(0deg); } 
                to { transform: rotate(360deg); } 
            }
            
            /* Bố cục liền mạch cho bảng và các khối */
            .product-table th {
                background-color: #f8f9fa;
                border-bottom: 2px solid #dee2e6;
                font-weight: 600;
                color: #495057;
            }
            .product-table td {
                vertical-align: middle;
                padding: 12px 8px;
            }
            .product-image {
                border-radius: 8px;
                box-shadow: 0 2px 4px rgba(0,0,0,0.1);
                transition: transform 0.2s;
            }
            .product-image:hover { 
                transform: scale(1.05); 
            }
            .price-cell { 
                font-weight: 600; 
                color: #dc3545; 
                font-size: 0.95rem; 
            }
            .stock-info { 
                font-size: 0.875rem; 
            }
            .stock-badge { 
                font-size: 0.75rem; 
                padding: 4px 8px; 
            }
            /* Thêm class sticky header cho bảng */
            .table thead th {
                position: sticky;
                top: 0;
                background: #fff;
                z-index: 2;
            }
            .table-hover tbody tr:hover {
                background: #f6f8fa;
            }
            
            #detailProductGallery img {
                height: 60px;
                width: 60px;
                object-fit: cover;
                border-radius: 6px;
                border: 2px solid #dee2e6;
                cursor: pointer;
                transition: border 0.2s;
            }
            #detailProductGallery img.selected {
                border: 2px solid #4facfe;
            }
            
            /* Responsive Design - Large Tablets and Small Desktops */
            @media (max-width: 1024px) {
                .sidebar {
                    width: 200px;
                    min-width: 200px;
                    max-width: 200px;
                }
                .chart-container {
                    height: 280px;
                }
                .stat-card .stat-icon {
                    font-size: 2.5rem;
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
                    padding: 8px 0 0 0;
                }
                .main-header {
                    padding: 12px 15px;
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
                .chart-container {
                    height: 250px;
                }
                .content-card, .chart-card {
                    padding: 15px 12px;
                }
                .stat-card {
                    padding: 12px;
                }
                .stat-card .stat-icon {
                    font-size: 2rem;
                }
                .table-responsive {
                    overflow-x: auto;
                }
                .modal-dialog {
                    margin: 10px;
                }
                .btn {
                    padding: 8px 12px;
                    font-size: 0.875rem;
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
                .header-right {
                    flex-shrink: 0;
                }
                .header-title {
                    font-size: 1rem;
                }
                .header-subtitle {
                    font-size: 0.75rem;
                }
                .user-avatar {
                    width: 30px;
                    height: 30px;
                    font-size: 0.9rem;
                    margin-right: 8px;
                }
                .user-info strong {
                    font-size: 0.8rem;
                }
                .user-info small {
                    font-size: 0.7rem;
                }
                .content-card, .chart-card {
                    padding: 10px 8px;
                }
                .chart-container {
                    height: 200px;
                }
                .stat-card {
                    padding: 10px;
                    margin-bottom: 10px;
                }
                .stat-card .stat-icon {
                    font-size: 1.5rem;
                }
                .table-responsive {
                    font-size: 0.875rem;
                }
                .table td, .table th {
                    padding: 8px 4px;
                }
                .modal-dialog {
                    margin: 5px;
                    max-width: calc(100% - 10px);
                }
                .btn {
                    padding: 6px 10px;
                    font-size: 0.8rem;
                }
                .product-image {
                    width: 60px;
                    height: 60px;
                }
                
                /* Mobile table improvements */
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
                .content-card, .chart-card {
                    padding: 8px 6px;
                }
                .chart-container {
                    height: 180px;
                }
                .stat-card {
                    padding: 8px;
                }
                .stat-card .stat-icon {
                    font-size: 1.25rem;
                }
                .table-responsive {
                    font-size: 0.8rem;
                }
                .table td, .table th {
                    padding: 6px 3px;
                }
                .product-image {
                    width: 50px;
                    height: 50px;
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
        </style>
</head>
<body>
   
    <!-- Đã bỏ khai báo lại biến view ở đây để tránh trùng lặp -->
    <div class="sidebar">
        <div class="sidebar-header">
            <img src="Anh/logo1.png" alt="Logo" height="35" class="me-2">
            <strong class="fs-5">DK Admin</strong>
        </div>
        <nav class="nav flex-column">
            <a href="AdminDashboardServlet?action=home" class="nav-link <%= "home".equals(view) ? "active" : "" %>"><i class="bi bi-house-door-fill"></i> Trang chủ</a>
            <a href="ReportServlet" class="nav-link <%= "report".equals(view) ? "active" : "" %>"><i class="bi bi-bar-chart-line-fill"></i> Báo cáo</a>
            <a href="AdminUserServlet" class="nav-link <%= "account".equals(view) ? "active" : "" %>"><i class="bi bi-people-fill"></i> Tài khoản</a>
            <a href="ProductServlet?action=product" class="nav-link <%= "product".equals(view) ? "active" : "" %>"><i class="bi bi-box-seam-fill"></i> Sản phẩm</a>
            <a href="CategoryServlet" class="nav-link <%= "category".equals(view) ? "active" : "" %>"><i class="bi bi-tags-fill"></i> Danh mục</a>
            <a href="BrandServlet" class="nav-link <%= "brand".equals(view) ? "active" : "" %>"><i class="bi bi-award-fill"></i> Hãng sản phẩm</a>
        </nav>
    </div>

    <!-- Mobile sidebar overlay -->
    <div class="sidebar-overlay" id="sidebarOverlay"></div>
    
    <div class="main-content">
        <header class="main-header">
            <div class="header-left">
                <button class="mobile-menu-toggle" id="mobileMenuToggle" type="button" title="Menu">
                    <i class="bi bi-list"></i>
                </button>
                <div class="header-info">
                    <h1 class="header-title">DK Admin</h1>
                    <p class="header-subtitle">Hệ thống quản lý</p>
                </div>
            </div>
            <div class="header-right">
                <a href="index.jsp" class="btn btn-primary">
                    <i class="bi bi-shop me-2"></i>
                    <span class="d-none d-md-inline">Trang bán hàng</span>
                    <span class="d-md-none">Bán hàng</span>
                </a>
                <div class="dropdown">
                    <a href="#" class="d-flex align-items-center text-dark text-decoration-none dropdown-toggle user-menu" data-bs-toggle="dropdown">
                        <div class="user-avatar">
                            <i class="bi bi-person-circle"></i>
                        </div>
                        <div class="user-info d-none d-sm-block">
                            <strong><%= session.getAttribute("username") != null ? session.getAttribute("username") : "Admin" %></strong>
                            <small class="d-block text-muted">Quản trị viên</small>
                        </div>
                    </a>
                    <ul class="dropdown-menu dropdown-menu-end">
                        <li><a class="dropdown-item" href="staff-dashboard.jsp"><i class="bi bi-person-badge me-2"></i>Trang nhân viên</a></li>
                        <li><hr class="dropdown-divider"></li>
                        <li><a class="dropdown-item" href="logout.jsp"><i class="bi bi-box-arrow-right me-2"></i>Đăng xuất</a></li>
                    </ul>
                </div>
            </div>
        </header>

        
            <%-- View: HOME --%>
            <% if("home".equals(view)) { %>
                <div class="content-card">
                    <h3>Chào mừng đến với hệ thống quản lý DK STORE!</h3>
                    <p class="text-muted">Chọn một chức năng từ menu bên trái để bắt đầu công việc của bạn.</p>
                </div>
            <% } %>

            <%-- View: REPORT --%>
            <% if("report".equals(view)) { %>
                <div class="content-card">
                    <div class="d-flex justify-content-between align-items-center mb-4">
                        <div>
                            <h2 class="mb-1">Bảng điều khiển & Báo cáo</h2>
                            <p class="text-muted mb-0">Tổng quan hoạt động kinh doanh</p>
                        </div>
                        <div class="d-flex gap-2">
                            <input type="date" id="startDate" class="form-control" value="2025-01-01">
                            <input type="date" id="endDate" class="form-control" value="2025-12-31">
                            <button class="btn btn-primary" onclick="filterReports()">
                                <i class="bi bi-funnel me-1"></i>Lọc
                            </button>
                        </div>
                    </div>

                    <!-- Thống kê tổng quan -->
                    <div class="row g-4 mb-4">
                        <%
                            Map<String, Object> dashboardSummary = (Map<String, Object>) request.getAttribute("dashboardSummary");
                            if (dashboardSummary == null) {
                                dashboardSummary = new HashMap<>();
                                dashboardSummary.put("totalOrders", 0);
                                dashboardSummary.put("completedOrders", 0);
                                dashboardSummary.put("totalRevenue", 0.0);
                                dashboardSummary.put("avgOrderValue", 0.0);
                                dashboardSummary.put("totalProducts", 0);
                                dashboardSummary.put("totalStock", 0);
                                dashboardSummary.put("totalUsers", 0);
                                dashboardSummary.put("newUsers", 0);
                            }
                        %>
                        <div class="col-xl-3 col-md-6">
                            <div class="stat-card bg-info bg-opacity-10 text-info border-start border-4 border-info">
                                <div class="d-flex justify-content-between align-items-center">
                                    <div>
                                        <h6 class="mb-1 text-muted">Tổng đơn hàng</h6>
                                        <h3 class="fw-bold mb-0" id="totalOrders"><%= dashboardSummary.get("totalOrders") %></h3>
                                    </div>
                                    <div class="stat-icon">
                                        <i class="bi bi-cart-check"></i>
                                    </div>
                                </div>
                            </div>
                        </div>
                        <div class="col-xl-3 col-md-6">
                            <div class="stat-card bg-success bg-opacity-10 text-success border-start border-4 border-success">
                                <div class="d-flex justify-content-between align-items-center">
                                    <div>
                                        <h6 class="mb-1 text-muted">Tổng doanh thu</h6>
                                        <h3 class="fw-bold mb-0" id="totalRevenue">
                                            <% 
                                            Double totalRevenue = (Double) dashboardSummary.get("totalRevenue");
                                            if (totalRevenue != null && totalRevenue > 0) {
                                                out.print(String.format("%,.0f ₫", totalRevenue));
                                            } else {
                                                out.print("0 ₫");
                                            }
                                            %>
                                        </h3>
                                    </div>
                                    <div class="stat-icon">
                                        <i class="bi bi-currency-dollar"></i>
                                    </div>
                                </div>
                            </div>
                        </div>
                        <div class="col-xl-3 col-md-6">
                            <div class="stat-card bg-warning bg-opacity-10 text-warning border-start border-4 border-warning">
                                <div class="d-flex justify-content-between align-items-center">
                                    <div>
                                        <h6 class="mb-1 text-muted">Tổng sản phẩm</h6>
                                        <h3 class="fw-bold mb-0" id="totalProducts"><%= dashboardSummary.get("totalProducts") %></h3>
                                    </div>
                                    <div class="stat-icon">
                                        <i class="bi bi-boxes"></i>
                                    </div>
                                </div>
                            </div>
                        </div>
                        <div class="col-xl-3 col-md-6">
                            <div class="stat-card bg-primary bg-opacity-10 text-primary border-start border-4 border-primary">
                                <div class="d-flex justify-content-between align-items-center">
                                    <div>
                                        <h6 class="mb-1 text-muted">Tổng người dùng</h6>
                                        <h3 class="fw-bold mb-0" id="totalUsers"><%= dashboardSummary.get("totalUsers") %></h3>
                                    </div>
                                    <div class="stat-icon">
                                        <i class="bi bi-people"></i>
                                    </div>
                                </div>
                            </div>
                        </div>
                    </div>

                    <!-- Biểu đồ -->
                    <div class="row g-4">
                        <div class="col-lg-6">
                            <div class="chart-card">
                                <div class="chart-header">
                                    <h5 class="chart-title">Doanh thu theo tháng</h5>
                                    <p class="chart-subtitle">Biểu đồ doanh thu hàng tháng</p>
                                </div>
                                <div class="chart-container" data-chart="revenueMonthChart">
                                    <% 
                                    List<Map<String, Object>> revenueByMonth = (List<Map<String, Object>>) request.getAttribute("revenueByMonth");
                                    Boolean hasOrderData = (Boolean) request.getAttribute("hasOrderData");
                                    if (hasOrderData != null && hasOrderData && revenueByMonth != null && !revenueByMonth.isEmpty()) { 
                                    %>
                                        <canvas id="revenueMonthChart"></canvas>
                                    <% } else { %>
                                        <div class="text-center text-muted py-5">
                                            <i class="bi bi-graph-down fs-1"></i>
                                            <p class="mt-2">Chưa có dữ liệu doanh thu theo tháng</p>
                                            <small>Vui lòng tạo đơn hàng để xem báo cáo doanh thu</small>
                                        </div>
                                    <% } %>
                                </div>
                            </div>
                        </div>
                        <div class="col-lg-6">
                            <div class="chart-card">
                                <div class="chart-header">
                                    <h5 class="chart-title">Doanh thu theo năm</h5>
                                    <p class="chart-subtitle">Xu hướng doanh thu hàng năm</p>
                                </div>
                                <div class="chart-container" data-chart="revenueYearChart">
                                    <% 
                                    List<Map<String, Object>> revenueByYear = (List<Map<String, Object>>) request.getAttribute("revenueByYear");
                                    if (hasOrderData != null && hasOrderData && revenueByYear != null && !revenueByYear.isEmpty()) { 
                                    %>
                                        <canvas id="revenueYearChart"></canvas>
                                    <% } else { %>
                                        <div class="text-center text-muted py-5">
                                            <i class="bi bi-graph-down fs-1"></i>
                                            <p class="mt-2">Chưa có dữ liệu doanh thu theo năm</p>
                                            <small>Vui lòng tạo đơn hàng để xem báo cáo doanh thu</small>
                                        </div>
                                    <% } %>
                                </div>
                            </div>
                        </div>
                        <div class="col-lg-4">
                            <div class="chart-card">
                                <div class="chart-header">
                                    <h5 class="chart-title">Trạng thái đơn hàng</h5>
                                    <p class="chart-subtitle">Phân bố trạng thái đơn hàng</p>
                                </div>
                                <div class="chart-container" data-chart="ordersStatusChart">
                                    <canvas id="ordersStatusChart"></canvas>
                                </div>
                            </div>
                        </div>
                        <div class="col-lg-4">
                            <div class="chart-card">
                                <div class="chart-header">
                                    <h5 class="chart-title">Top sản phẩm bán chạy</h5>
                                    <p class="chart-subtitle">Sản phẩm được ưa chuộng nhất</p>
                                </div>
                                <div class="chart-container" data-chart="topProductsChart">
                                    <canvas id="topProductsChart"></canvas>
                                </div>
                            </div>
                        </div>
                        <div class="col-lg-4">
                            <div class="chart-card">
                                <div class="chart-header">
                                    <h5 class="chart-title">Phân loại người dùng</h5>
                                    <p class="chart-subtitle">Thống kê vai trò người dùng</p>
                                </div>
                                <div class="chart-container" data-chart="usersRoleChart">
                                    <canvas id="usersRoleChart"></canvas>
                                </div>
                            </div>
                        </div>
                    </div>

                    <!-- Thông tin bổ sung -->
                    <div class="row g-4 mt-4">
                        <div class="col-lg-6">
                            <div class="chart-card">
                                <div class="chart-header">
                                    <h5 class="chart-title">Thống kê nhanh</h5>
                                    <p class="chart-subtitle">Các chỉ số quan trọng</p>
                                </div>
                                <div class="row g-3">
                                    <div class="col-6">
                                        <div class="text-center p-3 bg-light rounded">
                                            <h4 class="text-primary mb-1" id="deliveryRate">95%</h4>
                                            <small class="text-muted">Tỷ lệ giao hàng thành công</small>
                                        </div>
                                    </div>
                                    <div class="col-6">
                                        <div class="text-center p-3 bg-light rounded">
                                            <h4 class="text-success mb-1" id="avgRating">4.8/5</h4>
                                            <small class="text-muted">Đánh giá trung bình</small>
                                        </div>
                                    </div>
                                    <div class="col-6">
                                        <div class="text-center p-3 bg-light rounded">
                                            <h4 class="text-warning mb-1" id="avgProcessingTime">2.5h</h4>
                                            <small class="text-muted">Thời gian xử lý trung bình</small>
                                        </div>
                                    </div>
                                    <div class="col-6">
                                        <div class="text-center p-3 bg-light rounded">
                                            <h4 class="text-info mb-1" id="growthRate">15%</h4>
                                            <small class="text-muted">Tăng trưởng so với tháng trước</small>
                                        </div>
                                    </div>
                                </div>
                            </div>
                        </div>
                        <div class="col-lg-6">
                            <div class="chart-card">
                                <div class="chart-header">
                                    <h5 class="chart-title">Tổng quan doanh thu</h5>
                                    <p class="chart-subtitle">Thống kê chi tiết</p>
                                </div>
                                <div class="row g-3">
                                    <div class="col-6">
                                        <div class="text-center p-3 bg-light rounded">
                                            <h4 class="text-primary mb-1" id="totalRevenue">
                                                <% 
                                                if (totalRevenue != null && totalRevenue > 0) {
                                                    out.print(String.format("%,.0f ₫", totalRevenue));
                                                } else {
                                                    out.print("0 ₫");
                                                }
                                                %>
                                            </h4>
                                            <small class="text-muted">Tổng doanh thu</small>
                                        </div>
                                    </div>
                                    <div class="col-6">
                                        <div class="text-center p-3 bg-light rounded">
                                            <h4 class="text-success mb-1" id="avgOrderValue">
                                                <% 
                                                Double avgOrderValue = (Double) dashboardSummary.get("avgOrderValue");
                                                if (avgOrderValue != null && avgOrderValue > 0) {
                                                    out.print(String.format("%,.0f ₫", avgOrderValue));
                                                } else {
                                                    out.print("0 ₫");
                                                }
                                                %>
                                            </h4>
                                            <small class="text-muted">Giá trị đơn hàng trung bình</small>
                                        </div>
                                    </div>
                                    <div class="col-6">
                                        <div class="text-center p-3 bg-light rounded">
                                            <h4 class="text-warning mb-1" id="totalOrders"><%= dashboardSummary.get("totalOrders") %></h4>
                                            <small class="text-muted">Tổng số đơn hàng</small>
                                        </div>
                                    </div>
                                    <div class="col-6">
                                        <div class="text-center p-3 bg-light rounded">
                                            <h4 class="text-info mb-1" id="topProductName">-</h4>
                                            <small class="text-muted">Sản phẩm bán chạy nhất</small>
                                        </div>
                                    </div>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
            <% } %>

            <%-- View: ACCOUNT --%>
            <% if("account".equals(view)) { 
                if (userList.isEmpty()) { %>
                    <div class="alert alert-info text-center mt-3">
                      <i class="bi bi-info-circle me-1"></i>Không có dữ liệu tài khoản để hiển thị.
                    </div>
            <%  } %>
                <div class="content-card">
                    <div class="d-flex justify-content-between align-items-center mb-4"><h2 class="mb-0">Quản lý Tài khoản</h2><button class="btn btn-info" data-bs-toggle="modal" data-bs-target="#addUserModal"><i class="bi bi-plus-circle me-1"></i> Thêm Tài Khoản</button></div>
                    <% if (errorMessage != null) { %>
                        <div class="alert alert-danger"><%= errorMessage %></div>
                    <% } %>
                    <% if (successMessage != null) { %>
                        <div class="alert alert-success"><%= successMessage %></div>
                    <% } %>
                    <div class="table-responsive"><table class="table table-hover align-middle">
                        <thead class="table-light"><tr><th>ID</th><th>Tên người dùng</th><th>Điện thoại</th><th>Email</th><th>Vai trò</th><th class="text-center">Thao tác</th></tr></thead>
                        <tbody><% for (User user : userList) { %>
                            <tr><td data-label="ID"><%= user.getId() %></td><td data-label="Tên người dùng"><%= user.getUsername() %></td><td data-label="Điện thoại"><%= user.getPhone() %></td><td data-label="Email"><%= user.getEmail() %></td><td data-label="Vai trò"><span class="badge text-bg-secondary"><%= user.getRole() %></span></td>
                                <td class="text-center" data-label="Thao tác">
                                    <button type="button" class="btn btn-sm btn-outline-warning" data-bs-toggle="modal" data-bs-target="#updateUserModal" data-id="<%= user.getId() %>" data-username="<%= user.getUsername() %>" data-password="<%= user.getPassword() %>" data-phone="<%= user.getPhone() %>" data-email="<%= user.getEmail() %>" data-address="<%= user.getAddress() %>" data-role="<%= user.getRole() %>" title="Sửa"><i class="bi bi-pencil-fill"></i></button>
                                    <form action="AdminUserServlet" method="post" class="d-inline"><input type="hidden" name="action" value="delete"><input type="hidden" name="userId" value="<%= user.getId() %>"><input type="hidden" name="view" value="account"><button type="submit" class="btn btn-sm btn-outline-danger" onclick="return confirm('Bạn có chắc muốn xóa?');" title="Xóa"><i class="bi bi-trash3-fill"></i></button></form>
                                </td>
                            </tr>
                        <% } %></tbody>
                    </table></div>
                </div>
            <% } %>

            <%-- View: PRODUCT & VIEWDELETED --%>
            <% if ("product".equals(view)) { %>
    <% 
       String actionTab = request.getParameter("action");
      
       boolean isDeletedTab = "viewDeleted".equals(actionTab);
       if (isDeletedTab) {
           productList = (List<Product>) request.getAttribute("deletedProductList");
       } else {
           productList = (List<Product>) request.getAttribute("products");
       }
       if (productList == null) productList = new ArrayList<>();
       if (productList.isEmpty()) { %>
        <div class="alert alert-info text-center mt-3">
          <i class="bi bi-info-circle me-1"></i>Không có dữ liệu sản phẩm để hiển thị.
        </div>
    <%  } %>
    <ul class="nav nav-tabs mb-3">
      <li class="nav-item">
        <a class="nav-link <%= (actionTab == null || "view".equals(actionTab)) ? "active" : "" %>" href="ProductServlet">Sản phẩm</a>
      </li>
      <li class="nav-item">
        <a class="nav-link <%= isDeletedTab ? "active" : "" %>" href="ProductServlet?action=viewDeleted">Sản phẩm đã xóa</a>
      </li>
    </ul>
    <div class="content-card">
        <div class="d-flex justify-content-between align-items-center mb-4">
            <h2 class="mb-0">Quản lý Sản phẩm</h2>
            <div class="d-flex gap-2">
                <a href="CategoryServlet" class="btn btn-outline-info">
                    <i class="bi bi-tags me-1"></i>Quản lý Danh mục
                </a>
                <% if (!isDeletedTab) { %>
                <button class="btn btn-info" data-bs-toggle="modal" data-bs-target="#addProductModal">
                    <i class="bi bi-plus-circle me-1"></i> Thêm Sản phẩm
                </button>
                <% } %>
            </div>
        </div>
        
        <!-- Advanced Search Section -->
        <div class="search-section mb-4">
            <div class="card border-0 shadow-sm">
                <div class="card-body">
                    <div class="row g-3">
                        <div class="col-md-4">
                            <div class="input-group">
                                <span class="input-group-text bg-primary text-white">
                                    <i class="bi bi-search"></i>
                                </span>
                                <input type="text" id="productSearchInput" class="form-control" 
                                       placeholder="Tìm kiếm theo tên, mô tả, model...">
                            </div>
                        </div>
                        <div class="col-md-2">
                            <select id="categoryFilter" class="form-select">
                                <option value="">Tất cả danh mục</option>
                                <% for (Category cat : categoryList) { %>
                                    <option value="<%= cat.getName() %>"><%= cat.getName() %></option>
                                <% } %>
                            </select>
                        </div>
                        <div class="col-md-2">
                            <select id="brandFilter" class="form-select">
                                <option value="">Tất cả hãng</option>
                                <% for (Brand brand : brandList) { %>
                                    <option value="<%= brand.getName() %>"><%= brand.getName() %></option>
                                <% } %>
                            </select>
                        </div>
                        <div class="col-md-2">
                            <select id="statusFilter" class="form-select">
                                <option value="">Tất cả trạng thái</option>
                                <option value="active">Đang bán</option>
                                <option value="inactive">Ẩn</option>
                                <option value="out_of_stock">Hết hàng</option>
                            </select>
                        </div>
                        <div class="col-md-2">
                            <div class="d-flex gap-2">
                                <button type="button" id="clearFilters" class="btn btn-outline-secondary">
                                    <i class="bi bi-x-circle"></i>
                                </button>
                                <button type="button" id="advancedSearchToggle" class="btn btn-outline-primary">
                                    <i class="bi bi-funnel"></i>
                                </button>
                            </div>
                        </div>
                    </div>
                    
                    <!-- Advanced Filters -->
                    <div class="advanced-filters mt-3" id="advancedFilters" style="display: none;">
                        <div class="row g-3">
                            <div class="col-md-3">
                                <label class="form-label">Khoảng giá:</label>
                                <div class="d-flex gap-2">
                                    <input type="number" id="minPrice" class="form-control" placeholder="Từ">
                                    <input type="number" id="maxPrice" class="form-control" placeholder="Đến">
                                </div>
                            </div>
                            <div class="col-md-3">
                                <label class="form-label">Tồn kho:</label>
                                <div class="d-flex gap-2">
                                    <input type="number" id="minStock" class="form-control" placeholder="Từ">
                                    <input type="number" id="maxStock" class="form-control" placeholder="Đến">
                                </div>
                            </div>
                            <div class="col-md-3">
                                <label class="form-label">Sắp xếp:</label>
                                <select id="sortBy" class="form-select">
                                    <option value="">Mặc định</option>
                                    <option value="name-asc">Tên A-Z</option>
                                    <option value="name-desc">Tên Z-A</option>
                                    <option value="price-asc">Giá tăng dần</option>
                                    <option value="price-desc">Giá giảm dần</option>
                                    <option value="stock-asc">Tồn kho tăng dần</option>
                                    <option value="stock-desc">Tồn kho giảm dần</option>
                                    <option value="created-desc">Mới nhất</option>
                                    <option value="created-asc">Cũ nhất</option>
                                </select>
                            </div>
                            <div class="col-md-3">
                                <label class="form-label">Xuất xứ:</label>
                                <select id="originFilter" class="form-select">
                                    <option value="">Tất cả</option>
                                    <option value="Việt Nam">Việt Nam</option>
                                    <option value="Trung Quốc">Trung Quốc</option>
                                    <option value="Hàn Quốc">Hàn Quốc</option>
                                    <option value="Nhật Bản">Nhật Bản</option>
                                    <option value="Thái Lan">Thái Lan</option>
                                    <option value="Malaysia">Malaysia</option>
                                </select>
                            </div>
                        </div>
                    </div>
                    
                    <!-- Search Results Info -->
                    <div class="search-results-info mt-3" id="searchResultsInfo" style="display: none;">
                        <div class="d-flex justify-content-between align-items-center">
                            <div>
                                <span class="badge bg-primary me-2">Kết quả tìm kiếm</span>
                                <span id="resultsCount">0</span> sản phẩm được tìm thấy
                            </div>
                            <button type="button" class="btn btn-sm btn-outline-primary" id="clearSearch">
                                <i class="bi bi-x-circle"></i> Xóa tìm kiếm
                            </button>
                        </div>
                    </div>
                </div>
            </div>
        </div>
        <% if (errorMessage != null) { %>
            <div class="alert alert-danger"><%= errorMessage %></div>
        <% } %>
        <% if (successMessage != null) { %>
            <div class="alert alert-success"><%= successMessage %></div>
        <% } %>
        <% if (categoryList == null || categoryList.isEmpty()) { %>
            <div class="alert alert-warning" role="alert">
                <h5 class="alert-heading"><i class="bi bi-exclamation-triangle me-2"></i>Chưa có danh mục nào!</h5>
                <p>Bạn cần tạo ít nhất một danh mục trước khi thêm sản phẩm.</p>
                <hr>
                <p class="mb-0">
                    <a href="CategoryServlet" class="btn btn-warning">
                        <i class="bi bi-plus-circle me-1"></i>Tạo danh mục đầu tiên
                    </a>
                </p>
            </div>
        <% } else if (productList.isEmpty()) { %>
            <div class="alert alert-info text-center">
                <% if (isDeletedTab) { %>
                    Không có sản phẩm đã xóa nào!
                <% } else { %>
                    Không có sản phẩm nào!
                <% } %>
            </div>
        <% } else { %>
            <div class="table-responsive">
                <table class="table table-hover align-middle product-table">
                    <thead class="table-light">
                        <tr>
                            <th>ID</th>
                            <th>Ảnh</th>
                            <th>Tên</th>
                            <th>Giá</th>
                            <th>Tồn kho</th>
                            <th>Danh mục</th>
                            <th>Hãng</th>
                            <th>Model</th>
                            <th>Ngày tạo</th>
                            <th>Ngày cập nhật</th>
                            <th>Trạng thái</th>
                            <th class="text-center">Thao tác</th>
                        </tr>
                    </thead>
                    <tbody>
                        <% for (Product p : productList) { 
                            String categoryName = "Chưa có danh mục";
                            if (p.getCategoryId() != null) {
                                for (Category cat : categoryList) {
                                    if (cat.getId() == p.getCategoryId()) {
                                        categoryName = cat.getName();
                                        break;
                                    }
                                }
                            }
                            // Lấy ảnh chính của sản phẩm
                            dao.ProductImageDAO imageDAO = new dao.ProductImageDAO();
                            java.util.List<model.ProductImage> images = imageDAO.getImagesByProductId(p.getId());
                            String imagesJson = new com.google.gson.Gson().toJson(images);
                            model.ProductImage mainImage = null;
                            if (images != null && !images.isEmpty()) {
                                for (model.ProductImage img : images) {
                                    if (img.isMain()) {
                                        mainImage = img;
                                        break;
                                    }
                                }
                                if (mainImage == null) mainImage = images.get(0);
                            }
                            String imageUrl = mainImage != null ? mainImage.getImageUrl() : "Anh/no-image.png";
                        %>
                            <tr>
                                <td data-label="ID"><%= p.getId() %></td>
                                <td data-label="Ảnh">
                                    <img src="<%= imageUrl %>" alt="<%= p.getName() %>" style="width: 80px; height: 80px; object-fit: cover; border-radius: 8px;">
                                </td>
                                <td data-label="Tên"><%= p.getName() %></td>
                                <td class="price-cell" data-label="Giá"><%= formatCurrency(p.getPrice()) %></td>
                                <td data-label="Tồn kho">
                                    <div class="d-flex flex-column align-items-start">
                                        <small class="text-muted stock-info"><%= p.getStock() %> sản phẩm</small>
                                        <% if (p.getStock() > 10) { %>
                                            <span class="badge bg-success mt-1">Còn hàng</span>
                                        <% } else if (p.getStock() > 0) { %>
                                            <span class="badge bg-warning text-dark mt-1">Sắp hết</span>
                                        <% } else { %>
                                            <span class="badge bg-danger mt-1">Hết hàng</span>
                                        <% } %>
                                    </div>
                                </td>
                                <td data-label="Danh mục"><span class="badge text-bg-primary"><%= categoryName %></span></td>
                                <td data-label="Hãng">
                                    <% 
                                    String brandName = "Chưa có hãng";
                                    if (p.getBrandId() != null) {
                                        for (Brand brand : brandList) {
                                            if (brand.getId() == p.getBrandId()) {
                                                brandName = brand.getName();
                                                break;
                                            }
                                        }
                                    }
                                    %>
                                    <span class="badge text-bg-secondary"><%= brandName %></span>
                                </td>
                                <td data-label="Model">
                                    <% 
                                    String modelName = p.getModel() != null ? p.getModel() : "Chưa có";
                                    %>
                                    <small class="text-muted"><%= modelName %></small>
                                </td>
                                <td data-label="Ngày tạo"><%= p.getCreatedAt() != null ? p.getCreatedAt().toString() : "" %></td>
                                <td data-label="Ngày cập nhật"><%= p.getUpdatedAt() != null ? p.getUpdatedAt().toString() : "" %></td>
                                <td data-label="Trạng thái">
                                    <form method="post" action="ProductServlet" class="d-inline">
                                        <input type="hidden" name="action" value="updateStatus" />
                                        <input type="hidden" name="id" value="<%= p.getId() %>" />
                                        <input type="hidden" name="view" value="product">
                                        <select name="status" class="form-select form-select-sm status-select" onchange="this.form.submit()">
                                            <option value="active" <%= "active".equals(p.getStatus()) ? "selected" : "" %>>Đang bán</option>
                                            <option value="inactive" <%= "inactive".equals(p.getStatus()) ? "selected" : "" %>>Ẩn</option>
                                            <option value="out_of_stock" <%= "out_of_stock".equals(p.getStatus()) ? "selected" : "" %>>Hết hàng</option>
                                        </select>
                                    </form>
                                </td>
                                <td class="text-center" data-label="Thao tác">
                                    <% if (!isDeletedTab) { %>
                                    <button class="btn btn-sm btn-outline-info" data-bs-toggle="modal" data-bs-target="#productDetailModal" 
                                            data-id="<%= p.getId() %>" 
                                            data-name="<%= p.getName() != null ? p.getName().replace("\"", "&quot;") : "" %>" 
                                            data-price="<%= p.getPrice() %>" 
                                            data-stock="<%= p.getStock() %>" 
                                            data-description="<%= p.getDescription() != null ? p.getDescription().replace("\"", "&quot;") : "" %>" 
                                            data-category-id="<%= p.getCategoryId() %>" 
                                            data-category-name="<%= categoryName %>"
                                            data-brand-id="<%= p.getBrandId() %>"
                                            data-brand-name="<%= brandName %>"
                                            data-material="<%= p.getMaterial() != null ? p.getMaterial().replace("\"", "&quot;") : "" %>"
                                            data-origin="<%= p.getOrigin() != null ? p.getOrigin().replace("\"", "&quot;") : "" %>"
                                            data-warranty-months="<%= p.getWarrantyMonths() %>"
                                            data-power="<%= p.getPower() != null ? p.getPower().replace("\"", "&quot;") : "" %>"
                                            data-model="<%= p.getModel() != null ? p.getModel().replace("\"", "&quot;") : "" %>"
                                            data-status="<%= p.getStatus() != null ? p.getStatus() : "" %>"
                                            data-created-at="<%= p.getCreatedAt() != null ? p.getCreatedAt().toString() : "" %>"
                                            data-updated-at="<%= p.getUpdatedAt() != null ? p.getUpdatedAt().toString() : "" %>"
                                            data-images='<%= imagesJson %>'
                                            title="Xem chi tiết">
                                        <i class="bi bi-eye-fill"></i>
                                    </button>
                                    <button class="btn btn-sm btn-outline-warning" data-bs-toggle="modal" data-bs-target="#editProductModal" 
                                            data-id="<%= p.getId() %>" 
                                            data-name="<%= p.getName() != null ? p.getName().replace("\"", "&quot;") : "" %>" 
                                            data-price="<%= p.getPrice() %>" 
                                            data-stock="<%= p.getStock() %>" 
                                            data-description="<%= p.getDescription() != null ? p.getDescription().replace("\"", "&quot;") : "" %>" 
                                            data-category-id="<%= p.getCategoryId() %>" 
                                            data-brand-id="<%= p.getBrandId() %>"
                                            data-material="<%= p.getMaterial() != null ? p.getMaterial().replace("\"", "&quot;") : "" %>"
                                            data-origin="<%= p.getOrigin() != null ? p.getOrigin().replace("\"", "&quot;") : "" %>"
                                            data-warranty-months="<%= p.getWarrantyMonths() %>"
                                            data-power="<%= p.getPower() != null ? p.getPower().replace("\"", "&quot;") : "" %>"
                                            data-model="<%= p.getModel() != null ? p.getModel().replace("\"", "&quot;") : "" %>" title="Sửa">
                                        <i class="bi bi-pencil-fill"></i>
                                    </button>
                                    <a href="ProductServlet?action=delete&id=<%= p.getId() %>" class="btn btn-sm btn-outline-danger" onclick="return confirm('Bạn chắc chắn muốn xoá?')" title="Xóa">
                                        <i class="bi bi-trash3-fill"></i>
                                    </a>
                                    <% } else { %>
                                    <a href="ProductServlet?action=restore&id=<%= p.getId() %>" class="btn btn-sm btn-success" onclick="return confirm('Khôi phục sản phẩm này?')" title="Khôi phục">
                                        <i class="bi bi-arrow-counterclockwise"></i> Khôi phục
                                    </a>
                                    <% } %>
                                </td>
                            </tr>
                            <%-- DEBUG: Hiển thị số lượng ảnh và id sản phẩm --%>
                            <tr>
                                <td colspan="10" style="color:red; font-size:12px;">DEBUG: ID: <%= p.getId() %> - Số ảnh: <%= images.size() %></td>
                            </tr>
                        <% } %>
                    </tbody>
                </table>
            </div>
        <% } %>
    </div>
<% } %>
            <%-- View: CATEGORY --%>
            
            <% if ("category".equals(view)) { %>
                <% 
               
                if (categoryList == null) categoryList = new ArrayList<>();
                if (categoryList.isEmpty()) { %>
                    <div class="alert alert-info text-center mt-3">
                      <i class="bi bi-info-circle me-1"></i>Không có dữ liệu danh mục để hiển thị.
                    </div>
            <%  } %>
                    <div class="d-flex justify-content-between align-items-center mb-4">
                        <h2 class="mb-0">Quản lý Danh mục</h2>
                        <button class="btn btn-info" data-bs-toggle="modal" data-bs-target="#addCategoryModal">
                            <i class="bi bi-plus-circle me-1"></i> Thêm Danh mục
                        </button>
                    </div>
                    <% if (errorMessage != null) { %>
                        <div class="alert alert-danger"><%= errorMessage %></div>
                    <% } %>
                    <% if (successMessage != null) { %>
                        <div class="alert alert-success">
                            <% if ("add".equals(successMessage)) { %>
                                Thêm danh mục thành công!
                            <% } else if ("update".equals(successMessage)) { %>
                                Cập nhật danh mục thành công!
                            <% } else if ("delete".equals(successMessage)) { %>
                                Xóa danh mục thành công!
                            <% } else if ("toggle".equals(successMessage)) { %>
                                Thay đổi trạng thái danh mục thành công!
                            <% } %>
                        </div>
                    <% } %>
                    <div class="table-responsive">
                        <table class="table table-hover align-middle">
                            <thead class="table-light">
                                <tr>
                                    <th>ID</th>
                                    <th>Tên danh mục</th>
                                    <th>Trạng thái</th>
                                    <th class="text-center">Thao tác</th>
                                </tr>
                            </thead>
                            <tbody>
                                <% for (Category c : categoryList) { %>
                                    <tr>
                                        <td data-label="ID"><%= c.getId() %></td>
                                        <td data-label="Tên danh mục"><%= c.getName() %></td>
                                        <td data-label="Trạng thái">
                                            <% if ("active".equals(c.getStatus())) { %>
                                                <span class="badge text-bg-success">Hiển thị</span>
                                            <% } else { %>
                                                <span class="badge text-bg-secondary">Ẩn</span>
                                            <% } %>
                                        </td>
                                        <td class="text-center" data-label="Thao tác">
                                            <button type="button" class="btn btn-sm btn-outline-warning" 
                                                    data-bs-toggle="modal" data-bs-target="#editCategoryModal" 
                                                    data-id="<%= c.getId() %>" data-name="<%= c.getName() %>" title="Sửa">
                                                <i class="bi bi-pencil-fill"></i>
                                            </button>
                                            <form action="CategoryServlet" method="post" class="d-inline">
                                                <input type="hidden" name="action" value="toggleStatus">
                                                <input type="hidden" name="id" value="<%= c.getId() %>">
                                                <input type="hidden" name="view" value="category">
                                                <button type="submit" class="btn btn-sm <%= "active".equals(c.getStatus()) ? "btn-outline-warning" : "btn-outline-success" %>" 
                                                        title="<%= "active".equals(c.getStatus()) ? "Ẩn" : "Hiển thị" %>">
                                                    <i class="bi <%= "active".equals(c.getStatus()) ? "bi-eye-slash" : "bi-eye" %>"></i>
                                                </button>
                                            </form>
                                            <form action="CategoryServlet" method="post" class="d-inline">
                                                <input type="hidden" name="action" value="deleteCategory">
                                                <input type="hidden" name="id" value="<%= c.getId() %>">
                                                <input type="hidden" name="view" value="category">
                                                <button type="submit" class="btn btn-sm btn-outline-danger" 
                                                        onclick="return confirm('Bạn có chắc muốn xóa danh mục này?')" title="Xóa">
                                                    <i class="bi bi-trash3-fill"></i>
                                                </button>
                                            </form>
                                        </td>
                                    </tr>
                                <% } %>
                            </tbody>
                        </table>
                    </div>
                
            <% } %>

            <%-- View: BRAND --%>
            <% if ("brand".equals(view)) { %>
                <% 
                
                if (brandList == null) brandList = new ArrayList<>();
                if (brandList.isEmpty()) { %>
                    <div class="alert alert-info text-center mt-3">
                      <i class="bi bi-info-circle me-1"></i>Không có dữ liệu hãng để hiển thị.
                    </div>
            <%  }
            %>
                <div class="content-card">
                    <div class="d-flex justify-content-between align-items-center mb-4">
                        <h2 class="mb-0">Quản lý Hãng sản phẩm</h2>
                        <button class="btn btn-info" data-bs-toggle="modal" data-bs-target="#addBrandModal">
                            <i class="bi bi-plus-circle me-1"></i> Thêm Hãng
                        </button>
                    </div>
                    <% if (errorMessage != null) { %>
                        <div class="alert alert-danger"><%= errorMessage %></div>
                    <% } %>
                    <% if (successMessage != null) { %>
                        <div class="alert alert-success">
                            <% if ("add".equals(successMessage)) { %>
                                Thêm hãng thành công!
                            <% } else if ("update".equals(successMessage)) { %>
                                Cập nhật hãng thành công!
                            <% } else if ("delete".equals(successMessage)) { %>
                                Xóa hãng thành công!
                            <% } else if ("toggle".equals(successMessage)) { %>
                                Thay đổi trạng thái hãng thành công!
                            <% } %>
                        </div>
                    <% } %>
                    <div class="table-responsive">
                        <table class="table table-hover align-middle">
                            <thead class="table-light">
                                <tr>
                                    <th>ID</th>
                                    <th>Tên hãng</th>
                                    <th>Trạng thái</th>
                                    <th class="text-center">Thao tác</th>
                                </tr>
                            </thead>
                            <tbody>
                                <% 
                                for (Brand brand : brandList) { 
                                %>
                                    <tr>
                                        <td data-label="ID"><%= brand.getId() %></td>
                                        <td data-label="Tên hãng"><%= brand.getName() %></td>
                                        <td data-label="Trạng thái">
                                            <% if ("active".equals(brand.getStatus())) { %>
                                                <span class="badge text-bg-success">Hiển thị</span>
                                            <% } else { %>
                                                <span class="badge text-bg-secondary">Ẩn</span>
                                            <% } %>
                                        </td>
                                        <td class="text-center" data-label="Thao tác">
                                            <button type="button" class="btn btn-sm btn-outline-warning" 
                                                    data-bs-toggle="modal" data-bs-target="#editBrandModal" 
                                                    data-id="<%= brand.getId() %>" data-name="<%= brand.getName() %>" title="Sửa">
                                                <i class="bi bi-pencil-fill"></i>
                                            </button>
                                            <form action="BrandServlet" method="post" class="d-inline">
                                                <input type="hidden" name="action" value="toggleStatus">
                                                <input type="hidden" name="id" value="<%= brand.getId() %>">
                                                <input type="hidden" name="view" value="brand">
                                                <button type="submit" class="btn btn-sm <%= "active".equals(brand.getStatus()) ? "btn-outline-warning" : "btn-outline-success" %>" 
                                                        title="<%= "active".equals(brand.getStatus()) ? "Ẩn" : "Hiển thị" %>">
                                                    <i class="bi <%= "active".equals(brand.getStatus()) ? "bi-eye-slash" : "bi-eye" %>"></i>
                                                </button>
                                            </form>
                                            <form action="BrandServlet" method="post" class="d-inline">
                                                <input type="hidden" name="action" value="deleteBrand">
                                                <input type="hidden" name="id" value="<%= brand.getId() %>">
                                                <input type="hidden" name="view" value="brand">
                                                <button type="submit" class="btn btn-sm btn-outline-danger" 
                                                        onclick="return confirm('Bạn có chắc muốn xóa hãng này?')" title="Xóa">
                                                    <i class="bi bi-trash3-fill"></i>
                                                </button>
                                            </form>
                                        </td>
                                    </tr>
                                <% } %>
                            </tbody>
                        </table>
                    </div>
                </div>
            <% } %>

            <%-- View: MANAGE SIZE --%>
            <%-- Đã xóa toàn bộ block quản lý size vì hệ thống không còn chức năng size --%>
        
    </div>

    <div class="modal fade" id="addUserModal" tabindex="-1">
        <div class="modal-dialog">
            <form action="AdminUserServlet" method="post" class="modal-content">
                <input type="hidden" name="action" value="add">
                <input type="hidden" name="view" value="account">
                <div class="modal-header"><h5 class="modal-title">Thêm Tài Khoản Mới</h5><button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Đóng"></button></div>
                <div class="modal-body">
                    <div class="mb-3"><label class="form-label">Tên người dùng</label><input type="text" name="username" class="form-control" required></div>
                    <div class="mb-3"><label class="form-label">Mật khẩu</label><input type="password" name="password" class="form-control" required></div>
                    <div class="mb-3"><label class="form-label">Số điện thoại</label><input type="text" name="phone" class="form-control"></div>
                    <div class="mb-3"><label class="form-label">Email</label><input type="email" name="email" class="form-control"></div>
                    <div class="mb-3"><label class="form-label">Địa chỉ</label><input type="text" name="address" class="form-control"></div>
                    <div class="mb-3"><label class="form-label">Vai trò</label><select name="role" class="form-select"><option value="customer">Khách hàng</option><option value="admin">Quản trị viên</option></select></div>
                </div>
                <div class="modal-footer"><button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Đóng</button><button type="submit" class="btn btn-info">Thêm</button></div>
            </form>
        </div>
    </div>
    <div class="modal fade" id="updateUserModal" tabindex="-1">
        <div class="modal-dialog">
            <form action="AdminUserServlet" method="post" class="modal-content">
                <input type="hidden" name="action" value="update">
                <input type="hidden" name="userId" id="updateUserId">
                <input type="hidden" name="view" value="account">
                <div class="modal-header"><h5 class="modal-title">Cập Nhật Tài Khoản</h5><button type="button" class="btn-close" data-bs-dismiss="modal"></button></div>
                <div class="modal-body">
                    <div class="mb-3"><label class="form-label">Tên người dùng</label><input type="text" name="username" id="updateUsername" class="form-control" required></div>
                    <div class="mb-3"><label class="form-label">Mật khẩu (Để trống nếu không đổi)</label><input type="password" name="password" id="updatePassword" class="form-control"></div>
                    <div class="mb-3"><label class="form-label">Số điện thoại</label><input type="text" name="phone" id="updatePhone" class="form-control"></div>
                    <div class="mb-3"><label class="form-label">Email</label><input type="email" name="email" id="updateEmail" class="form-control"></div>
                    <div class="mb-3"><label class="form-label">Địa chỉ</label><input type="text" name="address" id="updateAddress" class="form-control"></div>
                    <div class="mb-3"><label class="form-label">Vai trò</label><select name="role" class="form-select" id="updateRole">
                        <option value="customer">Khách hàng</option>
                        <option value="employee">Nhân viên</option>
                        <option value="admin">Quản trị viên</option>
                    </select></div>
                </div>
                <div class="modal-footer"><button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Đóng</button><button type="submit" class="btn btn-info">Cập nhật</button></div>
            </form>
        </div>
    </div>
    <div class="modal fade" id="addProductModal" tabindex="-1" aria-hidden="true">
        <div class="modal-dialog modal-lg">
            <form action="ProductServlet" method="post" enctype="multipart/form-data" class="modal-content">
                <input type="hidden" name="action" value="add">
                <input type="hidden" name="view" value="product">
                <div class="modal-header">
                    <h5 class="modal-title">Thêm Sản phẩm Mới</h5>
                    <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
                </div>
                <div class="modal-body">
                    <div class="row">
                        <div class="col-md-6">
                            <div class="mb-3">
                                <label class="form-label">Tên sản phẩm <span class="text-danger">*</span></label>
                                <input type="text" name="name" class="form-control" required>
                            </div>
                        </div>
                    </div>
                    <div class="row">
                        <div class="col-md-6">
                            <div class="mb-3">
                                <label class="form-label">Danh mục <span class="text-danger">*</span></label>
                                <select name="categoryId" class="form-select" required>
                                    <option value="">Chọn danh mục</option>
                                    <% for (Category cat : categoryList) { %>
                                        <option value="<%= cat.getId() %>"><%= cat.getName() %></option>
                                    <% } %>
                                </select>
                            </div>
                        </div>
                        <div class="col-md-6">
                            <div class="mb-3">
                                <label class="form-label">Hãng sản xuất</label>
                                <select name="brandId" class="form-select">
                                    <option value="">Chọn hãng</option>
                                    <% for (Brand brand : brandList) { %>
                                        <option value="<%= brand.getId() %>"><%= brand.getName() %></option>
                                    <% } %>
                                </select>
                            </div>
                        </div>
                    </div>
                    <div class="row">
                        <div class="col-md-4">
                            <div class="mb-3">
                                <label class="form-label">Giá (VNĐ) <span class="text-danger">*</span></label>
                                <input type="number" name="price" class="form-control" min="0" step="1000" required>
                            </div>
                        </div>
                        <div class="col-md-4">
                            <div class="mb-3">
                                <label class="form-label">Tồn kho <span class="text-danger">*</span></label>
                                <input type="number" name="stock" class="form-control" min="0" value="0" required>
                            </div>
                        </div>
                        <div class="col-md-4">
                            <div class="mb-3">
                                <label class="form-label">Bảo hành (tháng)</label>
                                <input type="number" name="warrantyMonths" class="form-control" min="0">
                            </div>
                        </div>
                    </div>
                    <div class="row">
                        <div class="col-md-4">
                            <div class="mb-3">
                                <label class="form-label">Chất liệu</label>
                                <input type="text" name="material" class="form-control" placeholder="VD: Nhựa, Kim loại">
                            </div>
                        </div>
                        <div class="col-md-4">
                            <div class="mb-3">
                                <label class="form-label">Xuất xứ</label>
                                <input type="text" name="origin" class="form-control" placeholder="VD: Việt Nam, Hàn Quốc">
                            </div>
                        </div>
                        <div class="col-md-4">
                            <div class="mb-3">
                                <label class="form-label">Công suất</label>
                                <input type="text" name="power" class="form-control" placeholder="VD: 200W, 350W">
                            </div>
                        </div>
                    </div>
                    <div class="row">
                        <div class="col-md-6">
                            <div class="mb-3">
                                <label class="form-label">Model</label>
                                <input type="text" name="model" class="form-control" placeholder="VD: LG-315INV, SS-9KG">
                            </div>
                        </div>
                    </div>
                    <div class="mb-3">
                        <label class="form-label">Mô tả</label>
                        <textarea name="description" class="form-control" rows="3" placeholder="Mô tả chi tiết sản phẩm..."></textarea>
                    </div>
                    
                    <!-- Phần quản lý ảnh sản phẩm -->
                    <div class="mb-3">
                        <label class="form-label">Ảnh sản phẩm</label>
                        <div class="row">
                            <div class="col-md-8">
                                <input type="url" name="imageUrl" id="mainImageUrl" class="form-control" placeholder="https://example.com/image.jpg" required>
                                <div class="form-text">Nhập URL ảnh chính của sản phẩm</div>
                            </div>
                            <div class="col-md-4">
                                <input type="text" name="altText" id="mainImageAltText" class="form-control" placeholder="Mô tả ảnh">
                                <div class="form-text">Mô tả ảnh cho SEO</div>
                            </div>
                        </div>
                    </div>
                    
                    <!-- Ảnh phụ -->
                    <div class="mb-3">
                        <label class="form-label">Ảnh phụ (tùy chọn)</label>
                        <div id="additionalImagesContainer">
                            <div class="row mb-2">
                                <div class="col-md-8">
                                    <input type="url" name="additionalImageUrls[]" class="form-control" placeholder="https://example.com/image2.jpg">
                                </div>
                                <div class="col-md-3">
                                    <input type="text" name="additionalAltTexts[]" class="form-control" placeholder="Mô tả ảnh">
                                </div>
                                <div class="col-md-1">
                                    <button type="button" class="btn btn-outline-danger btn-sm" onclick="removeImageRow(this)">
                                        <i class="bi bi-trash"></i>
                                    </button>
                                </div>
                            </div>
                        </div>
                        <button type="button" class="btn btn-outline-info btn-sm" onclick="addImageRow()">
                            <i class="bi bi-plus"></i> Thêm ảnh phụ
                        </button>
                    </div>
                    
                    <!-- Preview ảnh -->
                    <div class="mb-3">
                        <label class="form-label">Xem trước ảnh</label>
                        <div id="imagePreviewContainer" class="row g-2">
                            <!-- Ảnh preview sẽ được hiển thị ở đây -->
                        </div>
                    </div>
                    
                   
                   
                </div>
                <div class="modal-footer">
                    <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Đóng</button>
                    <button type="submit" class="btn btn-info">Thêm Sản phẩm</button>
                </div>
            </form>
        </div>
    </div>

    <!-- Modal Sửa Sản phẩm -->
    <div class="modal fade" id="editProductModal" tabindex="-1">
        <div class="modal-dialog modal-lg">
            <form action="ProductServlet" method="post" enctype="multipart/form-data" class="modal-content">
                <input type="hidden" name="action" value="update">
                <input type="hidden" name="id" id="editProductId">
                <input type="hidden" name="view" value="product">
                <div class="modal-header">
                    <h5 class="modal-title">Cập nhật Sản phẩm</h5>
                    <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Đóng"></button>
                </div>
                <div class="modal-body">
                    <div class="row">
                        <div class="col-md-6">
                            <div class="mb-3">
                                <label class="form-label">Mã sản phẩm</label>
                                <input type="number" name="productId" id="editProductCode" class="form-control" readonly>
                            </div>
                        </div>
                        <div class="col-md-6">
                            <div class="mb-3">
                                <label class="form-label">Tên sản phẩm <span class="text-danger">*</span></label>
                                <input type="text" name="name" id="editProductName" class="form-control" required>
                            </div>
                        </div>
                    </div>
                    <div class="row">
                        <div class="col-md-6">
                            <div class="mb-3">
                                <label class="form-label">Danh mục <span class="text-danger">*</span></label>
                                <select name="categoryId" id="editProductCategory" class="form-select" required>
                                    <option value="">Chọn danh mục</option>
                                    <% for (Category cat : categoryList) { %>
                                        <option value="<%= cat.getId() %>"><%= cat.getName() %></option>
                                    <% } %>
                                </select>
                            </div>
                        </div>
                        <div class="col-md-6">
                            <div class="mb-3">
                                <label class="form-label">Hãng sản xuất</label>
                                <select name="brandId" id="editProductBrand" class="form-select">
                                    <option value="">Chọn hãng</option>
                                    <% for (Brand brand : brandList) { %>
                                        <option value="<%= brand.getId() %>"><%= brand.getName() %></option>
                                    <% } %>
                                </select>
                            </div>
                        </div>
                    </div>
                    <div class="row">
                        <div class="col-md-4">
                            <div class="mb-3">
                                <label class="form-label">Giá (VNĐ) <span class="text-danger">*</span></label>
                                <input type="number" name="price" id="editProductPrice" class="form-control" min="0" step="1000" required>
                            </div>
                        </div>
                        <div class="col-md-4">
                            <div class="mb-3">
                                <label class="form-label">Tồn kho <span class="text-danger">*</span></label>
                                <input type="number" name="stock" id="editProductStock" class="form-control" min="0" required>
                            </div>
                        </div>
                        <div class="col-md-4">
                            <div class="mb-3">
                                <label class="form-label">Bảo hành (tháng)</label>
                                <input type="number" name="warrantyMonths" id="editProductWarranty" class="form-control" min="0">
                            </div>
                        </div>
                    </div>
                    <div class="row">
                        <div class="col-md-4">
                            <div class="mb-3">
                                <label class="form-label">Chất liệu</label>
                                <input type="text" name="material" id="editProductMaterial" class="form-control" placeholder="VD: Nhựa, Kim loại">
                            </div>
                        </div>
                        <div class="col-md-4">
                            <div class="mb-3">
                                <label class="form-label">Xuất xứ</label>
                                <input type="text" name="origin" id="editProductOrigin" class="form-control" placeholder="VD: Việt Nam, Hàn Quốc">
                            </div>
                        </div>
                        <div class="col-md-4">
                            <div class="mb-3">
                                <label class="form-label">Công suất</label>
                                <input type="text" name="power" id="editProductPower" class="form-control" placeholder="VD: 200W, 350W">
                            </div>
                        </div>
                    </div>
                    <div class="row">
                        <div class="col-md-6">
                            <div class="mb-3">
                                <label class="form-label">Model</label>
                                <input type="text" name="model" id="editProductModel" class="form-control" placeholder="VD: LG-315INV, SS-9KG">
                            </div>
                        </div>
                    </div>
                    <div class="mb-3">
                        <label class="form-label">Mô tả</label>
                        <textarea name="description" id="editProductDescription" class="form-control" rows="3"></textarea>
                    </div>
                    
                    <!-- Phần quản lý ảnh sản phẩm -->
                    <div class="mb-3">
                        <label class="form-label">Ảnh sản phẩm hiện tại</label>
                        <div id="currentImagesContainer" class="row g-2 mb-3">
                            <!-- Ảnh hiện tại sẽ được hiển thị ở đây -->
                        </div>
                    </div>
                    
                    <div class="mb-3">
                        <label class="form-label">Thêm ảnh mới</label>
                        <div class="row">
                            <div class="col-md-8">
                                <input type="url" name="newImageUrl" id="newImageUrl" class="form-control" placeholder="https://example.com/new-image.jpg">
                                <div class="form-text">Nhập URL ảnh mới</div>
                            </div>
                            <div class="col-md-4">
                                <input type="text" name="newImageAltText" id="newImageAltText" class="form-control" placeholder="Mô tả ảnh">
                                <div class="form-text">Mô tả ảnh</div>
                            </div>
                        </div>
                        <div class="mt-2">
                            <div class="form-check">
                                <input class="form-check-input" type="checkbox" name="setAsMain" value="true" id="setAsMain">
                                <label class="form-check-label" for="setAsMain">
                                    Đặt làm ảnh chính
                                </label>
                            </div>
                        </div>
                        <button type="button" class="btn btn-outline-info btn-sm mt-2" onclick="addNewImage()">
                            <i class="bi bi-plus"></i> Thêm ảnh
                        </button>
                    </div>
                    
                    <!-- Preview ảnh mới -->
                    <div class="mb-3">
                        <label class="form-label">Xem trước ảnh mới</label>
                        <div id="editImagePreviewContainer" class="row g-2">
                            <!-- Ảnh preview sẽ được hiển thị ở đây -->
                        </div>
                    </div>
                    <script>
                    // Load ảnh hiện tại của sản phẩm
                    function loadCurrentImages(productId) {
                        $.get('ProductImageServlet', {action: 'getImages', productId: productId}, function(res) {
                            if (res.success) {
                                let html = '';
                                res.images.forEach(function(img) {
                                    html += `<div class="col-md-3">
                                        <div class="card position-relative">
                                            <img src="${img.imageUrl}" class="card-img-top" style="height: 120px; object-fit: cover;" alt="${img.altText || ''}">
                                            <button class="btn btn-danger btn-sm btn-delete-image position-absolute top-0 end-0 m-1" data-image-id="${img.id}" data-product-id="${productId}">&times;</button>
                                            <div class="card-body p-2">
                                                <small class="text-muted">${img.isMain ? 'Ảnh chính' : 'Ảnh phụ'}</small>
                                            </div>
                                        </div>
                                    </div>`;
                                });
                                $('#currentImagesContainer').html(html);
                            }
                        });
                    }
                    
                    // Thêm ảnh mới bằng URL
                    function addNewImage() {
                        const imageUrl = $('#newImageUrl').val().trim();
                        const altText = $('#newImageAltText').val().trim();
                        const isMain = $('#setAsMain').is(':checked');
                        const productId = $('#editProductId').val();
                        
                        if (!imageUrl) {
                            alert('Vui lòng nhập URL ảnh!');
                            return;
                        }
                        
                        $.post('ProductImageServlet', {
                            action: 'addImage',
                            productId: productId,
                            imageUrl: imageUrl,
                            altText: altText,
                            isMain: isMain
                        }, function(res) {
                            if (res.success) {
                                alert('Thêm ảnh thành công!');
                                loadCurrentImages(productId);
                                $('#newImageUrl').val('');
                                $('#newImageAltText').val('');
                                $('#setAsMain').prop('checked', false);
                            } else {
                                alert('Lỗi: ' + res.message);
                            }
                        });
                    }
                    
                    // Đặt ảnh làm chính
                    function setMainImage(imageId, productId) {
                        $.post('ProductImageServlet', {
                            action: 'setMainImage',
                            imageId: imageId,
                            productId: productId
                        }, function(res) {
                            if (res.success) {
                                alert('Đặt ảnh chính thành công!');
                                loadCurrentImages(productId);
                            } else {
                                alert('Lỗi: ' + res.message);
                            }
                        });
                    }
                    
                    // Xóa ảnh
                    function deleteImage(imageId) {
                        if (!confirm('Bạn có chắc muốn xóa ảnh này?')) return;
                        
                        $.post('ProductImageServlet', {
                            action: 'deleteImage',
                            imageId: imageId
                        }, function(res) {
                            if (res.success) {
                                alert('Xóa ảnh thành công!');
                                loadCurrentImages($('#editProductId').val());
                            } else {
                                alert('Lỗi: ' + res.message);
                            }
                        });
                    }
                    
                    // Preview ảnh khi nhập URL
                    function previewImage(inputId, containerId) {
                        const url = $(inputId).val().trim();
                        if (url) {
                            const html = '<div class="col-md-3">' +
                                '<div class="card">' +
                                    '<img src="' + url + '" class="card-img-top" style="height: 120px; object-fit: cover;" alt="Preview">' +
                                    '<div class="card-body p-2">' +
                                        '<small class="text-muted">Xem trước</small>' +
                                    '</div>' +
                                '</div>' +
                            '</div>';
                            $(containerId).html(html);
                        } else {
                            $(containerId).html('');
                        }
                    }
                    
                    // Thêm dòng ảnh phụ
                    function addImageRow() {
                        const container = $('#additionalImagesContainer');
                        const newRow = '<div class="row mb-2">' +
                            '<div class="col-md-8">' +
                                '<input type="url" name="additionalImageUrls[]" class="form-control" placeholder="https://example.com/image.jpg">' +
                            '</div>' +
                            '<div class="col-md-3">' +
                                '<input type="text" name="additionalAltTexts[]" class="form-control" placeholder="Mô tả ảnh">' +
                            '</div>' +
                            '<div class="col-md-1">' +
                                '<button type="button" class="btn btn-outline-danger btn-sm" onclick="removeImageRow(this)">' +
                                    '<i class="bi bi-trash"></i>' +
                                '</button>' +
                            '</div>' +
                        '</div>';
                        container.append(newRow);
                    }
                    
                    // Xóa dòng ảnh phụ
                    function removeImageRow(button) {
                        $(button).closest('.row').remove();
                    }
                    </script>
                </div>
                <div class="modal-footer">
                    <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Đóng</button>
                    <button type="submit" class="btn btn-info">Cập nhật</button>
                </div>
            </form>
        </div>
    </div>

    <!-- Modal Thêm Danh mục -->
    <div class="modal fade" id="addCategoryModal" tabindex="-1">
        <div class="modal-dialog">
            <form action="CategoryServlet" method="post" class="modal-content">
                <input type="hidden" name="action" value="addCategory">
                <input type="hidden" name="view" value="category">
                <div class="modal-header">
                    <h5 class="modal-title">Thêm Danh mục Mới</h5>
                    <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Đóng"></button>
                </div>
                <div class="modal-body">
                    <div class="mb-3">
                        <label class="form-label">Tên danh mục</label>
                        <input type="text" name="name" class="form-control" required>
                    </div>
                </div>
                <div class="modal-footer">
                    <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Đóng</button>
                    <button type="submit" class="btn btn-primary">Thêm</button>
                </div>
            </form>
        </div>
    </div>

    <!-- Modal Sửa Danh mục -->
    <div class="modal fade" id="editCategoryModal" tabindex="-1">
        <div class="modal-dialog">
            <form action="CategoryServlet" method="post" class="modal-content">
                <input type="hidden" name="action" value="updateCategory">
                <input type="hidden" name="id" id="editCategoryId">
                <input type="hidden" name="view" value="category">
                <div class="modal-header">
                    <h5 class="modal-title">Cập nhật Danh mục</h5>
                    <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Đóng"></button>
                </div>
                <div class="modal-body">
                    <div class="mb-3">
                        <label class="form-label">Tên danh mục</label>
                        <input type="text" name="name" id="editCategoryName" class="form-control" required>
                    </div>
                </div>
                <div class="modal-footer">
                    <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Đóng</button>
                    <button type="submit" class="btn btn-info">Cập nhật</button>
                </div>
            </form>
        </div>
    </div>


   
   
    </script>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
    <script src="javascript/reports.js"></script>
    <script src="javascript/variant-management.js"></script>
    
    <!-- Mobile menu functionality -->
    <script>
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
    

    
    <script>
     
       
        
        function removeVariant(button) {
            button.closest('.variant-item').remove();
        }
        
        // Xử lý modal sửa sản phẩm
        document.addEventListener('DOMContentLoaded', function() {
            const editProductModal = document.getElementById('editProductModal');
            if (editProductModal) {
                editProductModal.addEventListener('show.bs.modal', function(event) {
                    const button = event.relatedTarget;
                    const id = button.getAttribute('data-id');
                    const name = button.getAttribute('data-name');
                    const price = button.getAttribute('data-price');
                    const stock = button.getAttribute('data-stock');
                    const description = button.getAttribute('data-description');
                    const categoryId = button.getAttribute('data-category-id');
                    
                    // Set các giá trị form
                    document.getElementById('editProductId').value = id;
                    document.getElementById('editProductName').value = name;
                    document.getElementById('editProductPrice').value = price;
                    document.getElementById('editProductStock').value = stock;
                    document.getElementById('editProductDescription').value = description;
                    
                    // Set lại giá trị select danh mục
                    if (categoryId) {
                        document.getElementById('editProductCategory').value = categoryId;
                    }
                    
                    // Load ảnh hiện tại của sản phẩm
                    loadCurrentProductImages(id);
                    
                    // Load ảnh sản phẩm cho quản lý ảnh
                    if (typeof loadProductImages === 'function') {
                        loadProductImages(id);
                    }
                });
            }
            
            // Xử lý preview ảnh trong form thêm sản phẩm
            const mainImageInput = document.querySelector('input[name="mainImage"]');
            const additionalImagesInput = document.querySelector('input[name="additionalImages"]');
            
            if (mainImageInput) {
                mainImageInput.addEventListener('change', function() {
                    handleImagePreview(this, 'imagePreviewContainer');
                });
            }
            
            if (additionalImagesInput) {
                additionalImagesInput.addEventListener('change', function() {
                    handleImagePreview(this, 'imagePreviewContainer');
                });
            }
            
            // Xử lý preview ảnh trong form sửa sản phẩm
            const newMainImageInput = document.querySelector('input[name="newMainImage"]');
            const newAdditionalImagesInput = document.querySelector('input[name="newAdditionalImages"]');
            
            if (newMainImageInput) {
                newMainImageInput.addEventListener('change', function() {
                    handleImagePreview(this, 'editImagePreviewContainer');
                });
            }
            
            if (newAdditionalImagesInput) {
                newAdditionalImagesInput.addEventListener('change', function() {
                    handleImagePreview(this, 'editImagePreviewContainer');
                });
            }
            
            // Xử lý form upload ảnh sản phẩm
            const productImagesForm = document.getElementById('productImagesForm');
            if (productImagesForm) {
                productImagesForm.addEventListener('submit', function(e) {
                    e.preventDefault();
                    
                    const formData = new FormData(this);
                    formData.append('action', 'uploadImages');
                    
                    fetch('ProductImageServlet', {
                        method: 'POST',
                        body: formData,
                        credentials: 'same-origin'
                    })
                    .then(response => response.json())
                    .then(data => {
                        if (data.success) {
                            alert('Thêm ảnh thành công!');
                            this.reset();
                            hideUploadImagesForm();
                            loadProductImages(currentProductId);
                        } else {
                            alert('Lỗi: ' + data.message);
                        }
                    })
                    .catch(error => {
                        console.error('Error uploading images:', error);
                        alert('Lỗi khi thêm ảnh');
                    });
                });
            }
            
            // Xử lý modal quản lý ảnh sản phẩm
            const productImagesModal = document.getElementById('productImagesModal');
            if (productImagesModal) {
                productImagesModal.addEventListener('hidden.bs.modal', function() {
                    hideUploadImagesForm();
                    const form = document.getElementById('productImagesForm');
                    if (form) form.reset();
                });
            }
        });
        
        // Load ảnh hiện tại của sản phẩm
        function loadCurrentProductImages(productId) {
            const container = document.getElementById('currentImagesContainer');
            container.innerHTML = `
                <div class="text-center">
                    <div class="spinner-border spinner-border-sm" role="status">
                        <span class="visually-hidden">Đang tải...</span>
                    </div>
                    <small>Đang tải ảnh...</small>
                </div>
            `;

            fetch(`ProductImageServlet?action=getImages&productId=${productId}`, {
                credentials: 'same-origin'
            })
                .then(response => response.json())
                .then(data => {
                    if (data.success && data.images && data.images.length > 0) {
                        displayCurrentProductImages(data.images);
                    } else {
                        container.innerHTML = `
                            <div class="col-12">
                                <div class="alert alert-info py-2">
                                    <small><i class="bi bi-info-circle me-1"></i>Chưa có ảnh nào cho sản phẩm này</small>
                                </div>
                            </div>
                        `;
                    }
                })
                .catch(error => {
                    console.error('Error loading current images:', error);
                    container.innerHTML = `
                        <div class="col-12">
                            <div class="alert alert-warning py-2">
                                <small><i class="bi bi-exclamation-triangle me-1"></i>Không thể tải ảnh hiện tại</small>
                            </div>
                        </div>
                    `;
                });
        }
        
        // Hiển thị ảnh hiện tại của sản phẩm
        function displayCurrentProductImages(images) {
            const container = document.getElementById('currentImagesContainer');
            
            let html = '';
            images.forEach((image, index) => {
                const mainBadge = image.isMain ? 
                    '<span class="badge bg-primary">Chính</span>' : 
                    '<span class="badge bg-secondary">Phụ</span>';
                
                html += `
                    <div class="col-md-3 col-sm-4 col-6">
                        <div class="position-relative">
                            <img src="data:${image.imageType || 'image/jpeg'};base64,${image.imageData || ''}" 
                                 class="img-thumbnail" style="height: 80px; object-fit: cover;" alt="${image.imageName || 'Product image'}">
                            <div class="position-absolute top-0 start-0">
                                ${mainBadge}
                            </div>
                            <div class="position-absolute bottom-0 end-0">
                                <small class="text-muted">#${index + 1}</small>
                            </div>
                        </div>
                    </div>
                `;
            });

            container.innerHTML = html;
        }

        // Xử lý modal cập nhật tài khoản
        $(document).ready(function() {
            $('#updateUserModal').on('show.bs.modal', function (event) {
                var button = $(event.relatedTarget);
                $('#updateUserId').val(button.data('id'));
                $('#updateUsername').val(button.data('username'));
                $('#updatePassword').val(''); // Luôn để trống khi sửa
                $('#updatePhone').val(button.data('phone'));
                $('#updateEmail').val(button.data('email'));
                $('#updateAddress').val(button.data('address'));
                $('#updateRole').val(button.data('role'));
            });
            
            // Xử lý modal sửa danh mục
            $('#editCategoryModal').on('show.bs.modal', function (event) {
                var button = $(event.relatedTarget);
                var id = button.data('id');
                var name = button.data('name');
                $('#editCategoryId').val(id);
                $('#editCategoryName').val(name);
            });
            
            // Xử lý accessibility cho tất cả modal
            $('.modal').on('show.bs.modal', function() {
                // Loại bỏ inert khi modal hiển thị
                $(this).removeAttr('inert');
                // Đặt focus vào element đầu tiên có thể focus
                $(this).find('input, select, textarea, button').first().focus();
            });
            
            $('.modal').on('hidden.bs.modal', function() {
                // Thêm inert khi modal ẩn để ngăn focus
                $(this).attr('inert', '');
            });
        });

        // Thêm hàm xử lý preview ảnh
        function handleImagePreview(input, previewContainerId) {
            const container = document.getElementById(previewContainerId);
            container.innerHTML = '';
            if (input.files && input.files.length > 0) {
                Array.from(input.files).forEach(file => {
                    const reader = new FileReader();
                    reader.onload = function(e) {
                        const img = document.createElement('img');
                        img.src = e.target.result;
                        img.className = 'img-thumbnail m-1';
                        img.style.height = '80px';
                        img.style.objectFit = 'cover';
                        container.appendChild(img);
                    };
                    reader.readAsDataURL(file);
                });
            }
        }

       

       
        function onColorChange(select, inputId, isArray) {
            var customInput = document.getElementById(inputId);
            if (select.value === 'custom') {
                customInput.style.display = 'block';
                customInput.required = true;
            } else {
                customInput.style.display = 'none';
                customInput.required = false;
            }
        }
    </script>
    <% if ("report".equals(view)) { %>
    
    
    <script>
        document.addEventListener('DOMContentLoaded', function() {
            loadChartData();
        });
    </script>
    <% } %>

    <script>
    $(document).ready(function() {
      // Khi mở modal quản lý ảnh sản phẩm
      $('#productImagesModal').on('show.bs.modal', function(event) {
        var button = $(event.relatedTarget);
        var productId = button.data('product-id');
        if (productId) {
          $('#productImagesFormProductId').val(productId);
          loadProductImages(productId);
        }
      });
      
      // Xử lý form upload ảnh
      $('#productImagesForm').on('submit', function(e) {
        e.preventDefault();
        var formData = new FormData(this);
        
        $.ajax({
          url: 'ProductImageServlet',
          type: 'POST',
          data: formData,
          processData: false,
          contentType: false,
          success: function(response) {
            if (response.success) {
              alert(response.message);
              loadProductImages($('#productImagesFormProductId').val());
              $('#productImagesForm')[0].reset();
            } else {
              alert('Lỗi: ' + response.message);
            }
          },
          error: function() {
            alert('Lỗi khi upload ảnh');
          }
        });
      });
    });
    
    function loadProductImages(productId) {
      $.get('ProductImageServlet', {action: 'getImages', productId: productId}, function(response) {
        if (response.success) {
          var container = $('#currentImagesContainer');
          container.empty();
          
          response.images.forEach(function(image) {
            var html = `
              <div class="col-md-4 mb-2">
                <div class="card">
                  <img src="${image.imageUrl}" class="card-img-top" style="height: 150px; object-fit: cover;" alt="${image.altText || ''}">
                  <div class="card-body p-2">
                    <input type="text" class="form-control form-control-sm mb-1" value="${image.altText || ''}" 
                           onchange="updateAltText(${image.id}, this.value)" placeholder="Mô tả ảnh">
                    <div class="btn-group btn-group-sm w-100">
                      <button class="btn btn-outline-info" onclick="setMainImage(${image.id}, ${productId})" 
                              ${image.isMain ? 'disabled' : ''}>
                        ${image.isMain ? 'Ảnh chính' : 'Đặt làm chính'}
                      </button>
                      <button class="btn btn-outline-danger" onclick="deleteImage(${image.id})">
                        <i class="bi bi-trash"></i>
                      </button>
                    </div>
                  </div>
                </div>
              </div>
            `;
            container.append(html);
          });
        }
      });
    }
    
    function setMainImage(imageId, productId) {
      $.post('ProductImageServlet', {action: 'setMainImage', imageId: imageId, productId: productId}, function(response) {
        if (response.success) {
          alert(response.message);
          loadProductImages(productId);
        } else {
          alert('Lỗi: ' + response.message);
        }
      });
    }
    
    function deleteImage(imageId) {
      if (confirm('Bạn có chắc muốn xóa ảnh này?')) {
        $.post('ProductImageServlet', {action: 'deleteImage', imageId: imageId}, function(response) {
          if (response.success) {
            alert(response.message);
            loadProductImages($('#productImagesFormProductId').val());
          } else {
            alert('Lỗi: ' + response.message);
          }
        });
      }
    }
    
    function updateAltText(imageId, altText) {
      $.post('ProductImageServlet', {action: 'updateAltText', imageId: imageId, altText: altText}, function(response) {
        if (response.success) {
          // Có thể hiển thị thông báo nhỏ hoặc không
        } else {
          alert('Lỗi: ' + response.message);
        }
      });
    }
    </script>

    <!-- Modal quản lý ảnh sản phẩm -->
    <div class="modal fade" id="productImagesModal" tabindex="-1" aria-labelledby="productImagesModalLabel" aria-hidden="true">
      <div class="modal-dialog modal-lg">
        <div class="modal-content">
          <div class="modal-header">
            <h5 class="modal-title" id="productImagesModalLabel">Quản lý ảnh sản phẩm</h5>
            <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Đóng"></button>
          </div>
          <div class="modal-body">
            <!-- Form thêm ảnh sản phẩm bằng URL -->
            <form id="productImagesForm" action="ProductImageServlet" method="post" class="mb-3">
              <input type="hidden" name="action" value="addImage"/>
              <input type="hidden" name="productId" id="productImagesFormProductId" value=""/>
              <div class="row">
                <div class="col-md-8">
                  <div class="mb-2">
                    <label class="form-label">URL ảnh sản phẩm</label>
                    <input type="url" name="imageUrl" class="form-control" placeholder="https://example.com/image.jpg" required>
                  </div>
                </div>
                <div class="col-md-4">
                  <div class="mb-2">
                    <label class="form-label">Mô tả ảnh (alt text)</label>
                    <input type="text" name="altText" class="form-control" placeholder="Mô tả ảnh">
                  </div>
                </div>
              </div>
              <div class="mb-2">
                <div class="form-check">
                  <input class="form-check-input" type="checkbox" name="isMain" value="true" id="isMainImage">
                  <label class="form-check-label" for="isMainImage">
                    Đặt làm ảnh chính
                  </label>
                </div>
              </div>
              <button type="submit" class="btn btn-success">Thêm ảnh</button>
            </form>
            
            <hr>
            
            <!-- Danh sách ảnh hiện tại -->
            <h6>Ảnh hiện tại</h6>
            <div id="currentImagesContainer" class="row g-2 mb-3">
              <!-- Ảnh hiện tại sẽ được hiển thị ở đây -->
            </div>
          </div>
        </div>
      </div>
    </div>

    <!-- Modal Thêm Hãng -->
    <div class="modal fade" id="addBrandModal" tabindex="-1">
        <div class="modal-dialog">
            <form action="BrandServlet" method="post" class="modal-content">
                <input type="hidden" name="action" value="addBrand">
                <input type="hidden" name="view" value="brand">
                <div class="modal-header">
                    <h5 class="modal-title">Thêm Hãng Mới</h5>
                    <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Đóng"></button>
                </div>
                <div class="modal-body">
                    <div class="mb-3">
                        <label class="form-label">Tên hãng <span class="text-danger">*</span></label>
                        <input type="text" name="name" class="form-control" required>
                    </div>
                </div>
                <div class="modal-footer">
                    <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Đóng</button>
                    <button type="submit" class="btn btn-primary">Thêm</button>
                </div>
            </form>
        </div>
    </div>

    <!-- Modal Sửa Hãng -->
    <div class="modal fade" id="editBrandModal" tabindex="-1">
        <div class="modal-dialog">
            <form action="BrandServlet" method="post" class="modal-content">
                <input type="hidden" name="action" value="updateBrand">
                <input type="hidden" name="id" id="editBrandId">
                <input type="hidden" name="view" value="brand">
                <div class="modal-header">
                    <h5 class="modal-title">Cập Nhật Hãng</h5>
                    <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Đóng"></button>
                </div>
                <div class="modal-body">
                    <div class="mb-3">
                        <label class="form-label">Tên hãng <span class="text-danger">*</span></label>
                        <input type="text" name="name" id="editBrandName" class="form-control" required>
                    </div>
                </div>
                <div class="modal-footer">
                    <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Đóng</button>
                    <button type="submit" class="btn btn-primary">Cập nhật</button>
                </div>
            </form>
        </div>
    </div>

    <!-- Modal Chi tiết Sản phẩm -->
    <div class="modal fade" id="productDetailModal" tabindex="-1" aria-labelledby="productDetailModalLabel" aria-hidden="true">
        <div class="modal-dialog modal-lg">
            <div class="modal-content">
                <div class="modal-header">
                    <h5 class="modal-title" id="productDetailModalLabel">
                        <i class="bi bi-box-seam me-2"></i>Chi tiết Sản phẩm
                    </h5>
                    <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Đóng"></button>
                </div>
                <div class="modal-body">
                    <div class="row">
                        <!-- Cột trái: Ảnh sản phẩm -->
                        <div class="col-md-4">
                            <div class="text-center mb-2">
                                <img id="detailProductImage" src="Anh/no-image.png" alt="Ảnh sản phẩm" 
                                     class="img-fluid rounded border border-3 border-primary"
                                     style="max-height: 320px; object-fit: contain; transition: border 0.2s;">
                            </div>
                            <div class="mb-3">
                                <div id="detailProductGallery" class="d-flex flex-row flex-nowrap justify-content-center align-items-center gap-2" style="overflow-x:auto;"></div>
                            </div>
                        </div>
                        <!-- Cột phải: Thông tin chi tiết sản phẩm -->
                        <div class="col-md-8">
                            <div class="row">
                                <div class="col-12">
                                    <h4 id="detailProductName" class="text-primary mb-3"></h4>
                                </div>
                            </div>
                            <div class="row mb-3">
                                <div class="col-md-6">
                                    <div class="card border-0 bg-light">
                                        <div class="card-body p-3">
                                            <h6 class="card-title text-muted mb-2">
                                                <i class="bi bi-currency-dollar me-1"></i>Giá bán
                                            </h6>
                                            <h5 id="detailProductPrice" class="text-danger fw-bold mb-0"></h5>
                                        </div>
                                    </div>
                                </div>
                                <div class="col-md-6">
                                    <div class="card border-0 bg-light">
                                        <div class="card-body p-3">
                                            <h6 class="card-title text-muted mb-2">
                                                <i class="bi bi-box me-1"></i>Tồn kho
                                            </h6>
                                            <div class="d-flex align-items-center">
                                                <h5 id="detailProductStock" class="mb-0 me-2"></h5>
                                                <span id="detailStockStatus" class="badge"></span>
                                            </div>
                                        </div>
                                    </div>
                                </div>
                            </div>
                            <div class="row mb-3">
                                <div class="col-md-6">
                                    <div class="mb-3">
                                        <label class="form-label fw-bold text-muted">
                                            <i class="bi bi-tag me-1"></i>Danh mục
                                        </label>
                                        <p id="detailProductCategory" class="mb-0"></p>
                                    </div>
                                </div>
                                <div class="col-md-6">
                                    <div class="mb-3">
                                        <label class="form-label fw-bold text-muted">
                                            <i class="bi bi-award me-1"></i>Hãng sản xuất
                                        </label>
                                        <p id="detailProductBrand" class="mb-0"></p>
                                    </div>
                                </div>
                            </div>
                            <div class="row mb-3">
                                <div class="col-md-6">
                                    <div class="mb-3">
                                        <label class="form-label fw-bold text-muted">
                                            <i class="bi bi-gear me-1"></i>Model
                                        </label>
                                        <p id="detailProductModel" class="mb-0"></p>
                                    </div>
                                </div>
                                <div class="col-md-6">
                                    <div class="mb-3">
                                        <label class="form-label fw-bold text-muted">
                                            <i class="bi bi-shield-check me-1"></i>Trạng thái
                                        </label>
                                        <p id="detailProductStatus" class="mb-0"></p>
                                    </div>
                                </div>
                            </div>
                            <div class="row mb-3">
                                <div class="col-md-6">
                                    <div class="mb-3">
                                        <label class="form-label fw-bold text-muted">
                                            <i class="bi bi-palette me-1"></i>Chất liệu
                                        </label>
                                        <p id="detailProductMaterial" class="mb-0"></p>
                                    </div>
                                </div>
                                <div class="col-md-6">
                                    <div class="mb-3">
                                        <label class="form-label fw-bold text-muted">
                                            <i class="bi bi-geo-alt me-1"></i>Xuất xứ
                                        </label>
                                        <p id="detailProductOrigin" class="mb-0"></p>
                                    </div>
                                </div>
                            </div>
                            <div class="row mb-3">
                                <div class="col-md-6">
                                    <div class="mb-3">
                                        <label class="form-label fw-bold text-muted">
                                            <i class="bi bi-lightning me-1"></i>Công suất
                                        </label>
                                        <p id="detailProductPower" class="mb-0"></p>
                                    </div>
                                </div>
                                <div class="col-md-6">
                                    <div class="mb-3">
                                        <label class="form-label fw-bold text-muted">
                                            <i class="bi bi-calendar-check me-1"></i>Bảo hành
                                        </label>
                                        <p id="detailProductWarranty" class="mb-0"></p>
                                    </div>
                                </div>
                            </div>
                            <div class="mb-3">
                                <label class="form-label fw-bold text-muted">
                                    <i class="bi bi-file-text me-1"></i>Mô tả
                                </label>
                                <div id="detailProductDescription" class="border rounded p-3 bg-light"></div>
                            </div>
                            <div class="row">
                                <div class="col-md-6">
                                    <div class="mb-3">
                                        <label class="form-label fw-bold text-muted">
                                            <i class="bi bi-calendar-plus me-1"></i>Ngày tạo
                                        </label>
                                        <p id="detailProductCreatedAt" class="mb-0"></p>
                                    </div>
                                </div>
                                <div class="col-md-6">
                                    <div class="mb-3">
                                        <label class="form-label fw-bold text-muted">
                                            <i class="bi bi-calendar-arrow-up me-1"></i>Ngày cập nhật
                                        </label>
                                        <p id="detailProductUpdatedAt" class="mb-0"></p>
                                    </div>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
                <div class="modal-footer">
                    <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">
                        <i class="bi bi-x-circle me-1"></i>Đóng
                    </button>
                    <button type="button" class="btn btn-warning" id="editFromDetailBtn">
                        <i class="bi bi-pencil me-1"></i>Sửa sản phẩm
                    </button>
                </div>
            </div>
        </div>
    </div>

    <script>
        // Xử lý modal sửa hãng
        $('#editBrandModal').on('show.bs.modal', function (event) {
            var button = $(event.relatedTarget);
            var id = button.data('id');
            var name = button.data('name');
            $('#editBrandId').val(id);
            $('#editBrandName').val(name);
        });
        
        // Xử lý modal sửa sản phẩm với brandId
        $('#editProductModal').on('show.bs.modal', function (event) {
            var button = $(event.relatedTarget);
            var id = button.data('id');
            var name = button.data('name');
            var price = button.data('price');
            var stock = button.data('stock');
            var description = button.data('description');
            var categoryId = button.data('category-id');
            var brandId = button.data('brand-id');
            var material = button.data('material');
            var origin = button.data('origin');
            var warrantyMonths = button.data('warranty-months');
            var power = button.data('power');
            var model = button.data('model');
            
            $('#editProductId').val(id);
            $('#editProductCode').val(id);
            $('#editProductName').val(name);
            $('#editProductPrice').val(price);
            $('#editProductStock').val(stock);
            $('#editProductDescription').val(description);
            $('#editProductCategory').val(categoryId);
            $('#editProductBrand').val(brandId);
            $('#editProductMaterial').val(material);
            $('#editProductOrigin').val(origin);
            $('#editProductWarranty').val(warrantyMonths);
            $('#editProductPower').val(power);
            $('#editProductModel').val(model);
            
            // Load ảnh hiện tại của sản phẩm
            if (id) {
                loadCurrentImages(id);
            }
        });
        
        // Preview ảnh khi nhập URL
        $('#mainImageUrl').on('input', function() {
            previewImage('#mainImageUrl', '#imagePreviewContainer');
        });
        
        $('#newImageUrl').on('input', function() {
            previewImage('#newImageUrl', '#editImagePreviewContainer');
        });
        
        // Xử lý modal chi tiết sản phẩm
        $('#productDetailModal').on('show.bs.modal', function (event) {
            var button = $(event.relatedTarget);
            var imagesJson = button.data('images');
            var images = [];
            if (!Array.isArray(imagesJson)) {
                try {
                    images = imagesJson ? JSON.parse(imagesJson) : [];
                } catch (e) {
                    images = [];
                }
            }
            console.log('images array:', images);
            if (!Array.isArray(images) || images.length === 0) {
                console.warn('Không có ảnh nào được truyền vào modal chi tiết sản phẩm!');
            }
            // Lấy thông tin sản phẩm từ data-attributes
            var name = button.data('name');
            var price = button.data('price');
            var stock = button.data('stock');
            var description = button.data('description');
            var categoryName = button.data('category-name') || 'Chưa có danh mục';
            var brandName = button.data('brand-name') || 'Chưa có hãng';
            var model = button.data('model');
            var material = button.data('material');
            var origin = button.data('origin');
            var warrantyMonths = button.data('warranty-months');
            var power = button.data('power');
            var status = button.data('status');
            var createdAt = button.data('created-at');
            var updatedAt = button.data('updated-at');

            // Render gallery
            var mainImageUrl = images.length > 0 ? images[0].imageUrl : 'Anh/no-image.png';
            $('#detailProductImage').attr('src', mainImageUrl);

            var galleryHtml = '';
            if (Array.isArray(images) && images.length > 0) {
                images.forEach(function(img, idx) {
                    var url = (img && img.imageUrl) ? img.imageUrl : 'Anh/no-image.png';
                    var imgId = (img && img.id) ? img.id : '';
                    galleryHtml += '<img src="' + url + '" onerror="this.src=\'Anh/no-image.png\'" ' +
                        'class="img-thumbnail detail-gallery-thumb' + (idx === 0 ? ' selected' : '') + '" ' +
                        'style="height:60px;width:60px;object-fit:cover;cursor:pointer;margin:2px;" ' +
                        'data-img-url="' + url + '" data-image-id="' + imgId + '">';
                });
            } else {
                galleryHtml = '<img src="Anh/no-image.png" class="img-thumbnail detail-gallery-thumb selected" ' +
                    'style="height:60px;width:60px;object-fit:cover;cursor:pointer;margin:2px;">';
            }
            $('#detailProductGallery').html(galleryHtml);

            $('.detail-gallery-thumb').off('click').on('click', function() {
                var url = $(this).attr('data-img-url') || 'Anh/no-image.png';
                $('#detailProductImage').attr('src', url);
                $('.detail-gallery-thumb').removeClass('selected');
                $(this).addClass('selected');
            });

            // Hiển thị thông tin vào modal
            $('#detailProductName').text(name || 'Chưa có tên');
            $('#detailProductPrice').text(formatCurrency(price || 0));
            $('#detailProductStock').text((stock || 0) + ' sản phẩm');
            $('#detailProductDescription').text(description || 'Chưa có mô tả');
            $('#detailProductCategory').text(categoryName);
            $('#detailProductBrand').text(brandName);
            $('#detailProductModel').text(model || 'Chưa có');
            $('#detailProductMaterial').text(material || 'Chưa có thông tin');
            $('#detailProductOrigin').text(origin || 'Chưa có thông tin');
            $('#detailProductWarranty').text((warrantyMonths || 0) + ' tháng');
            $('#detailProductPower').text(power || 'Chưa có thông tin');
            $('#detailProductCreatedAt').text(createdAt || 'Chưa có thông tin');
            $('#detailProductUpdatedAt').text(updatedAt || 'Chưa có thông tin');

            // Hiển thị trạng thái tồn kho
            var stockStatus = '';
            if (stock <= 0) {
                stockStatus = '<span class="badge bg-danger">Hết hàng</span>';
            } else if (stock <= 10) {
                stockStatus = '<span class="badge bg-warning text-dark">Sắp hết</span>';
            } else {
                stockStatus = '<span class="badge bg-success">Còn hàng</span>';
            }
            $('#detailStockStatus').html(stockStatus);

            // Hiển thị trạng thái sản phẩm
            var statusText = '';
            var statusClass = '';
            switch(status) {
                case 'active':
                    statusText = 'Đang bán';
                    statusClass = 'text-success';
                    break;
                case 'inactive':
                    statusText = 'Ẩn';
                    statusClass = 'text-warning';
                    break;
                case 'out_of_stock':
                    statusText = 'Hết hàng';
                    statusClass = 'text-danger';
                    break;
                default:
                    statusText = 'Không xác định';
                    statusClass = 'text-muted';
            }
            $('#detailProductStatus').html('<span class="' + statusClass + '">' + statusText + '</span>');

            // ... phần render gallery giữ nguyên ...
        });
        
        // Xử lý nút sửa từ modal chi tiết
        $('#editFromDetailBtn').on('click', function() {
            var productId = $('#productDetailModal').data('productId');
            if (productId) {
                // Đóng modal chi tiết
                $('#productDetailModal').modal('hide');
                
                // Tìm và click vào nút sửa của sản phẩm tương ứng
                setTimeout(function() {
                    $('button[data-bs-target="#editProductModal"][data-id="' + productId + '"]').click();
                }, 300);
            }
        });
        
        // Helper function để format tiền tệ
        function formatCurrency(amount) {
            try {
                var longAmount = Math.round(amount);
                var numberStr = String(longAmount);
                var formatted = '';
                var count = 0;
                for (var i = numberStr.length - 1; i >= 0; i--) {
                    if (count > 0 && count % 3 == 0) {
                        formatted = '.' + formatted;
                    }
                    formatted = numberStr.charAt(i) + formatted;
                    count++;
                }
                return formatted + ' ₫';
            } catch (e) {
                return String(Math.round(amount)) + ' ₫';
            }
        }
    </script>

    <!-- Alert tự động ẩn -->
    <div id="alertBox" class="alert position-fixed top-0 end-0 m-3" style="z-index: 9999; display:none; min-width: 250px;"></div>

    <script>
    // Alert tự động ẩn
    function showAlert(message, type='success') {
      $('#alertBox').removeClass('alert-success alert-danger').addClass('alert-' + type).text(message).fadeIn();
      setTimeout(() => $('#alertBox').fadeOut(), 2500);
    }
    // Hiển thị alert nếu có thông báo từ server
    $(function(){
      var success = $('.alert-success').text().trim();
      var error = $('.alert-danger').text().trim();
      if(success) showAlert(success, 'success');
      if(error) showAlert(error, 'danger');
    });

    // Modal xác nhận xóa
    let deleteForm;
    $(document).on('click', '.btn-confirm-delete', function(e){
      e.preventDefault();
      deleteForm = $(this).closest('form');
      $('#confirmDeleteModal').modal('show');
    });
    $('#confirmDeleteBtn').on('click', function(){
      if(deleteForm) deleteForm.submit();
    });

    // Focus vào trường đầu tiên khi mở modal
    $('.modal').on('shown.bs.modal', function () {
      $(this).find('input, select, textarea').filter(':visible:first').focus();
    });

    // Khởi tạo biểu đồ báo cáo
    <% if("report".equals(view)) { %>
    $(document).ready(function() {
        // Biểu đồ doanh thu theo tháng
        <% 
        List<Map<String, Object>> revenueByMonth = (List<Map<String, Object>>) request.getAttribute("revenueByMonth");
        Boolean hasOrderData = (Boolean) request.getAttribute("hasOrderData");
        if (hasOrderData != null && hasOrderData && revenueByMonth != null && !revenueByMonth.isEmpty()) { 
        %>
            const revenueByMonth = <%= new com.google.gson.Gson().toJson(revenueByMonth) %>;
            const monthLabels = revenueByMonth.map(item => 'Tháng ' + item.month + '/' + item.year);
            const revenueMonthData = revenueByMonth.map(item => item.revenue);
            const orderCountData = revenueByMonth.map(item => item.orderCount);
            
            new Chart(document.getElementById('revenueMonthChart'), {
                type: 'bar',
                data: {
                    labels: monthLabels,
                    datasets: [{
                        label: 'Doanh thu (VNĐ)',
                        data: revenueMonthData,
                        backgroundColor: 'rgba(75, 192, 192, 0.6)',
                        borderColor: 'rgba(75, 192, 192, 1)',
                        borderWidth: 1
                    }, {
                        label: 'Số đơn hàng',
                        data: orderCountData,
                        backgroundColor: 'rgba(255, 159, 64, 0.6)',
                        borderColor: 'rgba(255, 159, 64, 1)',
                        borderWidth: 1,
                        yAxisID: 'y1'
                    }]
                },
                options: {
                    responsive: true,
                    maintainAspectRatio: false,
                    scales: {
                        y: {
                            type: 'linear',
                            display: true,
                            position: 'left',
                            title: {
                                display: true,
                                text: 'Doanh thu (VNĐ)'
                            }
                        },
                        y1: {
                            type: 'linear',
                            display: true,
                            position: 'right',
                            title: {
                                display: true,
                                text: 'Số đơn hàng'
                            },
                            grid: {
                                drawOnChartArea: false,
                            },
                        }
                    }
                }
            });
        <% } %>

        // Biểu đồ doanh thu theo năm
        <% 
        List<Map<String, Object>> revenueByYear = (List<Map<String, Object>>) request.getAttribute("revenueByYear");
        if (hasOrderData != null && hasOrderData && revenueByYear != null && !revenueByYear.isEmpty()) { 
        %>
            const revenueByYear = <%= new com.google.gson.Gson().toJson(revenueByYear) %>;
            const yearLabels = revenueByYear.map(item => 'Năm ' + item.year);
            const revenueYearData = revenueByYear.map(item => item.revenue);
            
            new Chart(document.getElementById('revenueYearChart'), {
                type: 'line',
                data: {
                    labels: yearLabels,
                    datasets: [{
                        label: 'Doanh thu (VNĐ)',
                        data: revenueYearData,
                        borderColor: 'rgba(153, 102, 255, 1)',
                        backgroundColor: 'rgba(153, 102, 255, 0.2)',
                        fill: true,
                        tension: 0.3
                    }]
                },
                options: {
                    responsive: true,
                    maintainAspectRatio: false,
                    scales: {
                        y: {
                            beginAtZero: true
                        }
                    }
                }
            });
        <% } %>

        // Biểu đồ trạng thái đơn hàng
        <% 
        List<Map<String, Object>> ordersByStatus = (List<Map<String, Object>>) request.getAttribute("ordersByStatus");
        if (ordersByStatus != null && !ordersByStatus.isEmpty()) { 
        %>
            const ordersByStatus = <%= new com.google.gson.Gson().toJson(ordersByStatus) %>;
            const statusLabels = ordersByStatus.map(item => item.status);
            const statusCount = ordersByStatus.map(item => item.count);
            
            new Chart(document.getElementById('ordersStatusChart'), {
                type: 'doughnut',
                data: {
                    labels: statusLabels,
                    datasets: [{
                        data: statusCount,
                        backgroundColor: [
                            'rgba(255, 99, 132, 0.8)',
                            'rgba(54, 162, 235, 0.8)',
                            'rgba(255, 206, 86, 0.8)',
                            'rgba(75, 192, 192, 0.8)',
                            'rgba(153, 102, 255, 0.8)'
                        ]
                    }]
                },
                options: {
                    responsive: true,
                    maintainAspectRatio: false,
                    plugins: {
                        legend: {
                            position: 'bottom'
                        }
                    }
                }
            });
        <% } %>

        // Biểu đồ top sản phẩm
        <% 
        List<Map<String, Object>> topProducts = (List<Map<String, Object>>) request.getAttribute("topProducts");
        if (topProducts != null && !topProducts.isEmpty()) { 
        %>
            const topProducts = <%= new com.google.gson.Gson().toJson(topProducts) %>;
            const productLabels = topProducts.map(item => item.name);
            const productSold = topProducts.map(item => item.totalSold);
            
            new Chart(document.getElementById('topProductsChart'), {
                type: 'bar',
                data: {
                    labels: productLabels,
                    datasets: [{
                        label: 'Số lượng bán',
                        data: productSold,
                        backgroundColor: 'rgba(255, 159, 64, 0.8)',
                        borderColor: 'rgba(255, 159, 64, 1)',
                        borderWidth: 1
                    }]
                },
                options: {
                    responsive: true,
                    maintainAspectRatio: false,
                    indexAxis: 'y',
                    scales: {
                        x: {
                            beginAtZero: true
                        }
                    }
                }
            });
        <% } %>

        // Biểu đồ người dùng theo vai trò
        <% 
        List<Map<String, Object>> usersByRole = (List<Map<String, Object>>) request.getAttribute("usersByRole");
        if (usersByRole != null && !usersByRole.isEmpty()) { 
        %>
            const usersByRole = <%= new com.google.gson.Gson().toJson(usersByRole) %>;
            const roleLabels = usersByRole.map(item => item.role);
            const roleCount = usersByRole.map(item => item.count);
            
            new Chart(document.getElementById('usersRoleChart'), {
                type: 'pie',
                data: {
                    labels: roleLabels,
                    datasets: [{
                        data: roleCount,
                        backgroundColor: [
                            'rgba(255, 99, 132, 0.8)',
                            'rgba(54, 162, 235, 0.8)',
                            'rgba(255, 206, 86, 0.8)'
                        ]
                    }]
                },
                options: {
                    responsive: true,
                    maintainAspectRatio: false,
                    plugins: {
                        legend: {
                            position: 'bottom'
                        }
                    }
                }
            });
        <% } %>
    });

    // Hàm lọc báo cáo
    function filterReports() {
        var startDate = document.getElementById('startDate').value;
        var endDate = document.getElementById('endDate').value;
        
        if (startDate && endDate) {
            window.location.href = 'ReportServlet?startDate=' + startDate + '&endDate=' + endDate;
        } else {
            alert('Vui lòng chọn khoảng thời gian');
        }
    }
    <% } %>

    // Loading spinner trên nút submit
    $('form').on('submit', function(){
      var btn = $(this).find('button[type=submit]');
      btn.find('.spinner-border').removeClass('d-none');
    });
    
    // Product Search Functionality
    <% if ("product".equals(view)) { %>
    let allProducts = [];
    let filteredProducts = [];
    let searchTimeout;
    
    // Initialize search functionality
    document.addEventListener('DOMContentLoaded', function() {
        initializeProductSearch();
        loadAllProducts();
    });
    
    function initializeProductSearch() {
        const searchInput = document.getElementById('productSearchInput');
        const categoryFilter = document.getElementById('categoryFilter');
        const brandFilter = document.getElementById('brandFilter');
        const statusFilter = document.getElementById('statusFilter');
        const advancedToggle = document.getElementById('advancedSearchToggle');
        const advancedFilters = document.getElementById('advancedFilters');
        const clearFilters = document.getElementById('clearFilters');
        const clearSearch = document.getElementById('clearSearch');
        
        // Search input with debouncing
        if (searchInput) {
            searchInput.addEventListener('input', function() {
                clearTimeout(searchTimeout);
                searchTimeout = setTimeout(() => {
                    performProductSearch();
                }, 300);
            });
        }
        
        // Filter changes
        [categoryFilter, brandFilter, statusFilter].forEach(filter => {
            if (filter) {
                filter.addEventListener('change', performProductSearch);
            }
        });
        
        // Toggle advanced filters
        if (advancedToggle) {
            advancedToggle.addEventListener('click', function() {
                const isVisible = advancedFilters.style.display !== 'none';
                advancedFilters.style.display = isVisible ? 'none' : 'block';
                this.innerHTML = isVisible ? '<i class="bi bi-funnel"></i>' : '<i class="bi bi-funnel-fill"></i>';
            });
        }
        
        // Clear filters
        if (clearFilters) {
            clearFilters.addEventListener('click', function() {
                document.getElementById('minPrice').value = '';
                document.getElementById('maxPrice').value = '';
                document.getElementById('minStock').value = '';
                document.getElementById('maxStock').value = '';
                document.getElementById('sortBy').value = '';
                document.getElementById('originFilter').value = '';
                performProductSearch();
            });
        }
        
        // Clear search
        if (clearSearch) {
            clearSearch.addEventListener('click', clearAllProductSearch);
        }
        
        // Advanced filter inputs
        const advancedInputs = ['minPrice', 'maxPrice', 'minStock', 'maxStock', 'sortBy', 'originFilter'];
        advancedInputs.forEach(inputId => {
            const input = document.getElementById(inputId);
            if (input) {
                input.addEventListener('change', performProductSearch);
            }
        });
        
        // Keyboard shortcuts
        if (searchInput) {
            searchInput.addEventListener('keydown', function(e) {
                if (e.key === 'Escape') {
                    clearAllProductSearch();
                }
            });
        }
    }
    
    function loadAllProducts() {
        const productRows = document.querySelectorAll('.product-table tbody tr');
        allProducts = Array.from(productRows).map(row => {
            return {
                element: row,
                name: row.querySelector('td[data-label="Tên"]')?.textContent.toLowerCase() || '',
                price: parseFloat(row.querySelector('td[data-label="Giá"]')?.textContent.replace(/[^\d]/g, '') || '0'),
                stock: parseInt(row.querySelector('td[data-label="Tồn kho"] .stock-info')?.textContent.replace(/[^\d]/g, '') || '0'),
                category: row.querySelector('td[data-label="Danh mục"] .badge')?.textContent.toLowerCase() || '',
                brand: row.querySelector('td[data-label="Hãng"] .badge')?.textContent.toLowerCase() || '',
                status: row.querySelector('td[data-label="Trạng thái"] select')?.value || '',
                model: row.querySelector('td[data-label="Model"]')?.textContent.toLowerCase() || '',
                origin: extractOrigin(row.querySelector('td[data-label="Tên"]')?.textContent || ''),
                originalDisplay: row.style.display
            };
        });
        filteredProducts = [...allProducts];
    }
    
    function extractOrigin(productName) {
        const origins = ['Việt Nam', 'Trung Quốc', 'Hàn Quốc', 'Nhật Bản', 'Thái Lan', 'Malaysia'];
        for (const origin of origins) {
            if (productName.toLowerCase().includes(origin.toLowerCase())) {
                return origin;
            }
        }
        return '';
    }
    
    function performProductSearch() {
        const searchTerm = document.getElementById('productSearchInput')?.value.toLowerCase().trim() || '';
        const categoryFilter = document.getElementById('categoryFilter')?.value.toLowerCase() || '';
        const brandFilter = document.getElementById('brandFilter')?.value.toLowerCase() || '';
        const statusFilter = document.getElementById('statusFilter')?.value || '';
        const minPrice = parseFloat(document.getElementById('minPrice')?.value) || 0;
        const maxPrice = parseFloat(document.getElementById('maxPrice')?.value) || Infinity;
        const minStock = parseInt(document.getElementById('minStock')?.value) || 0;
        const maxStock = parseInt(document.getElementById('maxStock')?.value) || Infinity;
        const sortBy = document.getElementById('sortBy')?.value || '';
        const originFilter = document.getElementById('originFilter')?.value.toLowerCase() || '';
        
        // Filter products
        filteredProducts = allProducts.filter(product => {
            const matchesSearch = searchTerm === '' || 
                                product.name.includes(searchTerm) || 
                                product.model.includes(searchTerm);
            const matchesCategory = categoryFilter === '' || product.category.includes(categoryFilter);
            const matchesBrand = brandFilter === '' || product.brand.includes(brandFilter);
            const matchesStatus = statusFilter === '' || product.status === statusFilter;
            const matchesPrice = product.price >= minPrice && product.price <= maxPrice;
            const matchesStock = product.stock >= minStock && product.stock <= maxStock;
            const matchesOrigin = originFilter === '' || product.origin.toLowerCase() === originFilter;
            
            return matchesSearch && matchesCategory && matchesBrand && matchesStatus && 
                   matchesPrice && matchesStock && matchesOrigin;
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
            case 'stock-asc':
                products.sort((a, b) => a.stock - b.stock);
                break;
            case 'stock-desc':
                products.sort((a, b) => b.stock - a.stock);
                break;
            case 'created-desc':
                // Sort by creation date (newest first) - would need to extract date from DOM
                break;
            case 'created-asc':
                // Sort by creation date (oldest first) - would need to extract date from DOM
                break;
        }
    }
    
    function updateProductDisplay() {
        const searchResultsInfo = document.getElementById('searchResultsInfo');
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
                }, index * 30);
            });
            
            // Show search results info
            if (searchResultsInfo) {
                searchResultsInfo.style.display = 'block';
                if (resultsCount) {
                    resultsCount.textContent = filteredProducts.length;
                }
            }
        } else {
            // Show no results message
            showNoResultsMessage();
        }
    }
    
    function showNoResultsMessage() {
        const tableContainer = document.querySelector('.table-responsive');
        let noResultsMsg = document.getElementById('noResultsMessage');
        
        if (!noResultsMsg) {
            noResultsMsg = document.createElement('div');
            noResultsMsg.id = 'noResultsMessage';
            noResultsMsg.className = 'no-results';
            noResultsMsg.innerHTML = `
                <i class="bi bi-search"></i>
                <h4>Không tìm thấy sản phẩm</h4>
                <p>Không có sản phẩm nào phù hợp với tiêu chí tìm kiếm của bạn.</p>
                <button type="button" class="btn btn-primary" onclick="clearAllProductSearch()">
                    <i class="bi bi-arrow-left"></i> Xem tất cả sản phẩm
                </button>
            `;
            tableContainer.appendChild(noResultsMsg);
        }
        
        // Hide search results info
        const searchResultsInfo = document.getElementById('searchResultsInfo');
        if (searchResultsInfo) {
            searchResultsInfo.style.display = 'none';
        }
    }
    
    function clearAllProductSearch() {
        // Reset all inputs
        const inputs = ['productSearchInput', 'categoryFilter', 'brandFilter', 'statusFilter', 
                       'minPrice', 'maxPrice', 'minStock', 'maxStock', 'sortBy', 'originFilter'];
        
        inputs.forEach(inputId => {
            const input = document.getElementById(inputId);
            if (input) {
                input.value = '';
            }
        });
        
        // Hide advanced filters
        const advancedFilters = document.getElementById('advancedFilters');
        const advancedToggle = document.getElementById('advancedSearchToggle');
        if (advancedFilters) {
            advancedFilters.style.display = 'none';
        }
        if (advancedToggle) {
            advancedToggle.innerHTML = '<i class="bi bi-funnel"></i>';
        }
        
        // Reset display
        filteredProducts = [...allProducts];
        updateProductDisplay();
        
        // Hide search info
        const searchResultsInfo = document.getElementById('searchResultsInfo');
        if (searchResultsInfo) {
            searchResultsInfo.style.display = 'none';
        }
        
        // Remove no results message
        const noResultsMsg = document.getElementById('noResultsMessage');
        if (noResultsMsg) {
            noResultsMsg.remove();
        }
        
        // Show all products
        allProducts.forEach(product => {
            product.element.style.display = product.originalDisplay || '';
            product.element.classList.remove('hidden', 'visible');
        });
    }
    <% } %>
    </script>

    <!-- Modal xác nhận xóa -->
    <div class="modal fade" id="confirmDeleteModal" tabindex="-1">
      <div class="modal-dialog modal-dialog-centered">
        <div class="modal-content">
          <div class="modal-header"><h5 class="modal-title">Xác nhận xóa</h5></div>
          <div class="modal-body">Bạn có chắc chắn muốn xóa mục này?</div>
          <div class="modal-footer">
            <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Hủy</button>
            <button type="button" class="btn btn-danger" id="confirmDeleteBtn">Xóa</button>
          </div>
        </div>
      </div>
    </div>

    <!-- Tooltip cho nút Sửa/Xóa -->
    <script>
    $(function () {
      $('[data-bs-toggle="tooltip"]').tooltip();
    });
    </script>

    <script>
    // Hàm xóa ảnh: lấy đúng imageId từ data-image-id
    $(document).on('click', '.btn-delete-image', function() {
        var imageId = $(this).data('image-id');
        var productId = $(this).data('product-id');
        if (!imageId || !productId) {
            alert('Không tìm thấy ID ảnh hoặc sản phẩm để xóa!');
            return;
        }
        $.post('ProductImageServlet', {
            action: 'deleteImage',
            imageId: imageId,
            productId: productId
        }, function(res) {
            if (res.success) {
                alert('Xóa ảnh thành công!');
                loadCurrentImages(productId);
            } else {
                alert('Lỗi: ' + res.message);
            }
        });
    });
    </script>

  
</body>
</html>

