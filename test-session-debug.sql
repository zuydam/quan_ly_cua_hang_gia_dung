-- Script debug session và kiểm tra user login
-- Chạy để kiểm tra xem user có tồn tại và có thể review không

-- ========================================
-- PHẦN 1: KIỂM TRA USER
-- ========================================

-- 1.1 Kiểm tra user ID = 3 có tồn tại không
SELECT id, username, email, role, status 
FROM user 
WHERE id = 3;

-- 1.2 Kiểm tra tất cả users
SELECT id, username, email, role, status 
FROM user 
ORDER BY id;

-- 1.3 Kiểm tra user có thể review (role = 'user' hoặc 'admin')
SELECT id, username, email, role, status 
FROM user 
WHERE role IN ('user', 'admin') AND status = 'active'
ORDER BY id;

-- ========================================
-- PHẦN 2: KIỂM TRA PRODUCT
-- ========================================

-- 2.1 Kiểm tra product ID = 102 có tồn tại không
SELECT id, name, price, stock, status, category_id, brand_id
FROM product 
WHERE id = 102;

-- 2.2 Kiểm tra product có active không
SELECT id, name, price, stock, status, category_id, brand_id
FROM product 
WHERE id = 102 AND status = 'active';

-- ========================================
-- PHẦN 3: KIỂM TRA REVIEW HIỆN TẠI
-- ========================================

-- 3.1 Kiểm tra review của user 3 cho product 102
SELECT r.*, u.username, p.name as product_name 
FROM review r 
JOIN user u ON r.user_id = u.id 
JOIN product p ON r.product_id = p.id 
WHERE r.user_id = 3 AND r.product_id = 102;

-- 3.2 Kiểm tra tất cả review của product 102
SELECT r.*, u.username, p.name as product_name 
FROM review r 
JOIN user u ON r.user_id = u.id 
JOIN product p ON r.product_id = p.id 
WHERE r.product_id = 102
ORDER BY r.created_at DESC;

-- 3.3 Thống kê review theo user
SELECT u.username, u.id as user_id,
       COUNT(r.id) as total_reviews,
       AVG(r.rating) as avg_rating
FROM user u
LEFT JOIN review r ON u.id = r.user_id
GROUP BY u.id, u.username
ORDER BY total_reviews DESC;

-- ========================================
-- PHẦN 4: TEST THÊM REVIEW
-- ========================================

-- 4.1 Test thêm review mới cho user 3, product 102
INSERT INTO review (product_id, user_id, rating, comment) 
VALUES (102, 3, 5, 'Test review từ script debug session');

-- 4.2 Kiểm tra review vừa thêm
SELECT r.*, u.username, p.name as product_name 
FROM review r 
JOIN user u ON r.user_id = u.id 
JOIN product p ON r.product_id = p.id 
WHERE r.product_id = 102 AND r.user_id = 3
ORDER BY r.created_at DESC;

-- 4.3 Xóa review test
DELETE FROM review WHERE product_id = 102 AND user_id = 3 AND comment = 'Test review từ script debug session';

-- ========================================
-- PHẦN 5: KIỂM TRA SESSION ATTRIBUTES
-- ========================================

-- 5.1 Tạo bảng tạm để test session (nếu cần)
-- CREATE TABLE session_debug (
--     id INT AUTO_INCREMENT PRIMARY KEY,
--     session_id VARCHAR(255),
--     user_id INT,
--     username VARCHAR(255),
--     created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
-- );

-- 5.2 Thống kê cuối cùng
SELECT 'User Summary' as info,
       COUNT(*) as total_users,
       SUM(CASE WHEN role = 'user' THEN 1 ELSE 0 END) as regular_users,
       SUM(CASE WHEN role = 'admin' THEN 1 ELSE 0 END) as admin_users,
       SUM(CASE WHEN status = 'active' THEN 1 ELSE 0 END) as active_users
FROM user
UNION ALL
SELECT 'Product Summary' as info,
       COUNT(*) as total_products,
       SUM(CASE WHEN status = 'active' THEN 1 ELSE 0 END) as active_products,
       AVG(price) as avg_price,
       0 as dummy
FROM product
UNION ALL
SELECT 'Review Summary' as info,
       COUNT(*) as total_reviews,
       COUNT(DISTINCT user_id) as unique_users,
       COUNT(DISTINCT product_id) as unique_products,
       AVG(rating) as avg_rating
FROM review; 