package dao;

import model.CartItem;
import model.Product;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class CartDAO {
    private ProductDAO productDAO = new ProductDAO();
    
    // Thêm sản phẩm vào giỏ hàng
    public boolean addToCart(int userId, int productId, int quantity, Integer variantId, Integer sizeId) {
        try (Connection conn = DBConnection.getConnection()) {
            // Kiểm tra xem user đã có cart chưa
            int cartId = getOrCreateCartId(conn, userId);
            
            // Kiểm tra xem sản phẩm đã có trong cart chưa
            String checkQuery = "SELECT id, quantity FROM cart_item WHERE cart_id = ? AND product_id = ?";
            try (PreparedStatement stmt = conn.prepareStatement(checkQuery)) {
                stmt.setInt(1, cartId);
                stmt.setInt(2, productId);
                ResultSet rs = stmt.executeQuery();
                
                if (rs.next()) {
                    // Cập nhật số lượng
                    int existingQuantity = rs.getInt("quantity");
                    int newQuantity = existingQuantity + quantity;
                    String updateQuery = "UPDATE cart_item SET quantity = ? WHERE cart_id = ? AND product_id = ?";
                    try (PreparedStatement updateStmt = conn.prepareStatement(updateQuery)) {
                        updateStmt.setInt(1, newQuantity);
                        updateStmt.setInt(2, cartId);
                        updateStmt.setInt(3, productId);
                        return updateStmt.executeUpdate() > 0;
                    }
                } else {
                    // Thêm mới
                    String insertQuery = "INSERT INTO cart_item (cart_id, product_id, quantity) VALUES (?, ?, ?)";
                    try (PreparedStatement insertStmt = conn.prepareStatement(insertQuery)) {
                        insertStmt.setInt(1, cartId);
                        insertStmt.setInt(2, productId);
                        insertStmt.setInt(3, quantity);
                        return insertStmt.executeUpdate() > 0;
                    }
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }
    
    // Lấy hoặc tạo cart_id cho user
    private int getOrCreateCartId(Connection conn, int userId) throws SQLException {
        String checkQuery = "SELECT id FROM cart WHERE user_id = ?";
        try (PreparedStatement stmt = conn.prepareStatement(checkQuery)) {
            stmt.setInt(1, userId);
            ResultSet rs = stmt.executeQuery();
            if (rs.next()) {
                return rs.getInt("id");
            }
        }
        
        // Tạo cart mới
        String insertQuery = "INSERT INTO cart (user_id) VALUES (?)";
        try (PreparedStatement stmt = conn.prepareStatement(insertQuery, Statement.RETURN_GENERATED_KEYS)) {
            stmt.setInt(1, userId);
            stmt.executeUpdate();
            ResultSet rs = stmt.getGeneratedKeys();
            if (rs.next()) {
                return rs.getInt(1);
            }
        }
        return -1;
    }
    
    // Lấy giỏ hàng của user
    public List<CartItem> getCartByUserId(int userId) {
        List<CartItem> cartItems = new ArrayList<>();
        String query = "SELECT ci.*, p.name, p.price, p.description, p.stock AS product_stock " +
                      "FROM cart_item ci " +
                      "JOIN cart c ON ci.cart_id = c.id " +
                      "JOIN product p ON ci.product_id = p.id " +
                      "WHERE c.user_id = ? " +
                      "ORDER BY ci.id DESC";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query)) {
            stmt.setInt(1, userId);
            ResultSet rs = stmt.executeQuery();
            while (rs.next()) {
                Product product = new Product();
                product.setId(rs.getInt("product_id"));
                product.setName(rs.getString("name"));
                product.setPrice(rs.getDouble("price"));
                product.setDescription(rs.getString("description"));
                product.setStock(rs.getInt("product_stock"));
                CartItem item = new CartItem(product, rs.getInt("quantity"));
                cartItems.add(item);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return cartItems;
    }
    
    // Cập nhật số lượng sản phẩm trong giỏ hàng
    public boolean updateCartQuantity(int userId, int productId, int quantity, Integer variantId, Integer sizeId) {
        try (Connection conn = DBConnection.getConnection()) {
            int cartId = getOrCreateCartId(conn, userId);
            if (cartId == -1) return false;
            
            if (quantity > 0) {
                String query = "UPDATE cart_item SET quantity = ? WHERE cart_id = ? AND product_id = ?";
                try (PreparedStatement stmt = conn.prepareStatement(query)) {
                    stmt.setInt(1, quantity);
                    stmt.setInt(2, cartId);
                    stmt.setInt(3, productId);
                    return stmt.executeUpdate() > 0;
                }
            } else {
                return removeFromCart(userId, productId, variantId, sizeId);
            }
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }
    
    // Xóa sản phẩm khỏi giỏ hàng
    public boolean removeFromCart(int userId, int productId, Integer variantId, Integer sizeId) {
        try (Connection conn = DBConnection.getConnection()) {
            int cartId = getOrCreateCartId(conn, userId);
            if (cartId == -1) return false;
            
            String query = "DELETE FROM cart_item WHERE cart_id = ? AND product_id = ?";
            try (PreparedStatement stmt = conn.prepareStatement(query)) {
                stmt.setInt(1, cartId);
                stmt.setInt(2, productId);
                return stmt.executeUpdate() > 0;
            }
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }
    
    // Xóa toàn bộ giỏ hàng của user
    public boolean clearCart(int userId) {
        try (Connection conn = DBConnection.getConnection()) {
            int cartId = getOrCreateCartId(conn, userId);
            if (cartId == -1) return false;
            
            String query = "DELETE FROM cart_item WHERE cart_id = ?";
            try (PreparedStatement stmt = conn.prepareStatement(query)) {
                stmt.setInt(1, cartId);
                return stmt.executeUpdate() > 0;
            }
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }
    
    // Kiểm tra sản phẩm đã có trong giỏ hàng chưa
    public boolean isProductInCart(int userId, int productId, Integer variantId, Integer sizeId) {
        try (Connection conn = DBConnection.getConnection()) {
            int cartId = getOrCreateCartId(conn, userId);
            if (cartId == -1) return false;
            
            String query = "SELECT COUNT(*) FROM cart_item WHERE cart_id = ? AND product_id = ?";
            try (PreparedStatement stmt = conn.prepareStatement(query)) {
                stmt.setInt(1, cartId);
                stmt.setInt(2, productId);
                ResultSet rs = stmt.executeQuery();
                if (rs.next()) {
                    return rs.getInt(1) > 0;
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }
    
    // Lấy tổng số sản phẩm trong giỏ hàng
    public int getCartItemCount(int userId) {
        try (Connection conn = DBConnection.getConnection()) {
            int cartId = getOrCreateCartId(conn, userId);
            if (cartId == -1) return 0;
            
            String query = "SELECT SUM(quantity) FROM cart_item WHERE cart_id = ?";
            try (PreparedStatement stmt = conn.prepareStatement(query)) {
                stmt.setInt(1, cartId);
                ResultSet rs = stmt.executeQuery();
                if (rs.next()) {
                    return rs.getInt(1);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return 0;
    }
    
    // Lấy tổng giá trị giỏ hàng
    public double getCartTotal(int userId) {
        try (Connection conn = DBConnection.getConnection()) {
            int cartId = getOrCreateCartId(conn, userId);
            if (cartId == -1) return 0.0;
            
            String query = "SELECT SUM(ci.quantity * p.price) as total " +
                          "FROM cart_item ci " +
                          "JOIN product p ON ci.product_id = p.id " +
                          "WHERE ci.cart_id = ?";
            try (PreparedStatement stmt = conn.prepareStatement(query)) {
                stmt.setInt(1, cartId);
                ResultSet rs = stmt.executeQuery();
                if (rs.next()) {
                    return rs.getDouble("total");
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return 0.0;
    }
} 