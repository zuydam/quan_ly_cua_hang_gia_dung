-- Script test logic ẩn/hiện theo script SQL đơn giản
-- Sử dụng script: add-status-columns.sql

-- Bước 1: Kiểm tra dữ liệu hiện tại
SELECT '=== KIỂM TRA DỮ LIỆU HIỆN TẠI ===' as step;

-- Kiểm tra cấu trúc bảng
DESCRIBE category;
DESCRIBE brand;
DESCRIBE product;

-- Kiểm tra dữ liệu
SELECT 'Category Data' as table_name, id, name, 
       CASE 
           WHEN status IS NULL THEN 'NULL'
           WHEN status = '' THEN 'EMPTY'
           ELSE status
       END as status
FROM category
ORDER BY id;

SELECT 'Brand Data' as table_name, id, name,
       CASE 
           WHEN status IS NULL THEN 'NULL'
           WHEN status = '' THEN 'EMPTY'
           ELSE status
       END as status
FROM brand
ORDER BY id;

-- Bước 2: Thực hiện script ẩn/hiện
SELECT '=== THỰC HIỆN SCRIPT ẨN/HIỆN ===' as step;

-- Thêm cột status nếu chưa có
ALTER TABLE category ADD COLUMN status VARCHAR(20) DEFAULT 'active';
ALTER TABLE brand ADD COLUMN status VARCHAR(20) DEFAULT 'active';

-- Cập nhật dữ liệu hiện tại
UPDATE category SET status = 'active' WHERE status IS NULL;
UPDATE brand SET status = 'active' WHERE status IS NULL;

-- Bước 3: Test logic ẩn/hiện
SELECT '=== TEST LOGIC ẨN/HIỆN ===' as step;

-- Test 1: Ẩn một category
UPDATE category SET status = 'hidden' WHERE id = 1;
SELECT 'Category 1 hidden' as test, id, name, status FROM category WHERE id = 1;

-- Test 2: Ẩn một brand  
UPDATE brand SET status = 'hidden' WHERE id = 1;
SELECT 'Brand 1 hidden' as test, id, name, status FROM brand WHERE id = 1;

-- Test 3: Kiểm tra sản phẩm bị ẩn
SELECT 'Products affected by hidden category/brand' as test,
       p.id, p.name, p.status,
       c.name as category_name, c.status as category_status,
       b.name as brand_name, b.status as brand_status
FROM product p
LEFT JOIN category c ON p.category_id = c.id
LEFT JOIN brand b ON p.brand_id = b.id
WHERE c.status = 'hidden' OR b.status = 'hidden'
ORDER BY p.id;

-- Test 4: Hiện lại category và brand
UPDATE category SET status = 'active' WHERE id = 1;
UPDATE brand SET status = 'active' WHERE id = 1;

-- Test 5: Kiểm tra sản phẩm được hiện lại
SELECT 'Products visible after showing category/brand' as test,
       p.id, p.name, p.status,
       c.name as category_name, c.status as category_status,
       b.name as brand_name, b.status as brand_status
FROM product p
LEFT JOIN category c ON p.category_id = c.id
LEFT JOIN brand b ON p.brand_id = b.id
WHERE c.status = 'active' AND b.status = 'active'
ORDER BY p.id;

-- Bước 4: Kiểm tra logic filter trong ProductDAO
SELECT '=== TEST LOGIC FILTER PRODUCTDAO ===' as step;

-- Test query tương tự ProductDAO.getAllProducts()
SELECT 'Products visible to users (active only)' as test,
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

-- Bước 5: Thống kê cuối cùng
SELECT '=== THỐNG KÊ CUỐI CÙNG ===' as step;

SELECT 'Category Summary' as table_name, COUNT(*) as total,
       SUM(CASE WHEN status = 'active' THEN 1 ELSE 0 END) as active_count,
       SUM(CASE WHEN status = 'hidden' THEN 1 ELSE 0 END) as hidden_count
FROM category
UNION ALL
SELECT 'Brand Summary' as table_name, COUNT(*) as total,
       SUM(CASE WHEN status = 'active' THEN 1 ELSE 0 END) as active_count,
       SUM(CASE WHEN status = 'hidden' THEN 1 ELSE 0 END) as hidden_count
FROM brand
UNION ALL
SELECT 'Product Summary' as table_name, COUNT(*) as total,
       SUM(CASE WHEN status = 'active' THEN 1 ELSE 0 END) as active_count,
       SUM(CASE WHEN status = 'hidden' THEN 1 ELSE 0 END) as hidden_count
FROM product; 