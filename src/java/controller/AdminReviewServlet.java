package controller;

import dao.ReviewDAO;
import model.Review;
import model.User;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.io.PrintWriter;
import java.util.List;

@WebServlet("/admin-review")
public class AdminReviewServlet extends HttpServlet {
    private ReviewDAO reviewDAO;

    @Override
    public void init() throws ServletException {
        reviewDAO = new ReviewDAO();
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        HttpSession session = request.getSession();
        User user = (User) session.getAttribute("user");
        
        // Check if user is logged in and has admin/employee role
        if (user == null || (!"admin".equals(user.getRole()) && !"employee".equals(user.getRole()))) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN, "Access denied");
            return;
        }

        String action = request.getParameter("action");
        
        if ("getAllReviews".equals(action)) {
            getAllReviews(request, response);
        } else if ("getReviewById".equals(action)) {
            getReviewById(request, response);
        } else {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Invalid action");
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        HttpSession session = request.getSession();
        User user = (User) session.getAttribute("user");
        
        // Check if user is logged in and has admin/employee role
        if (user == null || (!"admin".equals(user.getRole()) && !"employee".equals(user.getRole()))) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN, "Access denied");
            return;
        }

        String action = request.getParameter("action");
        
        if ("delete".equals(action)) {
            deleteReview(request, response);
        } else {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Invalid action");
        }
    }

    private void getAllReviews(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        try {
            List<Review> reviews = reviewDAO.getAllReviews();
            
            response.setContentType("application/json");
            response.setCharacterEncoding("UTF-8");
            PrintWriter out = response.getWriter();
            
            out.print("{\"reviews\": [");
            boolean first = true;
            for (Review review : reviews) {
                if (!first) out.print(",");
                out.print("{");
                out.print("\"id\": " + review.getId() + ",");
                out.print("\"productId\": " + review.getProductId() + ",");
                out.print("\"productName\": \"" + escapeJson(review.getProductName()) + "\",");
                out.print("\"userId\": " + review.getUserId() + ",");
                out.print("\"userName\": \"" + escapeJson(review.getUserName()) + "\",");
                out.print("\"rating\": " + review.getRating() + ",");
                out.print("\"comment\": \"" + escapeJson(review.getComment()) + "\",");
                out.print("\"createdAt\": \"" + review.getCreatedAt() + "\",");
                out.print("\"updatedAt\": \"" + review.getUpdatedAt() + "\"");
                out.print("}");
                first = false;
            }
            out.print("]}");
        } catch (Exception e) {
            response.sendError(HttpServletResponse.SC_INTERNAL_SERVER_ERROR, "Error retrieving reviews");
        }
    }

    private void getReviewById(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        try {
            int reviewId = Integer.parseInt(request.getParameter("reviewId"));
            Review review = reviewDAO.getReviewById(reviewId);
            
            response.setContentType("application/json");
            response.setCharacterEncoding("UTF-8");
            PrintWriter out = response.getWriter();
            
            if (review != null) {
                out.print("{");
                out.print("\"id\": " + review.getId() + ",");
                out.print("\"productId\": " + review.getProductId() + ",");
                out.print("\"productName\": \"" + escapeJson(review.getProductName()) + "\",");
                out.print("\"userId\": " + review.getUserId() + ",");
                out.print("\"userName\": \"" + escapeJson(review.getUserName()) + "\",");
                out.print("\"rating\": " + review.getRating() + ",");
                out.print("\"comment\": \"" + escapeJson(review.getComment()) + "\",");
                out.print("\"createdAt\": \"" + review.getCreatedAt() + "\",");
                out.print("\"updatedAt\": \"" + review.getUpdatedAt() + "\"");
                out.print("}");
            } else {
                out.print("{\"error\": \"Review not found\"}");
            }
        } catch (NumberFormatException e) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Invalid review ID");
        } catch (Exception e) {
            response.sendError(HttpServletResponse.SC_INTERNAL_SERVER_ERROR, "Error retrieving review");
        }
    }

    private void deleteReview(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        try {
            int reviewId = Integer.parseInt(request.getParameter("reviewId"));
            
            // Verify review exists
            Review existingReview = reviewDAO.getReviewById(reviewId);
            if (existingReview == null) {
                response.sendError(HttpServletResponse.SC_NOT_FOUND, "Review not found");
                return;
            }

            boolean success = reviewDAO.deleteReview(reviewId);

            response.setContentType("application/json");
            response.setCharacterEncoding("UTF-8");
            PrintWriter out = response.getWriter();
            
            if (success) {
                out.print("{\"success\": true, \"message\": \"Review deleted successfully\"}");
            } else {
                out.print("{\"success\": false, \"message\": \"Failed to delete review\"}");
            }
        } catch (NumberFormatException e) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Invalid review ID");
        } catch (Exception e) {
            response.sendError(HttpServletResponse.SC_INTERNAL_SERVER_ERROR, "Error deleting review");
        }
    }

    private String escapeJson(String text) {
        if (text == null) return "";
        return text.replace("\\", "\\\\")
                  .replace("\"", "\\\"")
                  .replace("\n", "\\n")
                  .replace("\r", "\\r")
                  .replace("\t", "\\t");
    }
} 