-- Script logic ẩn/hiện đơn giản theo yêu cầu
-- Sử dụng script: add-status-columns.sql

-- Bước 1: Thiết lập cột status (nếu chưa có)
-- Thêm cột status vào bảng category
ALTER TABLE category ADD COLUMN status VARCHAR(20) DEFAULT 'active';

-- Thêm cột status vào bảng brand  
ALTER TABLE brand ADD COLUMN status VARCHAR(20) DEFAULT 'active';

-- Cập nhật tất cả dữ liệu hiện tại thành active
UPDATE category SET status = 'active' WHERE status IS NULL;
UPDATE brand SET status = 'active' WHERE status IS NULL;

-- Bước 2: Logic ẩn/hiện category
-- Ẩn category (thay đổi status từ 'active' thành 'hidden')
UPDATE category SET status = 'hidden' WHERE id = ?;

-- Hiện category (thay đổi status từ 'hidden' thành 'active')  
UPDATE category SET status = 'active' WHERE id = ?;

-- Bước 3: Logic ẩn/hiện brand
-- Ẩn brand (thay đổi status từ 'active' thành 'hidden')
UPDATE brand SET status = 'hidden' WHERE id = ?;

-- Hiện brand (thay đổi status từ 'hidden' thành 'active')
UPDATE brand SET status = 'active' WHERE id = ?;

-- Bước 4: Kiểm tra kết quả
-- Xem danh sách category
SELECT id, name, status FROM category ORDER BY id;

-- Xem danh sách brand
SELECT id, name, status FROM brand ORDER BY id;

-- Xem sản phẩm hiển thị cho user (chỉ active)
SELECT p.id, p.name, p.status,
       c.name as category_name, c.status as category_status,
       b.name as brand_name, b.status as brand_status
FROM product p
LEFT JOIN category c ON p.category_id = c.id
LEFT JOIN brand b ON p.brand_id = b.id
WHERE p.status = 'active' 
  AND (c.status = 'active' OR c.status IS NULL)
  AND (b.status = 'active' OR b.status IS NULL)
ORDER BY p.id DESC; 