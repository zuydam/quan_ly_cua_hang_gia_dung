/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/Classes/Class.java to edit this template
 */
package dao;
import java.sql.*;
import java.util.*;

/**
 *
 * @author khanh
 */
public class ReportDAO {
    
    // 1. Lấy doanh thu theo tháng với chi tiết
    public List<Map<String, Object>> getRevenueByMonth(String startDate, String endDate) {
        List<Map<String, Object>> revenueByMonth = new ArrayList<>();
        String sql = "SELECT MONTH(o.created_at) AS month, " +
                     "YEAR(o.created_at) AS year, " +
                     "COUNT(o.id) AS order_count, " +
                     "COALESCE(SUM(o.total), 0) AS revenue, " +
                     "COALESCE(AVG(o.total), 0) AS avg_order_value " +
                     "FROM `order` o " +
                     "WHERE o.created_at BETWEEN ? AND ? " +
                     "AND o.status IN ('completed', 'paid', 'shipped') " +
                     "GROUP BY YEAR(o.created_at), MONTH(o.created_at) " +
                     "ORDER BY year, month";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, startDate);
            ps.setString(2, endDate);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Map<String, Object> map = new HashMap<>();
                    map.put("month", rs.getInt("month"));
                    map.put("year", rs.getInt("year"));
                    map.put("orderCount", rs.getInt("order_count"));
                    map.put("revenue", rs.getDouble("revenue"));
                    map.put("avgOrderValue", rs.getDouble("avg_order_value"));
                    revenueByMonth.add(map);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
            System.out.println("Lỗi khi lấy doanh thu theo tháng: " + e.getMessage());
        }
        return revenueByMonth;
    }

    // 2. Lấy doanh thu theo năm với chi tiết
    public List<Map<String, Object>> getRevenueByYear(String startDate, String endDate) {
        List<Map<String, Object>> revenueByYear = new ArrayList<>();
        String sql = "SELECT YEAR(o.created_at) AS year, " +
                     "COUNT(o.id) AS order_count, " +
                     "COALESCE(SUM(o.total), 0) AS revenue, " +
                     "COALESCE(AVG(o.total), 0) AS avg_order_value " +
                     "FROM `order` o " +
                     "WHERE o.created_at BETWEEN ? AND ? " +
                     "AND o.status IN ('completed', 'paid', 'shipped') " +
                     "GROUP BY YEAR(o.created_at) " +
                     "ORDER BY year";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, startDate);
            ps.setString(2, endDate);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Map<String, Object> map = new HashMap<>();
                    map.put("year", rs.getInt("year"));
                    map.put("orderCount", rs.getInt("order_count"));
                    map.put("revenue", rs.getDouble("revenue"));
                    map.put("avgOrderValue", rs.getDouble("avg_order_value"));
                    revenueByYear.add(map);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
            System.out.println("Lỗi khi lấy doanh thu theo năm: " + e.getMessage());
        }
        return revenueByYear;
    }

    // 3. Lấy số lượng đơn hàng theo trạng thái chi tiết
    public List<Map<String, Object>> getOrdersByStatus(String startDate, String endDate) {
        List<Map<String, Object>> ordersByStatus = new ArrayList<>();
        String sql = "SELECT o.status, " +
                     "COUNT(o.id) AS count, " +
                     "COALESCE(SUM(o.total), 0) AS total_value " +
                     "FROM `order` o " +
                     "WHERE o.created_at BETWEEN ? AND ? " +
                     "GROUP BY o.status " +
                     "ORDER BY count DESC";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, startDate);
            ps.setString(2, endDate);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Map<String, Object> map = new HashMap<>();
                    map.put("status", rs.getString("status"));
                    map.put("count", rs.getInt("count"));
                    map.put("totalValue", rs.getDouble("total_value"));
                    ordersByStatus.add(map);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
            System.out.println("Lỗi khi lấy đơn hàng theo trạng thái: " + e.getMessage());
        }
        return ordersByStatus;
    }

    // 4. Lấy top sản phẩm bán chạy nhất với chi tiết
    public List<Map<String, Object>> getTopProducts(String startDate, String endDate) {
        List<Map<String, Object>> topProducts = new ArrayList<>();
        String sql = "SELECT p.id, p.name, p.price, " +
                     "SUM(od.quantity) AS total_sold, " +
                     "SUM(od.quantity * od.price) AS total_revenue, " +
                     "COUNT(DISTINCT o.id) AS order_count " +
                     "FROM order_detail od " +
                     "JOIN `order` o ON od.order_id = o.id " +
                     "JOIN product p ON od.product_id = p.id " +
                     "WHERE o.created_at BETWEEN ? AND ? " +
                     "AND o.status IN ('completed', 'paid', 'shipped') " +
                     "GROUP BY p.id, p.name, p.price " +
                     "ORDER BY total_sold DESC " +
                     "LIMIT 10";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, startDate);
            ps.setString(2, endDate);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Map<String, Object> map = new HashMap<>();
                    map.put("id", rs.getInt("id"));
                    map.put("name", rs.getString("name"));
                    map.put("price", rs.getDouble("price"));
                    map.put("totalSold", rs.getInt("total_sold"));
                    map.put("totalRevenue", rs.getDouble("total_revenue"));
                    map.put("orderCount", rs.getInt("order_count"));
                    topProducts.add(map);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
            System.out.println("Lỗi khi lấy top sản phẩm: " + e.getMessage());
        }
        return topProducts;
    }

    // 5. Lấy tổng số lượng sản phẩm trong kho với chi tiết
    public Map<String, Object> getInventorySummary() {
        Map<String, Object> summary = new HashMap<>();
        String sql = "SELECT " +
                     "COUNT(*) AS total_products, " +
                     "SUM(stock) AS total_stock, " +
                     "COUNT(CASE WHEN stock = 0 THEN 1 END) AS out_of_stock, " +
                     "COUNT(CASE WHEN stock <= 10 AND stock > 0 THEN 1 END) AS low_stock, " +
                     "AVG(price) AS avg_price " +
                     "FROM product " +
                     "WHERE status = 'active'";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            if (rs.next()) {
                summary.put("totalProducts", rs.getInt("total_products"));
                summary.put("totalStock", rs.getInt("total_stock"));
                summary.put("outOfStock", rs.getInt("out_of_stock"));
                summary.put("lowStock", rs.getInt("low_stock"));
                summary.put("avgPrice", rs.getDouble("avg_price"));
            }
        } catch (SQLException e) {
            e.printStackTrace();
            System.out.println("Lỗi khi lấy thống kê kho: " + e.getMessage());
        }
        return summary;
    }

    // 6. Lấy thống kê người dùng theo vai trò
    public List<Map<String, Object>> getUsersByRole() {
        List<Map<String, Object>> usersByRole = new ArrayList<>();
        String sql = "SELECT role, COUNT(*) AS count, " +
                     "COUNT(CASE WHEN created_at >= DATE_SUB(NOW(), INTERVAL 30 DAY) THEN 1 END) AS new_users " +
                     "FROM user " +
                     "GROUP BY role " +
                     "ORDER BY count DESC";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                Map<String, Object> map = new HashMap<>();
                map.put("role", rs.getString("role"));
                map.put("count", rs.getInt("count"));
                map.put("newUsers", rs.getInt("new_users"));
                usersByRole.add(map);
            }
        } catch (SQLException e) {
            e.printStackTrace();
            System.out.println("Lỗi khi lấy thống kê người dùng: " + e.getMessage());
        }
        return usersByRole;
    }

    // 7. Lấy thống kê tổng quan
    public Map<String, Object> getDashboardSummary(String startDate, String endDate) {
        Map<String, Object> summary = new HashMap<>();
        
        // Thống kê đơn hàng
        String orderSql = "SELECT " +
                         "COUNT(*) AS total_orders, " +
                         "COUNT(CASE WHEN status IN ('completed', 'paid', 'shipped') THEN 1 END) AS completed_orders, " +
                         "COALESCE(SUM(CASE WHEN status IN ('completed', 'paid', 'shipped') THEN total ELSE 0 END), 0) AS total_revenue, " +
                         "COALESCE(AVG(CASE WHEN status IN ('completed', 'paid', 'shipped') THEN total ELSE NULL END), 0) AS avg_order_value " +
                         "FROM `order` " +
                         "WHERE created_at BETWEEN ? AND ?";
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(orderSql)) {
            ps.setString(1, startDate);
            ps.setString(2, endDate);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    summary.put("totalOrders", rs.getInt("total_orders"));
                    summary.put("completedOrders", rs.getInt("completed_orders"));
                    summary.put("totalRevenue", rs.getDouble("total_revenue"));
                    summary.put("avgOrderValue", rs.getDouble("avg_order_value"));
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
            System.out.println("Lỗi khi lấy thống kê tổng quan: " + e.getMessage());
        }
        
        // Thống kê sản phẩm
        Map<String, Object> inventorySummary = getInventorySummary();
        summary.putAll(inventorySummary);
        
        // Thống kê người dùng
        String userSql = "SELECT COUNT(*) AS total_users, " +
                        "COUNT(CASE WHEN created_at >= DATE_SUB(NOW(), INTERVAL 30 DAY) THEN 1 END) AS new_users " +
                        "FROM user";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(userSql);
             ResultSet rs = ps.executeQuery()) {
            if (rs.next()) {
                summary.put("totalUsers", rs.getInt("total_users"));
                summary.put("newUsers", rs.getInt("new_users"));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        
        return summary;
    }

    // 8. Lấy thống kê theo danh mục
    public List<Map<String, Object>> getRevenueByCategory(String startDate, String endDate) {
        List<Map<String, Object>> revenueByCategory = new ArrayList<>();
        String sql = "SELECT c.name AS category_name, " +
                     "COUNT(DISTINCT o.id) AS order_count, " +
                     "SUM(od.quantity) AS total_sold, " +
                     "COALESCE(SUM(od.quantity * od.price), 0) AS total_revenue " +
                     "FROM order_detail od " +
                     "JOIN `order` o ON od.order_id = o.id " +
                     "JOIN product p ON od.product_id = p.id " +
                     "JOIN category c ON p.category_id = c.id " +
                     "WHERE o.created_at BETWEEN ? AND ? " +
                     "AND o.status IN ('completed', 'paid', 'shipped') " +
                     "GROUP BY c.id, c.name " +
                     "ORDER BY total_revenue DESC";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, startDate);
            ps.setString(2, endDate);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Map<String, Object> map = new HashMap<>();
                    map.put("categoryName", rs.getString("category_name"));
                    map.put("orderCount", rs.getInt("order_count"));
                    map.put("totalSold", rs.getInt("total_sold"));
                    map.put("totalRevenue", rs.getDouble("total_revenue"));
                    revenueByCategory.add(map);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
            System.out.println("Lỗi khi lấy doanh thu theo danh mục: " + e.getMessage());
        }
        return revenueByCategory;
    }

    // 9. Lấy thống kê theo thương hiệu
    public List<Map<String, Object>> getRevenueByBrand(String startDate, String endDate) {
        List<Map<String, Object>> revenueByBrand = new ArrayList<>();
        String sql = "SELECT b.name AS brand_name, " +
                     "COUNT(DISTINCT o.id) AS order_count, " +
                     "SUM(od.quantity) AS total_sold, " +
                     "COALESCE(SUM(od.quantity * od.price), 0) AS total_revenue " +
                     "FROM order_detail od " +
                     "JOIN `order` o ON od.order_id = o.id " +
                     "JOIN product p ON od.product_id = p.id " +
                     "JOIN brand b ON p.brand_id = b.id " +
                     "WHERE o.created_at BETWEEN ? AND ? " +
                     "AND o.status IN ('completed', 'paid', 'shipped') " +
                     "GROUP BY b.id, b.name " +
                     "ORDER BY total_revenue DESC";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, startDate);
            ps.setString(2, endDate);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Map<String, Object> map = new HashMap<>();
                    map.put("brandName", rs.getString("brand_name"));
                    map.put("orderCount", rs.getInt("order_count"));
                    map.put("totalSold", rs.getInt("total_sold"));
                    map.put("totalRevenue", rs.getDouble("total_revenue"));
                    revenueByBrand.add(map);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
            System.out.println("Lỗi khi lấy doanh thu theo thương hiệu: " + e.getMessage());
        }
        return revenueByBrand;
    }

    // 10. Kiểm tra có dữ liệu đơn hàng không
    public boolean hasOrderData(String startDate, String endDate) {
        String sql = "SELECT COUNT(*) AS orderCount FROM `order` WHERE created_at BETWEEN ? AND ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, startDate);
            ps.setString(2, endDate);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return rs.getInt("orderCount") > 0;
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
            System.out.println("Lỗi khi kiểm tra dữ liệu đơn hàng: " + e.getMessage());
        }
        return false;
    }

    // 11. Lấy tổng doanh thu trong khoảng thời gian
    public double getTotalRevenue(String startDate, String endDate) {
        String sql = "SELECT COALESCE(SUM(total), 0) AS totalRevenue " +
                     "FROM `order` " +
                     "WHERE created_at BETWEEN ? AND ? " +
                     "AND status IN ('completed', 'paid', 'shipped')";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, startDate);
            ps.setString(2, endDate);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return rs.getDouble("totalRevenue");
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
            System.out.println("Lỗi khi lấy tổng doanh thu: " + e.getMessage());
        }
        return 0.0;
    }

    // 12. Lấy thống kê chat support
    public Map<String, Object> getChatStatistics(String startDate, String endDate) {
        Map<String, Object> chatStats = new HashMap<>();
        String sql = "SELECT " +
                     "COUNT(*) AS total_rooms, " +
                     "COUNT(CASE WHEN status = 'active' THEN 1 END) AS active_rooms, " +
                     "COUNT(CASE WHEN status = 'closed' THEN 1 END) AS closed_rooms, " +
                     "COUNT(CASE WHEN status = 'waiting' THEN 1 END) AS waiting_rooms " +
                     "FROM chat_room " +
                     "WHERE created_at BETWEEN ? AND ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, startDate);
            ps.setString(2, endDate);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    chatStats.put("totalRooms", rs.getInt("total_rooms"));
                    chatStats.put("activeRooms", rs.getInt("active_rooms"));
                    chatStats.put("closedRooms", rs.getInt("closed_rooms"));
                    chatStats.put("waitingRooms", rs.getInt("waiting_rooms"));
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
            System.out.println("Lỗi khi lấy thống kê chat: " + e.getMessage());
        }
        return chatStats;
    }
}
