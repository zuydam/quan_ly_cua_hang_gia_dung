-- Kiểm tra dữ liệu voucher trong database
SELECT '=== VOUCHER TABLE ===' as info;
SELECT * FROM voucher;

SELECT '=== VOUCHER_USAGE TABLE ===' as info;
SELECT * FROM voucher_usage;

SELECT '=== ORDER TABLE ===' as info;
SELECT id, user_id, total, status, created_at FROM `order` ORDER BY id DESC LIMIT 10;

SELECT '=== VOUCHER USAGE WITH DETAILS ===' as info;
SELECT 
    vu.id,
    vu.order_id,
    vu.user_id,
    vu.used_at,
    v.code as voucher_code,
    v.description as voucher_description,
    v.discount_type,
    v.discount_value,
    v.min_order_value,
    v.max_discount_value
FROM voucher_usage vu
JOIN voucher v ON vu.voucher_id = v.id
ORDER BY vu.order_id DESC;

-- Kiểm tra voucher cho order cụ thể
SELECT '=== VOUCHER FOR ORDER 15 ===' as info;
SELECT 
    vu.order_id,
    v.code as voucher_code,
    v.description as voucher_description,
    v.discount_type,
    v.discount_value
FROM voucher_usage vu
JOIN voucher v ON vu.voucher_id = v.id
WHERE vu.order_id = 15; 