package util;

import java.util.Base64;

public class ImageUtils {
    
    /**
     * Chuyển đổi byte array thành base64 string
     */
    public static String bytesToBase64(byte[] bytes) {
        if (bytes == null || bytes.length == 0) {
            return "";
        }
        return Base64.getEncoder().encodeToString(bytes);
    }
    
    /**
     * Chuyển đổi base64 string thành byte array
     */
    public static byte[] base64ToBytes(String base64String) {
        if (base64String == null || base64String.isEmpty()) {
            return new byte[0];
        }
        return Base64.getDecoder().decode(base64String);
    }
    
    /**
     * Kiểm tra xem byte array có phải là ảnh hợp lệ không
     */
    public static boolean isValidImage(byte[] bytes) {
        if (bytes == null || bytes.length < 4) {
            return false;
        }
        
        // Kiểm tra magic bytes của các định dạng ảnh phổ biến
        // JPEG
        if (bytes[0] == (byte) 0xFF && bytes[1] == (byte) 0xD8) {
            return true;
        }
        
        // PNG
        if (bytes[0] == (byte) 0x89 && bytes[1] == 0x50 && bytes[2] == 0x4E && bytes[3] == 0x47) {
            return true;
        }
        
        // GIF
        if ((bytes[0] == 0x47 && bytes[1] == 0x49 && bytes[2] == 0x46) ||
            (bytes[0] == 0x47 && bytes[1] == 0x49 && bytes[2] == 0x46)) {
            return true;
        }
        
        return false;
    }
    
    /**
     * Lấy định dạng ảnh từ byte array
     */
    public static String getImageFormat(byte[] bytes) {
        if (bytes == null || bytes.length < 4) {
            return "unknown";
        }
        
        // JPEG
        if (bytes[0] == (byte) 0xFF && bytes[1] == (byte) 0xD8) {
            return "image/jpeg";
        }
        
        // PNG
        if (bytes[0] == (byte) 0x89 && bytes[1] == 0x50 && bytes[2] == 0x4E && bytes[3] == 0x47) {
            return "image/png";
        }
        
        // GIF
        if ((bytes[0] == 0x47 && bytes[1] == 0x49 && bytes[2] == 0x46) ||
            (bytes[0] == 0x47 && bytes[1] == 0x49 && bytes[2] == 0x46)) {
            return "image/gif";
        }
        
        return "image/jpeg"; // Default
    }
} 