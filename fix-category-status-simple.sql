-- Script sửa lỗi "Không thể thay đổi trạng thái danh mục"
-- Sử dụng script: add-status-columns.sql

-- Bước 1: Thiết lập cột status cho category
-- Thêm cột status vào bảng category
ALTER TABLE category ADD COLUMN status VARCHAR(20) DEFAULT 'active';

-- Cập nhật tất cả dữ liệu hiện tại thành active
UPDATE category SET status = 'active' WHERE status IS NULL;

-- Bước 2: Test thay đổi trạng thái đơn giản
-- Lấy category đầu tiên để test
SELECT 'Category đầu tiên trước khi thay đổi' as test, id, name, status 
FROM category 
WHERE id = (SELECT MIN(id) FROM category);

-- Thay đổi trạng thái từ active thành hidden
UPDATE category SET status = 'hidden' WHERE id = (SELECT MIN(id) FROM category);

-- Kiểm tra kết quả
SELECT 'Category đầu tiên sau khi ẩn' as test, id, name, status 
FROM category 
WHERE id = (SELECT MIN(id) FROM category);

-- Thay đổi trạng thái từ hidden thành active
UPDATE category SET status = 'active' WHERE id = (SELECT MIN(id) FROM category);

-- Kiểm tra kết quả
SELECT 'Category đầu tiên sau khi hiện' as test, id, name, status 
FROM category 
WHERE id = (SELECT MIN(id) FROM category);

-- Bước 3: Kiểm tra logic ProductDAO
-- Test query tương tự ProductDAO.getAllProducts()
SELECT 'Sản phẩm hiển thị cho user (chỉ active)' as test,
       p.id, p.name, p.status,
       c.name as category_name, c.status as category_status
FROM product p
LEFT JOIN category c ON p.category_id = c.id
WHERE p.status = 'active' 
  AND (c.status = 'active' OR c.status IS NULL)
ORDER BY p.id DESC;

-- Bước 4: Thống kê
SELECT 'Category Summary' as table_name, COUNT(*) as total,
       SUM(CASE WHEN status = 'active' THEN 1 ELSE 0 END) as active_count,
       SUM(CASE WHEN status = 'hidden' THEN 1 ELSE 0 END) as hidden_count
FROM category; 