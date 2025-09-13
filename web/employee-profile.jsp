<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="dao.UserDAO, model.User" %>
<%@ page import="dao.OrderDAO, model.Order" %>
<%@ page import="java.util.List" %>
<%@ page import="java.text.NumberFormat, java.util.Locale, java.text.SimpleDateFormat" %>
<%
    // Xử lý form POST
    if ("POST".equals(request.getMethod())) {
        String action = request.getParameter("action");
        UserDAO userDAO = new UserDAO();
        
        if ("updateProfile".equals(action)) {
            try {
                Integer userId = (Integer) session.getAttribute("userId");
                User currentUser = userDAO.getUserById(userId);
                
                if (currentUser != null) {
                    String email = request.getParameter("email");
                    String fullName = request.getParameter("fullName");
                    String phone = request.getParameter("phone");
                    String address = request.getParameter("address");
                    String birthDateStr = request.getParameter("birthDate");
                    String gender = request.getParameter("gender");
                    
                    // Cập nhật thông tin
                    currentUser.setEmail(email);
                    currentUser.setFullName(fullName);
                    currentUser.setPhone(phone);
                    currentUser.setAddress(address);
                    currentUser.setGender(gender);
                    
                    if (birthDateStr != null && !birthDateStr.trim().isEmpty()) {
                        try {
                            SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd");
                            java.util.Date parsedDate = sdf.parse(birthDateStr);
                            currentUser.setBirthDate(new java.sql.Date(parsedDate.getTime()));
                        } catch (Exception e) {
                            // Giữ nguyên ngày sinh cũ nếu parse lỗi
                        }
                    }
                    
                    boolean success = userDAO.updateUser(currentUser);
                    if (success) {
                        response.sendRedirect("employee-profile.jsp?message=Thông tin đã được cập nhật thành công!");
                        return;
                    } else {
                        response.sendRedirect("employee-profile.jsp?error=Không thể cập nhật thông tin!");
                        return;
                    }
                }
            } catch (Exception e) {
                response.sendRedirect("employee-profile.jsp?error=Có lỗi xảy ra: " + e.getMessage());
                return;
            }
        } else if ("changePassword".equals(action)) {
            try {
                Integer userId = (Integer) session.getAttribute("userId");
                User currentUser = userDAO.getUserById(userId);
                
                if (currentUser != null) {
                    String currentPassword = request.getParameter("currentPassword");
                    String newPassword = request.getParameter("newPassword");
                    String confirmPassword = request.getParameter("confirmPassword");
                    
                    // Validate
                    if (!newPassword.equals(confirmPassword)) {
                        response.sendRedirect("employee-profile.jsp?error=Mật khẩu xác nhận không khớp!");
                        return;
                    }
                    
                    if (newPassword.length() < 8) {
                        response.sendRedirect("employee-profile.jsp?error=Mật khẩu phải có ít nhất 8 ký tự!");
                        return;
                    }
                    
                    if (!currentUser.getPassword().equals(currentPassword)) {
                        response.sendRedirect("employee-profile.jsp?error=Mật khẩu hiện tại không đúng!");
                        return;
                    }
                    
                    // Cập nhật mật khẩu
                    currentUser.setPassword(newPassword);
                    boolean success = userDAO.updateUser(currentUser);
                    
                    if (success) {
                        response.sendRedirect("employee-profile.jsp?message=Mật khẩu đã được thay đổi thành công!");
                        return;
                    } else {
                        response.sendRedirect("employee-profile.jsp?error=Không thể thay đổi mật khẩu!");
                        return;
                    }
                }
            } catch (Exception e) {
                response.sendRedirect("employee-profile.jsp?error=Có lỗi xảy ra: " + e.getMessage());
                return;
            }
        }
    }

    // Kiểm tra đăng nhập
    Integer userId = (Integer) session.getAttribute("userId");
    String role = (String) session.getAttribute("role");
    
    if (userId == null) {
        response.sendRedirect("login.jsp");
        return;
    }
    
    // Kiểm tra quyền nhân viên
    if (!"employee".equals(role) && !"admin".equals(role)) {
        response.sendRedirect("index.jsp");
        return;
    }
    
    UserDAO userDAO = new UserDAO();
    User currentUser = userDAO.getUserById(userId);
    
    if (currentUser == null) {
        response.sendRedirect("login.jsp");
        return;
    }
    
    // Lấy thông tin đơn hàng của nhân viên (nếu có)
    OrderDAO orderDAO = new OrderDAO();
    List<Order> userOrders = orderDAO.getOrdersByUserId(userId);
    
    // Định dạng tiền tệ
    Locale localeVN = new Locale("vi", "VN");
    NumberFormat currencyFormatter = NumberFormat.getCurrencyInstance(localeVN);
    SimpleDateFormat dateFormatter = new SimpleDateFormat("dd/MM/yyyy HH:mm");
    
    // Xử lý thông báo
    String message = request.getParameter("message");
    String error = request.getParameter("error");
