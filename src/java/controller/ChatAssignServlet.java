package controller;

import dao.ChatRoomDAO;
import dao.ChatMessageDAO;
import model.User;
import model.ChatMessage;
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

@WebServlet(name = "ChatAssignServlet", urlPatterns = {"/chat-assign"})
public class ChatAssignServlet extends HttpServlet {
    private ChatRoomDAO chatRoomDAO;
    private ChatMessageDAO chatMessageDAO;

    @Override
    public void init() throws ServletException {
        chatRoomDAO = new ChatRoomDAO();
        chatMessageDAO = new ChatMessageDAO();
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        request.setCharacterEncoding("UTF-8");
        response.setContentType("application/json;charset=UTF-8");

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
            String chatRoomIdStr = request.getParameter("chatRoomId");
            
            if (chatRoomIdStr == null) {
                response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Chat room ID required");
                return;
            }

            int chatRoomId = Integer.parseInt(chatRoomIdStr);
            
            // Kiểm tra chat room có tồn tại không
            if (chatRoomDAO.getChatRoomById(chatRoomId) == null) {
                response.sendError(HttpServletResponse.SC_NOT_FOUND, "Chat room not found");
                return;
            }
            
            // Assign employee to chat room
            boolean success = chatRoomDAO.assignEmployeeToChatRoom(chatRoomId, user.getId());
            
            // Tạo tin nhắn chào mừng nếu assign thành công
            if (success) {
                try {
                    String welcomeMessage = "Xin chào! Tôi là " + user.getUsername() + ", nhân viên hỗ trợ của DK Store. Tôi có thể giúp gì cho bạn?";
                    ChatMessage message = new ChatMessage(chatRoomId, user.getId(), welcomeMessage, "text");
                    chatMessageDAO.createMessage(message);
                } catch (Exception e) {
                    System.out.println("Lỗi tạo tin nhắn chào mừng: " + e.getMessage());
                    // Không fail toàn bộ request nếu chỉ lỗi tạo tin nhắn chào mừng
                }
            }
            
            JsonObject json = new JsonObject();
            json.addProperty("success", success);
            if (success) {
                json.addProperty("employeeId", user.getId());
                json.addProperty("message", "Chat room assigned successfully");
            } else {
                json.addProperty("message", "Failed to assign chat room");
            }
            
            PrintWriter out = response.getWriter();
            out.print(json.toString());
            out.flush();
            
        } catch (SQLException e) {
            e.printStackTrace();
            response.sendError(HttpServletResponse.SC_INTERNAL_SERVER_ERROR, "Database error");
        } catch (NumberFormatException e) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Invalid chat room ID");
        }
    }
} 