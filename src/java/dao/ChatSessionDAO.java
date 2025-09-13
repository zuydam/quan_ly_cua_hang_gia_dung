package dao;

import model.ChatSession;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class ChatSessionDAO {
    // Thêm phiên chat mới
    public int createSession(ChatSession session) throws SQLException {
        String sql = "INSERT INTO chat_session (chat_room_id, user_id, employee_id, status) VALUES (?, ?, ?, ?)";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            stmt.setInt(1, session.getChatRoomId());
            stmt.setInt(2, session.getUserId());
            if (session.getEmployeeId() != null) stmt.setInt(3, session.getEmployeeId());
            else stmt.setNull(3, Types.INTEGER);
            stmt.setString(4, session.getStatus());
            int affectedRows = stmt.executeUpdate();
            if (affectedRows == 0) throw new SQLException("Creating session failed, no rows affected.");
            try (ResultSet generatedKeys = stmt.getGeneratedKeys()) {
                if (generatedKeys.next()) return generatedKeys.getInt(1);
                else throw new SQLException("Creating session failed, no ID obtained.");
            }
        }
    }
    // Lấy phiên chat theo id
    public ChatSession getSessionById(int id) throws SQLException {
        String sql = "SELECT * FROM chat_session WHERE id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setInt(1, id);
            try (ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) return map(rs);
            }
        }
        return null;
    }
    // Lấy các phiên chat theo user
    public List<ChatSession> getSessionsByUserId(int userId) throws SQLException {
        String sql = "SELECT * FROM chat_session WHERE user_id = ? ORDER BY start_time DESC";
        List<ChatSession> list = new ArrayList<>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setInt(1, userId);
            try (ResultSet rs = stmt.executeQuery()) {
                while (rs.next()) list.add(map(rs));
            }
        }
        return list;
    }
    // Cập nhật trạng thái phiên chat
    public boolean updateSessionStatus(int sessionId, String status) throws SQLException {
        String sql = "UPDATE chat_session SET status = ? WHERE id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setString(1, status);
            stmt.setInt(2, sessionId);
            return stmt.executeUpdate() > 0;
        }
    }
    // Kết thúc phiên chat
    public boolean endSession(int sessionId) throws SQLException {
        String sql = "UPDATE chat_session SET status = 'ended', end_time = NOW() WHERE id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setInt(1, sessionId);
            return stmt.executeUpdate() > 0;
        }
    }
    // Helper
    private ChatSession map(ResultSet rs) throws SQLException {
        ChatSession s = new ChatSession();
        s.setId(rs.getInt("id"));
        s.setChatRoomId(rs.getInt("chat_room_id"));
        s.setUserId(rs.getInt("user_id"));
        int empId = rs.getInt("employee_id");
        s.setEmployeeId(rs.wasNull() ? null : empId);
        s.setStartTime(rs.getTimestamp("start_time"));
        s.setEndTime(rs.getTimestamp("end_time"));
        s.setStatus(rs.getString("status"));
        return s;
    }
} 