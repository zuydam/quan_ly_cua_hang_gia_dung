/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/JSP_Servlet/Servlet.java to edit this template
 */
package controller;

import dao.ProductDAO;
import dao.ProductImageDAO;
import java.io.IOException;
import java.io.PrintWriter;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import model.Product;
import model.ProductImage;

/**
 *
 * @author khanh
 */
@WebServlet(name = "ImageServlet", urlPatterns = {"/ImageServlet"})
public class ImageServlet extends HttpServlet {
     private static final long serialVersionUID = 1L;
    private ProductDAO productDAO = new ProductDAO();
    private ProductImageDAO productImageDAO = new ProductImageDAO();
    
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
            out.println("<title>Servlet ImageServlet</title>");
            out.println("</head>");
            out.println("<body>");
            out.println("<h1>Servlet ImageServlet at " + request.getContextPath() + "</h1>");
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
        String imgIdParam = request.getParameter("imgId");
        String idParam = request.getParameter("id");
        ProductImage image = null;

        if (imgIdParam != null && imgIdParam.matches("\\d+")) {
            int imgId = Integer.parseInt(imgIdParam);
            image = productImageDAO.getImageById(imgId);
        } else if (idParam != null && idParam.matches("\\d+")) {
            int productId = Integer.parseInt(idParam);
            image = productImageDAO.getMainImage(productId);
        }

        if (image != null && image.getImageUrl() != null) {
            String imageUrl = image.getImageUrl();
            // Kiểm tra nếu là URL external
            if (imageUrl.startsWith("http://") || imageUrl.startsWith("https://")) {
                response.sendRedirect(imageUrl);
            } else {
                String realPath = getServletContext().getRealPath("") + java.io.File.separator + imageUrl;
                java.io.File imageFile = new java.io.File(realPath);
                if (imageFile.exists()) {
                    String contentType = "image/jpeg";
                    if (imageUrl.toLowerCase().endsWith(".png")) {
                        contentType = "image/png";
                    } else if (imageUrl.toLowerCase().endsWith(".gif")) {
                        contentType = "image/gif";
                    } else if (imageUrl.toLowerCase().endsWith(".webp")) {
                        contentType = "image/webp";
                    }
                    response.setContentType(contentType);
                    response.setContentLength((int) imageFile.length());
                    try (java.io.FileInputStream fis = new java.io.FileInputStream(imageFile);
                         java.io.OutputStream out = response.getOutputStream()) {
                        byte[] buffer = new byte[4096];
                        int bytesRead;
                        while ((bytesRead = fis.read(buffer)) != -1) {
                            out.write(buffer, 0, bytesRead);
                        }
                    }
                } else {
                    serveDefaultImage(response);
                }
            }
        } else {
            serveDefaultImage(response);
        }
    }

    /**
     * Serves the default image when no product image is found
     */
    private void serveDefaultImage(HttpServletResponse response) throws IOException {
        String defaultImagePath = getServletContext().getRealPath("") + java.io.File.separator + "Anh" + java.io.File.separator + "no-image.png";
        java.io.File defaultImage = new java.io.File(defaultImagePath);
        if (defaultImage.exists()) {
            response.setContentType("image/png");
            try (java.io.FileInputStream fis = new java.io.FileInputStream(defaultImage);
                 java.io.OutputStream out = response.getOutputStream()) {
                byte[] buffer = new byte[4096];
                int bytesRead;
                while ((bytesRead = fis.read(buffer)) != -1) {
                    out.write(buffer, 0, bytesRead);
                }
            }
        } else {
            response.sendError(HttpServletResponse.SC_NOT_FOUND, "Không tìm thấy ảnh sản phẩm.");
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
        processRequest(request, response);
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
