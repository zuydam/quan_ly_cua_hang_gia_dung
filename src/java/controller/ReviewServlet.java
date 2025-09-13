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
import java.sql.Timestamp;

@WebServlet("/review")
public class ReviewServlet extends HttpServlet {
    private ReviewDAO reviewDAO;

    @Override
    public void init() throws ServletException {
        reviewDAO = new ReviewDAO();
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        String action = request.getParameter("action");
        
        if ("getProductReviews".equals(action)) {
            getProductReviews(request, response);
        } else if ("getUserReview".equals(action)) {
            getUserReview(request, response);
        } else {
            sendJsonError(response, "Invalid action");
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        String action = request.getParameter("action");
        
        if ("add".equals(action)) {
            addReview(request, response);
        } else if ("update".equals(action)) {
            updateReview(request, response);
        } else if ("delete".equals(action)) {
            deleteReview(request, response);
        } else {
            sendJsonError(response, "Invalid action");
        }
    }

    private void getProductReviews(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        try {
            int productId = Integer.parseInt(request.getParameter("productId"));
            java.util.List<Review> reviews = reviewDAO.getReviewsByProductId(productId);
            
            request.setAttribute("reviews", reviews);
            request.getRequestDispatcher("/product-detail.jsp").forward(request, response);
        } catch (NumberFormatException e) {
            sendJsonError(response, "Invalid product ID");
        }
    }

    private void getUserReview(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        HttpSession session = request.getSession();
        User user = (User) session.getAttribute("currentUser");
        
        if (user == null) {
            sendJsonError(response, "User not logged in");
            return;
        }

        try {
            int productId = Integer.parseInt(request.getParameter("productId"));
            Review userReview = reviewDAO.getUserReviewForProduct(user.getId(), productId);
            
            response.setContentType("application/json");
            response.setCharacterEncoding("UTF-8");
            PrintWriter out = response.getWriter();
            
            if (userReview != null) {
                out.print("{\"exists\": true, \"review\": {");
                out.print("\"id\": " + userReview.getId() + ",");
                out.print("\"rating\": " + userReview.getRating() + ",");
                out.print("\"comment\": \"" + escapeJson(userReview.getComment()) + "\"");
                out.print("}}");
            } else {
                out.print("{\"exists\": false}");
            }
        } catch (NumberFormatException e) {
            sendJsonError(response, "Invalid product ID");
        }
    }

    private void addReview(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        HttpSession session = request.getSession();
        User user = (User) session.getAttribute("currentUser");
        
        if (user == null) {
            sendJsonError(response, "User not logged in");
            return;
        }

        try {
            int productId = Integer.parseInt(request.getParameter("productId"));
            int rating = Integer.parseInt(request.getParameter("rating"));
            String comment = request.getParameter("comment");

            // Validate rating
            if (rating < 1 || rating > 5) {
                sendJsonError(response, "Rating must be between 1 and 5");
                return;
            }

            // Check if user already reviewed this product
            Review existingReview = reviewDAO.getUserReviewForProduct(user.getId(), productId);
            if (existingReview != null) {
                sendJsonError(response, "User has already reviewed this product");
                return;
            }

            Review review = new Review(productId, user.getId(), rating, comment);
            boolean success = reviewDAO.addReview(review);

            response.setContentType("application/json");
            response.setCharacterEncoding("UTF-8");
            PrintWriter out = response.getWriter();
            
            if (success) {
                out.print("{\"success\": true, \"message\": \"Review added successfully\"}");
            } else {
                out.print("{\"success\": false, \"message\": \"Failed to add review\"}");
            }
        } catch (NumberFormatException e) {
            sendJsonError(response, "Invalid input parameters");
        }
    }

    private void updateReview(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        HttpSession session = request.getSession();
        User user = (User) session.getAttribute("currentUser");
        
        if (user == null) {
            sendJsonError(response, "User not logged in");
            return;
        }

        try {
            int reviewId = Integer.parseInt(request.getParameter("reviewId"));
            int rating = Integer.parseInt(request.getParameter("rating"));
            String comment = request.getParameter("comment");

            // Validate rating
            if (rating < 1 || rating > 5) {
                sendJsonError(response, "Rating must be between 1 and 5");
                return;
            }

            // Get existing review to verify ownership
            Review existingReview = reviewDAO.getReviewById(reviewId);
            if (existingReview == null) {
                sendJsonError(response, "Review not found");
                return;
            }

            if (existingReview.getUserId() != user.getId()) {
                sendJsonError(response, "Not authorized to update this review");
                return;
            }

            Review review = new Review();
            review.setId(reviewId);
            review.setUserId(user.getId());
            review.setRating(rating);
            review.setComment(comment);

            boolean success = reviewDAO.updateReview(review);

            response.setContentType("application/json");
            response.setCharacterEncoding("UTF-8");
            PrintWriter out = response.getWriter();
            
            if (success) {
                out.print("{\"success\": true, \"message\": \"Review updated successfully\"}");
            } else {
                out.print("{\"success\": false, \"message\": \"Failed to update review\"}");
            }
        } catch (NumberFormatException e) {
            sendJsonError(response, "Invalid input parameters");
        }
    }

    private void deleteReview(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        HttpSession session = request.getSession();
        User user = (User) session.getAttribute("currentUser");
        
        if (user == null) {
            sendJsonError(response, "User not logged in");
            return;
        }

        try {
            int reviewId = Integer.parseInt(request.getParameter("reviewId"));

            // Get existing review to verify ownership
            Review existingReview = reviewDAO.getReviewById(reviewId);
            if (existingReview == null) {
                sendJsonError(response, "Review not found");
                return;
            }

            if (existingReview.getUserId() != user.getId()) {
                sendJsonError(response, "Not authorized to delete this review");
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
            sendJsonError(response, "Invalid review ID");
        }
    }

    private void sendJsonError(HttpServletResponse response, String message) throws IOException {
        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");
        response.getWriter().print("{\"success\": false, \"message\": \"" + escapeJson(message) + "\"}");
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