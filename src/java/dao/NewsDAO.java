/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/Classes/Class.java to edit this template
 */
package dao;
import model.News;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;
/**
 *
 * @author khanh
 */
public class NewsDAO {
    
     public boolean addNews(String title, String content, String imagePath, String author, String scheduledAt, String status) {
        String sql = "INSERT INTO news (title, content, image_path, author, scheduled_at, status) VALUES (?, ?, ?, ?, ?, ?)";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setString(1, title);
            stmt.setString(2, content);
            stmt.setString(3, imagePath);
            stmt.setString(4, author);
            stmt.setString(5, scheduledAt);
            stmt.setString(6, status);
            return stmt.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }

    public boolean deleteNews(int id) {
        String sql = "DELETE FROM news WHERE id=?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setInt(1, id);
            return stmt.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }
    // Lấy danh sách tin tức (sắp xếp theo ngày giảm dần)
    public List<News> getAllNews() {
        List<News> newsList = new ArrayList<>();
        String sql = "SELECT * FROM news ORDER BY created_at DESC";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql);
             ResultSet rs = stmt.executeQuery()) {

            while (rs.next()) {
                News n = new News();
                n.setId(rs.getInt("id"));
                n.setTitle(rs.getString("title"));
                n.setContent(rs.getString("content"));
                n.setImagePath(rs.getString("image_path"));
                n.setAuthor(rs.getString("author"));
                n.setScheduledAt(rs.getTimestamp("scheduled_at"));
                n.setStatus(rs.getString("status"));
                
               // n.setCreatedAt(rs.getTimestamp("created_at"));
                newsList.add(n);
            }

        } catch (Exception e) {
            e.printStackTrace();
        }
        return newsList;
    }

      public boolean updateNews(int id, String title, String content, String imagePath, String author, String scheduledAt, String status) {
        String sql = "UPDATE news SET title=?, content=?, image_path=?, author=?, scheduled_at=?, status=? WHERE id=?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setString(1, title);
            stmt.setString(2, content);
            stmt.setString(3, imagePath);
            stmt.setString(4, author);
            stmt.setString(5, scheduledAt);
            stmt.setString(6, status);
            stmt.setInt(7, id);
            return stmt.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }
        public News getNewsById(int id) {
        String sql = "SELECT * FROM news WHERE id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setInt(1, id);
            ResultSet rs = stmt.executeQuery();
            if (rs.next()) {
                News n = new News();
                n.setId(rs.getInt("id"));
                n.setTitle(rs.getString("title"));
                n.setContent(rs.getString("content"));
                n.setImagePath(rs.getString("image_path"));
                n.setAuthor(rs.getString("author"));
                n.setScheduledAt(rs.getTimestamp("scheduled_at"));
                n.setStatus(rs.getString("status"));
             //   n.setCreatedAt(rs.getTimestamp("created_at"));
                return n;
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return null;
    }

    public List<News> getPublishedNews() {
        List<News> newsList = new ArrayList<>();
        String sql = "SELECT * FROM news ORDER BY created_at DESC";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql);
             ResultSet rs = stmt.executeQuery()) {
            while (rs.next()) {
                News n = new News();
                n.setId(rs.getInt("id"));
                n.setTitle(rs.getString("title"));
                n.setContent(rs.getString("content"));
                n.setImagePath(rs.getString("image_path"));
                n.setAuthor(rs.getString("author"));
                n.setScheduledAt(rs.getTimestamp("scheduled_at"));
                n.setStatus(rs.getString("status"));
                newsList.add(n);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return newsList;
    }
}
