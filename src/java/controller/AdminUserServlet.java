package controller;

import dao.UserDAO;
import dao.CategoryDAO;
import jakarta.servlet.*;
import jakarta.servlet.annotation.*;
import jakarta.servlet.http.*;
import model.User;
import model.Category;

import java.io.IOException;
import java.util.List;

@WebServlet(name = "AdminUserServlet", urlPatterns = {"/AdminUserServlet"})
public class AdminUserServlet extends HttpServlet {

    private UserDAO userDAO;

    @Override
    public void init() throws ServletException {
        userDAO = new UserDAO();
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        List<User> userList = userDAO.getAllUsers();
        request.setAttribute("userList", userList);
        
        // Load categoryList cho tất cả các view để tránh lỗi JSP
        CategoryDAO categoryDAO = new CategoryDAO();
        List<Category> categoryList = categoryDAO.getAllCategories();
        request.setAttribute("categoryList", categoryList);
        
        request.setAttribute("view", "account"); // Cho layout admin hiển thị phần quản lý tài khoản
        request.getRequestDispatcher("admin-layout.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String action = request.getParameter("action");
        String currentView = request.getParameter("view");
        if (currentView == null || currentView.isEmpty()) currentView = "account";

        if (action == null) {
            doGet(request, response);
            return;
        }

        switch (action) {
            case "add":
                addUser(request, response);
                break;
            case "update":
                updateUser(request, response);
                break;
            case "delete":
                deleteUser(request, response);
                break;
            default:
                doGet(request, response);
        }
    }

    private void addUser(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String username = request.getParameter("username");
        String password = request.getParameter("password");
        String phone = request.getParameter("phone");
        String email = request.getParameter("email");
        String address = request.getParameter("address");
        String role = request.getParameter("role");

        if (username == null || username.isEmpty()) {
            request.setAttribute("errorMessage", "Tên đăng nhập không được để trống!");
            forwardUserList(request, response);
            return;
        }
        if (email == null || email.isEmpty()) {
            request.setAttribute("errorMessage", "Email không được để trống!");
            forwardUserList(request, response);
            return;
        }
        if (!role.equals("admin") && !role.equals("employee") && !role.equals("customer")) {
            request.setAttribute("errorMessage", "Vai trò không hợp lệ!");
            forwardUserList(request, response);
            return;
        }
        if (userDAO.existsUsername(username)) {
            request.setAttribute("errorMessage", "Tên người dùng đã tồn tại!");
            forwardUserList(request, response);
            return;
        }
        if (userDAO.existsEmail(email)) {
            request.setAttribute("errorMessage", "Email đã tồn tại!");
            forwardUserList(request, response);
            return;
        }

        User newUser = new User(0, username, password, email, phone, address, role);
        try {
            if (userDAO.addUser(newUser)) {
                request.setAttribute("successMessage", "Thêm tài khoản thành công!");
            } else {
                request.setAttribute("errorMessage", "Không thể thêm tài khoản. Tên đăng nhập đã tồn tại hoặc dữ liệu không hợp lệ.");
            }
        } catch (Exception e) {
            request.setAttribute("errorMessage", "Lỗi: " + e.getMessage());
        }
        forwardUserList(request, response);
    }

    private void updateUser(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String userIdStr = request.getParameter("userId");
        String username = request.getParameter("username");
        String password = request.getParameter("password");
        String phone = request.getParameter("phone");
        String email = request.getParameter("email");
        String address = request.getParameter("address");
        String role = request.getParameter("role");

        if (userIdStr == null || username == null || username.isEmpty()) {
            request.setAttribute("errorMessage", "Thiếu dữ liệu bắt buộc!");
            forwardUserList(request, response);
            return;
        }

        int userId;
        try {
            userId = Integer.parseInt(userIdStr);
        } catch (NumberFormatException e) {
            request.setAttribute("errorMessage", "ID không hợp lệ!");
            forwardUserList(request, response);
            return;
        }

        User existingUser = userDAO.findById(userId);
        if (existingUser == null) {
            request.setAttribute("errorMessage", "Không tìm thấy tài khoản!");
            forwardUserList(request, response);
            return;
        }

        if (username == null || username.isEmpty()) {
            request.setAttribute("errorMessage", "Tên đăng nhập không được để trống!");
            forwardUserList(request, response);
            return;
        }
        if (email == null || email.isEmpty()) {
            request.setAttribute("errorMessage", "Email không được để trống!");
            forwardUserList(request, response);
            return;
        }
        if (!role.equals("admin") && !role.equals("employee") && !role.equals("customer")) {
            request.setAttribute("errorMessage", "Vai trò không hợp lệ!");
            forwardUserList(request, response);
            return;
        }
        if (userDAO.existsEmail(email) && !userDAO.getUserById(userId).getEmail().equals(email)) {
            request.setAttribute("errorMessage", "Email đã tồn tại!");
            forwardUserList(request, response);
            return;
        }

        if (userDAO.existsUsernameExceptSelf(username, userId)) {
            request.setAttribute("errorMessage", "Tên đăng nhập đã tồn tại. Vui lòng chọn tên khác!");
            forwardUserList(request, response);
            return;
        }

        // Nếu không nhập mật khẩu mới, giữ nguyên mật khẩu cũ
        String newPassword = (password != null && !password.isEmpty()) ? password : existingUser.getPassword();

        User updatedUser = new User(userId, username, newPassword, email, phone, address, role);
        try {
            if (userDAO.updateUser(updatedUser)) {
                request.setAttribute("successMessage", "Cập nhật tài khoản thành công!");
            } else {
                request.setAttribute("errorMessage", "Không thể cập nhật tài khoản. Dữ liệu không hợp lệ.");
            }
        } catch (Exception e) {
            request.setAttribute("errorMessage", "Lỗi: " + e.getMessage());
        }
        forwardUserList(request, response);
    }

    private void deleteUser(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String userIdStr = request.getParameter("userId");
        if (userIdStr != null) {
            try {
                int userId = Integer.parseInt(userIdStr);
                if (userDAO.deleteUser(userId)) {
                    request.setAttribute("successMessage", "Xóa tài khoản thành công!");
                } else {
                    request.setAttribute("errorMessage", "Không thể xóa tài khoản. Tài khoản không tồn tại hoặc có ràng buộc dữ liệu.");
                }
            } catch (Exception e) {
                request.setAttribute("errorMessage", "Lỗi: " + e.getMessage());
            }
        } else {
            request.setAttribute("errorMessage", "ID tài khoản không hợp lệ!");
        }
        forwardUserList(request, response);
    }

    // Hàm forward danh sách tài khoản và categoryList về admin-layout.jsp với view account
    private void forwardUserList(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        List<User> userList = userDAO.getAllUsers();
        request.setAttribute("userList", userList);
        CategoryDAO categoryDAO = new CategoryDAO();
        List<Category> categoryList = categoryDAO.getAllCategories();
        request.setAttribute("categoryList", categoryList);
        request.setAttribute("view", "account");
        request.getRequestDispatcher("admin-layout.jsp").forward(request, response);
    }

    @Override
    public String getServletInfo() {
        return "Servlet quản lý tài khoản người dùng trong trang Admin";
    }
}
