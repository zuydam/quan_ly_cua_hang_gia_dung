-- Tạo dữ liệu mẫu cho hệ thống báo cáo
-- Đảm bảo có dữ liệu để test báo cáo

-- 1. Thêm danh mục sản phẩm
INSERT INTO category (name) VALUES 
('Máy hút bụi'),
('Nồi cơm điện'),
('Điều hòa'),
('Máy giặt'),
('Tủ lạnh'),
('Bếp điện')
ON DUPLICATE KEY UPDATE name=name;

-- 2. Thêm thương hiệu
INSERT INTO brand (name) VALUES 
('Samsung'),
('LG'),
('Panasonic'),
('Electrolux'),
('Sharp')
ON DUPLICATE KEY UPDATE name=name;

-- 3. Thêm user test
INSERT INTO user (username, password, email, phone, address, role) VALUES 
('admin', 'admin123', 'admin@example.com', '0123456789', 'Hà Nội', 'admin'),
('customer1', 'pass123', 'customer1@example.com', '0987654321', 'TP.HCM', 'customer'),
('customer2', 'pass123', 'customer2@example.com', '0123456788', 'Đà Nẵng', 'customer'),
('employee1', 'emp123', 'employee1@example.com', '0123456787', 'Hà Nội', 'employee')
ON DUPLICATE KEY UPDATE username=username;

-- 4. Thêm sản phẩm mẫu
INSERT INTO product (name, description, price, stock, category_id, brand_id, material, origin, warranty_months, power, model, status) VALUES 
('Máy hút bụi Samsung VC-RB20V', 'Máy hút bụi không dây cao cấp', 2500000, 15, 1, 1, 'Nhựa cao cấp', 'Hàn Quốc', 24, '200W', 'VC-RB20V', 'active'),
('Nồi cơm điện Panasonic SR-MG181', 'Nồi cơm điện thông minh', 1200000, 25, 2, 3, 'Thép không gỉ', 'Nhật Bản', 12, '1000W', 'SR-MG181', 'active'),
('Điều hòa LG Inverter', 'Điều hòa tiết kiệm điện', 8500000, 8, 3, 2, 'Nhựa ABS', 'Hàn Quốc', 36, '12000BTU', 'LG-AC120', 'active'),
('Máy giặt Samsung 8kg', 'Máy giặt lồng đôi', 6500000, 12, 4, 1, 'Thép không gỉ', 'Hàn Quốc', 24, '8kg', 'SAMSUNG-WM8', 'active'),
('Tủ lạnh Sharp 300L', 'Tủ lạnh side by side', 12000000, 6, 5, 5, 'Thép không gỉ', 'Nhật Bản', 36, '300L', 'SHARP-SB300', 'active'),
('Bếp điện từ Electrolux', 'Bếp từ 3 vùng nấu', 3500000, 10, 6, 4, 'Kính cường lực', 'Thụy Điển', 24, '3000W', 'ELEC-BT3', 'active')
ON DUPLICATE KEY UPDATE name=name;

-- 5. Thêm đơn hàng mẫu cho năm 2025
INSERT INTO `order` (user_id, total, status, created_at) VALUES
(2, 2500000, 'completed', '2025-01-15 10:30:00'),
(2, 1200000, 'completed', '2025-01-20 14:45:00'),
(3, 8500000, 'completed', '2025-02-05 09:15:00'),
(2, 6500000, 'completed', '2025-02-18 16:20:00'),
(3, 12000000, 'completed', '2025-03-10 11:30:00'),
(2, 3500000, 'completed', '2025-03-25 13:45:00'),
(3, 2500000, 'completed', '2025-04-05 08:10:00'),
(2, 1200000, 'completed', '2025-04-20 15:25:00'),
(3, 8500000, 'completed', '2025-05-12 12:40:00'),
(2, 6500000, 'completed', '2025-05-28 10:55:00'),
(3, 12000000, 'completed', '2025-06-15 17:30:00'),
(2, 3500000, 'completed', '2025-06-30 14:20:00'),
(3, 2500000, 'completed', '2025-07-10 09:45:00'),
(2, 1200000, 'completed', '2025-07-25 16:15:00'),
(3, 8500000, 'completed', '2025-08-08 11:30:00'),
(2, 6500000, 'completed', '2025-08-22 13:45:00'),
(3, 12000000, 'completed', '2025-09-05 08:20:00'),
(2, 3500000, 'completed', '2025-09-18 15:10:00'),
(3, 2500000, 'completed', '2025-10-12 12:30:00'),
(2, 1200000, 'completed', '2025-10-28 09:45:00'),
(3, 8500000, 'completed', '2025-11-15 14:20:00'),
(2, 6500000, 'completed', '2025-11-30 16:35:00'),
(3, 12000000, 'completed', '2025-12-10 10:15:00'),
(2, 3500000, 'completed', '2025-12-25 13:50:00');

-- 6. Thêm đơn hàng với trạng thái khác nhau
INSERT INTO `order` (user_id, total, status, created_at) VALUES
(2, 2500000, 'pending', '2025-01-10 10:30:00'),
(3, 1200000, 'paid', '2025-02-15 14:45:00'),
(2, 8500000, 'shipped', '2025-03-20 09:15:00'),
(3, 6500000, 'cancelled', '2025-04-25 16:20:00');

