package controller;

import java.io.IOException;
import java.util.List;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import dao.ProductImageDAO;
import model.ProductImage;
import com.google.gson.Gson;
import java.util.HashMap;
import java.util.Map;

@WebServlet(name = "ProductImageServlet", urlPatterns = {"/ProductImageServlet"})
public class ProductImageServlet extends HttpServlet {
    
    private ProductImageDAO imageDAO;
    
    @Override
    public void init() throws ServletException {
        imageDAO = new ProductImageDAO();
    }
    
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        try {
            String action = request.getParameter("action");
            System.out.println("ProductImageServlet - Action: " + action);
            
            if ("getImages".equals(action)) {
                handleGetImages(request, response);
            } else if ("getMainImage".equals(action)) {
                handleGetMainImage(request, response);
            } else {
                sendErrorResponse(response, "Action không hợp lệ: " + action);
            }
        } catch (Exception e) {
            System.err.println("ProductImageServlet Error: " + e.getMessage());
            e.printStackTrace();
            sendErrorResponse(response, "Lỗi server: " + e.getMessage());
        }
    }
    
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        try {
            String action = request.getParameter("action");
            System.out.println("ProductImageServlet POST - Action: " + action);
            
            if ("addImage".equals(action)) {
                addImage(request, response);
            } else if ("setMainImage".equals(action)) {
                setMainImage(request, response);
            } else if ("deleteImage".equals(action)) {
                deleteImage(request, response);
            } else if ("updateAltText".equals(action)) {
                updateAltText(request, response);
            } else {
                sendErrorResponse(response, "Action không hợp lệ: " + action);
            }
        } catch (Exception e) {
            System.err.println("ProductImageServlet POST Error: " + e.getMessage());
            e.printStackTrace();
            sendErrorResponse(response, "Lỗi server: " + e.getMessage());
        }
    }
    
    private void handleGetImages(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        String productIdStr = request.getParameter("productId");
        System.out.println("ProductImageServlet - productId: " + productIdStr);
        
        if (productIdStr == null || productIdStr.trim().isEmpty()) {
            sendErrorResponse(response, "productId không được để trống!");
            return;
        }
        
        try {
            int productId = Integer.parseInt(productIdStr.trim());
            System.out.println("ProductImageServlet - Parsed productId: " + productId);
            
            List<ProductImage> images = imageDAO.getImagesByProductId(productId);
            System.out.println("ProductImageServlet - Found " + images.size() + " images");
            
            Map<String, Object> result = new HashMap<>();
            result.put("success", true);
            result.put("images", images);
            
            sendJsonResponse(response, result);
        } catch (NumberFormatException e) {
            System.err.println("ProductImageServlet - NumberFormatException: " + e.getMessage());
            sendErrorResponse(response, "productId không hợp lệ!");
        } catch (Exception e) {
            System.err.println("ProductImageServlet - Database Error: " + e.getMessage());
            e.printStackTrace();
            sendErrorResponse(response, "Lỗi database: " + e.getMessage());
        }
    }
    
    private void handleGetMainImage(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        String productIdStr = request.getParameter("productId");
        System.out.println("ProductImageServlet - getMainImage productId: " + productIdStr);
        
        if (productIdStr == null || productIdStr.trim().isEmpty()) {
            sendErrorResponse(response, "productId không được để trống!");
            return;
        }
        
        try {
            int productId = Integer.parseInt(productIdStr.trim());
            ProductImage mainImage = imageDAO.getMainImage(productId);
            
            Map<String, Object> result = new HashMap<>();
            result.put("success", true);
            if (mainImage != null) {
                result.put("imageUrl", mainImage.getImageUrl());
                System.out.println("ProductImageServlet - Main image URL: " + mainImage.getImageUrl());
            } else {
                result.put("imageUrl", null);
                System.out.println("ProductImageServlet - No main image found");
            }
            
            sendJsonResponse(response, result);
        } catch (NumberFormatException e) {
            System.err.println("ProductImageServlet - NumberFormatException: " + e.getMessage());
            sendErrorResponse(response, "productId không hợp lệ!");
        } catch (Exception e) {
            System.err.println("ProductImageServlet - Database Error: " + e.getMessage());
            e.printStackTrace();
            sendErrorResponse(response, "Lỗi database: " + e.getMessage());
        }
    }
    
    private void addImage(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        try {
            String productIdStr = request.getParameter("productId");
            String imageUrl = request.getParameter("imageUrl");
            String altText = request.getParameter("altText");
            String isMainStr = request.getParameter("isMain");
            
            System.out.println("ProductImageServlet - addImage params: productId=" + productIdStr + 
                             ", imageUrl=" + imageUrl + ", altText=" + altText + ", isMain=" + isMainStr);
            
            if (productIdStr == null || productIdStr.trim().isEmpty()) {
                sendErrorResponse(response, "productId không được để trống!");
                return;
            }
            
            int productId = Integer.parseInt(productIdStr.trim());
            boolean isMain = "true".equals(isMainStr);
            
            // Validate URL
            if (imageUrl == null || imageUrl.trim().isEmpty()) {
                sendErrorResponse(response, "URL ảnh không được để trống!");
                return;
            }
            
            // Lưu thông tin vào database
            ProductImage image = new ProductImage();
            image.setProductId(productId);
            image.setImageUrl(imageUrl.trim());
            image.setAltText(altText);
            image.setMain(isMain);
            
            if (isMain) {
                // Nếu là ảnh chính, đặt tất cả ảnh khác thành không phải ảnh chính
                imageDAO.setMainImage(0, productId); // Tạm thời set 0 để reset
            }
            
            boolean success = imageDAO.addImage(image);
            System.out.println("ProductImageServlet - addImage result: " + success);
            
            Map<String, Object> result = new HashMap<>();
            result.put("success", success);
            result.put("message", success ? "Thêm ảnh thành công!" : "Lỗi thêm ảnh!");
            
            sendJsonResponse(response, result);
            
        } catch (NumberFormatException e) {
            System.err.println("ProductImageServlet - NumberFormatException: " + e.getMessage());
            sendErrorResponse(response, "productId không hợp lệ!");
        } catch (Exception e) {
            System.err.println("ProductImageServlet - addImage Error: " + e.getMessage());
            e.printStackTrace();
            sendErrorResponse(response, "Lỗi thêm ảnh: " + e.getMessage());
        }
    }
    
    private void setMainImage(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        try {
            String imageIdStr = request.getParameter("imageId");
            String productIdStr = request.getParameter("productId");
            
            System.out.println("ProductImageServlet - setMainImage params: imageId=" + imageIdStr + 
                             ", productId=" + productIdStr);
            
            if (imageIdStr == null || imageIdStr.trim().isEmpty()) {
                sendErrorResponse(response, "imageId không được để trống!");
                return;
            }
            
            if (productIdStr == null || productIdStr.trim().isEmpty()) {
                sendErrorResponse(response, "productId không được để trống!");
                return;
            }
            
            int imageId = Integer.parseInt(imageIdStr.trim());
            int productId = Integer.parseInt(productIdStr.trim());
            
            boolean success = imageDAO.setMainImage(imageId, productId);
            System.out.println("ProductImageServlet - setMainImage result: " + success);
            
            Map<String, Object> result = new HashMap<>();
            result.put("success", success);
            result.put("message", success ? "Đặt ảnh chính thành công!" : "Lỗi đặt ảnh chính!");
            
            sendJsonResponse(response, result);
            
        } catch (NumberFormatException e) {
            System.err.println("ProductImageServlet - NumberFormatException: " + e.getMessage());
            sendErrorResponse(response, "imageId hoặc productId không hợp lệ!");
        } catch (Exception e) {
            System.err.println("ProductImageServlet - setMainImage Error: " + e.getMessage());
            e.printStackTrace();
            sendErrorResponse(response, "Lỗi: " + e.getMessage());
        }
    }
    
    private void deleteImage(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        try {
            String imageIdStr = request.getParameter("imageId");
            System.out.println("ProductImageServlet - deleteImage imageId: " + imageIdStr);
            
            if (imageIdStr == null || imageIdStr.trim().isEmpty()) {
                sendErrorResponse(response, "imageId không được để trống!");
                return;
            }
            
            int imageId = Integer.parseInt(imageIdStr.trim());
            
            // Xóa record trong database (không cần xóa file vì dùng URL)
            boolean success = imageDAO.deleteImage(imageId);
            System.out.println("ProductImageServlet - deleteImage result: " + success);
            
            Map<String, Object> result = new HashMap<>();
            result.put("success", success);
            result.put("message", success ? "Xóa ảnh thành công!" : "Lỗi xóa ảnh!");
            
            sendJsonResponse(response, result);
            
        } catch (NumberFormatException e) {
            System.err.println("ProductImageServlet - NumberFormatException: " + e.getMessage());
            sendErrorResponse(response, "imageId không hợp lệ!");
        } catch (Exception e) {
            System.err.println("ProductImageServlet - deleteImage Error: " + e.getMessage());
            e.printStackTrace();
            sendErrorResponse(response, "Lỗi: " + e.getMessage());
        }
    }
    
    private void updateAltText(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        try {
            String imageIdStr = request.getParameter("imageId");
            String altText = request.getParameter("altText");
            
            System.out.println("ProductImageServlet - updateAltText params: imageId=" + imageIdStr + 
                             ", altText=" + altText);
            
            if (imageIdStr == null || imageIdStr.trim().isEmpty()) {
                sendErrorResponse(response, "imageId không được để trống!");
                return;
            }
            
            int imageId = Integer.parseInt(imageIdStr.trim());
            
            ProductImage image = imageDAO.getImageById(imageId);
            if (image != null) {
                image.setAltText(altText);
                boolean success = imageDAO.updateImage(image);
                System.out.println("ProductImageServlet - updateAltText result: " + success);
                
                Map<String, Object> result = new HashMap<>();
                result.put("success", success);
                result.put("message", success ? "Cập nhật mô tả thành công!" : "Lỗi cập nhật mô tả!");
                
                sendJsonResponse(response, result);
            } else {
                sendErrorResponse(response, "Không tìm thấy ảnh!");
            }
            
        } catch (NumberFormatException e) {
            System.err.println("ProductImageServlet - NumberFormatException: " + e.getMessage());
            sendErrorResponse(response, "imageId không hợp lệ!");
        } catch (Exception e) {
            System.err.println("ProductImageServlet - updateAltText Error: " + e.getMessage());
            e.printStackTrace();
            sendErrorResponse(response, "Lỗi: " + e.getMessage());
        }
    }
    
    // Helper methods
    private void sendJsonResponse(HttpServletResponse response, Map<String, Object> result) throws IOException {
        try {
            response.setContentType("application/json");
            response.setCharacterEncoding("UTF-8");
            response.setStatus(HttpServletResponse.SC_OK);
            String json = new Gson().toJson(result);
            System.out.println("ProductImageServlet - Sending JSON: " + json);
            response.getWriter().write(json);
        } catch (Exception e) {
            System.err.println("ProductImageServlet - JSON Error: " + e.getMessage());
            e.printStackTrace();
            response.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
            response.getWriter().write("{\"success\":false,\"message\":\"Lỗi tạo JSON response\"}");
        }
    }
    
    private void sendErrorResponse(HttpServletResponse response, String message) throws IOException {
        try {
            Map<String, Object> result = new HashMap<>();
            result.put("success", false);
            result.put("message", message);
            System.out.println("ProductImageServlet - Error: " + message);
            sendJsonResponse(response, result);
        } catch (Exception e) {
            System.err.println("ProductImageServlet - Error Response Error: " + e.getMessage());
            e.printStackTrace();
            response.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
            response.getWriter().write("{\"success\":false,\"message\":\"Lỗi server\"}");
        }
    }
} 