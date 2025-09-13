/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/JSP_Servlet/Servlet.java to edit this template
 */
package controller;

import dao.DBConnection;
import dao.ReportDAO;
import java.io.IOException;
import java.io.PrintWriter;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.util.ArrayList;
import java.util.List;
import java.util.Map;
import java.util.HashMap;
import dao.CategoryDAO;
import model.Category;

/**
 *
 * @author khanh
 */
@WebServlet(name = "ReportServlet", urlPatterns = {"/ReportServlet"})
public class ReportServlet extends HttpServlet {
     private ReportDAO reportDAO;
        public void init() throws ServletException {
        reportDAO = new ReportDAO();
        
    }
    /**
     * Processes requests for both HTTP <code>GET</code> and <code>POST</code>
     * methods.
     *
     * @param request servlet request
     * @param response servlet response
     * @throws ServletException if a servlet-specific error occurs
     * @throws IOException if an I/O error occurs
     */
    protected void processRequest(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.setContentType("text/html;charset=UTF-8");
        try (PrintWriter out = response.getWriter()) {
            /* TODO output your page here. You may use following sample code. */
            out.println("<!DOCTYPE html>");
            out.println("<html>");
            out.println("<head>");
            out.println("<title>Servlet ReportServlet</title>");
            out.println("</head>");
            out.println("<body>");
            out.println("<h1>Servlet ReportServlet at " + request.getContextPath() + "</h1>");
            out.println("</body>");
            out.println("</html>");
        }
    }

    // <editor-fold defaultstate="collapsed" desc="HttpServlet methods. Click on the + sign on the left to edit the code.">
    /**
     * Handles the HTTP <code>GET</code> method.
     *
     * @param request servlet request
     * @param response servlet response
     * @throws ServletException if a servlet-specific error occurs
     * @throws IOException if an I/O error occurs
     */
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
       // Lấy bộ lọc ngày từ request, nếu không có thì sử dụng giá trị mặc định
       
        String startDate = request.getParameter("startDate");
        String endDate = request.getParameter("endDate");
        String format = request.getParameter("format");
        
        if(startDate == null || startDate.isEmpty()){
            startDate = "2025-01-01";
        }
        if(endDate == null || endDate.isEmpty()){
            endDate = "2025-12-31";
        }

        // Gọi các phương thức của DAO để lấy dữ liệu
        Map<String, Object> dashboardSummary = reportDAO.getDashboardSummary(startDate, endDate);
        List<Map<String, Object>> revenueByMonth = reportDAO.getRevenueByMonth(startDate, endDate);
        List<Map<String, Object>> revenueByYear = reportDAO.getRevenueByYear(startDate, endDate);
        List<Map<String, Object>> ordersByStatus = reportDAO.getOrdersByStatus(startDate, endDate);
        List<Map<String, Object>> topProducts = reportDAO.getTopProducts(startDate, endDate);
        List<Map<String, Object>> usersByRole = reportDAO.getUsersByRole();
        List<Map<String, Object>> revenueByCategory = reportDAO.getRevenueByCategory(startDate, endDate);
        List<Map<String, Object>> revenueByBrand = reportDAO.getRevenueByBrand(startDate, endDate);
        Map<String, Object> chatStatistics = reportDAO.getChatStatistics(startDate, endDate);
        
        // Kiểm tra có dữ liệu đơn hàng không
        boolean hasOrderData = reportDAO.hasOrderData(startDate, endDate);
        
        // Debug thông tin
        System.out.println("Start Date: " + startDate);
        System.out.println("End Date: " + endDate);
        System.out.println("Has Order Data: " + hasOrderData);
        System.out.println("Dashboard Summary: " + dashboardSummary);
        System.out.println("Revenue By Month Size: " + revenueByMonth.size());
        System.out.println("Revenue By Year Size: " + revenueByYear.size());

