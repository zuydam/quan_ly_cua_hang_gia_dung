package dao;
import model.VariantPrice;
import java.sql.*;
import java.util.*;
import java.math.BigDecimal;
public class VariantPriceDAO {
    public List<VariantPrice> getPriceHistoryByVariantId(int variantId) {
        List<VariantPrice> list = new ArrayList<>();
        String sql = "SELECT * FROM variant_prices WHERE variant_id = ? ORDER BY changed_at DESC";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setInt(1, variantId);
            try (ResultSet rs = stmt.executeQuery()) {
                while (rs.next()) {
                    list.add(map(rs));
                }
            }
        } catch (SQLException e) { e.printStackTrace(); }
        return list;
    }
    public boolean addPriceHistory(VariantPrice price) {
        String sql = "INSERT INTO variant_prices (variant_id, old_price, new_price, change_reason, changed_by, changed_at) VALUES (?, ?, ?, ?, ?, NOW())";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setInt(1, price.getVariantId());
            stmt.setBigDecimal(2, price.getOldPrice());
            stmt.setBigDecimal(3, price.getNewPrice());
            stmt.setString(4, price.getChangeReason());
            stmt.setInt(5, price.getChangedBy());
            return stmt.executeUpdate() > 0;
        } catch (SQLException e) { e.printStackTrace(); }
        return false;
    }
    public BigDecimal getCurrentPriceByVariantId(int variantId) {
        String sql = "SELECT new_price FROM variant_prices WHERE variant_id = ? ORDER BY changed_at DESC LIMIT 1";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setInt(1, variantId);
            try (ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) {
                    return rs.getBigDecimal("new_price");
                }
            }
        } catch (SQLException e) { e.printStackTrace(); }
        return null;
    }
    private VariantPrice map(ResultSet rs) throws SQLException {
        VariantPrice v = new VariantPrice();
        v.setId(rs.getInt("id"));
        v.setVariantId(rs.getInt("variant_id"));
        v.setOldPrice(rs.getBigDecimal("old_price"));
        v.setNewPrice(rs.getBigDecimal("new_price"));
        v.setChangeReason(rs.getString("change_reason"));
        v.setChangedBy(rs.getInt("changed_by"));
        v.setChangedAt(rs.getTimestamp("changed_at"));
        return v;
    }
} 