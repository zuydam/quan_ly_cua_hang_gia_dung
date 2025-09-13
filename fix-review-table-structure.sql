-- Script kiểm tra và sửa cấu trúc bảng review
-- Đảm bảo bảng review chỉ có created_at, không có updated_at

-- ========================================
-- PHẦN 1: KIỂM TRA CẤU TRÚC BẢNG REVIEW
-- ========================================

-- 1.1 Kiểm tra cấu trúc bảng review
DESCRIBE review;

-- 1.2 Kiểm tra các cột có trong bảng review
SELECT COLUMN_NAME, DATA_TYPE, IS_NULLABLE, COLUMN_DEFAULT
FROM INFORMATION_SCHEMA.COLUMNS 
WHERE TABLE_NAME = 'review' 
AND TABLE_SCHEMA = DATABASE()
ORDER BY ORDINAL_POSITION;

-- ========================================
-- PHẦN 2: SỬA CẤU TRÚC BẢNG (NẾU CẦN)
-- ========================================

-- 2.1 Xóa cột updated_at nếu tồn tại (chỉ chạy nếu cần)
-- ALTER TABLE review DROP COLUMN IF EXISTS updated_at;

-- 2.2 Đảm bảo cột created_at có DEFAULT NOW()
-- ALTER TABLE review MODIFY COLUMN created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP;

-- ========================================
-- PHẦN 3: KIỂM TRA DỮ LIỆU
-- ========================================

-- 3.1 Kiểm tra dữ liệu review hiện tại
SELECT * FROM review LIMIT 5;

-- 3.2 Kiểm tra số lượng review
SELECT COUNT(*) as total_reviews FROM review;

-- 3.3 Kiểm tra review với thông tin user và product
SELECT r.*, u.username, p.name as product_name 
FROM review r 
JOIN user u ON r.user_id = u.id 
JOIN product p ON r.product_id = p.id 
ORDER BY r.created_at DESC 
LIMIT 5;

-- ========================================
-- PHẦN 4: TEST INSERT/UPDATE
-- ========================================

-- 4.1 Test thêm review mới (nếu cần)
-- INSERT INTO review (product_id, user_id, rating, comment) 
-- VALUES (102, 3, 5, 'Test review sau khi sửa cấu trúc bảng');

-- 4.2 Test update review (nếu cần)
-- UPDATE review SET comment = 'Comment đã được cập nhật' 
-- WHERE id = (SELECT MAX(id) FROM review);

-- 4.3 Kiểm tra kết quả
SELECT r.*, u.username, p.name as product_name 
FROM review r 
JOIN user u ON r.user_id = u.id 
JOIN product p ON r.product_id = p.id 
ORDER BY r.created_at DESC 
LIMIT 3;

-- ========================================
-- PHẦN 5: THỐNG KÊ
-- ========================================

-- 5.1 Thống kê review theo product
SELECT p.name as product_name,
       COUNT(r.id) as review_count,
       AVG(r.rating) as avg_rating
FROM product p
LEFT JOIN review r ON p.id = r.product_id
GROUP BY p.id, p.name
HAVING review_count > 0
ORDER BY review_count DESC;

-- 5.2 Thống kê review theo user
SELECT u.username,
       COUNT(r.id) as total_reviews,
       AVG(r.rating) as avg_rating
FROM user u
LEFT JOIN review r ON u.id = r.user_id
GROUP BY u.id, u.username
HAVING total_reviews > 0
ORDER BY total_reviews DESC;

-- 5.3 Tổng quan review
SELECT 'Review Summary' as info,
       COUNT(*) as total_reviews,
       COUNT(DISTINCT user_id) as unique_users,
       COUNT(DISTINCT product_id) as unique_products,
       AVG(rating) as avg_rating
FROM review; 