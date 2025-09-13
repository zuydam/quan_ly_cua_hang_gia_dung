package controller;

import dao.ChatNotificationDAO;
import model.ChatNotification;
import jakarta.servlet.*;
import jakarta.servlet.http.*;
import jakarta.servlet.annotation.*;
import java.io.IOException;
import java.util.List;
import com.google.gson.Gson;

@WebServlet("/chat/notification")
public class ChatNotificationServlet extends HttpServlet {
    private ChatNotificationDAO notificationDAO = new ChatNotificationDAO();
    private Gson gson = new Gson();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        int userId = Integer.parseInt(req.getParameter("userId"));
        try {
            List<ChatNotification> notifications = notificationDAO.getNotificationsByUserId(userId);
            resp.setContentType("application/json");
            resp.getWriter().write(gson.toJson(notifications));
        } catch (Exception e) {
            resp.setStatus(500);
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        int notificationId = Integer.parseInt(req.getParameter("notificationId"));
        try {
            boolean ok = notificationDAO.markAsRead(notificationId);
            resp.setContentType("application/json");
            resp.getWriter().write("{\"success\":" + ok + "}");
        } catch (Exception e) {
            resp.setStatus(500);
        }
    }
} 