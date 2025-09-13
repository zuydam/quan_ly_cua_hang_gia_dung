package dao;

import model.Product;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class ProductDAO {
    // Lấy danh sách tất cả sản phẩm
    public List<Product> getAllProducts() {
        List<Product> products = new ArrayList<>();
        String query = "SELECT p.*, b.name AS brand_name FROM product p " +
                      "LEFT JOIN brand b ON p.brand_id = b.id " +
                      "LEFT JOIN category c ON p.category_id = c.id " +
                      "WHERE p.status = 'active' AND (c.status = 'active' OR c.status IS NULL) " +
                      "AND (b.status = 'active' OR b.status IS NULL) " +
                      "ORDER BY p.id DESC";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query);
             ResultSet rs = stmt.executeQuery()) {
            while (rs.next()) {
                Product product = mapResultSetToProduct(rs);
                products.add(product);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return products;
    }

    // Lấy sản phẩm theo ID
    public Product getProductById(int id) {
        Product product = null;
        String query = "SELECT p.*, b.name AS brand_name FROM product p " +
                      "LEFT JOIN brand b ON p.brand_id = b.id " +
                      "LEFT JOIN category c ON p.category_id = c.id " +
                      "WHERE p.id = ? AND p.status = 'active' " +
                      "AND (c.status = 'active' OR c.status IS NULL) " +
                      "AND (b.status = 'active' OR b.status IS NULL)";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query)) {
            stmt.setInt(1, id);
            ResultSet rs = stmt.executeQuery();
            if (rs.next()) {
                product = mapResultSetToProduct(rs);
            }
            rs.close();
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return product;
    }
    
    // Lấy sản phẩm theo brand
    public List<Product> getProductsByBrand(int brandId) {
        List<Product> products = new ArrayList<>();
        String query = "SELECT p.*, b.name AS brand_name FROM product p " +
                      "LEFT JOIN brand b ON p.brand_id = b.id " +
                      "LEFT JOIN category c ON p.category_id = c.id " +
                      "WHERE p.brand_id = ? AND p.status = 'active' " +
                      "AND b.status = 'active' AND (c.status = 'active' OR c.status IS NULL)";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query)) {
            stmt.setInt(1, brandId);
            ResultSet rs = stmt.executeQuery();
            while (rs.next()) {
                products.add(mapResultSetToProduct(rs));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return products;
    }

    // Thêm sản phẩm (không xử lý ảnh ở đây)
    public int addProduct(Product product) {
        int productId = -1;
        String query = "INSERT INTO product (name, price, description, stock, category_id, brand_id, material, origin, warranty_months, power, model, status, created_at, updated_at) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, NOW(), NOW())";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query, Statement.RETURN_GENERATED_KEYS)) {
            stmt.setString(1, product.getName());
            stmt.setDouble(2, product.getPrice());
            stmt.setString(3, product.getDescription());
            stmt.setInt(4, product.getStock());
            stmt.setObject(5, product.getCategoryId());
            stmt.setObject(6, product.getBrandId());
            stmt.setString(7, product.getMaterial());
            stmt.setString(8, product.getOrigin());
            // Xử lý warranty_months - có thể null
            if (product.getWarrantyMonths() != null) {
                stmt.setInt(9, product.getWarrantyMonths());
            } else {
                stmt.setNull(9, Types.INTEGER);
            }
            stmt.setString(10, product.getPower());
            stmt.setString(11, product.getModel());
            stmt.setString(12, product.getStatus());
            stmt.executeUpdate();
            ResultSet generatedKeys = stmt.getGeneratedKeys();
            if (generatedKeys.next()) {
                productId = generatedKeys.getInt(1);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return productId;
    }

    // Cập nhật sản phẩm (không xử lý ảnh ở đây)
    public boolean updateProduct(Product product) {
        boolean success = false;
        String query = "UPDATE product SET name = ?, price = ?, description = ?, stock = ?, category_id = ?, brand_id = ?, material = ?, origin = ?, warranty_months = ?, power = ?, model = ?, status = ?, updated_at = NOW() WHERE id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query)) {
            stmt.setString(1, product.getName());
            stmt.setDouble(2, product.getPrice());
            stmt.setString(3, product.getDescription());
            stmt.setInt(4, product.getStock());
            stmt.setObject(5, product.getCategoryId());
            stmt.setObject(6, product.getBrandId());
            stmt.setString(7, product.getMaterial());
            stmt.setString(8, product.getOrigin());
            stmt.setInt(9, product.getWarrantyMonths());
            stmt.setString(10, product.getPower());
            stmt.setString(11, product.getModel());
            stmt.setString(12, product.getStatus());
            stmt.setInt(13, product.getId());
            int rows = stmt.executeUpdate();
            success = rows > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return success;
    }

    // Xóa sản phẩm (không xử lý ảnh ở đây, rely on ON DELETE CASCADE)
    public void deleteProduct(int id) {
        String sql = "DELETE FROM product WHERE id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setInt(1, id);
            stmt.executeUpdate();
        } catch (SQLException e) {
            e.printStackTrace();
        }
    }

    // Lấy sản phẩm theo category
    public List<Product> getProductsByCategory(int categoryId) {
        List<Product> products = new ArrayList<>();
        String query = "SELECT p.*, b.name AS brand_name FROM product p " +
                      "LEFT JOIN brand b ON p.brand_id = b.id " +
                      "LEFT JOIN category c ON p.category_id = c.id " +
                      "WHERE p.category_id = ? AND p.status = 'active' " +
                      "AND c.status = 'active' AND (b.status = 'active' OR b.status IS NULL)";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query)) {
            stmt.setInt(1, categoryId);
            ResultSet rs = stmt.executeQuery();
            while (rs.next()) {
                products.add(mapResultSetToProduct(rs));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return products;
    }

    private Product mapResultSetToProduct(ResultSet rs) throws SQLException {
        int productId = rs.getInt("id");
        Product product = new Product(
            productId,
            rs.getString("name"),
            rs.getDouble("price"),
            rs.getString("description"),
            rs.getObject("category_id") != null ? rs.getInt("category_id") : null
        );
        product.setStock(rs.getInt("stock"));
        product.setCreatedAt(rs.getTimestamp("created_at"));
        product.setUpdatedAt(rs.getTimestamp("updated_at"));
        product.setBrandName(rs.getString("brand_name")); // Đổi thành setBrandName nếu model có
        product.setBrandId(rs.getObject("brand_id") != null ? rs.getInt("brand_id") : null);
        product.setMaterial(rs.getString("material"));
        product.setOrigin(rs.getString("origin"));
        product.setWarrantyMonths(rs.getInt("warranty_months"));
        product.setPower(rs.getString("power"));
        product.setModel(rs.getString("model"));
        product.setStatus(rs.getString("status"));
        return product;
    }
    
    // Lấy danh sách sản phẩm đã xóa
    public List<Product> getDeletedProducts() {
        List<Product> products = new ArrayList<>();
        String query = "SELECT p.*, b.name AS brand_name FROM product p LEFT JOIN brand b ON p.brand_id = b.id WHERE p.status = 'deleted' ORDER BY p.id DESC";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query);
             ResultSet rs = stmt.executeQuery()) {
            while (rs.next()) {
                products.add(mapResultSetToProduct(rs));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return products;
    }
    
    // Khôi phục sản phẩm đã xóa
    public boolean restoreProduct(int id) {
        String sql = "UPDATE product SET status = 'active' WHERE id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setInt(1, id);
            int rows = stmt.executeUpdate();
            return rows > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }
    
    // Kiểm tra tên sản phẩm đã tồn tại chưa
    public boolean isProductNameExists(String name, Integer excludeId) {
        String query = "SELECT COUNT(*) FROM product WHERE name = ?";
        if (excludeId != null) {
            query += " AND id != ?";
        }
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query)) {
            stmt.setString(1, name);
            if (excludeId != null) {
                stmt.setInt(2, excludeId);
            }
            ResultSet rs = stmt.executeQuery();
            if (rs.next()) {
                return rs.getInt(1) > 0;
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }
    
    // Kiểm tra ID sản phẩm đã tồn tại chưa
    public boolean isProductIdExists(int id) {
        String query = "SELECT COUNT(*) FROM product WHERE id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query)) {
            stmt.setInt(1, id);
            ResultSet rs = stmt.executeQuery();
            if (rs.next()) {
                return rs.getInt(1) > 0;
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }
    
    // Lấy ID sản phẩm vừa thêm
    public int getLastInsertedProductId() {
        String query = "SELECT LAST_INSERT_ID()";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query);
             ResultSet rs = stmt.executeQuery()) {
            if (rs.next()) {
                return rs.getInt(1);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return -1;
    }
    
    // Cập nhật trạng thái sản phẩm
    public boolean updateStatus(int id, String status) {
        String sql = "UPDATE product SET status = ? WHERE id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setString(1, status);
            stmt.setInt(2, id);
            int rows = stmt.executeUpdate();
            return rows > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    public List<Product> getAllProductsForAdmin() {
        List<Product> products = new ArrayList<>();
        String query = "SELECT p.*, b.name AS brand_name FROM product p LEFT JOIN brand b ON p.brand_id = b.id ORDER BY p.id DESC";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query);
             ResultSet rs = stmt.executeQuery()) {
            while (rs.next()) {
                Product product = mapResultSetToProduct(rs);
                products.add(product);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return products;
    }
} 