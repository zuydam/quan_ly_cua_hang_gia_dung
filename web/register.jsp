<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <title>Đăng Ký - DK Store</title>
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <!-- Bootstrap 5 -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css" rel="stylesheet">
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
        .register-box {
            max-width: 480px;
            margin: 0 auto;
            padding: 32px 28px 28px 28px;
            background: rgba(255,255,255,0.88);
            border-radius: 22px;
            box-shadow: 0 8px 32px rgba(37,99,235,0.14), 0 1.5px 6px rgba(0,0,0,0.10);
            backdrop-filter: blur(10px);
            -webkit-backdrop-filter: blur(10px);
        }
        .shop-title {
            display: block;
            text-align: center;
            font-size: 2.1rem;
            font-weight: 700;
            margin-bottom: 8px;
            background: linear-gradient(135deg, #2563eb, #f59e0b);
            -webkit-background-clip: text;
            -webkit-text-fill-color: transparent;
            background-clip: text;
        }
        h2 {
            text-align: center;
            color: #2563eb;
            font-weight: 700;
            margin-bottom: 22px;
        }
        .form-label {
            font-weight: 500;
            color: #2563eb;
        }
        .input-group {
            position: relative;
        }
        .input-group .form-control {
            padding-left: 2.5rem;
        }
        .input-group-text {
            position: absolute;
            left: 0.75rem;
            top: 50%;
            transform: translateY(-50%);
            background: transparent;
            border: none;
            color: #2563eb;
            font-size: 1.2rem;
            z-index: 2;
        }
        .form-control {
            border-radius: 12px;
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
        .btn-success {
            background: linear-gradient(135deg, #2563eb, #f59e0b);
            border: none;
            font-weight: 600;
            border-radius: 12px;
            transition: background 0.2s;
        }
        .btn-success:hover {
            background: #2563eb;
        }
        .btn-outline-secondary {
            border-radius: 12px;
            font-weight: 600;
        }
        .alert {
            border-radius: 10px;
        }
        .password-row {
            display: flex;
            gap: 12px;
        }
        .password-row > div {
            flex: 1 1 0;
        }
        .position-relative .btn-eye {
            position: absolute;
            right: 0.75rem;
            top: 50%;
            transform: translateY(-50%);
            z-index: 2;
            background: none;
            border: none;
            padding: 0;
            color: #6b7280;
        }
        .form-error {
            color: #ef4444;
            font-size: 0.97rem;
            margin-bottom: 8px;
            margin-top: -4px;
            min-height: 20px;
        }
        @media (max-width: 600px) {
            .register-box {
                margin: 32px 8px;
                padding: 20px 8px;
            }
            .password-row {
                flex-direction: column;
                gap: 0;
            }
        }
    </style>
</head>
<body>
<div class="container d-flex flex-column align-items-center justify-content-center" style="min-height:100vh;">
    <div class="w-100" style="max-width: 430px;">
        <div class="register-box p-4 bg-white rounded-4 shadow-sm border-0">
            <span class="shop-title">DKShop</span>
            <h2 class="mb-3">Đăng ký tài khoản</h2>
            <% String errorMessage = (String) request.getAttribute("errorMessage"); %>
            <% if(errorMessage != null) { %>
                <div class="alert alert-danger text-center py-2 mb-3"><%= errorMessage %></div>
            <% } %>
            <form action="RegisterServlet" method="post" autocomplete="off" onsubmit="return validatePasswords()">
                <div class="mb-3 input-group">
                    <span class="input-group-text"><i class="bi bi-person"></i></span>
                    <input type="text" name="username" id="username" class="form-control form-control-lg" placeholder="Nhập tên đăng nhập" required>
                </div>
                <div class="mb-3 password-row">
                    <div class="position-relative">
                        <label class="form-label" for="password">Mật khẩu</label>
                        <input type="password" name="password" id="password" class="form-control form-control-lg pe-5" placeholder="Nhập mật khẩu" required>
                        <button type="button" tabindex="-1" class="btn-eye" onclick="togglePassword('password','togglePasswordIcon')">
                            <i id="togglePasswordIcon" class="bi bi-eye-slash fs-5"></i>
                        </button>
                    </div>
                    <div class="position-relative">
                        <label class="form-label" for="confirmPassword">Xác nhận</label>
                        <input type="password" name="confirmPassword" id="confirmPassword" class="form-control form-control-lg pe-5" placeholder="Nhập lại mật khẩu" required>
                        <button type="button" tabindex="-1" class="btn-eye" onclick="togglePassword('confirmPassword','toggleConfirmIcon')">
                            <i id="toggleConfirmIcon" class="bi bi-eye-slash fs-5"></i>
                        </button>
                    </div>
                </div>
                <div id="passwordError" class="form-error"></div>
                <div class="mb-3 input-group">
                    <span class="input-group-text"><i class="bi bi-telephone"></i></span>
                    <input type="text" name="phone" id="phone" class="form-control form-control-lg" placeholder="Nhập số điện thoại">
                </div>
                <div class="mb-3 input-group">
                    <span class="input-group-text"><i class="bi bi-envelope"></i></span>
                    <input type="email" name="email" id="email" class="form-control form-control-lg" placeholder="Nhập email">
                </div>
                <div class="mb-3 input-group">
                    <span class="input-group-text"><i class="bi bi-geo-alt"></i></span>
                    <input type="text" name="address" id="address" class="form-control form-control-lg" placeholder="Nhập địa chỉ">
                </div>
                <div class="d-grid gap-2 mt-2">
                    <button type="submit" class="btn btn-success btn-lg">Đăng ký</button>
                    <a href="login.jsp" class="btn btn-outline-secondary btn-lg">← Quay lại Đăng nhập</a>
                </div>
            </form>
        </div>
    </div>
</div>
<script>
  function togglePassword(inputId, iconId) {
    const pwd = document.getElementById(inputId);
    const icon = document.getElementById(iconId);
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
  function validatePasswords() {
    const pwd = document.getElementById('password').value;
    const confirm = document.getElementById('confirmPassword').value;
    const errorDiv = document.getElementById('passwordError');
    if (pwd !== confirm) {
      errorDiv.textContent = 'Mật khẩu xác nhận không khớp!';
      document.getElementById('confirmPassword').focus();
      return false;
    } else {
      errorDiv.textContent = '';
    }
    return true;
  }
</script>

</body>
</html>