        // Nếu yêu cầu JSON data
        if ("json".equals(format)) {
            response.setContentType("application/json");
            response.setCharacterEncoding("UTF-8");
            
            StringBuilder jsonBuilder = new StringBuilder();
            jsonBuilder.append("{");
            jsonBuilder.append("\"totalProducts\":").append(dashboardSummary.get("totalProducts")).append(",");
            jsonBuilder.append("\"totalStock\":").append(dashboardSummary.get("totalStock")).append(",");
            
            // Revenue by month
            jsonBuilder.append("\"revenueByMonth\":[");
            for (int i = 0; i < revenueByMonth.size(); i++) {
                Map<String, Object> item = revenueByMonth.get(i);
                jsonBuilder.append("{");
                jsonBuilder.append("\"month\":").append(item.get("month")).append(",");
                jsonBuilder.append("\"revenue\":").append(item.get("revenue"));
                jsonBuilder.append("}");
                if (i < revenueByMonth.size() - 1) jsonBuilder.append(",");
            }
            jsonBuilder.append("],");
            
            // Revenue by year
            jsonBuilder.append("\"revenueByYear\":[");
            for (int i = 0; i < revenueByYear.size(); i++) {
                Map<String, Object> item = revenueByYear.get(i);
                jsonBuilder.append("{");
                jsonBuilder.append("\"year\":").append(item.get("year")).append(",");
                jsonBuilder.append("\"revenue\":").append(item.get("revenue"));
                jsonBuilder.append("}");
                if (i < revenueByYear.size() - 1) jsonBuilder.append(",");
            }
            jsonBuilder.append("],");
            
            // Orders by status
            jsonBuilder.append("\"ordersByStatus\":[");
            for (int i = 0; i < ordersByStatus.size(); i++) {
                Map<String, Object> item = ordersByStatus.get(i);
                jsonBuilder.append("{");
                jsonBuilder.append("\"status\":\"").append(item.get("status")).append("\",");
                jsonBuilder.append("\"count\":").append(item.get("count"));
                jsonBuilder.append("}");
                if (i < ordersByStatus.size() - 1) jsonBuilder.append(",");
            }
            jsonBuilder.append("],");
            
            // Top products
            jsonBuilder.append("\"topProducts\":[");
            for (int i = 0; i < topProducts.size(); i++) {
                Map<String, Object> item = topProducts.get(i);
                jsonBuilder.append("{");
                jsonBuilder.append("\"name\":\"").append(item.get("name")).append("\",");
                jsonBuilder.append("\"totalSold\":").append(item.get("totalSold"));
                jsonBuilder.append("}");
                if (i < topProducts.size() - 1) jsonBuilder.append(",");
            }
            jsonBuilder.append("],");
            
            // Users by role
            jsonBuilder.append("\"usersByRole\":[");
            for (int i = 0; i < usersByRole.size(); i++) {
                Map<String, Object> item = usersByRole.get(i);
                jsonBuilder.append("{");
                jsonBuilder.append("\"role\":\"").append(item.get("role")).append("\",");
                jsonBuilder.append("\"count\":").append(item.get("count"));
                jsonBuilder.append("}");
                if (i < usersByRole.size() - 1) jsonBuilder.append(",");
            }
            jsonBuilder.append("]");
            
            jsonBuilder.append("}");
            
            try (PrintWriter out = response.getWriter()) {
                out.print(jsonBuilder.toString());
            }
            return;
        }

        // Đẩy dữ liệu vào request
        request.setAttribute("dashboardSummary", dashboardSummary);
        request.setAttribute("revenueByMonth", revenueByMonth);
        request.setAttribute("revenueByYear", revenueByYear);
        request.setAttribute("ordersByStatus", ordersByStatus);
        request.setAttribute("topProducts", topProducts);
        request.setAttribute("usersByRole", usersByRole);
        request.setAttribute("revenueByCategory", revenueByCategory);
        request.setAttribute("revenueByBrand", revenueByBrand);
        request.setAttribute("chatStatistics", chatStatistics);
        request.setAttribute("hasOrderData", hasOrderData);
        
        // Load categoryList cho tất cả các view để tránh lỗi JSP
        CategoryDAO categoryDAO = new CategoryDAO();
        List<Category> categoryList = categoryDAO.getAllCategories();
        request.setAttribute("categoryList", categoryList);
        
        // 4. Đặt view = "report" để layout JSP biết cần hiển thị khối báo cáo
        request.setAttribute("view", "report");
        // Chuyển tiếp sang trang JSP hiển thị báo cáo
        request.getRequestDispatcher("admin-layout.jsp").forward(request, response);
    }
    /**
     * Handles the HTTP <code>POST</code> method.
     *
     * @param request servlet request
     * @param response servlet response
     * @throws ServletException if a servlet-specific error occurs
     * @throws IOException if an I/O error occurs
     */
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
       // processRequest(request, response);
       // Thường ta gọi doGet để xử lý chung
        doGet(request, response);
    }

    /**
     * Returns a short description of the servlet.
     *
     * @return a String containing servlet description
     */
    @Override
    public String getServletInfo() {
        return "Short description";
    }// </editor-fold>

}
