-- Script test để kiểm tra xem lỗi updated_at đã được sửa chưa
-- Chạy sau khi đã sửa ReviewDAO.java

-- ========================================
-- PHẦN 1: KIỂM TRA CẤU TRÚC BẢNG
-- ========================================

-- 1.1 Kiểm tra cấu trúc bảng review
DESCRIBE review;

-- 1.2 Xác nhận bảng chỉ có created_at, không có updated_at
SELECT COLUMN_NAME, DATA_TYPE 
FROM INFORMATION_SCHEMA.COLUMNS 
WHERE TABLE_NAME = 'review' 
AND TABLE_SCHEMA = DATABASE()
ORDER BY ORDINAL_POSITION;

-- ========================================
-- PHẦN 2: TEST DỮ LIỆU REVIEW
-- ========================================

-- 2.1 Kiểm tra dữ liệu review hiện tại
SELECT * FROM review ORDER BY created_at DESC LIMIT 5;

-- 2.2 Test query giống như ReviewDAO.getAllReviews()
SELECT r.*, u.username, p.name as product_name 
FROM review r 
JOIN user u ON r.user_id = u.id 
JOIN product p ON r.product_id = p.id 
ORDER BY r.created_at DESC 
LIMIT 5;

-- 2.3 Test query giống như ReviewDAO.getReviewsByProductId()
SELECT r.*, u.username, p.name as product_name 
FROM review r 
JOIN user u ON r.user_id = u.id 
JOIN product p ON r.product_id = p.id 
WHERE r.product_id = 102
ORDER BY r.created_at DESC;

-- 2.4 Test query giống như ReviewDAO.getUserReviewForProduct()
SELECT r.*, u.username, p.name as product_name 
FROM review r 
JOIN user u ON r.user_id = u.id 
JOIN product p ON r.product_id = p.id 
WHERE r.user_id = 3 AND r.product_id = 102;

-- ========================================
-- PHẦN 3: TEST THÊM REVIEW MỚI
-- ========================================

-- 3.1 Thêm review test để kiểm tra
INSERT INTO review (product_id, user_id, rating, comment) 
VALUES (102, 3, 4, 'Test review sau khi sửa lỗi updated_at - ' || NOW());

-- 3.2 Kiểm tra review vừa thêm
SELECT r.*, u.username, p.name as product_name 
FROM review r 
JOIN user u ON r.user_id = u.id 
JOIN product p ON r.product_id = p.id 
WHERE r.comment LIKE 'Test review sau khi sửa lỗi%'
ORDER BY r.created_at DESC;

-- ========================================
-- PHẦN 4: KIỂM TRA TÍNH NĂNG
-- ========================================

-- 4.1 Kiểm tra average rating
SELECT 
    p.name as product_name,
    COUNT(r.id) as review_count,
    AVG(r.rating) as avg_rating,
    MIN(r.rating) as min_rating,
    MAX(r.rating) as max_rating
FROM product p
LEFT JOIN review r ON p.id = r.product_id
GROUP BY p.id, p.name
HAVING review_count > 0
ORDER BY review_count DESC;

-- 4.2 Kiểm tra review count theo product
SELECT 
    p.name as product_name,
    COUNT(r.id) as review_count
FROM product p
LEFT JOIN review r ON p.id = r.product_id
GROUP BY p.id, p.name
ORDER BY review_count DESC;

-- 4.3 Kiểm tra user review summary
SELECT 
    u.username,
    COUNT(r.id) as total_reviews,
    AVG(r.rating) as avg_rating
FROM user u
LEFT JOIN review r ON u.id = r.user_id
GROUP BY u.id, u.username
HAVING total_reviews > 0
ORDER BY total_reviews DESC;

-- ========================================
-- PHẦN 5: DỌN DẸP TEST DATA
-- ========================================

-- 5.1 Xóa review test
DELETE FROM review WHERE comment LIKE 'Test review sau khi sửa lỗi%';

-- 5.2 Xác nhận đã xóa
SELECT COUNT(*) as remaining_test_reviews 
FROM review 
WHERE comment LIKE 'Test review sau khi sửa lỗi%';

-- ========================================
-- PHẦN 6: TỔNG KẾT
-- ========================================

-- 6.1 Thống kê cuối cùng
SELECT 'Review System Status' as info,
       COUNT(*) as total_reviews,
       COUNT(DISTINCT user_id) as unique_users,
       COUNT(DISTINCT product_id) as unique_products,
       AVG(rating) as avg_rating,
       'OK - No updated_at column error' as status
FROM review; 