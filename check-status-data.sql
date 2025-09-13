-- Script kiểm tra trạng thái của categories, brands và products
-- Kiểm tra trạng thái categories
SELECT 
    id,
    name,
    status,
    CASE 
        WHEN status = 'active' THEN 'Hiển thị'
        WHEN status = 'hidden' THEN 'Ẩn'
        ELSE 'Chưa cập nhật'
    END as status_vn
FROM category
ORDER BY id;

-- Kiểm tra trạng thái brands
SELECT 
    id,
    name,
    status,
    CASE 
        WHEN status = 'active' THEN 'Hiển thị'
        WHEN status = 'hidden' THEN 'Ẩn'
        ELSE 'Chưa cập nhật'
    END as status_vn
FROM brand
ORDER BY id;

-- Kiểm tra số lượng sản phẩm theo trạng thái
SELECT 
    'Product' as table_name,
    status,
    COUNT(*) as count
FROM product
GROUP BY status
UNION ALL
SELECT 
    'Category' as table_name,
    status,
    COUNT(*) as count
FROM category
GROUP BY status
UNION ALL
SELECT 
    'Brand' as table_name,
    status,
    COUNT(*) as count
FROM brand
GROUP BY status;

-- Kiểm tra sản phẩm thuộc category ẩn
SELECT 
    p.id,
    p.name as product_name,
    p.status as product_status,
    c.name as category_name,
    c.status as category_status
FROM product p
LEFT JOIN category c ON p.category_id = c.id
WHERE c.status = 'hidden' OR p.status = 'hidden'
ORDER BY c.id, p.id;

-- Kiểm tra sản phẩm thuộc brand ẩn
SELECT 
    p.id,
    p.name as product_name,
    p.status as product_status,
    b.name as brand_name,
    b.status as brand_status
FROM product p
LEFT JOIN brand b ON p.brand_id = b.id
WHERE b.status = 'hidden' OR p.status = 'hidden'
ORDER BY b.id, p.id; 