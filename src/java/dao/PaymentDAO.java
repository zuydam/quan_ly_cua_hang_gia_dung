package dao;

import java.sql.*;

public class PaymentDAO {

    public void createPayment(int orderId, String method, String status) {
        String sql = "INSERT INTO payment (order_id, method, status) VALUES (?, ?, ?)";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setInt(1, orderId);
            stmt.setString(2, method);
            stmt.setString(3, status);
            stmt.executeUpdate();

        } catch (SQLException e) {
            e.printStackTrace();
        }
    }

    public void updatePaymentStatus(int orderId, String status) {
        String checkSql = "SELECT id FROM payment WHERE order_id=?";
        String insertSql = "INSERT INTO payment (order_id, status) VALUES (?, ?)";
        String updateSql = "UPDATE payment SET status=? WHERE order_id=?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement checkStmt = conn.prepareStatement(checkSql)) {
            checkStmt.setInt(1, orderId);
            ResultSet rs = checkStmt.executeQuery();
            if (rs.next()) {
                try (PreparedStatement update = conn.prepareStatement(updateSql)) {
                    update.setString(1, status);
                    update.setInt(2, orderId);
                    update.executeUpdate();
                }
            } else {
                try (PreparedStatement insert = conn.prepareStatement(insertSql)) {
                    insert.setInt(1, orderId);
                    insert.setString(2, status);
                    insert.executeUpdate();
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
    }
}
