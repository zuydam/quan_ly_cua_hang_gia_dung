/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/JSP_Servlet/Servlet.java to edit this template
 */
package controller;

import dao.NewsDAO;
import java.io.IOException;
import java.io.PrintWriter;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

/**
 *
 * @author khanh
 */
@WebServlet(name = "AdminNewsServlet", urlPatterns = {"/AdminNewsServlet"})
public class AdminNewsServlet extends HttpServlet {
     private NewsDAO dao = new NewsDAO();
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
            out.println("<title>Servlet AdminNewsServlet</title>");
            out.println("</head>");
            out.println("<body>");
            out.println("<h1>Servlet AdminNewsServlet at " + request.getContextPath() + "</h1>");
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
        processRequest(request, response);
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
        request.setCharacterEncoding("UTF-8");
        String action = request.getParameter("action");
        String message = null;
        boolean success = false;
        try {
            HttpSession session = request.getSession(false);
            String author = (session != null) ? (String) session.getAttribute("username") : null;
            if (author == null || author.trim().isEmpty()) {
                throw new Exception("Không xác định được người dùng đăng nhập!");
            }
            if ("add".equals(action)) {
                String title = request.getParameter("title");
                String content = request.getParameter("content");
                String image = request.getParameter("imagePath");
                String status = request.getParameter("status");
                String scheduledAtStr = request.getParameter("scheduledAt");
                if (title == null || content == null || status == null) {
                    throw new Exception("Thiếu thông tin bắt buộc!");
                }
                success=dao.addNews(title, content, image, author, scheduledAtStr, status);
//                success = dao.addNews(title, content, image, author, scheduledAtStr, status);
                message = success ? "Thêm tin tức thành công!" : "Thêm tin tức thất bại!";
            } else if ("update".equals(action)) {
                String idStr = request.getParameter("id");
                if (idStr == null) throw new Exception("Thiếu ID tin tức!");
                int id;
                try { id = Integer.parseInt(idStr); } catch (NumberFormatException ex) { throw new Exception("ID không hợp lệ!"); }
                String title = request.getParameter("title");
                String content = request.getParameter("content");
                String image = request.getParameter("imagePath");
                String status = request.getParameter("status");
                String scheduledAtStr = request.getParameter("scheduledAt");
                if (title == null || content == null || status == null) {
                    throw new Exception("Thiếu thông tin bắt buộc!");
                }
                success = dao.updateNews(id, title, content, image, author, scheduledAtStr, status);
                message = success ? "Cập nhật tin tức thành công!" : "Cập nhật tin tức thất bại!";
            } else if ("delete".equals(action)) {
                String idStr = request.getParameter("id");
                if (idStr == null) throw new Exception("Thiếu ID tin tức!");
                int id;
                try { id = Integer.parseInt(idStr); } catch (NumberFormatException ex) { throw new Exception("ID không hợp lệ!"); }
                success = dao.deleteNews(id);
                message = success ? "Xóa tin tức thành công!" : "Xóa tin tức thất bại!";
            } else {
                throw new Exception("Hành động không hợp lệ!");
            }
        } catch (Exception e) {
            message = "Lỗi: " + e.getMessage();
        }
        // Sau thao tác, forward về admin-layout.jsp với view news và thông báo
        request.setAttribute("view", "news");
        request.setAttribute(success ? "successMessage" : "errorMessage", message);
        request.getRequestDispatcher("employee.jsp#news").forward(request, response);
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
