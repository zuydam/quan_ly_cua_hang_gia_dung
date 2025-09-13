package dao;

import model.Review;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class ReviewDAO {

    public ReviewDAO() {
    }

    // Add a new review
    public boolean addReview(Review review) {
        String sql = "INSERT INTO review (product_id, user_id, rating, comment) VALUES (?, ?, ?, ?)";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            
            ps.setInt(1, review.getProductId());
            ps.setInt(2, review.getUserId());
            ps.setInt(3, review.getRating());
            ps.setString(4, review.getComment());
            
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    // Update an existing review
    public boolean updateReview(Review review) {
        String sql = "UPDATE review SET rating = ?, comment = ? WHERE id = ? AND user_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            
            ps.setInt(1, review.getRating());
            ps.setString(2, review.getComment());
            ps.setInt(3, review.getId());
            ps.setInt(4, review.getUserId());
            
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    // Delete a review
    public boolean deleteReview(int reviewId) {
        String sql = "DELETE FROM review WHERE id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            
            ps.setInt(1, reviewId);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    // Get review by ID
    public Review getReviewById(int reviewId) {
        String sql = "SELECT r.*, u.username, p.name as product_name FROM review r " +
                    "JOIN user u ON r.user_id = u.id " +
                    "JOIN product p ON r.product_id = p.id " +
                    "WHERE r.id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            
            ps.setInt(1, reviewId);
            ResultSet rs = ps.executeQuery();
            
            if (rs.next()) {
                return mapResultSetToReview(rs);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }

    // Get reviews by product ID
    public List<Review> getReviewsByProductId(int productId) {
        List<Review> reviews = new ArrayList<>();
        String sql = "SELECT r.*, u.username, p.name as product_name FROM review r " +
                    "JOIN user u ON r.user_id = u.id " +
                    "JOIN product p ON r.product_id = p.id " +
                    "WHERE r.product_id = ? ORDER BY r.created_at DESC";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            
            ps.setInt(1, productId);
            ResultSet rs = ps.executeQuery();
            
            while (rs.next()) {
                reviews.add(mapResultSetToReview(rs));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return reviews;
    }

    // Get reviews by user ID
    public List<Review> getReviewsByUserId(int userId) {
        List<Review> reviews = new ArrayList<>();
        String sql = "SELECT r.*, u.username, p.name as product_name FROM review r " +
                    "JOIN user u ON r.user_id = u.id " +
                    "JOIN product p ON r.product_id = p.id " +
                    "WHERE r.user_id = ? ORDER BY r.created_at DESC";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            
            ps.setInt(1, userId);
            ResultSet rs = ps.executeQuery();
            
            while (rs.next()) {
                reviews.add(mapResultSetToReview(rs));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return reviews;
    }

    // Get all reviews (for admin)
    public List<Review> getAllReviews() {
        List<Review> reviews = new ArrayList<>();
        String sql = "SELECT r.*, u.username, p.name as product_name FROM review r " +
                    "JOIN user u ON r.user_id = u.id " +
                    "JOIN product p ON r.product_id = p.id " +
                    "ORDER BY r.created_at DESC";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            
            while (rs.next()) {
                reviews.add(mapResultSetToReview(rs));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return reviews;
    }

    // Check if user has already reviewed a product
    public Review getUserReviewForProduct(int userId, int productId) {
        String sql = "SELECT r.*, u.username, p.name as product_name FROM review r " +
                    "JOIN user u ON r.user_id = u.id " +
                    "JOIN product p ON r.product_id = p.id " +
                    "WHERE r.user_id = ? AND r.product_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            
            ps.setInt(1, userId);
            ps.setInt(2, productId);
            ResultSet rs = ps.executeQuery();
            
            if (rs.next()) {
                return mapResultSetToReview(rs);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }

    // Get average rating for a product
    public double getAverageRating(int productId) {
        String sql = "SELECT AVG(rating) as avg_rating FROM review WHERE product_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            
            ps.setInt(1, productId);
            ResultSet rs = ps.executeQuery();
            
            if (rs.next()) {
                return rs.getDouble("avg_rating");
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return 0.0;
    }

    // Get review count for a product
    public int getReviewCount(int productId) {
        String sql = "SELECT COUNT(*) as review_count FROM review WHERE product_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            
            ps.setInt(1, productId);
            ResultSet rs = ps.executeQuery();
            
            if (rs.next()) {
                return rs.getInt("review_count");
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return 0;
    }

    // Get average rating for a product (alternative method name)
    public double getAverageRatingForProduct(int productId) {
        return getAverageRating(productId);
    }

    // Get review count for a product (alternative method name)
    public int getReviewCountForProduct(int productId) {
        return getReviewCount(productId);
    }

    // Helper method to map ResultSet to Review object
    private Review mapResultSetToReview(ResultSet rs) throws SQLException {
        Review review = new Review();
        review.setId(rs.getInt("id"));
        review.setProductId(rs.getInt("product_id"));
        review.setUserId(rs.getInt("user_id"));
        review.setUserName(rs.getString("username"));
        review.setRating(rs.getInt("rating"));
        review.setComment(rs.getString("comment"));
        review.setCreatedAt(rs.getTimestamp("created_at"));
        // Bảng review chỉ có created_at, không có updated_at
        // Set updatedAt bằng createdAt hoặc null
        review.setUpdatedAt(rs.getTimestamp("created_at")); // Sử dụng created_at thay vì updated_at
        review.setProductName(rs.getString("product_name"));
        return review;
    }
} 