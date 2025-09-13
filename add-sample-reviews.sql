-- Script thêm review mẫu để test hiển thị
-- Chạy để có dữ liệu review để xem giao diện

-- ========================================
-- PHẦN 1: KIỂM TRA DỮ LIỆU HIỆN TẠI
-- ========================================

-- 1.1 Kiểm tra users có sẵn
SELECT id, username, email, role 
FROM user 
WHERE role IN ('user', 'admin') 
ORDER BY id;

-- 1.2 Kiểm tra products có sẵn
SELECT id, name, price 
FROM product 
WHERE status = 'active' 
ORDER BY id;

-- 1.3 Kiểm tra reviews hiện tại
SELECT r.*, u.username, p.name as product_name 
FROM review r 
JOIN user u ON r.user_id = u.id 
JOIN product p ON r.product_id = p.id 
ORDER BY r.created_at DESC;

-- ========================================
-- PHẦN 2: THÊM REVIEW MẪU
-- ========================================

-- 2.1 Thêm review cho product 102 (nếu chưa có)
INSERT INTO review (product_id, user_id, rating, comment) VALUES 
(102, 3, 5, 'Sản phẩm rất đẹp và chất lượng tốt! Tôi rất hài lòng với việc mua hàng này. Giao hàng nhanh, đóng gói cẩn thận.'),
(102, 4, 4, 'Sản phẩm đúng như mô tả, giá cả hợp lý. Chất liệu tốt, kiểu dáng đẹp. Sẽ mua thêm sản phẩm khác.'),
(102, 5, 5, 'Tuyệt vời! Sản phẩm vượt quá mong đợi. Chất lượng cao, thiết kế đẹp mắt. Rất đáng để mua.');

-- 2.2 Thêm review cho product 101
INSERT INTO review (product_id, user_id, rating, comment) VALUES 
(101, 3, 4, 'Sản phẩm tốt, đúng như hình ảnh. Giao hàng đúng hẹn, nhân viên phục vụ nhiệt tình.'),
(101, 4, 3, 'Sản phẩm ổn, nhưng có thể cải thiện thêm về chất liệu. Giá cả phù hợp.'),
(101, 5, 5, 'Rất hài lòng! Sản phẩm chất lượng cao, thiết kế đẹp. Đóng gói cẩn thận, giao hàng nhanh.');

-- 2.3 Thêm review cho product 103
INSERT INTO review (product_id, user_id, rating, comment) VALUES 
(103, 3, 5, 'Sản phẩm tuyệt vời! Chất lượng cao cấp, thiết kế hiện đại. Rất đáng tiền.'),
(103, 4, 4, 'Đẹp và chất lượng tốt. Giao hàng nhanh, nhân viên phục vụ tốt. Sẽ mua lại.'),
(103, 5, 4, 'Sản phẩm đúng như mô tả. Chất liệu tốt, kiểu dáng đẹp. Hài lòng với việc mua hàng.');

-- ========================================
-- PHẦN 3: KIỂM TRA KẾT QUẢ
-- ========================================

-- 3.1 Kiểm tra tất cả reviews sau khi thêm
SELECT r.*, u.username, p.name as product_name 
FROM review r 
JOIN user u ON r.user_id = u.id 
JOIN product p ON r.product_id = p.id 
ORDER BY r.created_at DESC;

-- 3.2 Thống kê review theo product
SELECT p.name as product_name,
       COUNT(r.id) as review_count,
       AVG(r.rating) as avg_rating,
       MIN(r.rating) as min_rating,
       MAX(r.rating) as max_rating
FROM product p
LEFT JOIN review r ON p.id = r.product_id
GROUP BY p.id, p.name
HAVING review_count > 0
ORDER BY review_count DESC;

-- 3.3 Thống kê review theo user
SELECT u.username,
       COUNT(r.id) as total_reviews,
       AVG(r.rating) as avg_rating
FROM user u
LEFT JOIN review r ON u.id = r.user_id
GROUP BY u.id, u.username
HAVING total_reviews > 0
ORDER BY total_reviews DESC;

-- 3.4 Kiểm tra review của product 102 (để test giao diện)
SELECT r.*, u.username, p.name as product_name 
FROM review r 
JOIN user u ON r.user_id = u.id 
JOIN product p ON r.product_id = p.id 
WHERE r.product_id = 102
ORDER BY r.created_at DESC;

-- ========================================
-- PHẦN 4: THỐNG KÊ TỔNG QUAN
-- ========================================

-- 4.1 Tổng quan review
SELECT 'Review Summary' as info,
       COUNT(*) as total_reviews,
       COUNT(DISTINCT user_id) as unique_users,
       COUNT(DISTINCT product_id) as unique_products,
       AVG(rating) as avg_rating,
       SUM(CASE WHEN rating = 5 THEN 1 ELSE 0 END) as five_star,
       SUM(CASE WHEN rating = 4 THEN 1 ELSE 0 END) as four_star,
       SUM(CASE WHEN rating = 3 THEN 1 ELSE 0 END) as three_star,
       SUM(CASE WHEN rating = 2 THEN 1 ELSE 0 END) as two_star,
       SUM(CASE WHEN rating = 1 THEN 1 ELSE 0 END) as one_star
FROM review; 