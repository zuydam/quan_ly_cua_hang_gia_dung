package dao;

import model.Category;
import java.sql.*;
import java.util.*;

public class CategoryDAO {
    public List<Category> getAllCategories() {
        List<Category> list = new ArrayList<>();
        String sql = "SELECT * FROM category ORDER BY id DESC";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql);
             ResultSet rs = stmt.executeQuery()) {
            while (rs.next()) {
                list.add(new Category(rs.getInt("id"), rs.getString("name"), rs.getString("status")));
            }
        } catch (SQLException e) { 
            e.printStackTrace(); 
        }
        return list;
    }
    
    // Lấy danh sách danh mục active (cho user)
    public List<Category> getActiveCategories() {
        List<Category> list = new ArrayList<>();
        String sql = "SELECT * FROM category WHERE status = 'active' ORDER BY name ASC";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql);
             ResultSet rs = stmt.executeQuery()) {
            while (rs.next()) {
                list.add(new Category(rs.getInt("id"), rs.getString("name"), rs.getString("status")));
            }
        } catch (SQLException e) { 
            e.printStackTrace(); 
        }
        return list;
    }
    
    public boolean addCategory(String name) {
        String sql = "INSERT INTO category(name, status) VALUES(?, 'active')";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setString(1, name);
            return stmt.executeUpdate() > 0;
        } catch (SQLException e) { 
            e.printStackTrace(); 
            return false; 
        }
    }
    
    public boolean updateCategory(int id, String name) {
        String sql = "UPDATE category SET name=? WHERE id=?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setString(1, name);
            stmt.setInt(2, id);
            return stmt.executeUpdate() > 0;
        } catch (SQLException e) { 
            e.printStackTrace(); 
            return false; 
        }
    }
    
    public boolean deleteCategory(int id) {
        // Kiểm tra xem danh mục có đang được sử dụng không
        if (isCategoryInUse(id)) {
            return false;
        }
        
        String sql = "DELETE FROM category WHERE id=?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setInt(1, id);
            return stmt.executeUpdate() > 0;
        } catch (SQLException e) { 
            e.printStackTrace(); 
            return false; 
        }
    }
    
    // Ẩn/hiện danh mục thay vì xóa (logic đơn giản)
    public boolean toggleCategoryStatus(int id) {
        try {
            // Lấy trạng thái hiện tại của danh mục
            String currentStatus = getCategoryStatus(id);
            String newStatus = "active".equals(currentStatus) ? "hidden" : "active";
            
            // Cập nhật trạng thái danh mục
            String updateCategorySql = "UPDATE category SET status = ? WHERE id = ?";
            try (Connection conn = DBConnection.getConnection();
                 PreparedStatement stmt = conn.prepareStatement(updateCategorySql)) {
                stmt.setString(1, newStatus);
                stmt.setInt(2, id);
                int rowsUpdated = stmt.executeUpdate();
                return rowsUpdated > 0;
            }
        } catch (SQLException e) { 
            e.printStackTrace(); 
            return false; 
        }
    }
    
    // Lấy trạng thái hiện tại của danh mục
    private String getCategoryStatus(int id) {
        String sql = "SELECT status FROM category WHERE id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setInt(1, id);
            ResultSet rs = stmt.executeQuery();
            if (rs.next()) {
                String status = rs.getString("status");
                return (status != null && !status.trim().isEmpty()) ? status : "active";
            }
        } catch (SQLException e) { 
            e.printStackTrace(); 
        }
        return "active"; // Mặc định là active nếu không tìm thấy
    }
    
    // Cập nhật trạng thái danh mục
    public boolean updateCategoryStatus(int id, String status) {
        String sql = "UPDATE category SET status = ? WHERE id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setString(1, status);
            stmt.setInt(2, id);
            return stmt.executeUpdate() > 0;
        } catch (SQLException e) { 
            e.printStackTrace(); 
            return false; 
        }
    }
    
    public Category getCategoryById(int id) {
        String sql = "SELECT * FROM category WHERE id=?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setInt(1, id);
            ResultSet rs = stmt.executeQuery();
            if (rs.next()) {
                return new Category(rs.getInt("id"), rs.getString("name"), rs.getString("status"));
            }
        } catch (SQLException e) { 
            e.printStackTrace(); 
        }
        return null;
    }
    
    public Category getCategoryByName(String name) {
        String sql = "SELECT * FROM category WHERE name=?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setString(1, name);
            ResultSet rs = stmt.executeQuery();
            if (rs.next()) {
                return new Category(rs.getInt("id"), rs.getString("name"), rs.getString("status"));
            }
        } catch (SQLException e) { 
            e.printStackTrace(); 
        }
        return null;
    }
    
    private boolean isCategoryInUse(int categoryId) {
        String sql = "SELECT COUNT(*) FROM product WHERE category_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setInt(1, categoryId);
            ResultSet rs = stmt.executeQuery();
            if (rs.next()) {
                return rs.getInt(1) > 0;
            }
        } catch (SQLException e) { 
            e.printStackTrace(); 
        }
        return false;
    }
} 