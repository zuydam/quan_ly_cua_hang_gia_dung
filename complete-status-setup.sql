-- Script hoàn chỉnh thiết lập cột status cho bảng category và brand
-- Bước 1: Kiểm tra cấu trúc hiện tại
SELECT '=== KIỂM TRA CẤU TRÚC BẢNG ===' as step;

-- Kiểm tra xem cột status đã tồn tại chưa
SELECT 'Category Status Column Check' as check_type,
       CASE 
           WHEN COUNT(*) > 0 THEN 'EXISTS'
           ELSE 'NOT EXISTS'
       END as status
FROM information_schema.columns 
WHERE table_name = 'category' AND column_name = 'status'
UNION ALL
SELECT 'Brand Status Column Check' as check_type,
       CASE 
           WHEN COUNT(*) > 0 THEN 'EXISTS'
           ELSE 'NOT EXISTS'
       END as status
FROM information_schema.columns 
WHERE table_name = 'brand' AND column_name = 'status';

-- Bước 2: Thêm cột status nếu chưa có
SELECT '=== THÊM CỘT STATUS ===' as step;

-- Thêm cột status vào bảng category (nếu chưa có)
ALTER TABLE category ADD COLUMN status VARCHAR(20) DEFAULT 'active';

-- Thêm cột status vào bảng brand (nếu chưa có)
ALTER TABLE brand ADD COLUMN status VARCHAR(20) DEFAULT 'active';

-- Bước 3: Cập nhật dữ liệu hiện tại
SELECT '=== CẬP NHẬT DỮ LIỆU ===' as step;

-- Cập nhật tất cả dữ liệu hiện tại thành active
UPDATE category SET status = 'active' WHERE status IS NULL OR status = '';
UPDATE brand SET status = 'active' WHERE status IS NULL OR status = '';

-- Bước 4: Kiểm tra kết quả
SELECT '=== KẾT QUẢ SAU KHI THIẾT LẬP ===' as step;

-- Kiểm tra dữ liệu category
SELECT 'Category Data' as table_name, id, name, status
FROM category
ORDER BY id;

-- Kiểm tra dữ liệu brand
SELECT 'Brand Data' as table_name, id, name, status
FROM brand
ORDER BY id;

-- Thống kê tổng quan
SELECT 'Category Summary' as table_name, COUNT(*) as total_records,
       SUM(CASE WHEN status = 'active' THEN 1 ELSE 0 END) as active_count,
       SUM(CASE WHEN status = 'hidden' THEN 1 ELSE 0 END) as hidden_count,
       SUM(CASE WHEN status IS NULL OR status = '' THEN 1 ELSE 0 END) as null_count
FROM category
UNION ALL
SELECT 'Brand Summary' as table_name, COUNT(*) as total_records,
       SUM(CASE WHEN status = 'active' THEN 1 ELSE 0 END) as active_count,
       SUM(CASE WHEN status = 'hidden' THEN 1 ELSE 0 END) as hidden_count,
       SUM(CASE WHEN status IS NULL OR status = '' THEN 1 ELSE 0 END) as null_count
FROM brand;

SELECT '=== HOÀN THÀNH THIẾT LẬP ===' as step; 