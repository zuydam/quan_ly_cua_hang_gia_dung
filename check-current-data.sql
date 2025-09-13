-- Script kiểm tra dữ liệu hiện tại của bảng category và brand
-- Kiểm tra cấu trúc bảng category
DESCRIBE category;

-- Kiểm tra dữ liệu bảng category
SELECT 'Category Data' as info, id, name, 
       CASE 
           WHEN status IS NULL THEN 'NULL'
           WHEN status = '' THEN 'EMPTY'
           ELSE status
       END as status
FROM category
ORDER BY id;

-- Kiểm tra cấu trúc bảng brand
DESCRIBE brand;

-- Kiểm tra dữ liệu bảng brand
SELECT 'Brand Data' as info, id, name,
       CASE 
           WHEN status IS NULL THEN 'NULL'
           WHEN status = '' THEN 'EMPTY'
           ELSE status
       END as status
FROM brand
ORDER BY id;

-- Thống kê tổng quan
SELECT 'Category Summary' as table_name, COUNT(*) as total_records,
       SUM(CASE WHEN status IS NULL THEN 1 ELSE 0 END) as null_status,
       SUM(CASE WHEN status = '' THEN 1 ELSE 0 END) as empty_status,
       SUM(CASE WHEN status = 'active' THEN 1 ELSE 0 END) as active_status,
       SUM(CASE WHEN status = 'hidden' THEN 1 ELSE 0 END) as hidden_status
FROM category
UNION ALL
SELECT 'Brand Summary' as table_name, COUNT(*) as total_records,
       SUM(CASE WHEN status IS NULL THEN 1 ELSE 0 END) as null_status,
       SUM(CASE WHEN status = '' THEN 1 ELSE 0 END) as empty_status,
       SUM(CASE WHEN status = 'active' THEN 1 ELSE 0 END) as active_status,
       SUM(CASE WHEN status = 'hidden' THEN 1 ELSE 0 END) as hidden_status
FROM brand; 