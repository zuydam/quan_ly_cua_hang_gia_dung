package dao;

import model.ChatNotification;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class ChatNotificationDAO {
    // Thêm notification mới
    public int createNotification(ChatNotification n) throws SQLException {
        String sql = "INSERT INTO chat_notification (user_id, chat_room_id, message_id, notification_type) VALUES (?, ?, ?, ?)";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            stmt.setInt(1, n.getUserId());
            stmt.setInt(2, n.getChatRoomId());
            stmt.setInt(3, n.getMessageId());
            stmt.setString(4, n.getNotificationType());
            int affectedRows = stmt.executeUpdate();
            if (affectedRows == 0) throw new SQLException("Creating notification failed, no rows affected.");
            try (ResultSet generatedKeys = stmt.getGeneratedKeys()) {
                if (generatedKeys.next()) return generatedKeys.getInt(1);
                else throw new SQLException("Creating notification failed, no ID obtained.");
            }
        }
    }
    // Lấy tất cả notification của user
    public List<ChatNotification> getNotificationsByUserId(int userId) throws SQLException {
        String sql = "SELECT * FROM chat_notification WHERE user_id = ? ORDER BY created_at DESC";
        List<ChatNotification> list = new ArrayList<>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setInt(1, userId);
            try (ResultSet rs = stmt.executeQuery()) {
                while (rs.next()) list.add(map(rs));
            }
        }
        return list;
    }
    // Lấy thông báo chưa đọc
    public List<ChatNotification> getUnreadNotifications(int userId) throws SQLException {
        String sql = "SELECT * FROM chat_notification WHERE user_id = ? AND is_read = 0 ORDER BY created_at DESC";
        List<ChatNotification> list = new ArrayList<>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setInt(1, userId);
            try (ResultSet rs = stmt.executeQuery()) {
                while (rs.next()) list.add(map(rs));
            }
        }
        return list;
    }
    // Đánh dấu đã đọc
    public boolean markAsRead(int notificationId) throws SQLException {
        String sql = "UPDATE chat_notification SET is_read = 1 WHERE id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setInt(1, notificationId);
            return stmt.executeUpdate() > 0;
        }
    }
    // Helper
    private ChatNotification map(ResultSet rs) throws SQLException {
        ChatNotification n = new ChatNotification();
        n.setId(rs.getInt("id"));
        n.setUserId(rs.getInt("user_id"));
        n.setChatRoomId(rs.getInt("chat_room_id"));
        n.setMessageId(rs.getInt("message_id"));
        n.setNotificationType(rs.getString("notification_type"));
        n.setRead(rs.getBoolean("is_read"));
        n.setCreatedAt(rs.getTimestamp("created_at"));
        return n;
    }
} 