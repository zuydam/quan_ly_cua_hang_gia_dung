-- Insert test data for chat functionality
USE bandogiadung;

-- Insert test chat room
INSERT INTO chat_room (user_id, employee_id, status, created_at) VALUES 
(1, NULL, 'waiting', NOW());

-- Insert test messages
INSERT INTO chat_message (chat_room_id, sender_id, message_type, content, created_at) VALUES 
(1, 1, 'text', 'Xin chào! Tôi cần hỗ trợ về sản phẩm', NOW()),
(1, 1, 'text', 'Có ai ở đây không?', NOW());

-- Check the data
SELECT * FROM chat_room;
SELECT * FROM chat_message; 