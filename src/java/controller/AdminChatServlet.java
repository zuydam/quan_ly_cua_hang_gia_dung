package controller;

import dao.ChatRoomDAO;
import dao.ChatMessageDAO;
import model.ChatRoom;
import model.ChatMessage;
import model.User;
import com.google.gson.Gson;
import com.google.gson.JsonObject;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.io.PrintWriter;
import java.sql.SQLException;
import java.util.List;

@WebServlet(name = "AdminChatServlet", urlPatterns = {"/admin-chat/*"})
public class AdminChatServlet extends HttpServlet {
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
        if (!"admin".equals(user.getRole()) && !"employee".equals(user.getRole())) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN, "Access denied");
            return;
        }
        
        try {
            switch (pathInfo) {
                case "/rooms":
                    getChatRooms(request, response, user);
                    break;
                case "/waiting":
                    getWaitingRooms(request, response, user);
                    break;
                case "/messages":
                    getMessages(request, response, user);
                    break;
                case "/assign":
                    assignRoom(request, response, user);
                    break;
                case "/close":
                    closeRoom(request, response, user);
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
        if (!"admin".equals(user.getRole()) && !"employee".equals(user.getRole())) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN, "Access denied");
            return;
        }
        
        try {
            switch (pathInfo) {
                case "/send":
                    sendMessage(request, response, user);
                    break;
                case "/read":
                    markAsRead(request, response, user);
                    break;
                case "/auto-assign":
                    autoAssignRooms(request, response, user);
                    break;
                case "/assign":
                    assignRoom(request, response, user);
                    break;
                default:
                    response.sendError(HttpServletResponse.SC_NOT_FOUND);
            }
        } catch (SQLException e) {
            e.printStackTrace();
            response.sendError(HttpServletResponse.SC_INTERNAL_SERVER_ERROR, "Database error");
        }
    }

    private void getChatRooms(HttpServletRequest request, HttpServletResponse response, User user) 
            throws SQLException, IOException {
        
        List<ChatRoom> chatRooms;
        
        if ("admin".equals(user.getRole())) {
            // Admin có thể xem tất cả chat rooms
            chatRooms = chatRoomDAO.getWaitingChatRooms();
        } else {
            // Employee chỉ xem chat rooms được phân công
            chatRooms = chatRoomDAO.getChatRoomsForEmployee(user.getId());
        }
        
        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");
        
        PrintWriter out = response.getWriter();
        out.print(gson.toJson(chatRooms));
        out.flush();
    }

    private void getWaitingRooms(HttpServletRequest request, HttpServletResponse response, User user) 
            throws SQLException, IOException {
        
        if (!"admin".equals(user.getRole())) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN, "Only admin can view waiting rooms");
            return;
        }
        
        List<ChatRoom> waitingRooms = chatRoomDAO.getWaitingChatRooms();
        
        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");
        
        PrintWriter out = response.getWriter();
        out.print(gson.toJson(waitingRooms));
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
        
        // Kiểm tra quyền truy cập
        ChatRoom chatRoom = chatRoomDAO.getChatRoomById(chatRoomId);
        if (chatRoom == null) {
            response.sendError(HttpServletResponse.SC_NOT_FOUND, "Chat room not found");
            return;
        }
        
        if (!"admin".equals(user.getRole()) && 
            (chatRoom.getEmployeeId() == null || !chatRoom.getEmployeeId().equals(user.getId()))) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN, "Access denied to this chat room");
            return;
        }
        
        List<ChatMessage> messages = chatMessageDAO.getMessagesByChatRoomId(chatRoomId);
        
        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");
        
        PrintWriter out = response.getWriter();
        out.print(gson.toJson(messages));
        out.flush();
    }

    private void assignRoom(HttpServletRequest request, HttpServletResponse response, User user) 
            throws SQLException, IOException {
        
        String chatRoomIdStr = request.getParameter("chatRoomId");
        String employeeIdStr = request.getParameter("employeeId");
        
        if (chatRoomIdStr == null) {
            System.out.println("[ASSIGN_CHAT] Thiếu chatRoomId. User: " + user.getUsername());
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Chat room ID required");
            return;
        }

        int chatRoomId = Integer.parseInt(chatRoomIdStr);
        int employeeId;
        
        if (employeeIdStr != null) {
            employeeId = Integer.parseInt(employeeIdStr);
        } else {
            // Tự động phân công employee có ít chat rooms nhất
            Integer availableEmployee = chatRoomDAO.getAvailableEmployee();
            if (availableEmployee == null) {
                System.out.println("[ASSIGN_CHAT] Không có employee khả dụng. User: " + user.getUsername() + ", ChatRoomId: " + chatRoomId);
                response.sendError(HttpServletResponse.SC_SERVICE_UNAVAILABLE, "No available employees");
                return;
            }
            employeeId = availableEmployee;
        }

        boolean success = chatRoomDAO.assignEmployeeToChatRoom(chatRoomId, employeeId);
        System.out.println("[ASSIGN_CHAT] User: " + user.getUsername() + " (ID: " + user.getId() + ") nhận chatRoomId: " + chatRoomId + ", assign cho employeeId: " + employeeId + ", success: " + success);

        JsonObject json = new JsonObject();
        json.addProperty("success", success);
        if (success) {
            json.addProperty("employeeId", employeeId);
        }
        
        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");
        
        PrintWriter out = response.getWriter();
        out.print(json.toString());
        out.flush();
    }

    private void closeRoom(HttpServletRequest request, HttpServletResponse response, User user) 
            throws SQLException, IOException {
        
        String chatRoomIdStr = request.getParameter("chatRoomId");
        if (chatRoomIdStr == null) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Chat room ID required");
            return;
        }

        int chatRoomId = Integer.parseInt(chatRoomIdStr);
        
        // Kiểm tra quyền truy cập
        ChatRoom chatRoom = chatRoomDAO.getChatRoomById(chatRoomId);
        if (chatRoom == null) {
            response.sendError(HttpServletResponse.SC_NOT_FOUND, "Chat room not found");
            return;
        }
        
        if (!"admin".equals(user.getRole()) && 
            (chatRoom.getEmployeeId() == null || !chatRoom.getEmployeeId().equals(user.getId()))) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN, "Access denied to this chat room");
            return;
        }
        
        boolean success = chatRoomDAO.closeChatRoom(chatRoomId);
        
        JsonObject json = new JsonObject();
        json.addProperty("success", success);
        
        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");
        
        PrintWriter out = response.getWriter();
        out.print(json.toString());
        out.flush();
    }

    private void sendMessage(HttpServletRequest request, HttpServletResponse response, User user) 
            throws SQLException, IOException {
        
        String chatRoomIdStr = request.getParameter("chatRoomId");
        String content = request.getParameter("content");
        String messageType = request.getParameter("messageType");
        
        if (chatRoomIdStr == null || content == null) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Chat room ID and content required");
            return;
        }

        int chatRoomId = Integer.parseInt(chatRoomIdStr);
        
        // Kiểm tra quyền truy cập
        ChatRoom chatRoom = chatRoomDAO.getChatRoomById(chatRoomId);
        if (chatRoom == null) {
            response.sendError(HttpServletResponse.SC_NOT_FOUND, "Chat room not found");
            return;
        }
        
        if (!"admin".equals(user.getRole()) && 
            (chatRoom.getEmployeeId() == null || !chatRoom.getEmployeeId().equals(user.getId()))) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN, "Access denied to this chat room");
            return;
        }
        
        if (messageType == null) {
            messageType = "text";
        }

        ChatMessage message = new ChatMessage(chatRoomId, user.getId(), content, messageType);
        
        int messageId = chatMessageDAO.createMessage(message);
        ChatMessage createdMessage = chatMessageDAO.getMessageById(messageId);
        
        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");
        
        PrintWriter out = response.getWriter();
        out.print(gson.toJson(createdMessage));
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

    private void autoAssignRooms(HttpServletRequest request, HttpServletResponse response, User user) 
            throws SQLException, IOException {
        
        if (!"admin".equals(user.getRole())) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN, "Only admin can auto-assign rooms");
            return;
        }
        
        List<ChatRoom> waitingRooms = chatRoomDAO.getWaitingChatRooms();
        int assignedCount = 0;
        
        for (ChatRoom room : waitingRooms) {
            Integer availableEmployee = chatRoomDAO.getAvailableEmployee();
            if (availableEmployee != null) {
                if (chatRoomDAO.assignEmployeeToChatRoom(room.getId(), availableEmployee)) {
                    assignedCount++;
                }
            }
        }
        
        JsonObject json = new JsonObject();
        json.addProperty("success", true);
        json.addProperty("assignedCount", assignedCount);
        json.addProperty("totalWaiting", waitingRooms.size());
        
        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");
        
        PrintWriter out = response.getWriter();
        out.print(json.toString());
        out.flush();
    }
} 