/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/Classes/Class.java to edit this template
 */
package dao;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class FavoriteDAO {
    
    // Kiểm tra sản phẩm đã được yêu thích chưa
    public boolean isFavorite(int userId, int productId) {
        String query = "SELECT COUNT(*) FROM favorite WHERE user_id = ? AND product_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query)) {
            stmt.setInt(1, userId);
            stmt.setInt(2, productId);
            ResultSet rs = stmt.executeQuery();
            if (rs.next()) {
                return rs.getInt(1) > 0;
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }
    
    // Thêm vào danh sách yêu thích
    public boolean addToFavorite(int userId, int productId) {
        String query = "INSERT INTO favorite (user_id, product_id) VALUES (?, ?)";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query)) {
            stmt.setInt(1, userId);
            stmt.setInt(2, productId);
            return stmt.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }
    
    // Xóa khỏi danh sách yêu thích
    public boolean removeFromFavorite(int userId, int productId) {
        String query = "DELETE FROM favorite WHERE user_id = ? AND product_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query)) {
            stmt.setInt(1, userId);
            stmt.setInt(2, productId);
            return stmt.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }
    
    // Lấy danh sách sản phẩm yêu thích của user
    public List<Integer> getFavoriteProductIds(int userId) {
        List<Integer> productIds = new ArrayList<>();
        String query = "SELECT product_id FROM favorite WHERE user_id = ? ORDER BY created_at DESC";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query)) {
            stmt.setInt(1, userId);
            ResultSet rs = stmt.executeQuery();
            while (rs.next()) {
                productIds.add(rs.getInt("product_id"));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return productIds;
    }
    
    // Đếm số sản phẩm yêu thích của user
    public int getFavoriteCount(int userId) {
        String query = "SELECT COUNT(*) FROM favorite WHERE user_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query)) {
            stmt.setInt(1, userId);
            ResultSet rs = stmt.executeQuery();
            if (rs.next()) {
                return rs.getInt(1);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return 0;
    }

    // Lấy danh sách Product yêu thích của user
    public List<model.Product> getFavoritesByUser(int userId) {
        List<model.Product> products = new ArrayList<>();
        List<Integer> productIds = getFavoriteProductIds(userId);
        dao.ProductDAO productDAO = new dao.ProductDAO();
        for (Integer pid : productIds) {
            model.Product p = productDAO.getProductById(pid);
            if (p != null) {
                products.add(p);
            }
        }
        return products;
    }
}
