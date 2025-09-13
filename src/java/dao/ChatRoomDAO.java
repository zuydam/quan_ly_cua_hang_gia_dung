package dao;

import model.ChatRoom;
import dao.DBConnection;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class ChatRoomDAO {
    
    // Tạo chat room mới
    public int createChatRoom(ChatRoom chatRoom) throws SQLException {
        String sql = "INSERT INTO chat_room (user_id, employee_id, status) VALUES (?, ?, ?)";
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            
            stmt.setInt(1, chatRoom.getUserId());
            if (chatRoom.getEmployeeId() != null) {
                stmt.setInt(2, chatRoom.getEmployeeId());
            } else {
                stmt.setNull(2, Types.INTEGER);
            }
            stmt.setString(3, chatRoom.getStatus());
            
            int affectedRows = stmt.executeUpdate();
            if (affectedRows == 0) {
                throw new SQLException("Creating chat room failed, no rows affected.");
            }
            
            try (ResultSet generatedKeys = stmt.getGeneratedKeys()) {
                if (generatedKeys.next()) {
                    return generatedKeys.getInt(1);
                } else {
                    throw new SQLException("Creating chat room failed, no ID obtained.");
                }
            }
        }
    }
    
    // Lấy chat room theo ID
    public ChatRoom getChatRoomById(int id) throws SQLException {
        String sql = "SELECT cr.*, u.username as user_name, e.username as employee_name " +
                    "FROM chat_room cr " +
                    "LEFT JOIN user u ON cr.user_id = u.id " +
                    "LEFT JOIN user e ON cr.employee_id = e.id " +
                    "WHERE cr.id = ?";
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setInt(1, id);
            
            try (ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) {
                    return mapResultSetToChatRoom(rs);
                }
            }
        }
        return null;
    }
    
    // Lấy chat room theo user ID
    public ChatRoom getChatRoomByUserId(int userId) throws SQLException {
        String sql = "SELECT cr.*, u.username as user_name, e.username as employee_name " +
                    "FROM chat_room cr " +
                    "LEFT JOIN user u ON cr.user_id = u.id " +
                    "LEFT JOIN user e ON cr.employee_id = e.id " +
                    "WHERE cr.user_id = ? AND cr.status != 'closed' " +
                    "ORDER BY cr.created_at DESC LIMIT 1";
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setInt(1, userId);
            
            try (ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) {
                    return mapResultSetToChatRoom(rs);
                }
            }
        }
        return null;
    }
    
    // Lấy tất cả chat rooms cho employee
    public List<ChatRoom> getChatRoomsForEmployee(int employeeId) throws SQLException {
        String sql = "SELECT cr.*, u.username as user_name, e.username as employee_name, " +
                    "(SELECT COUNT(*) FROM chat_message cm WHERE cm.chat_room_id = cr.id AND cm.is_read = 0 AND cm.sender_id != ?) as unread_count, " +
                    "(SELECT cm.content FROM chat_message cm WHERE cm.chat_room_id = cr.id ORDER BY cm.created_at DESC LIMIT 1) as last_message, " +
                    "(SELECT cm.created_at FROM chat_message cm WHERE cm.chat_room_id = cr.id ORDER BY cm.created_at DESC LIMIT 1) as last_message_time " +
                    "FROM chat_room cr " +
                    "LEFT JOIN user u ON cr.user_id = u.id " +
                    "LEFT JOIN user e ON cr.employee_id = e.id " +
                    // Sửa điều kiện WHERE để lấy cả chat room chưa phân công (status = 'waiting') hoặc đã phân công cho employee này (status != 'closed')
                    "WHERE (cr.employee_id = ? AND cr.status != 'closed') OR (cr.employee_id IS NULL AND cr.status = 'waiting') " +
                    "ORDER BY last_message_time DESC";
        
        List<ChatRoom> chatRooms = new ArrayList<>();
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setInt(1, employeeId);
            stmt.setInt(2, employeeId);
            
            try (ResultSet rs = stmt.executeQuery()) {
                while (rs.next()) {
                    chatRooms.add(mapResultSetToChatRoom(rs));
                }
            }
        }
        return chatRooms;
    }
    
    // Lấy tất cả chat rooms đang chờ
    public List<ChatRoom> getWaitingChatRooms() throws SQLException {
        String sql = "SELECT cr.*, u.username as user_name, e.username as employee_name " +
                    "FROM chat_room cr " +
                    "LEFT JOIN user u ON cr.user_id = u.id " +
                    "LEFT JOIN user e ON cr.employee_id = e.id " +
                    "WHERE cr.status = 'waiting' " +
                    "ORDER BY cr.created_at ASC";
        
        List<ChatRoom> chatRooms = new ArrayList<>();
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            try (ResultSet rs = stmt.executeQuery()) {
                while (rs.next()) {
                    chatRooms.add(mapResultSetToChatRoom(rs));
                }
            }
        }
        return chatRooms;
    }
    
    // Cập nhật trạng thái chat room
    public boolean updateChatRoomStatus(int chatRoomId, String status) throws SQLException {
        String sql = "UPDATE chat_room SET status = ? WHERE id = ?";
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setString(1, status);
            stmt.setInt(2, chatRoomId);
            
            return stmt.executeUpdate() > 0;
        }
    }
    
    // Gán employee cho chat room
    public boolean assignEmployeeToChatRoom(int chatRoomId, int employeeId) throws SQLException {
        String sql = "UPDATE chat_room SET employee_id = ?, status = 'active' WHERE id = ?";
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setInt(1, employeeId);
            stmt.setInt(2, chatRoomId);
            
            return stmt.executeUpdate() > 0;
        }
    }
    
    // Đóng chat room
    public boolean closeChatRoom(int chatRoomId) throws SQLException {
        String sql = "UPDATE chat_room SET status = 'closed', closed_at = NOW() WHERE id = ?";
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setInt(1, chatRoomId);
            
            return stmt.executeUpdate() > 0;
        }
    }
    
    // Lấy số lượng chat rooms đang hoạt động của employee
    public int getActiveChatRoomCount(int employeeId) throws SQLException {
        String sql = "SELECT COUNT(*) FROM chat_room WHERE employee_id = ? AND status = 'active'";
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setInt(1, employeeId);
            
            try (ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) {
                    return rs.getInt(1);
                }
            }
        }
        return 0;
    }
    
    // Lấy employee có ít chat rooms nhất
    public Integer getAvailableEmployee() throws SQLException {
        String sql = "SELECT u.id FROM user u " +
                    "WHERE u.role = 'employee' " +
                    "AND (SELECT COUNT(*) FROM chat_room cr WHERE cr.employee_id = u.id AND cr.status = 'active') < 5 " +
                    "ORDER BY (SELECT COUNT(*) FROM chat_room cr WHERE cr.employee_id = u.id AND cr.status = 'active') ASC " +
                    "LIMIT 1";
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            try (ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) {
                    return rs.getInt(1);
                }
            }
        }
        return null;
    }
    
    // Helper method để map ResultSet thành ChatRoom object
    private ChatRoom mapResultSetToChatRoom(ResultSet rs) throws SQLException {
        ChatRoom chatRoom = new ChatRoom();
        chatRoom.setId(rs.getInt("id"));
        chatRoom.setUserId(rs.getInt("user_id"));
        
        int employeeId = rs.getInt("employee_id");
        if (!rs.wasNull()) {
            chatRoom.setEmployeeId(employeeId);
        }
        
        chatRoom.setStatus(rs.getString("status"));
        chatRoom.setCreatedAt(rs.getTimestamp("created_at"));
        chatRoom.setClosedAt(rs.getTimestamp("closed_at"));
        chatRoom.setUserName(rs.getString("user_name"));
        chatRoom.setEmployeeName(rs.getString("employee_name"));
        
        // Additional fields
        try {
            chatRoom.setUnreadCount(rs.getInt("unread_count"));
        } catch (SQLException e) {
            // Field doesn't exist in this query
        }
        
        try {
            chatRoom.setLastMessage(rs.getString("last_message"));
        } catch (SQLException e) {
            // Field doesn't exist in this query
        }
        
        try {
            chatRoom.setLastMessageTime(rs.getTimestamp("last_message_time"));
        } catch (SQLException e) {
            // Field doesn't exist in this query
        }
        
        return chatRoom;
    }
} 