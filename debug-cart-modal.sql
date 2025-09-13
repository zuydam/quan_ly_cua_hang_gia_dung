-- Script debug cart và modal checkout
-- Chạy để kiểm tra dữ liệu

-- ========================================
-- PHẦN 1: KIỂM TRA DỮ LIỆU CART
-- ========================================

-- 1.1 Kiểm tra cart items của user 3
SELECT 
    ci.id,
    ci.user_id,
    ci.product_id,
    ci.quantity,
    p.name as product_name,
    p.price as unit_price,
    (p.price * ci.quantity) as line_total,
    u.username
FROM cart_item ci
JOIN product p ON ci.product_id = p.id
JOIN user u ON ci.user_id = u.id
WHERE ci.user_id = 3
ORDER BY ci.product_id;

-- 1.2 Kiểm tra ảnh sản phẩm trong cart
SELECT 
    ci.product_id,
    p.name as product_name,
    pi.image_url as main_image,
    pi.is_main
FROM cart_item ci
JOIN product p ON ci.product_id = p.id
LEFT JOIN product_image pi ON p.id = pi.product_id AND pi.is_main = 1
WHERE ci.user_id = 3
ORDER BY ci.product_id;

-- ========================================
-- PHẦN 2: KIỂM TRA MODAL DATA
-- ========================================

-- 2.1 Tạo dữ liệu test cho modal
-- Đảm bảo có ít nhất 2 sản phẩm trong cart
INSERT INTO cart_item (user_id, product_id, quantity) VALUES 
(3, 101, 1),
(3, 102, 2)
ON DUPLICATE KEY UPDATE quantity = VALUES(quantity);

-- 2.2 Kiểm tra sau khi thêm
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
-- PHẦN 3: KIỂM TRA PRODUCT IMAGES
-- ========================================

-- 3.1 Kiểm tra ảnh của các sản phẩm trong cart
SELECT 
    p.id,
    p.name,
    COUNT(pi.id) as image_count,
    GROUP_CONCAT(CASE WHEN pi.is_main = 1 THEN pi.image_url END) as main_image
FROM product p
LEFT JOIN product_image pi ON p.id = pi.product_id
WHERE p.id IN (SELECT DISTINCT product_id FROM cart_item WHERE user_id = 3)
GROUP BY p.id, p.name;

-- 3.2 Đảm bảo có ảnh chính cho các sản phẩm
UPDATE product_image 
SET is_main = 1 
WHERE product_id IN (101, 102) 
AND id = (SELECT MIN(id) FROM product_image WHERE product_id = product_image.product_id);

-- ========================================
-- PHẦN 4: TÍNH TOÁN TỔNG TIỀN
-- ========================================

-- 4.1 Tính tổng cart của user 3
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

-- ========================================
-- PHẦN 5: DEBUG INFO
-- ========================================

-- 5.1 Thông tin debug
SELECT 'CART DEBUG INFO' as info;

SELECT 
    'User 3 Cart Items' as description,
    COUNT(*) as count
FROM cart_item 
WHERE user_id = 3

UNION ALL

SELECT 
    'Products with Images' as description,
    COUNT(DISTINCT p.id) as count
FROM cart_item ci
JOIN product p ON ci.product_id = p.id
JOIN product_image pi ON p.id = pi.product_id
WHERE ci.user_id = 3

UNION ALL

SELECT 
    'Total Cart Value' as description,
    SUM(p.price * ci.quantity) as count
FROM cart_item ci
JOIN product p ON ci.product_id = p.id
WHERE ci.user_id = 3; 