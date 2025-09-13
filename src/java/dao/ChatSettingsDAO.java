package dao;

import model.ChatSettings;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class ChatSettingsDAO {
    // Lấy setting theo key
    public ChatSettings getSetting(String key) throws SQLException {
        String sql = "SELECT * FROM chat_settings WHERE setting_key = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setString(1, key);
            try (ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) return map(rs);
            }
        }
        return null;
    }
    // Cập nhật setting
    public boolean updateSetting(String key, String value) throws SQLException {
        String sql = "UPDATE chat_settings SET setting_value = ?, updated_at = NOW() WHERE setting_key = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setString(1, value);
            stmt.setString(2, key);
            return stmt.executeUpdate() > 0;
        }
    }
    // Lấy tất cả setting
    public List<ChatSettings> getAllSettings() throws SQLException {
        String sql = "SELECT * FROM chat_settings ORDER BY setting_key ASC";
        List<ChatSettings> list = new ArrayList<>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql);
             ResultSet rs = stmt.executeQuery()) {
            while (rs.next()) list.add(map(rs));
        }
        return list;
    }
    // Helper
    private ChatSettings map(ResultSet rs) throws SQLException {
        ChatSettings s = new ChatSettings();
        s.setId(rs.getInt("id"));
        s.setSettingKey(rs.getString("setting_key"));
        s.setSettingValue(rs.getString("setting_value"));
        s.setDescription(rs.getString("description"));
        s.setUpdatedAt(rs.getTimestamp("updated_at"));
        return s;
    }
} 