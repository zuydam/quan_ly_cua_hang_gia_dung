package controller;

import dao.ChatRoomDAO;
import dao.ChatMessageDAO;
import model.ChatRoom;
import model.ChatMessage;
import model.User;
import com.google.gson.Gson;
import com.google.gson.JsonObject;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.MultipartConfig;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import jakarta.servlet.http.Part;

import java.io.IOException;
import java.io.PrintWriter;
import java.sql.SQLException;
import java.sql.Timestamp;
import java.util.List;
import java.util.UUID;

@WebServlet(name = "ChatServlet", urlPatterns = {"/chat/*"})
@MultipartConfig(
    fileSizeThreshold = 1024 * 1024, // 1 MB
    maxFileSize = 1024 * 1024 * 5,   // 5 MB
    maxRequestSize = 1024 * 1024 * 10 // 10 MB
)
public class ChatServlet extends HttpServlet {
    private ChatRoomDAO chatRoomDAO;
    private ChatMessageDAO chatMessageDAO;
    private Gson gson;

    @Override
    public void init() throws ServletException {
        chatRoomDAO = new ChatRoomDAO();
        chatMessageDAO = new ChatMessageDAO();
        gson = new Gson();
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        String pathInfo = request.getPathInfo();
        if (pathInfo == null) {
            pathInfo = "/";
        }

        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("currentUser") == null) {
            response.sendError(HttpServletResponse.SC_UNAUTHORIZED, "User not logged in");
            return;
        }

        User user = (User) session.getAttribute("currentUser");
        
        try {
            switch (pathInfo) {
                case "/room":
                    getChatRoom(request, response, user);
                    break;
                case "/messages":
                    getMessages(request, response, user);
                    break;
                case "/unread":
                    getUnreadCount(request, response, user);
                    break;
                default:
                    response.sendError(HttpServletResponse.SC_NOT_FOUND);
            }
        } catch (SQLException e) {
            e.printStackTrace();
            response.sendError(HttpServletResponse.SC_INTERNAL_SERVER_ERROR, "Database error");
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        String pathInfo = request.getPathInfo();
        if (pathInfo == null) {
            pathInfo = "/";
        }

        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("currentUser") == null) {
            response.sendError(HttpServletResponse.SC_UNAUTHORIZED, "User not logged in");
            return;
        }

        User user = (User) session.getAttribute("currentUser");
        
