# Hướng dẫn khắc phục vấn đề báo cáo doanh thu không hiển thị

## Vấn đề
Phần doanh thu theo tháng và năm không hiển thị trong báo cáo tại trang https://017bd4124895.ngrok-free.app/FashionShop-main/ReportServlet

## Nguyên nhân có thể
1. **Không có dữ liệu đơn hàng** trong cơ sở dữ liệu
2. **Lỗi trong truy vấn SQL** khi lấy dữ liệu doanh thu
3. **Vấn đề với định dạng ngày** trong bộ lọc thời gian
4. **Lỗi JavaScript** khi khởi tạo biểu đồ

## Các bước khắc phục

### 1. Kiểm tra dữ liệu đơn hàng
Chạy script SQL sau để kiểm tra có dữ liệu đơn hàng không:

```sql
-- Kiểm tra tổng số đơn hàng
SELECT COUNT(*) as total_orders FROM `order`;

-- Kiểm tra đơn hàng theo tháng
SELECT MONTH(created_at) as month, COUNT(*) as order_count, SUM(total) as revenue
FROM `order` 
WHERE created_at BETWEEN '2025-01-01' AND '2025-12-31'
GROUP BY MONTH(created_at)
ORDER BY month;
```

### 2. Thêm dữ liệu đơn hàng mẫu
Nếu không có dữ liệu, chạy script `create-test-orders.sql` để thêm dữ liệu mẫu:

```sql
-- Tạo user test nếu chưa có
INSERT INTO user (username, password, phone, email, address, role) 
VALUES ('testuser', 'password', '0123456789', 'test@example.com', 'Test Address', 'customer')
ON DUPLICATE KEY UPDATE id=id;

-- Thêm đơn hàng mẫu cho năm 2025
INSERT INTO `order` (user_id, total, status, created_at) VALUES
(1, 1500000, 'completed', '2025-01-15 10:30:00'),
(1, 2300000, 'completed', '2025-02-20 14:45:00'),
(1, 1800000, 'completed', '2025-03-10 09:15:00'),
(1, 3200000, 'completed', '2025-04-05 16:20:00'),
(1, 2700000, 'completed', '2025-05-12 11:30:00'),
(1, 1900000, 'completed', '2025-06-18 13:45:00'),
(1, 4100000, 'completed', '2025-07-25 08:10:00'),
(1, 3500000, 'completed', '2025-08-30 15:25:00'),
(1, 2800000, 'completed', '2025-09-14 12:40:00'),
(1, 3600000, 'completed', '2025-10-22 10:55:00'),
(1, 4200000, 'completed', '2025-11-08 17:30:00'),
(1, 3800000, 'completed', '2025-12-15 14:20:00');
```

### 3. Cải thiện đã thực hiện

#### a) Cập nhật ReportDAO.java
- Thêm `COALESCE(SUM(total), 0)` để xử lý giá trị NULL
- Thêm `ORDER BY` để sắp xếp kết quả
- Thêm thông báo lỗi chi tiết

#### b) Cập nhật ReportServlet.java
- Thêm kiểm tra có dữ liệu đơn hàng không
- Thêm thông tin debug
- Thêm tổng doanh thu vào request

#### c) Cập nhật report.jsp
- Hiển thị thông báo khi không có dữ liệu
- Chỉ khởi tạo biểu đồ khi có dữ liệu
- Thêm hiển thị tổng doanh thu

### 4. Kiểm tra log
Xem log server để kiểm tra có lỗi SQL không:
- Kiểm tra console output của server
- Xem log lỗi trong ReportDAO

### 5. Test lại
Sau khi thực hiện các bước trên:
1. Restart server
2. Truy cập lại trang báo cáo
3. Kiểm tra xem biểu đồ doanh thu có hiển thị không

## Cấu trúc dữ liệu cần thiết

### Bảng `order`
```sql
CREATE TABLE `order` (
  `id` int NOT NULL AUTO_INCREMENT,
  `user_id` int NOT NULL,
  `total` decimal(10,2) NOT NULL,
  `status` varchar(50) NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`)
);
```

### Bảng `order_detail`
```sql
CREATE TABLE `order_detail` (
  `id` int NOT NULL AUTO_INCREMENT,
  `order_id` int NOT NULL,
  `product_id` int NOT NULL,
  `quantity` int NOT NULL,
  `price` decimal(10,2) NOT NULL,
  PRIMARY KEY (`id`)
);
```

## Lưu ý
- Đảm bảo có ít nhất một user trong bảng `user`
- Đảm bảo có ít nhất một sản phẩm trong bảng `product`
- Kiểm tra định dạng ngày trong bộ lọc (YYYY-MM-DD)
- Đảm bảo thư viện Chart.js được load đúng cách 