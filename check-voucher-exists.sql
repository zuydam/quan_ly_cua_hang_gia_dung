-- Kiểm tra dữ liệu voucher trong database
SELECT '=== KIỂM TRA DỮ LIỆU VOUCHER ===' as info;

-- 1. Kiểm tra bảng voucher có dữ liệu không
SELECT '1. Dữ liệu trong bảng voucher:' as info;
SELECT COUNT(*) as voucher_count FROM voucher;
SELECT * FROM voucher LIMIT 5;

-- 2. Kiểm tra bảng voucher_usage có dữ liệu không
SELECT '2. Dữ liệu trong bảng voucher_usage:' as info;
SELECT COUNT(*) as usage_count FROM voucher_usage;
SELECT * FROM voucher_usage LIMIT 5;

-- 3. Kiểm tra voucher cho order cụ thể
SELECT '3. Voucher cho order 15:' as info;
SELECT 
    vu.order_id,
    v.code as voucher_code,
    v.description as voucher_description,
    v.discount_type,
    v.discount_value,
    v.min_order_value,
    v.max_discount_value
FROM voucher_usage vu
JOIN voucher v ON vu.voucher_id = v.id
WHERE vu.order_id = 15;

-- 4. Kiểm tra tất cả voucher usage
SELECT '4. Tất cả voucher usage:' as info;
SELECT 
    vu.id,
    vu.order_id,
    vu.user_id,
    vu.used_at,
    v.code as voucher_code,
    v.description as voucher_description,
    v.discount_type,
    v.discount_value
FROM voucher_usage vu
JOIN voucher v ON vu.voucher_id = v.id
ORDER BY vu.order_id DESC;

-- 5. Kiểm tra order có voucher không
SELECT '5. Orders có voucher:' as info;
SELECT DISTINCT vu.order_id 
FROM voucher_usage vu 
ORDER BY vu.order_id DESC; 