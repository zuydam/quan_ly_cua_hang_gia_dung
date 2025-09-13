package dao;

import model.ProductImage;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class ProductImageDAO {
    
    /**
     * Lấy tất cả ảnh của một sản phẩm
     */
    public List<ProductImage> getImagesByProductId(int productId) {
        List<ProductImage> images = new ArrayList<>();
        String query = "SELECT * FROM product_image WHERE product_id = ? ORDER BY is_main DESC, id ASC";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query)) {
            stmt.setInt(1, productId);
            ResultSet rs = stmt.executeQuery();
            while (rs.next()) {
                ProductImage image = new ProductImage(
                    rs.getInt("id"),
                    rs.getInt("product_id"),
                    rs.getString("image_url"),
                    rs.getString("alt_text"),
                    rs.getBoolean("is_main")
                );
                images.add(image);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return images;
    }
    
    /**
     * Lấy ảnh chính của sản phẩm
     */
    public ProductImage getMainImage(int productId) {
        String query = "SELECT * FROM product_image WHERE product_id = ? AND is_main = true LIMIT 1";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query)) {
            stmt.setInt(1, productId);
            ResultSet rs = stmt.executeQuery();
            if (rs.next()) {
                return new ProductImage(
                    rs.getInt("id"),
                    rs.getInt("product_id"),
                    rs.getString("image_url"),
                    rs.getString("alt_text"),
                    rs.getBoolean("is_main")
                );
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }
    
    /**
     * Thêm ảnh mới
     */
    public boolean addImage(ProductImage image) {
        String query = "INSERT INTO product_image (product_id, image_url, alt_text, is_main) VALUES (?, ?, ?, ?)";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query)) {
            stmt.setInt(1, image.getProductId());
            stmt.setString(2, image.getImageUrl());
            stmt.setString(3, image.getAltText());
            stmt.setBoolean(4, image.isMain());
            int rows = stmt.executeUpdate();
            return rows > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }
    
    /**
     * Cập nhật ảnh
     */
    public boolean updateImage(ProductImage image) {
        String query = "UPDATE product_image SET image_url = ?, alt_text = ?, is_main = ? WHERE id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query)) {
            stmt.setString(1, image.getImageUrl());
            stmt.setString(2, image.getAltText());
            stmt.setBoolean(3, image.isMain());
            stmt.setInt(4, image.getId());
            int rows = stmt.executeUpdate();
            return rows > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }
    
    /**
     * Xóa ảnh
     */
    public boolean deleteImage(int imageId) {
        String query = "DELETE FROM product_image WHERE id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query)) {
            stmt.setInt(1, imageId);
            int rows = stmt.executeUpdate();
            return rows > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }
    
    /**
     * Cập nhật ảnh chính
     */
    public boolean setMainImage(int imageId, int productId) {
        try (Connection conn = DBConnection.getConnection()) {
            // Đặt tất cả ảnh của sản phẩm thành không phải ảnh chính
            String updateQuery = "UPDATE product_image SET is_main = false WHERE product_id = ?";
            try (PreparedStatement stmt = conn.prepareStatement(updateQuery)) {
                stmt.setInt(1, productId);
                stmt.executeUpdate();
            }
            
            // Đặt ảnh được chọn thành ảnh chính
            String mainQuery = "UPDATE product_image SET is_main = true WHERE id = ? AND product_id = ?";
            try (PreparedStatement stmt = conn.prepareStatement(mainQuery)) {
                stmt.setInt(1, imageId);
                stmt.setInt(2, productId);
                int rows = stmt.executeUpdate();
                return rows > 0;
            }
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }
    
    /**
     * Lấy ảnh theo ID
     */
    public ProductImage getImageById(int imageId) {
        String query = "SELECT * FROM product_image WHERE id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query)) {
            stmt.setInt(1, imageId);
            ResultSet rs = stmt.executeQuery();
            if (rs.next()) {
                return new ProductImage(
                    rs.getInt("id"),
                    rs.getInt("product_id"),
                    rs.getString("image_url"),
                    rs.getString("alt_text"),
                    rs.getBoolean("is_main")
                );
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }

    /**
     * Đếm số ảnh của sản phẩm
     */
    public int getImageCountByProductId(int productId) {
        String query = "SELECT COUNT(*) FROM product_image WHERE product_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query)) {
            stmt.setInt(1, productId);
            ResultSet rs = stmt.executeQuery();
            if (rs.next()) {
                return rs.getInt(1);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return 0;
    }

    /**
     * Thêm ảnh bằng URL
     */
    public boolean addImageByUrl(int productId, String imageUrl, boolean isMain, String altText) {
        String query = "INSERT INTO product_image (product_id, image_url, alt_text, is_main) VALUES (?, ?, ?, ?)";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query)) {
            stmt.setInt(1, productId);
            stmt.setString(2, imageUrl);
            stmt.setString(3, altText);
            stmt.setBoolean(4, isMain);
            int rows = stmt.executeUpdate();
            return rows > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    /**
     * Cập nhật alt text của ảnh
     */
    public boolean updateAltText(int imageId, String altText) {
        String query = "UPDATE product_image SET alt_text = ? WHERE id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query)) {
            stmt.setString(1, altText);
            stmt.setInt(2, imageId);
            int rows = stmt.executeUpdate();
            return rows > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    public boolean deleteAllImagesByProductId(int productId) {
        String query = "DELETE FROM product_image WHERE product_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query)) {
            stmt.setInt(1, productId);
            int rows = stmt.executeUpdate();
            return rows > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }
} 