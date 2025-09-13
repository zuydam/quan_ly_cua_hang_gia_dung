package dao;

import model.ChatMessage;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class ChatMessageDAO {
    
    // Tạo tin nhắn mới
    public int createMessage(ChatMessage message) throws SQLException {
        String sql = "INSERT INTO chat_message (chat_room_id, sender_id, message_type, content, file_url, file_name, file_size) " +
                    "VALUES (?, ?, ?, ?, ?, ?, ?)";
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            
            stmt.setInt(1, message.getChatRoomId());
            stmt.setInt(2, message.getSenderId());
            stmt.setString(3, message.getMessageType());
            stmt.setString(4, message.getContent());
            
            if (message.getFileUrl() != null) {
                stmt.setString(5, message.getFileUrl());
            } else {
                stmt.setNull(5, Types.VARCHAR);
            }
            
            if (message.getFileName() != null) {
                stmt.setString(6, message.getFileName());
            } else {
                stmt.setNull(6, Types.VARCHAR);
            }
            
            if (message.getFileSize() != null) {
                stmt.setInt(7, message.getFileSize());
            } else {
                stmt.setNull(7, Types.INTEGER);
            }
            
            int affectedRows = stmt.executeUpdate();
            if (affectedRows == 0) {
                throw new SQLException("Creating message failed, no rows affected.");
            }
            
            try (ResultSet generatedKeys = stmt.getGeneratedKeys()) {
                if (generatedKeys.next()) {
                    return generatedKeys.getInt(1);
                } else {
                    throw new SQLException("Creating message failed, no ID obtained.");
                }
            }
        }
    }
    
    // Lấy tin nhắn theo ID
    public ChatMessage getMessageById(int id) throws SQLException {
        String sql = "SELECT cm.*, u.username as sender_name, u.role as sender_role " +
                    "FROM chat_message cm " +
                    "LEFT JOIN user u ON cm.sender_id = u.id " +
                    "WHERE cm.id = ?";
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setInt(1, id);
            
            try (ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) {
                    return mapResultSetToChatMessage(rs);
                }
            }
        }
        return null;
    }
    
    // Lấy tất cả tin nhắn trong chat room
    public List<ChatMessage> getMessagesByChatRoomId(int chatRoomId) throws SQLException {
        String sql = "SELECT cm.*, u.username as sender_name, u.role as sender_role " +
                    "FROM chat_message cm " +
                    "LEFT JOIN user u ON cm.sender_id = u.id " +
                    "WHERE cm.chat_room_id = ? " +
                    "ORDER BY cm.created_at ASC";
        
        List<ChatMessage> messages = new ArrayList<>();
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setInt(1, chatRoomId);
            
            try (ResultSet rs = stmt.executeQuery()) {
                while (rs.next()) {
                    messages.add(mapResultSetToChatMessage(rs));
                }
            }
        }
        return messages;
    }
    
    // Lấy tin nhắn mới nhất trong chat room
    public ChatMessage getLastMessageByChatRoomId(int chatRoomId) throws SQLException {
        String sql = "SELECT cm.*, u.username as sender_name, u.role as sender_role " +
                    "FROM chat_message cm " +
                    "LEFT JOIN user u ON cm.sender_id = u.id " +
                    "WHERE cm.chat_room_id = ? " +
                    "ORDER BY cm.created_at DESC LIMIT 1";
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setInt(1, chatRoomId);
            
            try (ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) {
                    return mapResultSetToChatMessage(rs);
                }
            }
        }
        return null;
    }
    
    // Lấy tin nhắn chưa đọc cho user
    public List<ChatMessage> getUnreadMessagesForUser(int userId, int chatRoomId) throws SQLException {
        String sql = "SELECT cm.*, u.username as sender_name, u.role as sender_role " +
                    "FROM chat_message cm " +
                    "LEFT JOIN user u ON cm.sender_id = u.id " +
                    "WHERE cm.chat_room_id = ? AND cm.sender_id != ? AND cm.is_read = 0 " +
                    "ORDER BY cm.created_at ASC";
        
        List<ChatMessage> messages = new ArrayList<>();
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setInt(1, chatRoomId);
            stmt.setInt(2, userId);
            
            try (ResultSet rs = stmt.executeQuery()) {
                while (rs.next()) {
                    messages.add(mapResultSetToChatMessage(rs));
                }
            }
        }
        return messages;
    }
    
    // Đánh dấu tin nhắn đã đọc
    public boolean markMessageAsRead(int messageId) throws SQLException {
        String sql = "UPDATE chat_message SET is_read = 1 WHERE id = ?";
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setInt(1, messageId);
            
            return stmt.executeUpdate() > 0;
        }
    }
    
    // Đánh dấu tất cả tin nhắn trong chat room đã đọc cho user
    public boolean markAllMessagesAsRead(int chatRoomId, int userId) throws SQLException {
        String sql = "UPDATE chat_message SET is_read = 1 " +
                    "WHERE chat_room_id = ? AND sender_id != ? AND is_read = 0";
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setInt(1, chatRoomId);
            stmt.setInt(2, userId);
            
            return stmt.executeUpdate() > 0;
        }
    }
    
    // Lấy số tin nhắn chưa đọc cho user
    public int getUnreadMessageCount(int userId, int chatRoomId) throws SQLException {
        String sql = "SELECT COUNT(*) FROM chat_message " +
                    "WHERE chat_room_id = ? AND sender_id != ? AND is_read = 0";
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setInt(1, chatRoomId);
            stmt.setInt(2, userId);
            
            try (ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) {
                    return rs.getInt(1);
                }
            }
        }
        return 0;
    }
    
    // Lấy tin nhắn theo khoảng thời gian
    public List<ChatMessage> getMessagesByTimeRange(int chatRoomId, Timestamp startTime, Timestamp endTime) throws SQLException {
        String sql = "SELECT cm.*, u.username as sender_name, u.role as sender_role " +
                    "FROM chat_message cm " +
                    "LEFT JOIN user u ON cm.sender_id = u.id " +
                    "WHERE cm.chat_room_id = ? AND cm.created_at BETWEEN ? AND ? " +
                    "ORDER BY cm.created_at ASC";
        
        List<ChatMessage> messages = new ArrayList<>();
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setInt(1, chatRoomId);
            stmt.setTimestamp(2, startTime);
            stmt.setTimestamp(3, endTime);
            
            try (ResultSet rs = stmt.executeQuery()) {
                while (rs.next()) {
                    messages.add(mapResultSetToChatMessage(rs));
                }
            }
        }
        return messages;
    }
    
    // Xóa tin nhắn
    public boolean deleteMessage(int messageId) throws SQLException {
        String sql = "DELETE FROM chat_message WHERE id = ?";
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setInt(1, messageId);
            
            return stmt.executeUpdate() > 0;
        }
    }
    
    // Lấy tin nhắn theo loại
    public List<ChatMessage> getMessagesByType(int chatRoomId, String messageType) throws SQLException {
        String sql = "SELECT cm.*, u.username as sender_name, u.role as sender_role " +
                    "FROM chat_message cm " +
                    "LEFT JOIN user u ON cm.sender_id = u.id " +
                    "WHERE cm.chat_room_id = ? AND cm.message_type = ? " +
                    "ORDER BY cm.created_at DESC";
        
        List<ChatMessage> messages = new ArrayList<>();
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setInt(1, chatRoomId);
            stmt.setString(2, messageType);
            
            try (ResultSet rs = stmt.executeQuery()) {
                while (rs.next()) {
                    messages.add(mapResultSetToChatMessage(rs));
                }
            }
        }
        return messages;
    }
    
    // Helper method để map ResultSet thành ChatMessage object
    private ChatMessage mapResultSetToChatMessage(ResultSet rs) throws SQLException {
        ChatMessage message = new ChatMessage();
        message.setId(rs.getInt("id"));
        message.setChatRoomId(rs.getInt("chat_room_id"));
        message.setSenderId(rs.getInt("sender_id"));
        
        // Đảm bảo các trường không bị null
        String messageType = rs.getString("message_type");
        message.setMessageType(messageType != null ? messageType : "text");
        
        String content = rs.getString("content");
        message.setContent(content != null ? content : "");
        
        String fileUrl = rs.getString("file_url");
        message.setFileUrl(fileUrl != null ? fileUrl : "");
        
        String fileName = rs.getString("file_name");
        message.setFileName(fileName != null ? fileName : "");
        
        message.setFileSize(rs.getObject("file_size") != null ? rs.getInt("file_size") : 0);
        message.setRead(rs.getBoolean("is_read"));
        
        Timestamp createdAt = rs.getTimestamp("created_at");
        message.setCreatedAt(createdAt != null ? createdAt : null);
        
        // Các trường join từ bảng user
        String senderName = rs.getString("sender_name");
        String senderRole = rs.getString("sender_role");
        if (senderName == null || senderName.trim().isEmpty()) {
            if (senderRole != null && senderRole.equals("customer")) {
                senderName = "Khách";
            } else {
                senderName = "Nhân viên";
            }
        }
        message.setSenderName(senderName);
        message.setSenderRole(senderRole != null ? senderRole : "customer");
        
        return message;
    }
} 