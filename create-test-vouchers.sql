-- Tạo voucher test cho database
INSERT INTO voucher (code, description, discount_type, discount_value, min_order_value, max_discount_value, quantity, status) VALUES
('SAVE10', 'Giảm 10% cho đơn hàng', 'percent', 10.00, 100000.00, 50000.00, 100, 'active'),
('SAVE20', 'Giảm 20% cho đơn hàng', 'percent', 20.00, 200000.00, 100000.00, 50, 'active'),
('FIXED50K', 'Giảm cố định 50.000₫', 'fixed', 50000.00, 300000.00, 50000.00, 30, 'active'),
('FIXED100K', 'Giảm cố định 100.000₫', 'fixed', 100000.00, 500000.00, 100000.00, 20, 'active'),
('VC01', 'Test voucher 1', 'percent', 5.00, 50000.00, 25000.00, 10, 'active');

-- Kiểm tra voucher đã tạo
SELECT '=== VOUCHER ĐÃ TẠO ===' as info;
SELECT * FROM voucher WHERE status = 'active'; 