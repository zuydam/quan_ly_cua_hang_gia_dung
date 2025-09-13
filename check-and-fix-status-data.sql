-- Script kiểm tra và sửa dữ liệu status
-- Kiểm tra dữ liệu hiện tại
SELECT 'Category Status Check' as check_type, id, name, status, 
       CASE 
           WHEN status IS NULL THEN 'NULL - Need Fix'
           WHEN status = '' THEN 'Empty - Need Fix'
           WHEN LENGTH(status) > 20 THEN 'Too Long - Need Fix'
           ELSE 'OK'
       END as status_check
FROM category
WHERE status IS NULL OR status = '' OR LENGTH(status) > 20
UNION ALL
SELECT 'Brand Status Check' as check_type, id, name, status,
       CASE 
           WHEN status IS NULL THEN 'NULL - Need Fix'
           WHEN status = '' THEN 'Empty - Need Fix'
           WHEN LENGTH(status) > 20 THEN 'Too Long - Need Fix'
           ELSE 'OK'
       END as status_check
FROM brand
WHERE status IS NULL OR status = '' OR LENGTH(status) > 20;

-- Sửa dữ liệu NULL hoặc empty thành 'active'
UPDATE category SET status = 'active' WHERE status IS NULL OR status = '';
UPDATE brand SET status = 'active' WHERE status IS NULL OR status = '';

-- Kiểm tra lại sau khi sửa
SELECT 'Category After Fix' as check_type, COUNT(*) as total,
       SUM(CASE WHEN status = 'active' THEN 1 ELSE 0 END) as active_count,
       SUM(CASE WHEN status = 'hidden' THEN 1 ELSE 0 END) as hidden_count,
       SUM(CASE WHEN status IS NULL OR status = '' THEN 1 ELSE 0 END) as null_count
FROM category
UNION ALL
SELECT 'Brand After Fix' as check_type, COUNT(*) as total,
       SUM(CASE WHEN status = 'active' THEN 1 ELSE 0 END) as active_count,
       SUM(CASE WHEN status = 'hidden' THEN 1 ELSE 0 END) as hidden_count,
       SUM(CASE WHEN status IS NULL OR status = '' THEN 1 ELSE 0 END) as null_count
FROM brand; 