-- 7. Thêm chi tiết đơn hàng
INSERT INTO order_detail (order_id, product_id, quantity, price) VALUES
-- Đơn hàng 1
(1, 1, 1, 2500000),
-- Đơn hàng 2
(2, 2, 1, 1200000),
-- Đơn hàng 3
(3, 3, 1, 8500000),
-- Đơn hàng 4
(4, 4, 1, 6500000),
-- Đơn hàng 5
(5, 5, 1, 12000000),
-- Đơn hàng 6
(6, 6, 1, 3500000),
-- Đơn hàng 7
(7, 1, 1, 2500000),
-- Đơn hàng 8
(8, 2, 1, 1200000),
-- Đơn hàng 9
(9, 3, 1, 8500000),
-- Đơn hàng 10
(10, 4, 1, 6500000),
-- Đơn hàng 11
(11, 5, 1, 12000000),
-- Đơn hàng 12
(12, 6, 1, 3500000),
-- Đơn hàng 13
(13, 1, 1, 2500000),
-- Đơn hàng 14
(14, 2, 1, 1200000),
-- Đơn hàng 15
(15, 3, 1, 8500000),
-- Đơn hàng 16
(16, 4, 1, 6500000),
-- Đơn hàng 17
(17, 5, 1, 12000000),
-- Đơn hàng 18
(18, 6, 1, 3500000),
-- Đơn hàng 19
(19, 1, 1, 2500000),
-- Đơn hàng 20
(20, 2, 1, 1200000),
-- Đơn hàng 21
(21, 3, 1, 8500000),
-- Đơn hàng 22
(22, 4, 1, 6500000),
-- Đơn hàng 23
(23, 5, 1, 12000000),
-- Đơn hàng 24
(24, 6, 1, 3500000);

-- 8. Thêm chat rooms mẫu
INSERT INTO chat_room (user_id, employee_id, status, created_at) VALUES
(2, 4, 'active', '2025-01-15 10:30:00'),
(3, 4, 'closed', '2025-02-20 14:45:00'),
(2, NULL, 'waiting', '2025-03-10 09:15:00'),
(3, 4, 'active', '2025-04-05 16:20:00');

-- 9. Thêm chat messages mẫu
INSERT INTO chat_message (chat_room_id, sender_id, message_type, content, created_at) VALUES
(1, 2, 'text', 'Xin chào, tôi muốn hỏi về sản phẩm', '2025-01-15 10:30:00'),
(1, 4, 'text', 'Chào bạn, tôi có thể giúp gì cho bạn?', '2025-01-15 10:31:00'),
(2, 3, 'text', 'Sản phẩm có bảo hành không?', '2025-02-20 14:45:00'),
(2, 4, 'text', 'Có bạn, sản phẩm bảo hành 12 tháng', '2025-02-20 14:46:00'),
(4, 3, 'text', 'Tôi muốn đặt hàng', '2025-04-05 16:20:00'),
(4, 4, 'text', 'Bạn có thể đặt hàng qua website', '2025-04-05 16:21:00');

-- 10. Thêm reviews mẫu
INSERT INTO review (product_id, user_id, rating, comment, created_at) VALUES
(1, 2, 5, 'Sản phẩm rất tốt, hút bụi hiệu quả', '2025-01-20 10:30:00'),
(2, 3, 4, 'Nồi cơm ngon, tiết kiệm điện', '2025-02-25 14:45:00'),
(3, 2, 5, 'Điều hòa mát, tiết kiệm điện', '2025-03-15 09:15:00'),
(4, 3, 4, 'Máy giặt hoạt động tốt', '2025-04-10 16:20:00'),
(5, 2, 5, 'Tủ lạnh rộng, làm lạnh nhanh', '2025-05-15 11:30:00'),
(6, 3, 4, 'Bếp từ nấu nhanh, dễ sử dụng', '2025-06-20 13:45:00');

-- 11. Thêm vouchers mẫu
INSERT INTO voucher (code, description, discount_type, discount_value, min_order_value, max_discount_value, quantity, start_date, end_date, status) VALUES
('GIAM10', 'Giảm 10% cho đơn hàng từ 1 triệu', 'percent', 10.00, 1000000.00, 500000.00, 100, '2025-01-01 00:00:00', '2025-12-31 23:59:59', 'active'),
('GIAM50K', 'Giảm 50k cho đơn hàng từ 500k', 'fixed', 50000.00, 500000.00, 50000.00, 200, '2025-01-01 00:00:00', '2025-12-31 23:59:59', 'active'),
('GIAM20', 'Giảm 20% cho đơn hàng từ 2 triệu', 'percent', 20.00, 2000000.00, 1000000.00, 50, '2025-01-01 00:00:00', '2025-12-31 23:59:59', 'active');

-- 12. Thêm news mẫu
INSERT INTO news (title, content, author, status) VALUES
('Khuyến mãi mùa hè 2025', 'Giảm giá lên đến 50% cho các sản phẩm điện máy', 'Admin', 'published'),
('Sản phẩm mới ra mắt', 'Bộ sưu tập máy hút bụi thông minh mới nhất', 'Admin', 'published');

-- Hiển thị thống kê sau khi thêm dữ liệu
SELECT 'Thống kê sau khi thêm dữ liệu:' as info;
SELECT COUNT(*) as total_orders FROM `order`;
SELECT COUNT(*) as total_products FROM product;
SELECT COUNT(*) as total_users FROM user;
SELECT COUNT(*) as total_categories FROM category;
SELECT COUNT(*) as total_brands FROM brand; 