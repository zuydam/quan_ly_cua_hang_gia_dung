-- Script sửa kích thước cột status cho bảng category và brand
-- Kiểm tra và sửa kích thước cột status trong bảng category
ALTER TABLE category MODIFY COLUMN status VARCHAR(20) DEFAULT 'active';

-- Kiểm tra và sửa kích thước cột status trong bảng brand
ALTER TABLE brand MODIFY COLUMN status VARCHAR(20) DEFAULT 'active';

-- Cập nhật tất cả dữ liệu hiện tại thành active nếu chưa có
UPDATE category SET status = 'active' WHERE status IS NULL OR status = '';
UPDATE brand SET status = 'active' WHERE status IS NULL OR status = '';

-- Kiểm tra dữ liệu
SELECT 'Category' as table_name, COUNT(*) as total, 
       SUM(CASE WHEN status = 'active' THEN 1 ELSE 0 END) as active_count,
       SUM(CASE WHEN status = 'hidden' THEN 1 ELSE 0 END) as hidden_count
FROM category
UNION ALL
SELECT 'Brand' as table_name, COUNT(*) as total,
       SUM(CASE WHEN status = 'active' THEN 1 ELSE 0 END) as active_count,
       SUM(CASE WHEN status = 'hidden' THEN 1 ELSE 0 END) as hidden_count
FROM brand; 