-- Script test logic ẩn/hiện cuối cùng
-- Sử dụng script: add-status-columns.sql

-- Bước 1: Thiết lập cột status
-- Thêm cột status vào bảng category
ALTER TABLE category ADD COLUMN status VARCHAR(20) DEFAULT 'active';

-- Thêm cột status vào bảng brand  
ALTER TABLE brand ADD COLUMN status VARCHAR(20) DEFAULT 'active';

-- Cập nhật tất cả dữ liệu hiện tại thành active
UPDATE category SET status = 'active' WHERE status IS NULL;
UPDATE brand SET status = 'active' WHERE status IS NULL;

-- Bước 2: Test logic ẩn/hiện đơn giản
-- Test ẩn category
SELECT 'Category trước khi ẩn' as test, id, name, status FROM category WHERE id = 1;

UPDATE category SET status = 'hidden' WHERE id = 1;

SELECT 'Category sau khi ẩn' as test, id, name, status FROM category WHERE id = 1;

-- Test hiện category
UPDATE category SET status = 'active' WHERE id = 1;

SELECT 'Category sau khi hiện' as test, id, name, status FROM category WHERE id = 1;

-- Test ẩn brand
SELECT 'Brand trước khi ẩn' as test, id, name, status FROM brand WHERE id = 1;

UPDATE brand SET status = 'hidden' WHERE id = 1;

SELECT 'Brand sau khi ẩn' as test, id, name, status FROM brand WHERE id = 1;

-- Test hiện brand
UPDATE brand SET status = 'active' WHERE id = 1;

SELECT 'Brand sau khi hiện' as test, id, name, status FROM brand WHERE id = 1;

-- Bước 3: Kiểm tra logic ProductDAO
-- Test query tương tự ProductDAO.getAllProducts()
SELECT 'Sản phẩm hiển thị cho user (chỉ active)' as test,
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

-- Bước 4: Thống kê cuối cùng
SELECT 'Category Summary' as table_name, COUNT(*) as total,
       SUM(CASE WHEN status = 'active' THEN 1 ELSE 0 END) as active_count,
       SUM(CASE WHEN status = 'hidden' THEN 1 ELSE 0 END) as hidden_count
FROM category
UNION ALL
SELECT 'Brand Summary' as table_name, COUNT(*) as total,
       SUM(CASE WHEN status = 'active' THEN 1 ELSE 0 END) as active_count,
       SUM(CASE WHEN status = 'hidden' THEN 1 ELSE 0 END) as hidden_count
FROM brand;

-- Bước 5: Test logic toggle
-- Test toggle category từ active sang hidden
UPDATE category SET status = 'hidden' WHERE id = 1;
SELECT 'Category sau khi toggle sang hidden' as test, id, name, status FROM category WHERE id = 1;

-- Test toggle category từ hidden sang active
UPDATE category SET status = 'active' WHERE id = 1;
SELECT 'Category sau khi toggle sang active' as test, id, name, status FROM category WHERE id = 1;

-- Test toggle brand từ active sang hidden
UPDATE brand SET status = 'hidden' WHERE id = 1;
SELECT 'Brand sau khi toggle sang hidden' as test, id, name, status FROM brand WHERE id = 1;

-- Test toggle brand từ hidden sang active
UPDATE brand SET status = 'active' WHERE id = 1;
SELECT 'Brand sau khi toggle sang active' as test, id, name, status FROM brand WHERE id = 1; 