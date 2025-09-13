-- Kiểm tra tài khoản employee trong database
USE bandogiadung;

-- Xem tất cả users và roles
SELECT id, username, email, role, status FROM user WHERE role IN ('employee', 'admin');

-- Tạo tài khoản employee test nếu chưa có
INSERT INTO user (username, email, password, role, status, created_at) VALUES 
('employee1', 'employee1@dkstore.com', '123456', 'employee', 'active', NOW()),
('employee2', 'employee2@dkstore.com', '123456', 'employee', 'active', NOW())
ON DUPLICATE KEY UPDATE username = username;

-- Kiểm tra lại
SELECT id, username, email, role, status FROM user WHERE role IN ('employee', 'admin'); 