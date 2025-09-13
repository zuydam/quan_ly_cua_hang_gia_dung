package dao;

import model.Color;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class ColorDAO {
    
    // Lấy tất cả màu sắc
    public List<Color> getAllColors() {
        // Bảng color không tồn tại trong schema mới, trả về danh sách rỗng
        return new ArrayList<>();
    }
    
    // Lấy màu theo ID
    public Color getColorById(int id) {
        // Bảng color không tồn tại trong schema mới, trả về null
        return null;
    }
    
    // Thêm màu mới
    public boolean addColor(Color color) {
        // Bảng color không tồn tại trong schema mới, trả về false
        return false;
    }
    
    // Cập nhật màu
    public boolean updateColor(Color color) {
        // Bảng color không tồn tại trong schema mới, trả về false
        return false;
    }
    
    // Xóa màu
    public boolean deleteColor(int id) {
        // Bảng color không tồn tại trong schema mới, trả về false
        return false;
    }
} 