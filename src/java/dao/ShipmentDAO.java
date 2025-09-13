/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/Classes/Class.java to edit this template
 */
package dao;

import java.sql.*;
/**
 *
 * @author khanh
 */
public class ShipmentDAO {
    public void updateShipmentStatus(int orderId, String status) {
        String checkSql = "SELECT id FROM shipment WHERE order_id=?";
        String insertSql = "INSERT INTO shipment (order_id, status) VALUES (?, ?)";
        String updateSql = "UPDATE shipment SET status=? WHERE order_id=?";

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

        } catch (Exception e) {
            e.printStackTrace();
        }
    }
}
