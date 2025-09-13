package controller;

import dao.ChatSettingsDAO;
import model.ChatSettings;
import jakarta.servlet.*;
import jakarta.servlet.http.*;
import jakarta.servlet.annotation.*;
import java.io.IOException;
import java.util.List;
import com.google.gson.Gson;

@WebServlet("/chat/settings")
public class ChatSettingsServlet extends HttpServlet {
    private ChatSettingsDAO settingsDAO = new ChatSettingsDAO();
    private Gson gson = new Gson();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        try {
            List<ChatSettings> settings = settingsDAO.getAllSettings();
            resp.setContentType("application/json");
            resp.getWriter().write(gson.toJson(settings));
        } catch (Exception e) {
            resp.setStatus(500);
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        String key = req.getParameter("key");
        String value = req.getParameter("value");
        try {
            boolean ok = settingsDAO.updateSetting(key, value);
            resp.setContentType("application/json");
            resp.getWriter().write("{\"success\":" + ok + "}");
        } catch (Exception e) {
            resp.setStatus(500);
        }
    }
} 