package dao;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;
import java.util.Map;
import java.util.HashMap;
import model.Order;
import model.OrderDetail;

public class OrderDAO {

    public int createOrder(Integer userId, double total, String status, Integer discountId, String recipientName, String recipientPhone, String recipientAddress, String note, Integer shippingAddressId) {
        String sql = "INSERT INTO `order` (user_id, total, status, created_at) VALUES (?, ?, ?, NOW())";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            stmt.setObject(1, userId);
            stmt.setDouble(2, total);
            stmt.setString(3, status);
            stmt.executeUpdate();
            ResultSet rs = stmt.getGeneratedKeys();
            if (rs.next()) return rs.getInt(1);
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return -1;
    }

    public Order getOrderById(int orderId) {
        String sql = "SELECT o.*, p.method as payment_method, p.status as payment_status, s.status as shipment_status " +
                     "FROM `order` o " +
                     "LEFT JOIN payment p ON o.id = p.order_id " +
                     "LEFT JOIN shipment s ON o.id = s.order_id " +
                     "WHERE o.id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setInt(1, orderId);
            ResultSet rs = stmt.executeQuery();
            if (rs.next()) {
                Order order = new Order();
                order.setId(rs.getInt("id"));
                order.setUserId(rs.getInt("user_id"));
                order.setTotalPrice(rs.getDouble("total"));
                order.setStatus(rs.getString("status"));
                order.setOrderDate(rs.getTimestamp("created_at"));
                order.setPaymentMethod(rs.getString("payment_method"));
                order.setPaymentStatus(rs.getString("payment_status"));
                order.setShipmentStatus(rs.getString("shipment_status") != null ? rs.getString("shipment_status") : "pending");
                
                // Lấy danh sách chi tiết đơn hàng
                OrderDetailDAO detailDAO = new OrderDetailDAO();
                List<OrderDetail> details = detailDAO.getOrderDetailsByOrderId(orderId);
                order.setOrderDetails(details);
                
                return order;
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return null;
    }

    // Lấy danh sách sản phẩm trong đơn hàng
    public List<OrderDetail> getOrderDetails(int orderId) {
        List<OrderDetail> details = new ArrayList<>();
        String sql = "SELECT od.*, p.name as product_name, p.price as product_price " +
                     "FROM order_detail od " +
                     "JOIN product p ON od.product_id = p.id " +
                     "WHERE od.order_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setInt(1, orderId);
            ResultSet rs = stmt.executeQuery();
            while (rs.next()) {
                OrderDetail detail = new OrderDetail();
                detail.setId(rs.getInt("id"));
                detail.setOrder_id(rs.getInt("order_id"));
                detail.setProduct_id(rs.getInt("product_id"));
                detail.setQuantity(rs.getInt("quantity"));
                detail.setPrice(rs.getDouble("price"));
                detail.setProductName(rs.getString("product_name"));
                details.add(detail);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return details;
    }

    public List<Order> getAllOrders() {
        List<Order> list = new ArrayList<>();
        String sql = "SELECT o.*, p.status as payment_status, p.method as payment_method, s.status as shipment_status FROM `order` o " +
                     "LEFT JOIN payment p ON o.id = p.order_id " +
                     "LEFT JOIN shipment s ON o.id = s.order_id";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql);
             ResultSet rs = stmt.executeQuery()) {
            OrderDetailDAO detailDAO = new OrderDetailDAO();
            while (rs.next()) {
                Order o = new Order();
                o.setId(rs.getInt("id"));
                o.setUserId(rs.getInt("user_id"));
                o.setTotalPrice(rs.getDouble("total"));
                o.setOrderDate(rs.getTimestamp("created_at"));
                o.setStatus(rs.getString("status"));
                o.setPaymentStatus(rs.getString("payment_status"));
                o.setPaymentMethod(rs.getString("payment_method"));
                o.setShipmentStatus(rs.getString("shipment_status") != null ? rs.getString("shipment_status") : "pending");
                // Lấy danh sách chi tiết đơn hàng
                List<OrderDetail> details = detailDAO.getOrderDetailsByOrderId(o.getId());
                o.setOrderDetails(details);
                list.add(o);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }

    public void updateOrderStatus(int orderId, String status) {
        String sql = "UPDATE `order` SET status=? WHERE id=?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setString(1, status);
            stmt.setInt(2, orderId);
            stmt.executeUpdate();
        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    public void updateShipmentStatus(int orderId, String shipmentStatus) {
        String sql = "UPDATE shipment SET status=? WHERE order_id=?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setString(1, shipmentStatus);
            stmt.setInt(2, orderId);
            stmt.executeUpdate();
        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    public List<Order> getOrdersByUserId(int userId) {
        List<Order> orders = new ArrayList<>();
        String sql = "SELECT * FROM `order` WHERE user_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Order order = new Order();
                    order.setId(rs.getInt("id"));
                    order.setUserId(rs.getInt("user_id"));
                    order.setTotalPrice(rs.getDouble("total"));
                    order.setStatus(rs.getString("status"));
                    order.setOrderDate(rs.getTimestamp("created_at"));
                    
                    // Lấy danh sách chi tiết đơn hàng
                    OrderDetailDAO detailDAO = new OrderDetailDAO();
                    List<OrderDetail> details = detailDAO.getOrderDetailsByOrderId(order.getId());
                    order.setOrderDetails(details);
                    
                    orders.add(order);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return orders;
    }

    public void saveVoucherUsage(int voucherId, int userId, int orderId) {
        String sql = "INSERT INTO voucher_usage (voucher_id, user_id, order_id) VALUES (?, ?, ?)";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setInt(1, voucherId);
            stmt.setInt(2, userId);
            stmt.setInt(3, orderId);
            stmt.executeUpdate();
        } catch (SQLException e) {
            e.printStackTrace();
        }
    }

    public Map<String, Object> getVoucherInfoByOrderId(int orderId) {
        String sql = "SELECT v.code, v.description, v.discount_type, v.discount_value, v.min_order_value, v.max_discount_value, vu.used_at " +
                     "FROM voucher_usage vu " +
                     "JOIN voucher v ON vu.voucher_id = v.id " +
                     "WHERE vu.order_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setInt(1, orderId);
            ResultSet rs = stmt.executeQuery();
            if (rs.next()) {
                Map<String, Object> voucherInfo = new HashMap<>();
                voucherInfo.put("code", rs.getString("code"));
                voucherInfo.put("description", rs.getString("description"));
                voucherInfo.put("discountType", rs.getString("discount_type"));
                voucherInfo.put("discountValue", rs.getDouble("discount_value"));
                voucherInfo.put("minOrderValue", rs.getDouble("min_order_value"));
                voucherInfo.put("maxDiscountValue", rs.getDouble("max_discount_value"));
                voucherInfo.put("usedAt", rs.getTimestamp("used_at"));
                return voucherInfo;
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }

    // Helper để kiểm tra cột tồn tại trong ResultSet
    private boolean hasColumn(ResultSet rs, String columnName) {
        try {
            rs.findColumn(columnName);
            return true;
        } catch (SQLException e) {
            return false;
        }
    }
}
