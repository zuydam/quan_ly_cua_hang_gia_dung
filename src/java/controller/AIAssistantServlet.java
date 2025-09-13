package controller;

import util.OpenAIClient;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import com.google.gson.Gson;
import java.util.Collections;
import java.util.UUID;

@WebServlet("/ai/ask")
public class AIAssistantServlet extends HttpServlet {
    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        resp.setContentType("application/json;charset=UTF-8");
        
        String userMessage = req.getParameter("question");
        if (userMessage == null) userMessage = req.getParameter("message");
        
        // Lấy thông tin session và context
        HttpSession session = req.getSession();
        String sessionId = (String) session.getAttribute("aiSessionId");
        if (sessionId == null) {
            sessionId = UUID.randomUUID().toString();
            session.setAttribute("aiSessionId", sessionId);
        }
        
        // Lấy chatRoomId nếu có (từ chat widget)
        Integer chatRoomId = null;
        String chatRoomIdStr = req.getParameter("chatRoomId");
        if (chatRoomIdStr != null && !chatRoomIdStr.trim().isEmpty()) {
            try {
                chatRoomId = Integer.parseInt(chatRoomIdStr);
            } catch (NumberFormatException e) {
                // Bỏ qua nếu không parse được
            }
        }
        
        String aiReply;
        try {
            // Sử dụng hàm mới với context
            aiReply = OpenAIClient.askAIWithContext(userMessage != null ? userMessage : "", chatRoomId, sessionId);
            String json = new Gson().toJson(Collections.singletonMap("answer", aiReply));
            resp.getWriter().write(json);
        } catch (Exception e) {
            e.printStackTrace(); // Log lỗi chi tiết
            String errorMsg = "Xin lỗi, AI hiện không khả dụng. Lỗi: " + e.getMessage();
            String json = new Gson().toJson(Collections.singletonMap("error", errorMsg));
            resp.setStatus(500);
            resp.getWriter().write(json);
        }
    }
} 