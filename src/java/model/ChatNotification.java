package model;

import java.sql.Timestamp;

public class ChatNotification {
    private int id;
    private int userId;
    private int chatRoomId;
    private int messageId;
    private String notificationType; // new_message, room_assigned, room_closed
    private boolean isRead;
    private Timestamp createdAt;
    
    // Additional fields for display
    private String senderName;
    private String messagePreview;
    private String chatRoomTitle;

    public ChatNotification() {
    }

    public ChatNotification(int userId, int chatRoomId, int messageId, String notificationType) {
        this.userId = userId;
        this.chatRoomId = chatRoomId;
        this.messageId = messageId;
        this.notificationType = notificationType;
        this.isRead = false;
    }

    // Getters and Setters
    public int getId() {
        return id;
    }

    public void setId(int id) {
        this.id = id;
    }

    public int getUserId() {
        return userId;
    }

    public void setUserId(int userId) {
        this.userId = userId;
    }

    public int getChatRoomId() {
        return chatRoomId;
    }

    public void setChatRoomId(int chatRoomId) {
        this.chatRoomId = chatRoomId;
    }

    public int getMessageId() {
        return messageId;
    }

    public void setMessageId(int messageId) {
        this.messageId = messageId;
    }

    public String getNotificationType() {
        return notificationType;
    }

    public void setNotificationType(String notificationType) {
        this.notificationType = notificationType;
    }

    public boolean isRead() {
        return isRead;
    }

    public void setRead(boolean read) {
        isRead = read;
    }

    public Timestamp getCreatedAt() {
        return createdAt;
    }

    public void setCreatedAt(Timestamp createdAt) {
        this.createdAt = createdAt;
    }

    public String getSenderName() {
        return senderName;
    }

    public void setSenderName(String senderName) {
        this.senderName = senderName;
    }

    public String getMessagePreview() {
        return messagePreview;
    }

    public void setMessagePreview(String messagePreview) {
        this.messagePreview = messagePreview;
    }

    public String getChatRoomTitle() {
        return chatRoomTitle;
    }

    public void setChatRoomTitle(String chatRoomTitle) {
        this.chatRoomTitle = chatRoomTitle;
    }

    // Helper methods
    public boolean isNewMessageNotification() {
        return "new_message".equals(notificationType);
    }

    public boolean isRoomAssignedNotification() {
        return "room_assigned".equals(notificationType);
    }

    public boolean isRoomClosedNotification() {
        return "room_closed".equals(notificationType);
    }

    public String getNotificationText() {
        switch (notificationType) {
            case "new_message":
                return senderName + " đã gửi tin nhắn mới";
            case "room_assigned":
                return "Bạn đã được phân công hỗ trợ chat";
            case "room_closed":
                return "Cuộc trò chuyện đã kết thúc";
            default:
                return "Thông báo mới";
        }
    }

    @Override
    public String toString() {
        return "ChatNotification{" +
                "id=" + id +
                ", userId=" + userId +
                ", chatRoomId=" + chatRoomId +
                ", messageId=" + messageId +
                ", notificationType='" + notificationType + '\'' +
                ", isRead=" + isRead +
                ", createdAt=" + createdAt +
                '}';
    }
} 