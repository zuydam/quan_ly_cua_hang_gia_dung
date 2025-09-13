-- Thêm voucher usage cho order test
-- Giả sử có voucher với ID = 1 và order với ID = 15

-- Kiểm tra voucher có sẵn
SELECT '=== VOUCHER CÓ SẴN ===' as info;
SELECT id, code, description FROM voucher WHERE status = 'active';

-- Kiểm tra order có sẵn
SELECT '=== ORDER CÓ SẴN ===' as info;
SELECT id, user_id, total FROM `order` ORDER BY id DESC LIMIT 5;

-- Thêm voucher usage cho order 15 (nếu có voucher và order)
INSERT INTO voucher_usage (voucher_id, user_id, order_id) 
SELECT v.id, o.user_id, o.id
FROM voucher v, `order` o 
WHERE v.code = 'VC01' AND o.id = 15
LIMIT 1;

-- Thêm voucher usage cho order 14 (nếu có voucher và order)
INSERT INTO voucher_usage (voucher_id, user_id, order_id) 
SELECT v.id, o.user_id, o.id
FROM voucher v, `order` o 
WHERE v.code = 'SAVE10' AND o.id = 14
LIMIT 1;

-- Kiểm tra voucher usage đã thêm
SELECT '=== VOUCHER USAGE SAU KHI THÊM ===' as info;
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