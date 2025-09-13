-- Script test chức năng review sau khi sửa lỗi multipart
-- Chạy sau khi đã sửa ReviewServlet và product-detail.jsp

-- ========================================
-- PHẦN 1: KIỂM TRA CẤU TRÚC BẢNG
-- ========================================

-- 1.1 Kiểm tra cấu trúc bảng review
DESCRIBE review;

-- 1.2 Kiểm tra dữ liệu hiện tại
SELECT COUNT(*) as total_reviews FROM review;

-- 1.3 Kiểm tra các review của product 102
SELECT r.*, u.username, p.name as product_name 
FROM review r 
JOIN user u ON r.user_id = u.id 
JOIN product p ON r.product_id = p.id 
WHERE r.product_id = 102;

-- ========================================
-- PHẦN 2: TEST THÊM REVIEW MỚI
-- ========================================

-- 2.1 Kiểm tra xem user 3 đã review product 102 chưa
SELECT COUNT(*) as user_reviewed_count
FROM review 
WHERE user_id = 3 AND product_id = 102;

-- 2.2 Test thêm review mới (nếu chưa có)
INSERT INTO review (product_id, user_id, rating, comment) 
VALUES (102, 3, 5, 'Test review sau khi sửa lỗi multipart');

-- 2.3 Kiểm tra review vừa thêm
SELECT r.*, u.username, p.name as product_name 
FROM review r 
JOIN user u ON r.user_id = u.id 
JOIN product p ON r.product_id = p.id 
WHERE r.product_id = 102 AND r.user_id = 3;

-- ========================================
-- PHẦN 3: TEST UPDATE REVIEW
-- ========================================

-- 3.1 Test update review
UPDATE review 
SET rating = 4, comment = 'Updated review sau khi sửa lỗi multipart'
WHERE product_id = 102 AND user_id = 3;

-- 3.2 Kiểm tra review sau khi update
SELECT r.*, u.username, p.name as product_name 
FROM review r 
JOIN user u ON r.user_id = u.id 
JOIN product p ON r.product_id = p.id 
WHERE r.product_id = 102 AND r.user_id = 3;

-- ========================================
-- PHẦN 4: TEST DELETE REVIEW
-- ========================================

-- 4.1 Test delete review
DELETE FROM review WHERE product_id = 102 AND user_id = 3;

-- 4.2 Kiểm tra sau khi delete
SELECT COUNT(*) as reviews_after_delete
FROM review 
WHERE user_id = 3 AND product_id = 102;

-- ========================================
-- PHẦN 5: THỐNG KÊ CUỐI CÙNG
-- ========================================

-- 5.1 Thống kê review
SELECT 'Review Summary' as info,
       COUNT(*) as total_reviews,
       COUNT(DISTINCT product_id) as products_reviewed,
       COUNT(DISTINCT user_id) as users_reviewed,
       AVG(rating) as avg_rating
FROM review;

-- 5.2 Thống kê review theo product
SELECT p.name as product_name,
       COUNT(r.id) as review_count,
       AVG(r.rating) as avg_rating
FROM product p
LEFT JOIN review r ON p.id = r.product_id
GROUP BY p.id, p.name
HAVING review_count > 0
ORDER BY review_count DESC;

-- 5.3 Thống kê review theo user
SELECT u.username,
       COUNT(r.id) as review_count,
       AVG(r.rating) as avg_rating
FROM user u
LEFT JOIN review r ON u.id = r.user_id
GROUP BY u.id, u.username
HAVING review_count > 0
ORDER BY review_count DESC; 