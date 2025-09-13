package controller;

import dao.ChatSessionDAO;
import model.ChatSession;
import jakarta.servlet.*;
import jakarta.servlet.http.*;
import jakarta.servlet.annotation.*;
import java.io.IOException;
import java.util.List;
import com.google.gson.Gson;

@WebServlet("/chat/session")
public class ChatSessionServlet extends HttpServlet {
    private ChatSessionDAO sessionDAO = new ChatSessionDAO();
    private Gson gson = new Gson();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        String userIdParam = req.getParameter("userId");
        int userId = -1;
        try {
            userId = Integer.parseInt(userIdParam);
        } catch (Exception e) {
            userId = -1;
        }
        if (userId <= 0) {
            resp.setStatus(HttpServletResponse.SC_BAD_REQUEST);
            resp.setContentType("application/json");
            resp.getWriter().write("{\"success\":false,\"message\":\"userId không hợp lệ\"}");
            return;
        }
        try {
            List<ChatSession> sessions = sessionDAO.getSessionsByUserId(userId);
            resp.setContentType("application/json");
            resp.getWriter().write(gson.toJson(sessions));
        } catch (Exception e) {
            resp.setStatus(500);
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        // Kiểm tra chatRoomId
        String chatRoomIdParam = req.getParameter("chatRoomId");
        int chatRoomId = -1;
        try {
            chatRoomId = Integer.parseInt(chatRoomIdParam);
        } catch (Exception e) {
            chatRoomId = -1;
        }
        if (chatRoomId <= 0) {
            resp.setStatus(HttpServletResponse.SC_BAD_REQUEST);
            resp.setContentType("application/json");
            resp.getWriter().write("{\"success\":false,\"message\":\"chatRoomId không hợp lệ\"}");
            return;
        }
        // Kiểm tra userId
        String userIdParam = req.getParameter("userId");
        int userId = -1;
        try {
            userId = Integer.parseInt(userIdParam);
        } catch (Exception e) {
            userId = -1;
        }
        if (userId <= 0) {
            resp.setStatus(HttpServletResponse.SC_BAD_REQUEST);
            resp.setContentType("application/json");
            resp.getWriter().write("{\"success\":false,\"message\":\"userId không hợp lệ\"}");
            return;
        }
        // Kiểm tra employeeId (có thể null)
        String empStr = req.getParameter("employeeId");
        Integer employeeId = null;
        if (empStr != null && !empStr.isEmpty()) {
            try {
                employeeId = Integer.parseInt(empStr);
            } catch (Exception e) {
                employeeId = null;
            }
        }
        String status = req.getParameter("status");
        ChatSession session = new ChatSession();
        session.setChatRoomId(chatRoomId);
        session.setUserId(userId);
        session.setEmployeeId(employeeId);
        session.setStatus(status);
        try {
            int id = sessionDAO.createSession(session);
            resp.setContentType("application/json");
            resp.getWriter().write("{\"id\":" + id + "}");
        } catch (Exception e) {
            resp.setStatus(500);
        }
    }
} 