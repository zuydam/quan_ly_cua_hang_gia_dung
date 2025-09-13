package dao;
import model.VariantInventory;
import java.sql.*;
import java.util.*;
public class VariantInventoryDAO {
    public List<VariantInventory> getInventoryHistoryByVariantId(int variantId) {
        List<VariantInventory> list = new ArrayList<>();
        String sql = "SELECT * FROM variant_inventory WHERE variant_id = ? ORDER BY changed_at DESC";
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
    public boolean addInventoryHistory(VariantInventory inv) {
        String sql = "INSERT INTO variant_inventory (variant_id, old_stock, new_stock, change_reason, changed_by, changed_at) VALUES (?, ?, ?, ?, ?, NOW())";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setInt(1, inv.getVariantId());
            if (inv.getOldStock() != null) stmt.setInt(2, inv.getOldStock());
            else stmt.setNull(2, java.sql.Types.INTEGER);
            if (inv.getNewStock() != null) stmt.setInt(3, inv.getNewStock());
            else stmt.setNull(3, java.sql.Types.INTEGER);
            stmt.setString(4, inv.getChangeReason());
            stmt.setInt(5, inv.getChangedBy());
            return stmt.executeUpdate() > 0;
        } catch (SQLException e) { e.printStackTrace(); }
        return false;
    }
    public Integer getCurrentStockByVariantId(int variantId) {
        String sql = "SELECT new_stock FROM variant_inventory WHERE variant_id = ? ORDER BY changed_at DESC LIMIT 1";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setInt(1, variantId);
            try (ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) {
                    return rs.getInt("new_stock");
                }
            }
        } catch (SQLException e) { e.printStackTrace(); }
        return null;
    }
    private VariantInventory map(ResultSet rs) throws SQLException {
        VariantInventory v = new VariantInventory();
        v.setId(rs.getInt("id"));
        v.setVariantId(rs.getInt("variant_id"));
        v.setOldStock(rs.getInt("old_stock"));
        v.setNewStock(rs.getInt("new_stock"));
        v.setChangeReason(rs.getString("change_reason"));
        v.setChangedBy(rs.getInt("changed_by"));
        v.setChangedAt(rs.getTimestamp("changed_at"));
        return v;
    }
} 