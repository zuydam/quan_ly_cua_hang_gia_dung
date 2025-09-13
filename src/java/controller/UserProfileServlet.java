package controller;

import dao.UserDAO;
import model.User;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.sql.Date;
import java.text.SimpleDateFormat;

@WebServlet(name = "UserProfileServlet", urlPatterns = {"/UserProfileServlet"})
public class UserProfileServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        // Redirect to profile page
        response.sendRedirect("user-profile.jsp");
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        response.setContentType("text/html;charset=UTF-8");

        HttpSession session = request.getSession();
        Integer userId = (Integer) session.getAttribute("userId");
        String role = (String) session.getAttribute("role");

        // Kiểm tra đăng nhập và quyền
        if (userId == null) {
            response.sendRedirect("login.jsp");
            return;
        }

        if (!"employee".equals(role) && !"admin".equals(role)) {
            response.sendRedirect("index.jsp");
            return;
        }

        String action = request.getParameter("action");
        UserDAO userDAO = new UserDAO();

        try {
            switch (action) {
                case "updateProfile":
                    updateProfile(request, response, userId, userDAO, session);
                    break;
                case "changePassword":
                    changePassword(request, response, userId, userDAO);
                    break;
                default:
                    response.sendRedirect("user-profile.jsp");
                    break;
            }
        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect("user-profile.jsp?error=true");
        }
    }

    private void updateProfile(HttpServletRequest request, HttpServletResponse response, 
                             Integer userId, UserDAO userDAO, HttpSession session) throws IOException {
        try {
            // Lấy thông tin user hiện tại
            User currentUser = userDAO.getUserById(userId);
            if (currentUser == null) {
                response.sendRedirect("user-profile.jsp?error=true");
                return;
            }

            // Cập nhật thông tin từ form
            String email = request.getParameter("email");
            String fullName = request.getParameter("fullName");
            String phone = request.getParameter("phone");
            String address = request.getParameter("address");
            String birthDateStr = request.getParameter("birthDate");
            String gender = request.getParameter("gender");

            // Validate email
            if (email != null && !email.trim().isEmpty()) {
                // Kiểm tra email đã tồn tại chưa (trừ user hiện tại)
                User existingUser = userDAO.getUserByEmail(email);
                if (existingUser != null && existingUser.getUserId() != userId) {
                    response.sendRedirect("user-profile.jsp?error=email_exists");
                    return;
                }
                currentUser.setEmail(email);
            }

            // Cập nhật các trường khác
            currentUser.setFullName(fullName != null ? fullName.trim() : null);
            currentUser.setPhone(phone != null ? phone.trim() : null);
            currentUser.setAddress(address != null ? address.trim() : null);
            currentUser.setGender(gender != null && !gender.trim().isEmpty() ? gender : null);

            // Xử lý ngày sinh
            if (birthDateStr != null && !birthDateStr.trim().isEmpty()) {
                try {
                    SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd");
                    java.util.Date parsedDate = sdf.parse(birthDateStr);
                    currentUser.setBirthDate(new Date(parsedDate.getTime()));
                } catch (Exception e) {
                    // Nếu parse lỗi, giữ nguyên ngày sinh cũ
                }
            }

            // Lưu vào database
            boolean success = userDAO.updateUser(currentUser);
            
            if (success) {
                // Cập nhật session
                session.setAttribute("username", currentUser.getUsername());
                session.setAttribute("email", currentUser.getEmail());
                
                response.sendRedirect("user-profile.jsp?success=true");
            } else {
                response.sendRedirect("user-profile.jsp?error=update_failed");
            }

        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect("user-profile.jsp?error=true");
        }
    }

    private void changePassword(HttpServletRequest request, HttpServletResponse response, 
                              Integer userId, UserDAO userDAO) throws IOException {
        try {
            String currentPassword = request.getParameter("currentPassword");
            String newPassword = request.getParameter("newPassword");
            String confirmPassword = request.getParameter("confirmPassword");

            // Validate input
            if (currentPassword == null || newPassword == null || confirmPassword == null ||
                currentPassword.trim().isEmpty() || newPassword.trim().isEmpty() || confirmPassword.trim().isEmpty()) {
                response.sendRedirect("user-profile.jsp?error=missing_fields");
                return;
            }

            // Kiểm tra mật khẩu mới có khớp không
            if (!newPassword.equals(confirmPassword)) {
                response.sendRedirect("user-profile.jsp?error=password_mismatch");
                return;
            }

            // Kiểm tra độ dài mật khẩu
            if (newPassword.length() < 8) {
                response.sendRedirect("user-profile.jsp?error=password_too_short");
                return;
            }

            // Lấy thông tin user
            User currentUser = userDAO.getUserById(userId);
            if (currentUser == null) {
                response.sendRedirect("user-profile.jsp?error=user_not_found");
                return;
            }

            // Kiểm tra mật khẩu hiện tại
            if (!currentUser.getPassword().equals(currentPassword)) {
                response.sendRedirect("user-profile.jsp?error=wrong_current_password");
                return;
            }

            // Cập nhật mật khẩu mới
            currentUser.setPassword(newPassword);
            boolean success = userDAO.updateUser(currentUser);

            if (success) {
                response.sendRedirect("user-profile.jsp?password=changed");
            } else {
                response.sendRedirect("user-profile.jsp?error=password_update_failed");
            }

        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect("user-profile.jsp?error=true");
        }
    }
} 