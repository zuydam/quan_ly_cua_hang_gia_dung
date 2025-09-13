-- Script thêm cột status cho bảng category và brand
-- Thêm cột status vào bảng category
ALTER TABLE category ADD COLUMN status VARCHAR(20) DEFAULT 'active';

-- Thêm cột status vào bảng brand  
ALTER TABLE brand ADD COLUMN status VARCHAR(20) DEFAULT 'active';

-- Cập nhật tất cả dữ liệu hiện tại thành active
UPDATE category SET status = 'active' WHERE status IS NULL;
UPDATE brand SET status = 'active' WHERE status IS NULL; 