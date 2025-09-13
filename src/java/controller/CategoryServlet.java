package controller;

import java.io.IOException;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.util.List;
import dao.CategoryDAO;
import model.Category;

/**
 * Servlet quản lý danh mục sản phẩm
 */
@WebServlet(name = "CategoryServlet", urlPatterns = {"/CategoryServlet"})
public class CategoryServlet extends HttpServlet {

    private CategoryDAO categoryDAO;

    @Override
    public void init() throws ServletException {
        categoryDAO = new CategoryDAO();
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String action = request.getParameter("action");
        
        // Load categoryList cho tất cả các view
        List<Category> categoryList = categoryDAO.getAllCategories();
        request.setAttribute("categoryList", categoryList);
        
        if ("list".equals(action) || action == null) {
            request.setAttribute("view", "category");
            request.getRequestDispatcher("admin-layout.jsp").forward(request, response);
            return;
        }
        
        // Mặc định chuyển về trang danh mục
        request.setAttribute("view", "category");
        request.getRequestDispatcher("admin-layout.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String action = request.getParameter("action");
        String currentView = request.getParameter("view");
        if (currentView == null || currentView.isEmpty()) currentView = "category";
        
        try {
            switch (action) {
                case "addCategory":
                    handleAddCategory(request, response);
                    break;
                case "updateCategory":
                    handleUpdateCategory(request, response);
                    break;
                case "deleteCategory":
                    handleDeleteCategory(request, response);
                    break;
                case "toggleStatus":
                    handleToggleStatus(request, response);
                    break;
                default:
                    response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Action không hợp lệ");
            }
        } catch (Exception e) {
            request.setAttribute("errorMessage", "Lỗi: " + e.getMessage());
            request.setAttribute("view", currentView);
            request.setAttribute("categoryList", categoryDAO.getAllCategories());
            request.getRequestDispatcher("admin-layout.jsp").forward(request, response);
        }
    }

    private void handleAddCategory(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String name = request.getParameter("name");
        String currentView = request.getParameter("view");
        if (currentView == null || currentView.isEmpty()) currentView = "category";
        
        if (name != null && !name.trim().isEmpty()) {
            if (categoryDAO.addCategory(name.trim())) {
                request.setAttribute("successMessage", "add");
            } else {
                request.setAttribute("errorMessage", "Không thể thêm danh mục. Có thể tên danh mục đã tồn tại.");
            }
        } else {
            request.setAttribute("errorMessage", "Tên danh mục không được để trống.");
        }
        
        request.setAttribute("view", currentView);
        request.setAttribute("categoryList", categoryDAO.getAllCategories());
        request.getRequestDispatcher("admin-layout.jsp").forward(request, response);
    }

    private void handleUpdateCategory(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String idStr = request.getParameter("id");
        String name = request.getParameter("name");
        String currentView = request.getParameter("view");
        if (currentView == null || currentView.isEmpty()) currentView = "category";
        
        if (idStr != null && name != null && !name.trim().isEmpty()) {
            try {
                int id = Integer.parseInt(idStr);
                if (categoryDAO.updateCategory(id, name.trim())) {
                    request.setAttribute("successMessage", "update");
                } else {
                    request.setAttribute("errorMessage", "Không thể cập nhật danh mục.");
                }
            } catch (NumberFormatException e) {
                request.setAttribute("errorMessage", "ID danh mục không hợp lệ.");
            }
        } else {
            request.setAttribute("errorMessage", "Thông tin không hợp lệ.");
        }
        
        request.setAttribute("view", currentView);
        request.setAttribute("categoryList", categoryDAO.getAllCategories());
        request.getRequestDispatcher("admin-layout.jsp").forward(request, response);
    }

    private void handleDeleteCategory(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String idStr = request.getParameter("id");
        String currentView = request.getParameter("view");
        if (currentView == null || currentView.isEmpty()) currentView = "category";
        
        if (idStr != null) {
            try {
                int id = Integer.parseInt(idStr);
                if (categoryDAO.toggleCategoryStatus(id)) {
                    request.setAttribute("successMessage", "toggle");
                } else {
                    request.setAttribute("errorMessage", "Không thể thay đổi trạng thái danh mục.");
                }
            } catch (NumberFormatException e) {
                request.setAttribute("errorMessage", "ID danh mục không hợp lệ.");
            }
        } else {
            request.setAttribute("errorMessage", "ID danh mục không được cung cấp.");
        }
        
        request.setAttribute("view", currentView);
        request.setAttribute("categoryList", categoryDAO.getAllCategories());
        request.getRequestDispatcher("admin-layout.jsp").forward(request, response);
    }
    
    private void handleToggleStatus(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String idStr = request.getParameter("id");
        String currentView = request.getParameter("view");
        if (currentView == null || currentView.isEmpty()) currentView = "category";
        
        if (idStr != null) {
            try {
                int id = Integer.parseInt(idStr);
                if (categoryDAO.toggleCategoryStatus(id)) {
                    request.setAttribute("successMessage", "toggle");
                } else {
                    request.setAttribute("errorMessage", "Không thể thay đổi trạng thái danh mục.");
                }
            } catch (NumberFormatException e) {
                request.setAttribute("errorMessage", "ID danh mục không hợp lệ.");
            }
        } else {
            request.setAttribute("errorMessage", "ID danh mục không được cung cấp.");
        }
        
        request.setAttribute("view", currentView);
        request.setAttribute("categoryList", categoryDAO.getAllCategories());
        request.getRequestDispatcher("admin-layout.jsp").forward(request, response);
    }
} 