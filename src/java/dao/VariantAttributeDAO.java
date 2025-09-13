package dao;
import model.VariantAttribute;
import java.sql.*;
import java.util.*;
public class VariantAttributeDAO {
    public List<VariantAttribute> getAttributesByVariantId(int variantId) {
        List<VariantAttribute> list = new ArrayList<>();
        String sql = "SELECT * FROM variant_attributes WHERE variant_id = ? ORDER BY id";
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
    public boolean addAttribute(VariantAttribute attr) {
        String sql = "INSERT INTO variant_attributes (variant_id, attribute_name, attribute_value, created_at, updated_at) VALUES (?, ?, ?, NOW(), NOW())";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setInt(1, attr.getVariantId());
            stmt.setString(2, attr.getAttributeName());
            stmt.setString(3, attr.getAttributeValue());
            return stmt.executeUpdate() > 0;
        } catch (SQLException e) { e.printStackTrace(); }
        return false;
    }
    public boolean updateAttribute(VariantAttribute attr) {
        String sql = "UPDATE variant_attributes SET attribute_name=?, attribute_value=?, updated_at=NOW() WHERE id=?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setString(1, attr.getAttributeName());
            stmt.setString(2, attr.getAttributeValue());
            stmt.setInt(3, attr.getId());
            return stmt.executeUpdate() > 0;
        } catch (SQLException e) { e.printStackTrace(); }
        return false;
    }
    public boolean deleteAttribute(int id) {
        String sql = "DELETE FROM variant_attributes WHERE id=?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setInt(1, id);
            return stmt.executeUpdate() > 0;
        } catch (SQLException e) { e.printStackTrace(); }
        return false;
    }
    private VariantAttribute map(ResultSet rs) throws SQLException {
        VariantAttribute a = new VariantAttribute();
        a.setId(rs.getInt("id"));
        a.setVariantId(rs.getInt("variant_id"));
        a.setAttributeName(rs.getString("attribute_name"));
        a.setAttributeValue(rs.getString("attribute_value"));
        a.setCreatedAt(rs.getTimestamp("created_at"));
        a.setUpdatedAt(rs.getTimestamp("updated_at"));
        return a;
    }
} 