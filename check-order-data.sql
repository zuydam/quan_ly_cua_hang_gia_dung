-- Kiểm tra dữ liệu đơn hàng
SELECT COUNT(*) as total_orders FROM `order`;

-- Kiểm tra đơn hàng theo tháng
SELECT MONTH(created_at) as month, COUNT(*) as order_count, SUM(total) as revenue
FROM `order` 
WHERE created_at BETWEEN '2025-01-01' AND '2025-12-31'
GROUP BY MONTH(created_at)
ORDER BY month;

-- Kiểm tra đơn hàng theo năm
SELECT YEAR(created_at) as year, COUNT(*) as order_count, SUM(total) as revenue
FROM `order` 
WHERE created_at BETWEEN '2025-01-01' AND '2025-12-31'
GROUP BY YEAR(created_at)
ORDER BY year;

-- Kiểm tra trạng thái đơn hàng
SELECT status, COUNT(*) as count
FROM `order` 
WHERE created_at BETWEEN '2025-01-01' AND '2025-12-31'
GROUP BY status;

-- Kiểm tra top sản phẩm bán chạy
SELECT p.name, SUM(od.quantity) AS totalSold 
FROM order_detail od 
JOIN `order` o ON od.order_id = o.id 
JOIN product p ON od.product_id = p.id 
WHERE o.created_at BETWEEN '2025-01-01' AND '2025-12-31' 
GROUP BY p.id, p.name 
ORDER BY totalSold DESC 
LIMIT 5; 