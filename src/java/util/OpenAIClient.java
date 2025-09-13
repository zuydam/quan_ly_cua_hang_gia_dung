package util;

import java.io.IOException;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import java.net.URI;
import java.nio.charset.StandardCharsets;
import dao.DBConnection;

public class OpenAIClient {
    // Thay bằng API Key OpenRouter của bạn
    private static final String API_KEY = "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";
    private static final String API_URL = "https://openrouter.ai/api/v1/chat/completions";
    private static final HttpClient client = HttpClient.newHttpClient();
    
    // System prompt cho AI tư vấn
    private static final String SYSTEM_PROMPT = 
        "Bạn là AI tư vấn hỗ trợ khách hàng của cửa hàng bán đồ gia dụng DK Store. " +
        "Vai trò của bạn:\n" +
        "1. Tư vấn sản phẩm đồ gia dụng chất lượng cao\n" +
        "2. Giải đáp thắc mắc về tính năng, giá cả, khuyến mãi\n" +
        "3. Hướng dẫn mua hàng, thanh toán, giao hàng\n" +
        "4. Hỗ trợ đổi trả, bảo hành, dịch vụ khách hàng\n" +
        "5. Luôn thân thiện, nhiệt tình và chuyên nghiệp\n" +
        "6. Trả lời bằng tiếng Việt, ngắn gọn và dễ hiểu\n" +
        "7. Nếu không biết thông tin, hãy đề xuất liên hệ nhân viên\n" +
        "8. Luôn nhớ bạn là AI tư vấn của DK Store - cửa hàng đồ gia dụng uy tín";

    public static String askAI(String userMessage) throws IOException {
        return askAIWithContext(userMessage, null, null);
    }
    
    public static String askAIWithContext(String userMessage, Integer chatRoomId, String sessionId) throws IOException {
        try {
            // Tìm kiếm dữ liệu từ database trước
            String databaseInfo = searchInMyData(userMessage);
            String enhancedPrompt = userMessage;
            
            if (databaseInfo != null && !databaseInfo.isEmpty()) {
                enhancedPrompt = "Thông tin từ cơ sở dữ liệu DK Store:\n" + databaseInfo + "\n\nCâu hỏi của khách hàng: " + userMessage;
                System.out.println("[AI DEBUG] Enhanced prompt with database info: " + enhancedPrompt);
            } else {
                System.out.println("[AI DEBUG] No database info found for query: " + userMessage);
            }
            
            // Tạo JSON request đơn giản
            String jsonRequest = String.format(
                "{\"model\":\"openai/gpt-3.5-turbo\",\"messages\":[{\"role\":\"system\",\"content\":\"%s\"},{\"role\":\"user\",\"content\":\"%s\"}]}",
                SYSTEM_PROMPT.replace("\"", "\\\""),
                enhancedPrompt.replace("\"", "\\\"")
            );

            HttpRequest request = HttpRequest.newBuilder()
                .uri(URI.create(API_URL))
                .header("Authorization", "Bearer " + API_KEY)
                .header("HTTP-Referer", "http://localhost")
                .header("X-Title", "DKShop AI Chat")
                .header("Content-Type", "application/json")
                .POST(HttpRequest.BodyPublishers.ofString(jsonRequest, StandardCharsets.UTF_8))
                .build();

            HttpResponse<String> response = client.send(request, HttpResponse.BodyHandlers.ofString());
            
            if (response.statusCode() == 200) {
                // Parse response đơn giản
                String responseBody = response.body();
                if (responseBody.contains("\"content\":")) {
                    int start = responseBody.indexOf("\"content\":\"") + 11;
                    int end = responseBody.indexOf("\"", start);
                    if (start > 10 && end > start) {
                        String aiResponse = responseBody.substring(start, end);
                        aiResponse = aiResponse.replace("\\n", "\n").replace("\\\"", "\"");
                        
                        // Lưu lịch sử chat nếu có chatRoomId
                        if (chatRoomId != null) {
                            try {
                                System.out.println("Saving chat history for room: " + chatRoomId);
                                // TODO: Implement ChatHistoryDAO when available
                            } catch (Exception e) {
                                System.err.println("Lỗi khi lưu lịch sử chat: " + e.getMessage());
                            }
                        }
                        
                        return aiResponse;
                    }
                }
                return "Xin lỗi, tôi chưa có câu trả lời phù hợp.";
            } else {
                System.err.println("API Error: " + response.statusCode() + " - " + response.body());
                return "Xin lỗi, AI hiện không khả dụng. Vui lòng thử lại sau.";
            }
        } catch (Exception e) {
            System.err.println("Error calling AI API: " + e.getMessage());
            return "Xin lỗi, có lỗi xảy ra khi kết nối AI. Vui lòng thử lại sau.";
        }
    }