%>

<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Thông tin tài khoản - DK Store</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.css" rel="stylesheet">
    <link href="css/chat-widget.css" rel="stylesheet">
    <style>
        .profile-header {
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: white;
            padding: 2rem 0;
            margin-bottom: 2rem;
        }
        
        .profile-avatar {
            width: 120px;
            height: 120px;
            border-radius: 50%;
            border: 4px solid white;
            object-fit: cover;
            background-color: #f8f9fa;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 3rem;
            color: #6c757d;
        }
        
        .stats-card {
            background: white;
            border-radius: 15px;
            padding: 1.5rem;
            box-shadow: 0 4px 6px rgba(0, 0, 0, 0.1);
            transition: transform 0.3s ease;
        }
        
        .stats-card:hover {
            transform: translateY(-5px);
        }
        
        .nav-pills .nav-link {
            border-radius: 10px;
            margin: 0.25rem;
            color: #6c757d;
        }
        
        .nav-pills .nav-link.active {
            background-color: #667eea;
            color: white;
        }
        
        .form-control:focus {
            border-color: #667eea;
            box-shadow: 0 0 0 0.2rem rgba(102, 126, 234, 0.25);
        }
        
        .btn-primary {
            background-color: #667eea;
            border-color: #667eea;
        }
        
        .btn-primary:hover {
            background-color: #5a6fd8;
            border-color: #5a6fd8;
        }
    </style>
