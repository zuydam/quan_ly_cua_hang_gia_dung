/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/JSP_Servlet/Servlet.java to edit this template
 */
package controller;

import dao.FavoriteDAO;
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
@WebServlet(name = "FavoriteServlet", urlPatterns = {"/FavoriteServlet"})
public class FavoriteServlet extends HttpServlet {
    private FavoriteDAO dao = new FavoriteDAO();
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
            out.println("<title>Servlet FavoriteServlet</title>");
            out.println("</head>");
            out.println("<body>");
            out.println("<h1>Servlet FavoriteServlet at " + request.getContextPath() + "</h1>");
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
        HttpSession session = request.getSession(false);
        Integer userId = (session != null) ? (Integer) session.getAttribute("userId") : null;
        String action = request.getParameter("action");
        String idParam = request.getParameter("id");
        boolean isAjax = "XMLHttpRequest".equals(request.getHeader("X-Requested-With"));
        if (userId == null || idParam == null || !idParam.matches("\\d+")) {
            response.sendRedirect("login.jsp");
            return;
        }
        int productId = Integer.parseInt(idParam);
        Integer sizeId = null;
        String sizeIdParam = request.getParameter("sizeId");
        if (sizeIdParam != null && !sizeIdParam.isEmpty()) {
            sizeId = Integer.parseInt(sizeIdParam);
        }
        String message = null;
        try {
            if ("remove".equals(action)) {
                boolean success = dao.removeFromFavorite(userId, productId);
                message = success ? "Đã xóa sản phẩm khỏi danh sách yêu thích." : "Không thể xóa sản phẩm khỏi danh sách yêu thích.";
                response.sendRedirect("favorite.jsp?message=" + java.net.URLEncoder.encode(message, "UTF-8"));
            } else if ("add".equals(action)) {
                boolean existed = dao.isFavorite(userId, productId);
                boolean success = false;
                if (!existed) {
                    success = dao.addToFavorite(userId, productId);
                }
                message = existed ? "Sản phẩm đã có trong danh sách yêu thích." :
                        (success ? "Đã thêm sản phẩm vào danh sách yêu thích." : "Thêm sản phẩm vào yêu thích thất bại.");
                if (isAjax) {
                    response.setContentType("application/json;charset=UTF-8");
                    response.getWriter().write("{\"status\":" + (!existed && success) + ",\"message\":\"" + message + "\"}");
                    return;
                }
                response.sendRedirect("product-detail.jsp?id=" + productId + "&message=" + java.net.URLEncoder.encode(message, "UTF-8"));
                return;
            } else {
                response.sendRedirect("index.jsp");
            }
        } catch (Exception e) {
            message = "Có lỗi xảy ra, vui lòng thử lại sau.";
            if (isAjax) {
                response.setContentType("application/json;charset=UTF-8");
                response.getWriter().write("{\"status\":false,\"message\":\"" + message + "\"}");
                return;
            }
            response.sendRedirect("favorite.jsp?errorMessage=" + java.net.URLEncoder.encode(message, "UTF-8"));
        }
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
        HttpSession session = request.getSession(false);
        Integer userId = (session != null) ? (Integer) session.getAttribute("userId") : null;
        String action = request.getParameter("action");
        String productIdParam = request.getParameter("productId");
        String message = null;
        
        if (userId == null) {
            response.setContentType("application/json;charset=UTF-8");
            response.getWriter().write("{\"success\":false,\"message\":\"Vui lòng đăng nhập để thực hiện chức năng này\"}");
            return;
        }
        
        try {
            if ("add".equals(action) && productIdParam != null && productIdParam.matches("\\d+")) {
                int productId = Integer.parseInt(productIdParam);
                boolean existed = dao.isFavorite(userId, productId);
                boolean success = false;
                
                if (!existed) {
                    success = dao.addToFavorite(userId, productId);
                }
                
                message = existed ? "Sản phẩm đã có trong danh sách yêu thích." :
                        (success ? "Đã thêm sản phẩm vào danh sách yêu thích." : "Thêm sản phẩm vào yêu thích thất bại.");
                
                response.setContentType("application/json;charset=UTF-8");
                response.getWriter().write("{\"success\":" + (!existed && success) + ",\"message\":\"" + message + "\"}");
                
            } else if ("remove".equals(action) && productIdParam != null && productIdParam.matches("\\d+")) {
                int productId = Integer.parseInt(productIdParam);
                boolean success = dao.removeFromFavorite(userId, productId);
                message = success ? "Sản phẩm đã được xóa khỏi danh sách yêu thích" : "Không thể xóa sản phẩm khỏi danh sách yêu thích";
                response.sendRedirect("user-profile.jsp?message=" + java.net.URLEncoder.encode(message, "UTF-8"));
            } else {
                response.setContentType("application/json;charset=UTF-8");
                response.getWriter().write("{\"success\":false,\"message\":\"Tham số không hợp lệ\"}");
            }
        } catch (Exception e) {
            message = "Có lỗi xảy ra, vui lòng thử lại sau.";
            response.setContentType("application/json;charset=UTF-8");
            response.getWriter().write("{\"success\":false,\"message\":\"" + message + "\"}");
        }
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
