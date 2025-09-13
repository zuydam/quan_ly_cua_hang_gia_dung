package controller;

import java.io.IOException;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

/**
 * AdminServlet - Servlet chính cho admin, chuyển hướng đến các servlet chuyên biệt
 * @author khanh
 */
@WebServlet(name = "AdminServlet", urlPatterns = {"/AdminServlet"})
public class AdminServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String action = request.getParameter("action");
        
        // Chuyển hướng đến các servlet chuyên biệt
        if ("category".equals(action)) {
            response.sendRedirect("CategoryServlet");
            return;
        }
        
        if ("brand".equals(action)) {
            response.sendRedirect("BrandServlet");
            return;
        }
        
        // Chuyển hướng đến AdminDashboardServlet cho các action khác
        response.sendRedirect("AdminDashboardServlet" + (action != null ? "?action=" + action : ""));
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String action = request.getParameter("action");
        
        // Chuyển hướng POST requests đến các servlet chuyên biệt
        if ("addCategory".equals(action) || "updateCategory".equals(action) || "deleteCategory".equals(action)) {
            response.sendRedirect("CategoryServlet");
            return;
        }
        
        if ("addBrand".equals(action) || "updateBrand".equals(action) || "deleteBrand".equals(action)) {
            response.sendRedirect("BrandServlet");
            return;
        }
        
        // Chuyển hướng đến AdminDashboardServlet cho các action khác
        response.sendRedirect("AdminDashboardServlet");
    }
} 