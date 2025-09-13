<%@ tag body-content="empty" %>
<%@ attribute name="amount" required="true" type="java.lang.Double" %>
<%@ attribute name="showSymbol" required="false" type="java.lang.Boolean" %>

<%!
    // Helper method để định dạng tiền tệ Việt Nam
    public String formatVietnameseCurrency(double amount, boolean showSymbol) {
        try {
            // Chuyển đổi thành long để tránh vấn đề với số thập phân
            long longAmount = Math.round(amount);
            
            // Định dạng theo chuẩn Việt Nam: 1.234.567 ₫
            String numberStr = String.valueOf(longAmount);
            
            // Thêm dấu chấm phân cách hàng nghìn từ phải sang trái
            StringBuilder formatted = new StringBuilder();
            int count = 0;
            for (int i = numberStr.length() - 1; i >= 0; i--) {
                if (count > 0 && count % 3 == 0) {
                    formatted.insert(0, ".");
                }
                formatted.insert(0, numberStr.charAt(i));
                count++;
            }
            
            return formatted.toString() + (showSymbol ? " ₫" : "");
        } catch (Exception e) {
            // Fallback nếu có lỗi
            return String.valueOf((long)amount) + (showSymbol ? " ₫" : "");
        }
    }
%>

<%= formatVietnameseCurrency(amount, showSymbol != null ? showSymbol : true) %> 