</head>
<body>
    <!-- Header -->
    <div class="profile-header">
        <div class="container">
            <div class="row align-items-center">
                <div class="col-md-2 text-center">
                    <div class="profile-avatar mx-auto">
                        <i class="bi bi-person-fill"></i>
                    </div>
                </div>
                <div class="col-md-8">
                    <h2 class="mb-1"><%= currentUser.getUsername() %></h2>
                    <p class="mb-2">
                        <i class="bi bi-envelope me-2"></i><%= currentUser.getEmail() %>
                    </p>
                    <p class="mb-0">
                        <i class="bi bi-shield-check me-2"></i>
                        <span class="badge bg-success">
                            <%= "admin".equals(currentUser.getRole()) ? "Quản trị viên" : "Nhân viên" %>
                        </span>
                    </p>
                </div>
                <div class="col-md-2 text-end">
                    <a href="employee.jsp" class="btn btn-outline-light">
                        <i class="bi bi-arrow-left me-2"></i>Quay lại
                    </a>
                </div>
            </div>
        </div>
    </div>

    <div class="container">
        <!-- Alert Messages -->
        <% if (message != null && !message.isEmpty()) { %>
            <div class="alert alert-success alert-dismissible fade show" role="alert">
                <i class="bi bi-check-circle me-2"></i>
                <%= message %>
                <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
            </div>
        <% } %>
        
        <% if (error != null && !error.isEmpty()) { %>
            <div class="alert alert-danger alert-dismissible fade show" role="alert">
                <i class="bi bi-exclamation-triangle me-2"></i>
                <%= error %>
                <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
            </div>
        <% } %>

        <!-- Stats Cards -->
        <div class="row mb-4">
            <div class="col-md-4">
                <div class="stats-card text-center">
                    <i class="bi bi-box-seam text-primary fs-1 mb-3"></i>
                    <h4 class="mb-1"><%= userOrders != null ? userOrders.size() : 0 %></h4>
                    <p class="text-muted mb-0">Đơn hàng đã xử lý</p>
                </div>
            </div>
            <div class="col-md-4">
                <div class="stats-card text-center">
                    <i class="bi bi-person-check text-success fs-1 mb-3"></i>
                    <h4 class="mb-1">
                        <%= "admin".equals(currentUser.getRole()) ? "Quản trị viên" : "Nhân viên" %>
                    </h4>
                    <p class="text-muted mb-0">Vai trò</p>
                </div>
            </div>
            <div class="col-md-4">
                <div class="stats-card text-center">
                    <i class="bi bi-shield-check text-info fs-1 mb-3"></i>
                    <h4 class="mb-1">Hoạt động</h4>
                    <p class="text-muted mb-0">Trạng thái tài khoản</p>
                </div>
            </div>
        </div>

        <!-- Navigation Tabs -->
        <div class="row">
            <div class="col-12">
                <ul class="nav nav-pills mb-4" id="profileTabs" role="tablist">
                    <li class="nav-item" role="presentation">
                        <button class="nav-link active" id="profile-tab" data-bs-toggle="pill" data-bs-target="#profile" type="button" role="tab">
                            <i class="bi bi-person me-2"></i>Thông tin cá nhân
                        </button>
                    </li>
                    <li class="nav-item" role="presentation">
                        <button class="nav-link" id="security-tab" data-bs-toggle="pill" data-bs-target="#security" type="button" role="tab">
                            <i class="bi bi-shield-lock me-2"></i>Bảo mật
                        </button>
                    </li>
                    <li class="nav-item" role="presentation">
                        <button class="nav-link" id="orders-tab" data-bs-toggle="pill" data-bs-target="#orders" type="button" role="tab">
                            <i class="bi bi-box-seam me-2"></i>Lịch sử xử lý
                        </button>
                    </li>
                </ul>
            </div>
        </div>

        <!-- Tab Content -->
        <div class="tab-content" id="profileTabContent">
            <!-- Thông tin cá nhân -->
            <div class="tab-pane fade show active" id="profile" role="tabpanel">
                <div class="row">
                    <div class="col-lg-8">
                        <div class="card border-0 shadow-sm">
                            <div class="card-header bg-white py-3">
                                <h5 class="mb-0">Thông tin cá nhân</h5>
                            </div>
                            <div class="card-body">
                                <form id="profileForm" method="post" action="employee-profile.jsp">
                                    <input type="hidden" name="action" value="updateProfile">
                                    <div class="row">
                                        <div class="col-md-6 mb-3">
                                            <label class="form-label">Tên đăng nhập</label>
                                            <input type="text" class="form-control" value="<%= currentUser.getUsername() %>" readonly>
                                        </div>
                                        <div class="col-md-6 mb-3">
                                            <label class="form-label">Email</label>
                                            <input type="email" name="email" class="form-control" value="<%= currentUser.getEmail() %>" required>
                                        </div>
                                    </div>
                                    <div class="row">
                                        <div class="col-md-6 mb-3">
                                            <label class="form-label">Họ và tên</label>
                                            <input type="text" name="fullName" class="form-control" value="<%= currentUser.getFullName() != null ? currentUser.getFullName() : "" %>">
                                        </div>
                                        <div class="col-md-6 mb-3">
                                            <label class="form-label">Số điện thoại</label>
                                            <input type="tel" name="phone" class="form-control" value="<%= currentUser.getPhone() != null ? currentUser.getPhone() : "" %>">
                                        </div>
                                    </div>
                                    <div class="mb-3">
                                        <label class="form-label">Địa chỉ</label>
                                        <textarea name="address" class="form-control" rows="3"><%= currentUser.getAddress() != null ? currentUser.getAddress() : "" %></textarea>
                                    </div>
                                    <div class="row">
                                        <div class="col-md-6 mb-3">
                                            <label class="form-label">Ngày sinh</label>
                                            <input type="date" name="birthDate" class="form-control" value="<%= currentUser.getBirthDate() != null ? new java.text.SimpleDateFormat("yyyy-MM-dd").format(currentUser.getBirthDate()) : "" %>">
                                        </div>
                                        <div class="col-md-6 mb-3">
                                            <label class="form-label">Giới tính</label>
                                            <select name="gender" class="form-select">
                                                <option value="">Chọn giới tính</option>
                                                <option value="male" <%= "male".equals(currentUser.getGender()) ? "selected" : "" %>>Nam</option>
                                                <option value="female" <%= "female".equals(currentUser.getGender()) ? "selected" : "" %>>Nữ</option>
                                                <option value="other" <%= "other".equals(currentUser.getGender()) ? "selected" : "" %>>Khác</option>
                                            </select>
                                        </div>
                                    </div>
                                    <button type="submit" class="btn btn-primary">
                                        <i class="bi bi-check-circle me-2"></i>Cập nhật thông tin
                                    </button>
                                </form>
                            </div>
                        </div>
                    </div>
                    <div class="col-lg-4">
                        <div class="card border-0 shadow-sm">
                            <div class="card-header bg-white py-3">
                                <h5 class="mb-0">Thông tin tài khoản</h5>
                            </div>
                            <div class="card-body">
                                <div class="mb-3">
                                    <label class="form-label text-muted">Vai trò</label>
                                    <p class="mb-0">
                                        <span class="badge bg-primary">
                                            <%= "admin".equals(currentUser.getRole()) ? "Quản trị viên" : "Nhân viên" %>
                                        </span>
                                    </p>
                                </div>
                                <div class="mb-3">
                                    <label class="form-label text-muted">Trạng thái</label>
                                    <p class="mb-0">
                                        <span class="badge bg-success">Hoạt động</span>
                                    </p>
                                </div>
                                <div class="mb-3">
                                    <label class="form-label text-muted">ID người dùng</label>
                                    <p class="mb-0">
                                        #<%= currentUser.getUserId() %>
                                    </p>
                                </div>
                                <div class="mb-3">
                                    <label class="form-label text-muted">Tên đăng nhập</label>
                                    <p class="mb-0">
                                        <%= currentUser.getUsername() %>
                                    </p>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
            </div>

            <!-- Bảo mật -->
            <div class="tab-pane fade" id="security" role="tabpanel">
                <div class="row">
                    <div class="col-lg-8">
                        <div class="card border-0 shadow-sm">
                            <div class="card-header bg-white py-3">
                                <h5 class="mb-0">Đổi mật khẩu</h5>
                            </div>
                            <div class="card-body">
                                <form id="passwordForm" method="post" action="employee-profile.jsp">
                                    <input type="hidden" name="action" value="changePassword">
                                    <div class="mb-3">
                                        <label class="form-label">Mật khẩu hiện tại</label>
                                        <input type="password" name="currentPassword" class="form-control" required>
                                    </div>
                                    <div class="mb-3">
                                        <label class="form-label">Mật khẩu mới</label>
                                        <input type="password" name="newPassword" class="form-control" required>
                                    </div>
                                    <div class="mb-3">
                                        <label class="form-label">Xác nhận mật khẩu mới</label>
                                        <input type="password" name="confirmPassword" class="form-control" required>
                                    </div>
                                    <button type="submit" class="btn btn-primary">
                                        <i class="bi bi-shield-lock me-2"></i>Đổi mật khẩu
                                    </button>
                                </form>
                            </div>
                        </div>
                    </div>
                    <div class="col-lg-4">
                        <div class="card border-0 shadow-sm">
                            <div class="card-header bg-white py-3">
                                <h5 class="mb-0">Bảo mật tài khoản</h5>
                            </div>
                            <div class="card-body">
                                <div class="alert alert-info">
                                    <i class="bi bi-info-circle me-2"></i>
                                    <strong>Lưu ý:</strong> Mật khẩu phải có ít nhất 8 ký tự, bao gồm chữ hoa, chữ thường và số.
                                </div>
                                <div class="alert alert-warning">
                                    <i class="bi bi-exclamation-triangle me-2"></i>
                                    <strong>Cảnh báo:</strong> Không chia sẻ mật khẩu với người khác.
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
            </div>

            <!-- Lịch sử xử lý -->
            <div class="tab-pane fade" id="orders" role="tabpanel">
                <div class="card border-0 shadow-sm">
                    <div class="card-header bg-white py-3">
                        <h5 class="mb-0">Lịch sử xử lý đơn hàng</h5>
                    </div>
                    <div class="card-body">
                        <% if (userOrders != null && !userOrders.isEmpty()) { %>
                            <div class="table-responsive">
                                <table class="table table-hover">
                                    <thead class="table-light">
                                        <tr>
                                            <th>Mã đơn</th>
                                            <th>Khách hàng</th>
                                            <th>Tổng tiền</th>
                                            <th>Ngày đặt</th>
                                            <th>Trạng thái</th>
                                        </tr>
                                    </thead>
                                    <tbody>
                                        <% for (Order order : userOrders) { %>
                                            <tr>
                                                <td><strong>#<%= order.getId() %></strong></td>
                                                <td>User #<%= order.getUserId() %></td>
                                                <td class="fw-bold text-danger"><%= currencyFormatter.format(order.getTotalPrice()) %></td>
                                                <td><%= dateFormatter.format(order.getOrderDate()) %></td>
                                                <td>
                                                    <% String statusClass = "bg-secondary";
                                                       if ("Delivered".equalsIgnoreCase(order.getStatus()) || "Đã giao".equalsIgnoreCase(order.getStatus())) statusClass = "bg-success";
                                                       else if ("Shipped".equalsIgnoreCase(order.getStatus()) || "Đang giao".equalsIgnoreCase(order.getStatus())) statusClass = "bg-primary";
                                                       else if ("Pending".equalsIgnoreCase(order.getStatus()) || "Đang xử lý".equalsIgnoreCase(order.getStatus())) statusClass = "bg-warning";
                                                       else if ("Cancelled".equalsIgnoreCase(order.getStatus()) || "Đã hủy".equalsIgnoreCase(order.getStatus())) statusClass = "bg-danger"; %>
                                                    <span class="badge <%= statusClass %>"><%= order.getStatus() %></span>
                                                </td>
                                            </tr>
                                        <% } %>
                                    </tbody>
                                </table>
                            </div>
                        <% } else { %>
                            <div class="text-center py-5">
                                <i class="bi bi-inbox fs-1 text-muted mb-3"></i>
                                <h5 class="text-muted">Chưa có đơn hàng nào</h5>
                                <p class="text-muted">Bạn chưa xử lý đơn hàng nào trong hệ thống.</p>
                            </div>
                        <% } %>
                    </div>
                </div>
            </div>
        </div>
    </div>

    <!-- Chat Widget -->
    <%
        Object userIdObj = session.getAttribute("userId");
        String userIdStr = (userIdObj != null) ? userIdObj.toString() : "";
        Object usernameObj = session.getAttribute("username");
        String usernameStr = (usernameObj != null) ? usernameObj.toString() : "";
    %>
    <jsp:include page="/WEB-INF/chat-widget.jsp">
        <jsp:param name="userId" value="<%= userIdStr %>" />
        <jsp:param name="username" value="<%= usernameStr %>" />
    </jsp:include>
    <script src="javascript/ai-widget.js"></script>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
    <script>
        // Form validation
        document.getElementById('passwordForm').addEventListener('submit', function(e) {
            const newPassword = document.querySelector('input[name="newPassword"]').value;
            const confirmPassword = document.querySelector('input[name="confirmPassword"]').value;
            
            if (newPassword !== confirmPassword) {
                e.preventDefault();
                alert('Mật khẩu xác nhận không khớp!');
                return;
            }
            
            if (newPassword.length < 8) {
                e.preventDefault();
                alert('Mật khẩu phải có ít nhất 8 ký tự!');
                return;
            }
        });
    </script>
</body>
</html> 