-- Tạo dữ liệu đơn hàng mẫu để test báo cáo doanh thu
-- Đảm bảo có ít nhất một user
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

-- Thêm đơn hàng cho năm 2024 để test biểu đồ theo năm
INSERT INTO `order` (user_id, total, status, created_at) VALUES
(1, 1200000, 'completed', '2024-06-15 10:30:00'),
(1, 1800000, 'completed', '2024-07-20 14:45:00'),
(1, 2200000, 'completed', '2024-08-10 09:15:00'),
(1, 1600000, 'completed', '2024-09-05 16:20:00'),
(1, 2400000, 'completed', '2024-10-12 11:30:00'),
(1, 1900000, 'completed', '2024-11-18 13:45:00'),
(1, 2800000, 'completed', '2024-12-25 08:10:00');

-- Thêm đơn hàng với trạng thái khác nhau
INSERT INTO `order` (user_id, total, status, created_at) VALUES
(1, 1500000, 'pending', '2025-01-20 10:30:00'),
(1, 2300000, 'processing', '2025-02-25 14:45:00'),
(1, 1800000, 'shipped', '2025-03-15 09:15:00'),
(1, 3200000, 'cancelled', '2025-04-10 16:20:00');

-- Thêm chi tiết đơn hàng (cần có sản phẩm trước)
-- Đảm bảo có ít nhất một sản phẩm
INSERT INTO product (name, category_id, brand_id, price, stock, warranty, material, origin, power, model, description) 
VALUES ('Test Product', 1, 1, 1000000, 10, 12, 'Test Material', 'Vietnam', '1000W', 'TEST001', 'Test Description')
ON DUPLICATE KEY UPDATE id=id;

-- Thêm chi tiết đơn hàng
INSERT INTO order_detail (order_id, product_id, quantity, price) VALUES
(1, 1, 2, 750000),
(2, 1, 3, 766667),
(3, 1, 2, 900000),
(4, 1, 4, 800000),
(5, 1, 3, 900000),
(6, 1, 2, 950000),
(7, 1, 5, 820000),
(8, 1, 4, 875000),
(9, 1, 3, 933333),
(10, 1, 4, 900000),
(11, 1, 5, 840000),
(12, 1, 4, 950000); 