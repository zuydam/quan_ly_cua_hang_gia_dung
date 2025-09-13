# Hướng dẫn cập nhật báo cáo trong admin-layout

## Tổng quan
Đã cập nhật hệ thống báo cáo để hiển thị trong admin-layout thay vì tạo trang riêng, giữ nguyên giao diện và tích hợp với hệ thống hiện tại.

## Các thay đổi đã thực hiện

### 1. ReportServlet.java
- ✅ Cập nhật để forward về `admin-layout.jsp` thay vì `admin-dashboard.jsp`
- ✅ Đặt `view = "report"` để layout biết cần hiển thị phần báo cáo
- ✅ Giữ nguyên tất cả logic lấy dữ liệu từ ReportDAO

### 2. admin-layout.jsp
- ✅ Cập nhật phần thống kê tổng quan với dữ liệu thực từ `dashboardSummary`
- ✅ Thêm xử lý trường hợp không có dữ liệu
- ✅ Cập nhật biểu đồ để sử dụng dữ liệu thực
- ✅ Thêm JavaScript để khởi tạo biểu đồ Chart.js
- ✅ Thêm hàm `filterReports()` để lọc dữ liệu

### 3. Dữ liệu hiển thị
- **Tổng đơn hàng**: Lấy từ `dashboardSummary.totalOrders`
- **Tổng doanh thu**: Lấy từ `dashboardSummary.totalRevenue` với format tiền tệ
- **Tổng sản phẩm**: Lấy từ `dashboardSummary.totalProducts`
- **Tổng người dùng**: Lấy từ `dashboardSummary.totalUsers`

### 4. Biểu đồ được cập nhật
- **Doanh thu theo tháng**: Hiển thị doanh thu và số đơn hàng
- **Doanh thu theo năm**: Xu hướng doanh thu hàng năm
- **Trạng thái đơn hàng**: Phân bố theo trạng thái
- **Top sản phẩm bán chạy**: Top 10 sản phẩm
- **Phân loại người dùng**: Theo vai trò

## Cách sử dụng

### 1. Chuẩn bị dữ liệu
```sql
-- Chạy script tạo dữ liệu mẫu
source create-sample-data.sql;
```

### 2. Truy cập báo cáo
```
http://localhost:8080/FashionShop-main/ReportServlet
```

### 3. Lọc dữ liệu
- Chọn khoảng thời gian trong bộ lọc
- Nhấn nút "Lọc" để cập nhật báo cáo

## Cấu trúc dữ liệu

### Dashboard Summary
```java
Map<String, Object> dashboardSummary = {
    "totalOrders": 28,
    "completedOrders": 24,
    "totalRevenue": 123456789.0,
    "avgOrderValue": 4567890.0,
    "totalProducts": 6,
    "totalStock": 76,
    "totalUsers": 4,
    "newUsers": 0
}
```

### Revenue By Month
```java
List<Map<String, Object>> revenueByMonth = [
    {
        "month": 1,
        "year": 2025,
        "orderCount": 2,
        "revenue": 3700000.0,
        "avgOrderValue": 1850000.0
    },
    // ...
]
```

## Xử lý trường hợp không có dữ liệu

### 1. Thống kê tổng quan
- Hiển thị 0 nếu không có dữ liệu
- Format tiền tệ đúng cách

### 2. Biểu đồ
- Hiển thị thông báo "Chưa có dữ liệu" với icon
- Hướng dẫn tạo dữ liệu mẫu

### 3. Thông báo lỗi
- Graceful handling khi không có dữ liệu
- Thông báo thân thiện cho người dùng

## JavaScript được thêm

### 1. Khởi tạo biểu đồ
```javascript
// Chỉ chạy khi view = "report"
<% if("report".equals(view)) { %>
$(document).ready(function() {
    // Khởi tạo các biểu đồ Chart.js
});
<% } %>
```

### 2. Hàm lọc báo cáo
```javascript
function filterReports() {
    var startDate = document.getElementById('startDate').value;
    var endDate = document.getElementById('endDate').value;
    
    if (startDate && endDate) {
        window.location.href = 'ReportServlet?startDate=' + startDate + '&endDate=' + endDate;
    } else {
        alert('Vui lòng chọn khoảng thời gian');
    }
}
```

## Các biểu đồ được tạo

### 1. Doanh thu theo tháng (Bar Chart)
- 2 trục Y: Doanh thu và số đơn hàng
- Màu sắc khác nhau cho từng dataset
- Responsive design

### 2. Doanh thu theo năm (Line Chart)
- Xu hướng doanh thu hàng năm
- Fill area với gradient
- Smooth curves

### 3. Trạng thái đơn hàng (Doughnut Chart)
- Phân bố theo trạng thái
- Legend ở bottom
- Màu sắc phân biệt

### 4. Top sản phẩm (Horizontal Bar Chart)
- Top 10 sản phẩm bán chạy
- Horizontal layout
- Số lượng bán

### 5. Phân loại người dùng (Pie Chart)
- Theo vai trò (customer, admin, employee)
- Màu sắc phân biệt
- Legend ở bottom

## Lưu ý quan trọng

### 1. Import cần thiết
```jsp
<%@ page import="com.google.gson.Gson" %>
<%@ page import="java.util.Map" %>
<%@ page import="java.util.HashMap" %>
```

### 2. Xử lý dữ liệu NULL
- Sử dụng `COALESCE` trong SQL
- Kiểm tra null trong JSP
- Default values khi không có dữ liệu

### 3. Performance
- Chỉ khởi tạo biểu đồ khi có dữ liệu
- Lazy loading cho Chart.js
- Optimize SQL queries

## Troubleshooting

### 1. Biểu đồ không hiển thị
- Kiểm tra dữ liệu trong database
- Xem console log cho lỗi JavaScript
- Kiểm tra Chart.js loading

### 2. Dữ liệu không chính xác
- Verify date range trong filter
- Kiểm tra trạng thái đơn hàng
- Check SQL queries trong ReportDAO

### 3. Lỗi JavaScript
- Kiểm tra import Gson
- Verify JSON format
- Check browser console

## Kết luận

Hệ thống báo cáo đã được tích hợp thành công vào admin-layout với:
- ✅ Dữ liệu thực từ database
- ✅ Giao diện nhất quán với hệ thống
- ✅ Biểu đồ tương tác và responsive
- ✅ Xử lý trường hợp không có dữ liệu
- ✅ Bộ lọc thời gian linh hoạt

Báo cáo giờ đây hiển thị chính xác và đầy đủ thông tin trong admin-layout như yêu cầu. 