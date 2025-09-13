-- Script kiểm tra và sửa lỗi bảng review
-- Dựa trên cấu trúc: id, product_id, user_id, rating, comment, created_at

-- Bước 1: Kiểm tra cấu trúc bảng review hiện tại
DESCRIBE review;

-- Bước 2: Kiểm tra dữ liệu hiện tại
SELECT * FROM review LIMIT 5;

-- Bước 3: Kiểm tra xem có lỗi nào không
SELECT COUNT(*) as total_reviews FROM review;

-- Bước 4: Test insert một review mới
INSERT INTO review (product_id, user_id, rating, comment) 
VALUES (102, 3, 5, 'Test review from script');

-- Bước 5: Kiểm tra review vừa thêm
SELECT * FROM review WHERE product_id = 102 AND user_id = 3;

-- Bước 6: Xóa review test
DELETE FROM review WHERE product_id = 102 AND user_id = 3 AND comment = 'Test review from script';

-- Bước 7: Kiểm tra lại dữ liệu
SELECT COUNT(*) as total_reviews_after_test FROM review;

-- Bước 8: Kiểm tra các review của product 102
SELECT r.*, u.username, p.name as product_name 
FROM review r 
JOIN user u ON r.user_id = u.id 
JOIN product p ON r.product_id = p.id 
WHERE r.product_id = 102;

-- Bước 9: Kiểm tra xem user 3 đã review product 102 chưa
SELECT COUNT(*) as user_reviewed 
FROM review 
WHERE user_id = 3 AND product_id = 102; 