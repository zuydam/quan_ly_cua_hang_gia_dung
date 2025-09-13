-- Script kiểm tra và sửa lỗi "Không thể thay đổi trạng thái danh mục"
-- Bước 1: Kiểm tra cấu trúc bảng category
SELECT '=== KIỂM TRA CẤU TRÚC BẢNG CATEGORY ===' as step;
DESCRIBE category;

-- Bước 2: Kiểm tra dữ liệu hiện tại
SELECT '=== KIỂM TRA DỮ LIỆU CATEGORY ===' as step;
SELECT id, name, 
       CASE 
           WHEN status IS NULL THEN 'NULL'
           WHEN status = '' THEN 'EMPTY'
           ELSE status
       END as status,
       CASE 
           WHEN status IS NULL THEN 'CẦN SỬA'
           WHEN status = '' THEN 'CẦN SỬA'
           WHEN LENGTH(status) > 20 THEN 'CẦN SỬA'
           ELSE 'OK'
       END as status_check
FROM category
ORDER BY id;

-- Bước 3: Sửa lỗi cột status nếu cần
SELECT '=== SỬA LỖI CỘT STATUS ===' as step;

-- Thêm cột status nếu chưa có
ALTER TABLE category ADD COLUMN status VARCHAR(20) DEFAULT 'active';

-- Sửa kích thước cột nếu cần
ALTER TABLE category MODIFY COLUMN status VARCHAR(20) DEFAULT 'active';

-- Cập nhật dữ liệu NULL hoặc empty
UPDATE category SET status = 'active' WHERE status IS NULL OR status = '';

-- Bước 4: Test thay đổi trạng thái
SELECT '=== TEST THAY ĐỔI TRẠNG THÁI ===' as step;

-- Lấy category đầu tiên để test
SELECT 'Category đầu tiên trước khi thay đổi' as test, id, name, status 
FROM category 
WHERE id = (SELECT MIN(id) FROM category);

-- Thay đổi trạng thái category đầu tiên
UPDATE category 
SET status = CASE 
    WHEN status = 'active' THEN 'hidden'
    ELSE 'active'
END 
WHERE id = (SELECT MIN(id) FROM category);

-- Kiểm tra kết quả
SELECT 'Category đầu tiên sau khi thay đổi' as test, id, name, status 
FROM category 
WHERE id = (SELECT MIN(id) FROM category);

-- Bước 5: Kiểm tra logic ProductDAO
SELECT '=== KIỂM TRA LOGIC PRODUCTDAO ===' as step;

-- Test query tương tự ProductDAO.getAllProducts()
SELECT 'Sản phẩm hiển thị cho user (chỉ active)' as test,
       p.id, p.name, p.status,
       c.name as category_name, c.status as category_status
FROM product p
LEFT JOIN category c ON p.category_id = c.id
WHERE p.status = 'active' 
  AND (c.status = 'active' OR c.status IS NULL)
ORDER BY p.id DESC;

-- Bước 6: Thống kê cuối cùng
SELECT '=== THỐNG KÊ CUỐI CÙNG ===' as step;

SELECT 'Category Summary' as table_name, COUNT(*) as total,
       SUM(CASE WHEN status = 'active' THEN 1 ELSE 0 END) as active_count,
       SUM(CASE WHEN status = 'hidden' THEN 1 ELSE 0 END) as hidden_count,
       SUM(CASE WHEN status IS NULL OR status = '' THEN 1 ELSE 0 END) as null_count
FROM category;

-- Bước 7: Kiểm tra lỗi có thể xảy ra
SELECT '=== KIỂM TRA LỖI CÓ THỂ XẢY RA ===' as step;

-- Kiểm tra xem có category nào không có ID hợp lệ không
SELECT 'Category không có ID hợp lệ' as check_type, COUNT(*) as count
FROM category 
WHERE id IS NULL OR id <= 0;

-- Kiểm tra xem có category nào có tên trống không
SELECT 'Category có tên trống' as check_type, COUNT(*) as count
FROM category 
WHERE name IS NULL OR name = '';

-- Kiểm tra xem có category nào có status không hợp lệ không
SELECT 'Category có status không hợp lệ' as check_type, COUNT(*) as count
FROM category 
WHERE status NOT IN ('active', 'hidden') AND status IS NOT NULL; 