package controller;

import java.io.IOException;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.util.List;
import dao.CategoryDAO;
import dao.BrandDAO;
import model.Category;
import model.Brand;

/**
 * Servlet quản lý dashboard chính của admin
 */
@WebServlet(name = "AdminDashboardServlet", urlPatterns = {"/AdminDashboardServlet"})
public class AdminDashboardServlet extends HttpServlet {

    private CategoryDAO categoryDAO;
    private BrandDAO brandDAO;

    @Override
    public void init() throws ServletException {
        categoryDAO = new CategoryDAO();
        brandDAO = new BrandDAO();
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String action = request.getParameter("action");
        
        // Load categoryList và sizeList cho tất cả các view
        loadCommonData(request);
        
        if (action == null) {
            action = "home";
        }

        switch(action) {
            case "home":
                request.setAttribute("view", "home");
                break;
            case "report":
                // Lấy dữ liệu báo cáo, setAttribute
                request.setAttribute("view", "report");
                break;
            case "account":
                // Chuyển hướng đến AdminUserServlet
                response.sendRedirect("AdminUserServlet");
                return;
            case "product":
                // Chuyển hướng đến ProductServlet
                response.sendRedirect("ProductServlet?action=product");
                return;
            case "category":
                // Chuyển hướng đến CategoryServlet
                response.sendRedirect("CategoryServlet");
                return;
            default:
                request.setAttribute("view", "home");
        }

        // Forward sang layout
        request.getRequestDispatcher("admin-layout.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        // Chuyển hướng POST requests đến doGet
        doGet(request, response);
    }

    /**
     * Load dữ liệu chung cho tất cả các view
     */
    private void loadCommonData(HttpServletRequest request) {
        try {
            // Load categoryList
            List<Category> categoryList = categoryDAO.getAllCategories();
            request.setAttribute("categoryList", categoryList);
            
            // Load brandList
            List<Brand> brandList = brandDAO.getAllBrands();
            request.setAttribute("brandList", brandList);
        } catch (Exception e) {
            System.err.println("Error loading common data: " + e.getMessage());
            e.printStackTrace();
        }
    }
} 