    // Hàm cũ để tương thích ngược
    public static String askAIWithCustomData(String userMessage) throws IOException {
        return askAIWithContext(userMessage, null, null);
    }
    
    // Hàm tìm kiếm dữ liệu từ database
    private static String searchInMyData(String query) {
        StringBuilder result = new StringBuilder();
        String keyword = "%" + query.toLowerCase() + "%";
        System.out.println("[AI DEBUG] Từ khóa tìm kiếm: " + keyword);
        
        try (java.sql.Connection conn = DBConnection.getConnection()) {
            // Test kết nối database trước
            System.out.println("[AI DEBUG] Database connection test: " + (conn != null ? "SUCCESS" : "FAILED"));
            
            // Sản phẩm - tìm kiếm theo tên và mô tả
            String sqlProduct = "SELECT p.name, p.description, p.price, p.stock, b.name as brand_name, c.name as category_name " +
                              "FROM product p " +
                              "LEFT JOIN brand b ON p.brand_id = b.id " +
                              "LEFT JOIN category c ON p.category_id = c.id " +
                              "WHERE LOWER(p.name) LIKE ? OR LOWER(p.description) LIKE ? " +
                              "ORDER BY p.name LIMIT 5";
            
            System.out.println("[AI DEBUG] SQL Product: " + sqlProduct);
            try (java.sql.PreparedStatement ps = conn.prepareStatement(sqlProduct)) {
                ps.setString(1, keyword);
                ps.setString(2, keyword);
                try (java.sql.ResultSet rs = ps.executeQuery()) {
                    int count = 0;
                    while (rs.next()) {
                        String name = rs.getString("name");
                        String desc = rs.getString("description");
                        Double price = rs.getDouble("price");
                        Integer stock = rs.getInt("stock");
                        String brandName = rs.getString("brand_name");
                        String categoryName = rs.getString("category_name");
                        
                        result.append("=== SẢN PHẨM ").append(++count).append(" ===\n");
                        if (name != null && !name.trim().isEmpty()) {
                            result.append("Tên: ").append(name.trim()).append("\n");
                        }
                        if (brandName != null && !brandName.trim().isEmpty()) {
                            result.append("Thương hiệu: ").append(brandName.trim()).append("\n");
                        }
                        if (categoryName != null && !categoryName.trim().isEmpty()) {
                            result.append("Danh mục: ").append(categoryName.trim()).append("\n");
                        }
                        if (desc != null && !desc.trim().isEmpty()) {
                            result.append("Mô tả: ").append(desc.trim()).append("\n");
                        }
                        if (price != null) {
                            result.append("Giá: ").append(String.format("%,.0f VNĐ", price)).append("\n");
                        }
                        if (stock != null) {
                            result.append("Tồn kho: ").append(stock).append(" sản phẩm\n");
                        }
                        result.append("\n");
                    }
                    System.out.println("[AI DEBUG] Sản phẩm tìm được: " + count);
                }
            }
            
            // Nếu không tìm thấy sản phẩm, tìm theo thương hiệu
            if (result.length() == 0) {
                String sqlBrand = "SELECT p.name, p.description, p.price, p.stock, b.name as brand_name " +
                                "FROM product p " +
                                "JOIN brand b ON p.brand_id = b.id " +
                                "WHERE LOWER(b.name) LIKE ? " +
                                "ORDER BY p.name LIMIT 3";
                
                System.out.println("[AI DEBUG] SQL Brand: " + sqlBrand);
                try (java.sql.PreparedStatement ps = conn.prepareStatement(sqlBrand)) {
                    ps.setString(1, keyword);
                    try (java.sql.ResultSet rs = ps.executeQuery()) {
                        int count = 0;
                        while (rs.next()) {
                            String name = rs.getString("name");
                            String desc = rs.getString("description");
                            Double price = rs.getDouble("price");
                            Integer stock = rs.getInt("stock");
                            String brandName = rs.getString("brand_name");
                            
                            result.append("=== SẢN PHẨM ").append(++count).append(" (Thương hiệu ").append(brandName).append(") ===\n");
                            if (name != null && !name.trim().isEmpty()) {
                                result.append("Tên: ").append(name.trim()).append("\n");
                            }
                            if (desc != null && !desc.trim().isEmpty()) {
                                result.append("Mô tả: ").append(desc.trim()).append("\n");
                            }
                            if (price != null) {
                                result.append("Giá: ").append(String.format("%,.0f VNĐ", price)).append("\n");
                            }
                            if (stock != null) {
                                result.append("Tồn kho: ").append(stock).append(" sản phẩm\n");
                            }
                            result.append("\n");
                        }
                        System.out.println("[AI DEBUG] Sản phẩm theo thương hiệu tìm được: " + count);
                    }
                }
            }
            
            // Nếu vẫn không tìm thấy, tìm theo danh mục
            if (result.length() == 0) {
                String sqlCategory = "SELECT p.name, p.description, p.price, p.stock, c.name as category_name " +
                                   "FROM product p " +
                                   "JOIN category c ON p.category_id = c.id " +
                                   "WHERE LOWER(c.name) LIKE ? " +
                                   "ORDER BY p.name LIMIT 3";
                
                System.out.println("[AI DEBUG] SQL Category: " + sqlCategory);
                try (java.sql.PreparedStatement ps = conn.prepareStatement(sqlCategory)) {
                    ps.setString(1, keyword);
                    try (java.sql.ResultSet rs = ps.executeQuery()) {
                        int count = 0;
                        while (rs.next()) {
                            String name = rs.getString("name");
                            String desc = rs.getString("description");
                            Double price = rs.getDouble("price");
                            Integer stock = rs.getInt("stock");
                            String categoryName = rs.getString("category_name");
                            
                            result.append("=== SẢN PHẨM ").append(++count).append(" (Danh mục ").append(categoryName).append(") ===\n");
                            if (name != null && !name.trim().isEmpty()) {
                                result.append("Tên: ").append(name.trim()).append("\n");
                            }
                            if (desc != null && !desc.trim().isEmpty()) {
                                result.append("Mô tả: ").append(desc.trim()).append("\n");
                            }
                            if (price != null) {
                                result.append("Giá: ").append(String.format("%,.0f VNĐ", price)).append("\n");
                            }
                            if (stock != null) {
                                result.append("Tồn kho: ").append(stock).append(" sản phẩm\n");
                            }
                            result.append("\n");
                        }
                        System.out.println("[AI DEBUG] Sản phẩm theo danh mục tìm được: " + count);
                    }
                }
            }
            
            // Tìm voucher nếu có từ khóa liên quan
            if (query.toLowerCase().contains("voucher") || query.toLowerCase().contains("mã giảm") || 
                query.toLowerCase().contains("khuyến mãi") || query.toLowerCase().contains("giảm giá")) {
                
                String sqlVoucher = "SELECT code, description, discount_type, discount_value, min_order_value, max_discount_value " +
                                  "FROM voucher WHERE status='active' LIMIT 3";
                
                System.out.println("[AI DEBUG] SQL Voucher: " + sqlVoucher);
                try (java.sql.PreparedStatement ps = conn.prepareStatement(sqlVoucher)) {
                    try (java.sql.ResultSet rs = ps.executeQuery()) {
                        int count = 0;
                        while (rs.next()) {
                            String code = rs.getString("code");
                            String desc = rs.getString("description");
                            String type = rs.getString("discount_type");
                            Double value = rs.getDouble("discount_value");
                            Double minOrder = rs.getDouble("min_order_value");
                            Double maxDiscount = rs.getDouble("max_discount_value");
                            
                            result.append("=== VOUCHER ").append(++count).append(" ===\n");
                            result.append("Mã: ").append(code).append("\n");
                            if (desc != null && !desc.trim().isEmpty()) {
                                result.append("Mô tả: ").append(desc.trim()).append("\n");
                            }
                            result.append("Loại giảm: ").append("percent".equals(type) ? "Phần trăm" : "Số tiền cố định").append("\n");
                            result.append("Giá trị: ").append(value).append("percent".equals(type) ? "%" : " VNĐ").append("\n");
                            if (minOrder != null && minOrder > 0) {
                                result.append("Đơn tối thiểu: ").append(String.format("%,.0f VNĐ", minOrder)).append("\n");
                            }
                            if (maxDiscount != null && maxDiscount > 0) {
                                result.append("Giảm tối đa: ").append(String.format("%,.0f VNĐ", maxDiscount)).append("\n");
                            }
                            result.append("\n");
                        }
                        System.out.println("[AI DEBUG] Voucher tìm được: " + count);
                    }
                }
            }
            
        } catch (Exception e) {
            System.err.println("[AI DEBUG] Lỗi tìm kiếm dữ liệu: " + e.getMessage());
            e.printStackTrace();
        }
        
        String resultStr = result.toString();
        System.out.println("[AI DEBUG] Kết quả trả về cho AI:\n" + resultStr);
        return resultStr;
    }
} 