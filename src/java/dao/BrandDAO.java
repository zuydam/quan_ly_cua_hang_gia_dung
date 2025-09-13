package dao;

import model.Brand;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

/**
 * DAO để quản lý thao tác với bảng brand
 * @author khanh
 */
public class BrandDAO {
    
    /**
     * Lấy tất cả hãng sản phẩm
     */
    public List<Brand> getAllBrands() {
        List<Brand> brands = new ArrayList<>();
        String query = "SELECT * FROM brand ORDER BY name ASC";
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query);
             ResultSet rs = stmt.executeQuery()) {
            
            while (rs.next()) {
                Brand brand = new Brand();
                brand.setId(rs.getInt("id"));
                brand.setName(rs.getString("name"));
                brand.setStatus(rs.getString("status"));
                brands.add(brand);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return brands;
    }
    
    /**
     * Lấy danh sách hãng active (cho user)
     */
    public List<Brand> getActiveBrands() {
        List<Brand> brands = new ArrayList<>();
        String query = "SELECT * FROM brand WHERE status = 'active' ORDER BY name ASC";
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query);
             ResultSet rs = stmt.executeQuery()) {
            
            while (rs.next()) {
                Brand brand = new Brand();
                brand.setId(rs.getInt("id"));
                brand.setName(rs.getString("name"));
                brand.setStatus(rs.getString("status"));
                brands.add(brand);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return brands;
    }
    
    /**
     * Lấy hãng sản phẩm theo ID
     */
    public Brand getBrandById(int id) {
        String query = "SELECT * FROM brand WHERE id = ?";
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query)) {
            
            stmt.setInt(1, id);
            ResultSet rs = stmt.executeQuery();
            
            if (rs.next()) {
                Brand brand = new Brand();
                brand.setId(rs.getInt("id"));
                brand.setName(rs.getString("name"));
                brand.setStatus(rs.getString("status"));
                return brand;
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }
    
    /**
     * Thêm hãng sản phẩm mới
     */
    public boolean addBrand(Brand brand) {
        String query = "INSERT INTO brand (name, status) VALUES (?, 'active')";
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query)) {
            
            stmt.setString(1, brand.getName());
            return stmt.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }
    
    /**
     * Cập nhật hãng sản phẩm
     */
    public boolean updateBrand(Brand brand) {
        String query = "UPDATE brand SET name = ? WHERE id = ?";
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query)) {
            
            stmt.setString(1, brand.getName());
            stmt.setInt(2, brand.getId());
            
            return stmt.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }
    
    /**
     * Xóa hãng sản phẩm
     */
    public boolean deleteBrand(int id) {
        String query = "DELETE FROM brand WHERE id = ?";
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query)) {
            
            stmt.setInt(1, id);
            return stmt.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }
    
    /**
     * Ẩn/hiện hãng sản phẩm thay vì xóa (logic đơn giản)
     */
    public boolean toggleBrandStatus(int id) {
        try {
            // Lấy trạng thái hiện tại của hãng
            String currentStatus = getBrandStatus(id);
            String newStatus = "active".equals(currentStatus) ? "hidden" : "active";
            
            // Cập nhật trạng thái hãng
            String updateBrandSql = "UPDATE brand SET status = ? WHERE id = ?";
            try (Connection conn = DBConnection.getConnection();
                 PreparedStatement stmt = conn.prepareStatement(updateBrandSql)) {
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
    
    /**
     * Lấy trạng thái hiện tại của hãng
     */
    private String getBrandStatus(int id) {
        String query = "SELECT status FROM brand WHERE id = ?";
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query)) {
            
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
    
    /**
     * Cập nhật trạng thái hãng sản phẩm
     */
    public boolean updateBrandStatus(int id, String status) {
        String query = "UPDATE brand SET status = ? WHERE id = ?";
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query)) {
            
            stmt.setString(1, status);
            stmt.setInt(2, id);
            return stmt.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }
    
    /**
     * Kiểm tra hãng sản phẩm có tồn tại không
     */
    public boolean isBrandExists(String name) {
        String query = "SELECT COUNT(*) FROM brand WHERE name = ?";
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query)) {
            
            stmt.setString(1, name);
            ResultSet rs = stmt.executeQuery();
            
            if (rs.next()) {
                return rs.getInt(1) > 0;
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }
    
    /**
     * Lấy hãng sản phẩm theo tên
     */
    public Brand getBrandByName(String name) {
        String query = "SELECT * FROM brand WHERE name = ?";
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query)) {
            
            stmt.setString(1, name);
            ResultSet rs = stmt.executeQuery();
            
            if (rs.next()) {
                Brand brand = new Brand();
                brand.setId(rs.getInt("id"));
                brand.setName(rs.getString("name"));
                brand.setStatus(rs.getString("status"));
                return brand;
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }
    
    /**
     * Lấy số lượng sản phẩm theo hãng
     */
    public int getProductCountByBrand(int brandId) {
        String query = "SELECT COUNT(*) FROM product WHERE brand_id = ?";
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query)) {
            
            stmt.setInt(1, brandId);
            ResultSet rs = stmt.executeQuery();
            
            if (rs.next()) {
                return rs.getInt(1);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return 0;
    }
} 