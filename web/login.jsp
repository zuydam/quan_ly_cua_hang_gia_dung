<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%-- Hãy chắc chắn file này được lưu với encoding UTF-8 (không phải ANSI hay UTF-8 BOM) để hiển thị tiếng Việt đúng! --%>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <title>Đăng Nhập - DK Store</title>
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <!-- Bootstrap CSS -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css" rel="stylesheet">
    <link href="css/style.css" rel="stylesheet">
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@300;400;500;600;700&display=swap" rel="stylesheet">
    <style>
        body {
            font-family: 'Poppins', -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, sans-serif;
            background: linear-gradient(120deg, #2563eb, #f59e0b, #a78bfa, #38bdf8, #2563eb);
            background-size: 300% 300%;
            animation: gradientBG 18s ease-in-out infinite;
            color: var(--text-dark, #1f2937);
            min-height: 100vh;
            background-attachment: fixed;
            position: relative;
            overflow-x: hidden;
        }
        @keyframes gradientBG {
            0% {background-position:0% 50%}
            50% {background-position:100% 50%}
            100% {background-position:0% 50%}
        }
        .navbar {
            background: rgba(255,255,255,0.95);
            border-bottom: 1px solid #e5e7eb;
            box-shadow: 0 2px 8px rgba(0,0,0,0.03);
        }
        .navbar-brand {
            font-weight: 800;
            font-size: 1.5rem;
            background: linear-gradient(135deg, #2563eb, #f59e0b);
            -webkit-background-clip: text;
            -webkit-text-fill-color: transparent;
            background-clip: text;
        }
        .login-box {
            max-width: 400px;
            margin: 0 auto;
            padding: 32px 28px 28px 28px;
            background: rgba(255,255,255,0.85);
            border-radius: 20px;
            box-shadow: 0 8px 32px rgba(37,99,235,0.12), 0 1.5px 6px rgba(0,0,0,0.08);
            backdrop-filter: blur(8px);
            -webkit-backdrop-filter: blur(8px);
        }
        .login-box h2 {
            text-align: center;
            margin-bottom: 28px;
            color: #2563eb;
            font-weight: 700;
        }
        .form-label {
            font-weight: 500;
            color: #2563eb;
        }
        .form-control {
            border-radius: 10px;
            border: 1.5px solid #e5e7eb;
            font-size: 1rem;
            padding: 10px 14px;
            margin-bottom: 8px;
            transition: border 0.2s;
        }
        .form-control:focus {
            border-color: #2563eb;
            box-shadow: 0 0 0 2px #2563eb22;
        }
        .btn-primary {
            background: linear-gradient(135deg, #2563eb, #f59e0b);
            border: none;
            font-weight: 600;
            border-radius: 10px;
            transition: background 0.2s;
        }
        .btn-primary:hover {
            background: #2563eb;
        }
        .btn-outline-secondary {
            border-radius: 10px;
            font-weight: 600;
        }
        .alert {
            border-radius: 10px;
        }
        @media (max-width: 600px) {
            .login-box {
                margin: 32px 8px;
                padding: 20px 8px;
            }
        }
    </style>
</head>
<body>
<div class="container d-flex flex-column align-items-center justify-content-center" style="min-height:100vh;">
    <div class="w-100" style="max-width: 400px;">
        <div class="login-box p-4 bg-white rounded-4 shadow-sm border-0">
            <div class="text-center mb-2">
                <span class="fw-bold fs-3" style="background: linear-gradient(135deg, #2563eb, #f59e0b); -webkit-background-clip: text; -webkit-text-fill-color: transparent; background-clip: text;">DKShop</span>
            </div>
            <h2 class="text-center mb-3 fw-bold" style="color:#2563eb;">Đăng nhập tài khoản</h2>
        <% String errorMessage = (String) request.getAttribute("errorMessage"); %>
        <% if (errorMessage != null) { %>
                <div class="alert alert-danger text-center py-2 mb-3"><%= errorMessage %></div>
        <% } %>
            <form action="LoginServlet" method="post" autocomplete="off">
            <div class="mb-3">
                    <label class="form-label" for="username">Tên đăng nhập</label>
                    <input type="text" name="username" id="username" class="form-control form-control-lg" placeholder="Nhập username" required autofocus>
                </div>
                <div class="mb-2">
                    <label class="form-label" for="password">Mật khẩu</label>
                    <div class="position-relative">
                        <input type="password" name="password" id="password" class="form-control form-control-lg pe-5" placeholder="Nhập mật khẩu" required>
                        <button type="button" tabindex="-1" class="btn btn-link p-0 border-0 position-absolute end-0 top-50 translate-middle-y me-3" style="height: 2rem;" onclick="togglePassword()">
                            <i id="togglePasswordIcon" class="bi bi-eye-slash fs-5 text-secondary"></i>
                        </button>
                    </div>
            </div>
                <div class="mb-3 text-end">
                    <a href="#" class="link-secondary small text-decoration-none">Quên mật khẩu?</a>
            </div>
                <div class="d-grid gap-2 mt-2">
                    <button type="submit" class="btn btn-primary btn-lg">Đăng nhập</button>
                    <a href="register.jsp" class="btn btn-outline-secondary btn-lg">Tạo tài khoản mới</a>
            </div>
        </form>
        </div>
    </div>
</div>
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
<script>
  window.contextPath = '<%= request.getContextPath() %>';
  function togglePassword() {
    const pwd = document.getElementById('password');
    const icon = document.getElementById('togglePasswordIcon');
    if (pwd.type === 'password') {
      pwd.type = 'text';
      icon.classList.remove('bi-eye-slash');
      icon.classList.add('bi-eye');
    } else {
      pwd.type = 'password';
      icon.classList.remove('bi-eye');
      icon.classList.add('bi-eye-slash');
    }
  }
</script>

</body>
</html>
