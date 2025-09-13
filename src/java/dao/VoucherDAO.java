package dao;

import model.Voucher;
import java.sql.*;
import java.util.*;
import java.math.BigDecimal;

public class VoucherDAO {
    public List<Voucher> getAllVouchers() {
        List<Voucher> list = new ArrayList<>();
        String sql = "SELECT * FROM voucher ORDER BY created_at DESC";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql);
             ResultSet rs = stmt.executeQuery()) {
            while (rs.next()) {
                list.add(mapVoucher(rs));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    public Voucher getVoucherById(int id) {
        String sql = "SELECT * FROM voucher WHERE id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setInt(1, id);
            ResultSet rs = stmt.executeQuery();
            if (rs.next()) {
                return mapVoucher(rs);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }

    public Voucher getVoucherByCode(String code) {
        String sql = "SELECT * FROM voucher WHERE code = ? AND status = 'active' AND quantity > 0 AND (start_date IS NULL OR start_date <= NOW()) AND (end_date IS NULL OR end_date >= NOW())";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setString(1, code);
            ResultSet rs = stmt.executeQuery();
            if (rs.next()) {
                return mapVoucher(rs);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }

    public boolean addVoucher(Voucher v) {
        String sql = "INSERT INTO voucher (code, description, discount_type, discount_value, min_order_value, max_discount_value, quantity, start_date, end_date, status) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setString(1, v.getCode());
            stmt.setString(2, v.getDescription());
            stmt.setString(3, v.getDiscountType());
            stmt.setBigDecimal(4, v.getDiscountValue());
            stmt.setBigDecimal(5, v.getMinOrderValue());
            stmt.setBigDecimal(6, v.getMaxDiscountValue());
            stmt.setInt(7, v.getQuantity());
            stmt.setTimestamp(8, v.getStartDate() != null ? new Timestamp(v.getStartDate().getTime()) : null);
            stmt.setTimestamp(9, v.getEndDate() != null ? new Timestamp(v.getEndDate().getTime()) : null);
            stmt.setString(10, v.getStatus());
            return stmt.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    public boolean updateVoucher(Voucher v) {
        String sql = "UPDATE voucher SET code=?, description=?, discount_type=?, discount_value=?, min_order_value=?, max_discount_value=?, quantity=?, start_date=?, end_date=?, status=? WHERE id=?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setString(1, v.getCode());
            stmt.setString(2, v.getDescription());
            stmt.setString(3, v.getDiscountType());
            stmt.setBigDecimal(4, v.getDiscountValue());
            stmt.setBigDecimal(5, v.getMinOrderValue());
            stmt.setBigDecimal(6, v.getMaxDiscountValue());
            stmt.setInt(7, v.getQuantity());
            stmt.setTimestamp(8, v.getStartDate() != null ? new Timestamp(v.getStartDate().getTime()) : null);
            stmt.setTimestamp(9, v.getEndDate() != null ? new Timestamp(v.getEndDate().getTime()) : null);
            stmt.setString(10, v.getStatus());
            stmt.setInt(11, v.getId());
            return stmt.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    public boolean deleteVoucher(int id) {
        String sql = "DELETE FROM voucher WHERE id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setInt(1, id);
            return stmt.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    private Voucher mapVoucher(ResultSet rs) throws SQLException {
        Voucher v = new Voucher();
        v.setId(rs.getInt("id"));
        v.setCode(rs.getString("code"));
        v.setDescription(rs.getString("description"));
        v.setDiscountType(rs.getString("discount_type"));
        v.setDiscountValue(rs.getBigDecimal("discount_value"));
        v.setMinOrderValue(rs.getBigDecimal("min_order_value"));
        v.setMaxDiscountValue(rs.getBigDecimal("max_discount_value"));
        v.setQuantity(rs.getInt("quantity"));
        v.setStartDate(rs.getTimestamp("start_date"));
        v.setEndDate(rs.getTimestamp("end_date"));
        v.setStatus(rs.getString("status"));
        v.setCreatedAt(rs.getTimestamp("created_at"));
        return v;
    }
} 