        try {
            switch (pathInfo) {
                case "/start":
                    startChat(request, response, user);
                    break;
                case "/send":
                    sendMessage(request, response, user);
                    break;
                case "/read":
                    markAsRead(request, response, user);
                    break;
                default:
                    response.sendError(HttpServletResponse.SC_NOT_FOUND);
            }
        } catch (SQLException e) {
            e.printStackTrace();
            response.sendError(HttpServletResponse.SC_INTERNAL_SERVER_ERROR, "Database error");
        }
    }

    private void getChatRoom(HttpServletRequest request, HttpServletResponse response, User user) 
            throws SQLException, IOException {
        
        ChatRoom chatRoom = chatRoomDAO.getChatRoomByUserId(user.getId());
        
        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");
        
        PrintWriter out = response.getWriter();
        if (chatRoom != null) {
            out.print(gson.toJson(chatRoom));
        } else {
            JsonObject json = new JsonObject();
            json.addProperty("message", "No active chat room found");
            out.print(json.toString());
        }
        out.flush();
    }

    private void getMessages(HttpServletRequest request, HttpServletResponse response, User user) 
            throws SQLException, IOException {
        
        String chatRoomIdStr = request.getParameter("chatRoomId");
        if (chatRoomIdStr == null) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Chat room ID required");
            return;
        }

        int chatRoomId = Integer.parseInt(chatRoomIdStr);
        List<ChatMessage> messages = chatMessageDAO.getMessagesByChatRoomId(chatRoomId);
        
        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");
        
        PrintWriter out = response.getWriter();
        out.print(gson.toJson(messages));
        out.flush();
    }

    private void getUnreadCount(HttpServletRequest request, HttpServletResponse response, User user) 
            throws SQLException, IOException {
        
        String chatRoomIdStr = request.getParameter("chatRoomId");
        if (chatRoomIdStr == null) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Chat room ID required");
            return;
        }

        int chatRoomId = Integer.parseInt(chatRoomIdStr);
        int unreadCount = chatMessageDAO.getUnreadMessageCount(user.getId(), chatRoomId);
        
        JsonObject json = new JsonObject();
        json.addProperty("unreadCount", unreadCount);
        
        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");
        
        PrintWriter out = response.getWriter();
        out.print(json.toString());
        out.flush();
    }

    private void startChat(HttpServletRequest request, HttpServletResponse response, User user) 
            throws SQLException, IOException {
        
        // Kiểm tra xem user đã có chat room chưa
        ChatRoom existingRoom = chatRoomDAO.getChatRoomByUserId(user.getId());
        
        if (existingRoom != null) {
            // Trả về chat room hiện tại
            response.setContentType("application/json");
            response.setCharacterEncoding("UTF-8");
            
            PrintWriter out = response.getWriter();
            out.print(gson.toJson(existingRoom));
            out.flush();
            return;
        }

        // Tạo chat room mới
        ChatRoom newRoom = new ChatRoom(user.getId());
        int roomId = chatRoomDAO.createChatRoom(newRoom);
        
        // Lấy chat room vừa tạo
        ChatRoom createdRoom = chatRoomDAO.getChatRoomById(roomId);
        
        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");
        
        PrintWriter out = response.getWriter();
        out.print(gson.toJson(createdRoom));
        out.flush();
    }

    private void sendMessage(HttpServletRequest request, HttpServletResponse response, User user) 
            throws SQLException, IOException, ServletException {
        String chatRoomIdStr = request.getParameter("chatRoomId");
        String content = request.getParameter("content");
        String messageType = request.getParameter("messageType");
        int chatRoomId;
        if (content == null || content.trim().isEmpty()) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Content required");
            return;
        }
        if (chatRoomIdStr == null) {
            // Nếu không có chatRoomId, tự động lấy hoặc tạo phòng chat cho user
            ChatRoom chatRoom = chatRoomDAO.getChatRoomByUserId(user.getId());
            if (chatRoom == null) {
                int newRoomId = chatRoomDAO.createChatRoom(new ChatRoom(user.getId()));
                chatRoom = chatRoomDAO.getChatRoomById(newRoomId);
            }
            chatRoomId = chatRoom.getId();
        } else {
            chatRoomId = Integer.parseInt(chatRoomIdStr);
        }
        if (messageType == null) {
            messageType = "text";
        }
        ChatMessage message = new ChatMessage(chatRoomId, user.getId(), content, messageType);
        // Xử lý file upload nếu có (chỉ khi là multipart)
        if (request.getContentType() != null && request.getContentType().toLowerCase().startsWith("multipart/")) {
        Part filePart = request.getPart("file");
        if (filePart != null && filePart.getSize() > 0) {
            String fileName = getSubmittedFileName(filePart);
            String fileExtension = getFileExtension(fileName);
            if (isAllowedFileType(fileExtension)) {
                String uploadPath = getServletContext().getRealPath("/uploads/chat/");
                    String uniqueFileName = java.util.UUID.randomUUID().toString() + "." + fileExtension;
                java.io.File uploadDir = new java.io.File(uploadPath);
                if (!uploadDir.exists()) {
                    uploadDir.mkdirs();
                }
                filePart.write(uploadPath + uniqueFileName);
                message.setFileUrl("/uploads/chat/" + uniqueFileName);
                }
            }
        }
        // Lưu tin nhắn
        chatMessageDAO.createMessage(message);
        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");
        PrintWriter out = response.getWriter();
        out.print("{\"success\":true}");
        out.flush();
    }

    private void markAsRead(HttpServletRequest request, HttpServletResponse response, User user) 
            throws SQLException, IOException {
        
        String chatRoomIdStr = request.getParameter("chatRoomId");
        if (chatRoomIdStr == null) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Chat room ID required");
            return;
        }

        int chatRoomId = Integer.parseInt(chatRoomIdStr);
        boolean success = chatMessageDAO.markAllMessagesAsRead(chatRoomId, user.getId());
        
        JsonObject json = new JsonObject();
        json.addProperty("success", success);
        
        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");
        
        PrintWriter out = response.getWriter();
        out.print(json.toString());
        out.flush();
    }

    // Helper methods
    private String getSubmittedFileName(Part part) {
        String contentDisp = part.getHeader("content-disposition");
        String[] tokens = contentDisp.split(";");
        for (String token : tokens) {
            if (token.trim().startsWith("filename")) {
                return token.substring(token.indexOf("=") + 2, token.length() - 1);
            }
        }
        return "";
    }

    private String getFileExtension(String fileName) {
        if (fileName.lastIndexOf(".") != -1 && fileName.lastIndexOf(".") != 0) {
            return fileName.substring(fileName.lastIndexOf(".") + 1).toLowerCase();
        }
        return "";
    }

    private boolean isAllowedFileType(String extension) {
        String[] allowedTypes = {"jpg", "jpeg", "png", "gif", "pdf", "doc", "docx"};
        for (String type : allowedTypes) {
            if (type.equals(extension)) {
                return true;
            }
        }
        return false;
    }

    private boolean isImageFile(String extension) {
        String[] imageTypes = {"jpg", "jpeg", "png", "gif"};
        for (String type : imageTypes) {
            if (type.equals(extension)) {
                return true;
            }
        }
        return false;
    }
} 