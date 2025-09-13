-- Script test toàn bộ chức năng ẩn/hiện và review
-- Chạy theo thứ tự: add-status-columns.sql -> test-complete-functionality.sql

-- ========================================
-- PHẦN 1: THIẾT LẬP CƠ BẢN
-- ========================================

-- 1.1 Thiết lập cột status cho category và brand
ALTER TABLE category ADD COLUMN status VARCHAR(20) DEFAULT 'active';
ALTER TABLE brand ADD COLUMN status VARCHAR(20) DEFAULT 'active';

-- 1.2 Cập nhật dữ liệu hiện tại
UPDATE category SET status = 'active' WHERE status IS NULL;
UPDATE brand SET status = 'active' WHERE status IS NULL;

-- ========================================
-- PHẦN 2: TEST CHỨC NĂNG ẨN/HIỆN
-- ========================================

-- 2.1 Kiểm tra trạng thái ban đầu
SELECT 'Category Status' as table_name, id, name, status FROM category ORDER BY id;
SELECT 'Brand Status' as table_name, id, name, status FROM brand ORDER BY id;

-- 2.2 Test ẩn category
UPDATE category SET status = 'hidden' WHERE id = 1;
SELECT 'Category sau khi ẩn ID=1' as test, id, name, status FROM category WHERE id = 1;

-- 2.3 Test ẩn brand
UPDATE brand SET status = 'hidden' WHERE id = 1;
SELECT 'Brand sau khi ẩn ID=1' as test, id, name, status FROM brand WHERE id = 1;

-- 2.4 Kiểm tra sản phẩm hiển thị cho user (chỉ active)
SELECT 'Sản phẩm hiển thị cho user' as test,
       p.id, p.name, p.status,
       c.name as category_name, c.status as category_status,
       b.name as brand_name, b.status as brand_status
FROM product p
LEFT JOIN brand b ON p.brand_id = b.id
LEFT JOIN category c ON p.category_id = c.id
WHERE p.status = 'active' 
  AND (c.status = 'active' OR c.status IS NULL)
  AND (b.status = 'active' OR b.status IS NULL)
ORDER BY p.id DESC;

-- 2.5 Test hiện lại category và brand
UPDATE category SET status = 'active' WHERE id = 1;
UPDATE brand SET status = 'active' WHERE id = 1;

-- ========================================
-- PHẦN 3: TEST CHỨC NĂNG REVIEW
-- ========================================

-- 3.1 Kiểm tra cấu trúc bảng review
DESCRIBE review;

-- 3.2 Kiểm tra dữ liệu review hiện tại
SELECT COUNT(*) as total_reviews FROM review;

-- 3.3 Test thêm review mới
INSERT INTO review (product_id, user_id, rating, comment) 
VALUES (102, 3, 5, 'Test review từ script SQL');

-- 3.4 Kiểm tra review vừa thêm
SELECT r.*, u.username, p.name as product_name 
FROM review r 
JOIN user u ON r.user_id = u.id 
JOIN product p ON r.product_id = p.id 
WHERE r.product_id = 102 AND r.user_id = 3;

-- 3.5 Test kiểm tra user đã review chưa
SELECT COUNT(*) as user_reviewed_count
FROM review 
WHERE user_id = 3 AND product_id = 102;

-- 3.6 Test update review
UPDATE review 
SET rating = 4, comment = 'Updated review từ script SQL'
WHERE product_id = 102 AND user_id = 3;

-- 3.7 Kiểm tra review sau khi update
SELECT r.*, u.username, p.name as product_name 
FROM review r 
JOIN user u ON r.user_id = u.id 
JOIN product p ON r.product_id = p.id 
WHERE r.product_id = 102 AND r.user_id = 3;

-- 3.8 Test delete review
DELETE FROM review WHERE product_id = 102 AND user_id = 3;

-- 3.9 Kiểm tra sau khi delete
SELECT COUNT(*) as reviews_after_delete
FROM review 
WHERE user_id = 3 AND product_id = 102;

-- ========================================
-- PHẦN 4: THỐNG KÊ CUỐI CÙNG
-- ========================================

-- 4.1 Thống kê trạng thái
SELECT 'Category Summary' as table_name, COUNT(*) as total,
       SUM(CASE WHEN status = 'active' THEN 1 ELSE 0 END) as active_count,
       SUM(CASE WHEN status = 'hidden' THEN 1 ELSE 0 END) as hidden_count
FROM category
UNION ALL
SELECT 'Brand Summary' as table_name, COUNT(*) as total,
       SUM(CASE WHEN status = 'active' THEN 1 ELSE 0 END) as active_count,
       SUM(CASE WHEN status = 'hidden' THEN 1 ELSE 0 END) as hidden_count
FROM brand;

-- 4.2 Thống kê review
SELECT 'Review Summary' as info,
       COUNT(*) as total_reviews,
       COUNT(DISTINCT product_id) as products_reviewed,
       COUNT(DISTINCT user_id) as users_reviewed,
       AVG(rating) as avg_rating
FROM review;

-- 4.3 Thống kê sản phẩm
SELECT 'Product Summary' as info,
       COUNT(*) as total_products,
       SUM(CASE WHEN status = 'active' THEN 1 ELSE 0 END) as active_products,
       SUM(CASE WHEN status = 'hidden' THEN 1 ELSE 0 END) as hidden_products
FROM product; 