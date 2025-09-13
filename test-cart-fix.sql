-- Script test để kiểm tra cart và checkout sau khi sửa lỗi
-- Chạy sau khi đã sửa cart.jsp

-- ========================================
-- PHẦN 1: KIỂM TRA DỮ LIỆU CẦN THIẾT
-- ========================================

-- 1.1 Kiểm tra users
SELECT id, username, email, role, status 
FROM user 
WHERE role = 'user' AND status = 'active'
ORDER BY id;

-- 1.2 Kiểm tra products có ảnh
SELECT p.id, p.name, p.price, p.status, 
       COUNT(pi.id) as image_count,
       MIN(CASE WHEN pi.is_main = 1 THEN pi.image_url END) as main_image
FROM product p
LEFT JOIN product_image pi ON p.id = pi.product_id
WHERE p.status = 'active'
GROUP BY p.id, p.name, p.price, p.status
HAVING image_count > 0
ORDER BY p.id;

-- 1.3 Kiểm tra cart items
SELECT ci.*, p.name as product_name, p.price, u.username
FROM cart_item ci
JOIN product p ON ci.product_id = p.id
JOIN user u ON ci.user_id = u.id
ORDER BY ci.user_id, ci.product_id;

-- ========================================
-- PHẦN 2: TEST THÊM SẢN PHẨM VÀO CART
-- ========================================

-- 2.1 Thêm sản phẩm vào cart cho user 3 (nếu chưa có)
INSERT INTO cart_item (user_id, product_id, quantity) VALUES 
(3, 101, 1),
(3, 102, 2),
(3, 103, 1)
ON DUPLICATE KEY UPDATE quantity = VALUES(quantity);

-- 2.2 Kiểm tra cart sau khi thêm
SELECT ci.*, p.name as product_name, p.price, 
       (p.price * ci.quantity) as line_total,
       u.username
FROM cart_item ci
JOIN product p ON ci.product_id = p.id
JOIN user u ON ci.user_id = u.id
WHERE ci.user_id = 3
ORDER BY ci.product_id;

-- ========================================
-- PHẦN 3: KIỂM TRA PRODUCT IMAGES
-- ========================================

-- 3.1 Kiểm tra ảnh sản phẩm
SELECT p.id, p.name, 
       pi.id as image_id, pi.image_url, pi.is_main
FROM product p
LEFT JOIN product_image pi ON p.id = pi.product_id
WHERE p.id IN (101, 102, 103)
ORDER BY p.id, pi.is_main DESC, pi.id;

-- 3.2 Kiểm tra ảnh chính của từng sản phẩm
SELECT p.id, p.name, pi.image_url as main_image
FROM product p
LEFT JOIN product_image pi ON p.id = pi.product_id AND pi.is_main = 1
WHERE p.id IN (101, 102, 103)
ORDER BY p.id;

-- ========================================
-- PHẦN 4: TEST VOUCHER
-- ========================================

-- 4.1 Kiểm tra voucher có sẵn
SELECT * FROM voucher 
WHERE status = 'active' AND quantity > 0
AND (start_date IS NULL OR start_date <= NOW())
AND (end_date IS NULL OR end_date >= NOW())
ORDER BY id;

-- 4.2 Test voucher cho cart
SELECT 
    ci.user_id,
    SUM(p.price * ci.quantity) as cart_total,
    v.code as voucher_code,
    v.discount_type,
    v.discount_value,
    v.min_order_value,
    CASE 
        WHEN SUM(p.price * ci.quantity) >= v.min_order_value THEN 'Có thể áp dụng'
        ELSE 'Không đủ điều kiện'
    END as can_apply
FROM cart_item ci
JOIN product p ON ci.product_id = p.id
CROSS JOIN voucher v
WHERE ci.user_id = 3 
AND v.status = 'active' 
AND v.quantity > 0
GROUP BY ci.user_id, v.id, v.code, v.discount_type, v.discount_value, v.min_order_value;

-- ========================================
-- PHẦN 5: TÍNH TOÁN TỔNG TIỀN
-- ========================================

-- 5.1 Tính tổng tiền cart của user 3
SELECT 
    ci.user_id,
    u.username,
    COUNT(ci.product_id) as item_count,
    SUM(ci.quantity) as total_quantity,
    SUM(p.price * ci.quantity) as subtotal,
    SUM(p.price * ci.quantity) * 0.1 as vat,
    SUM(p.price * ci.quantity) * 1.1 as total_with_vat
FROM cart_item ci
JOIN product p ON ci.product_id = p.id
JOIN user u ON ci.user_id = u.id
WHERE ci.user_id = 3
GROUP BY ci.user_id, u.username;

-- 5.2 Chi tiết từng sản phẩm trong cart
SELECT 
    ci.product_id,
    p.name as product_name,
    p.price as unit_price,
    ci.quantity,
    (p.price * ci.quantity) as line_total,
    pi.image_url as main_image
FROM cart_item ci
JOIN product p ON ci.product_id = p.id
LEFT JOIN product_image pi ON p.id = pi.product_id AND pi.is_main = 1
WHERE ci.user_id = 3
ORDER BY ci.product_id;

-- ========================================
-- PHẦN 6: KIỂM TRA ORDER HISTORY
-- ========================================

-- 6.1 Kiểm tra orders của user 3
SELECT o.*, 
       COUNT(od.id) as item_count,
       SUM(od.price * od.quantity) as order_total
FROM `order` o
LEFT JOIN order_detail od ON o.id = od.order_id
WHERE o.user_id = 3
GROUP BY o.id
ORDER BY o.created_at DESC;

-- 6.2 Kiểm tra order details
SELECT od.*, p.name as product_name
FROM order_detail od
JOIN product p ON od.product_id = p.id
JOIN `order` o ON od.order_id = o.id
WHERE o.user_id = 3
ORDER BY o.created_at DESC, od.id;

-- ========================================
-- PHẦN 7: DỌN DẸP TEST DATA
-- ========================================

-- 7.1 Xóa cart items test (nếu cần)
-- DELETE FROM cart_item WHERE user_id = 3;

-- 7.2 Kiểm tra cart sau khi dọn dẹp
SELECT COUNT(*) as remaining_cart_items 
FROM cart_item WHERE user_id = 3;

-- ========================================
-- PHẦN 8: TỔNG KẾT
-- ========================================

-- 8.1 Thống kê tổng quan
SELECT 'Cart System Status' as info,
       COUNT(DISTINCT ci.user_id) as users_with_cart,
       COUNT(ci.id) as total_cart_items,
       SUM(ci.quantity) as total_quantities,
       AVG(p.price * ci.quantity) as avg_cart_value
FROM cart_item ci
JOIN product p ON ci.product_id = p.id
UNION ALL
SELECT 'Product Images Status' as info,
       COUNT(DISTINCT p.id) as products_with_images,
       COUNT(pi.id) as total_images,
       COUNT(CASE WHEN pi.is_main = 1 THEN 1 END) as main_images,
       0 as dummy
FROM product p
LEFT JOIN product_image pi ON p.id = pi.product_id
WHERE p.status = 'active'; 