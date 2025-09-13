// AI Assistant Widget - Phiên bản ổn định
(function() {
    // Đợi DOM load xong
    function initAIWidget() {
        // Kiểm tra xem đã có AI widget chưa
        if (document.getElementById('ai-assistant-btn')) {
            return; // Đã có rồi, không tạo nữa
        }

        // Tạo nút AI
        const aiBtn = document.createElement('div');
        aiBtn.id = 'ai-assistant-btn';
        aiBtn.innerHTML = '<span style="font-size: 28px;">🤖</span>';
        aiBtn.style.cssText = `
            position: fixed;
            right: 20px;
            bottom: 90px;
            width: 56px;
            height: 56px;
            background: #0d6efd;
            color: #fff;
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
            box-shadow: 0 2px 8px rgba(0,0,0,0.15);
            cursor: pointer;
            z-index: 1001;
            transition: transform 0.2s ease;
        `;
        aiBtn.title = 'Trợ lý AI tư vấn mua hàng';
        
        // Hiệu ứng hover
        aiBtn.addEventListener('mouseenter', () => {
            aiBtn.style.transform = 'scale(1.1)';
        });
        aiBtn.addEventListener('mouseleave', () => {
            aiBtn.style.transform = 'scale(1)';
        });
        
        document.body.appendChild(aiBtn);

        // Tạo popup chat
        const chatPopup = document.createElement('div');
        chatPopup.id = 'ai-chat-popup';
        chatPopup.style.cssText = `
            position: fixed;
            right: 20px;
            bottom: 160px;
            width: 350px;
            height: 500px;
            background: #fff;
            border-radius: 15px;
            box-shadow: 0 10px 40px rgba(0,0,0,0.3);
            display: none;
            flex-direction: column;
            overflow: hidden;
            z-index: 1002;
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
        `;
        
        chatPopup.innerHTML = `
            <div style="background:linear-gradient(135deg, #667eea 0%, #764ba2 100%);color:#fff;padding:15px 20px;font-weight:bold;display:flex;align-items:center;justify-content:space-between;border-radius:15px 15px 0 0;">
                <span>Trợ lý AI tư vấn</span>
                <span id="ai-chat-close" style="cursor:pointer;font-size:20px;">&times;</span>
            </div>
            <div id="ai-chat-messages" style="flex:1;overflow-y:auto;padding:20px;background:#f8f9fa;height:340px;"></div>
            <form id="ai-chat-form" style="display:flex;padding:10px 12px 12px 12px;background:#f8f9fa;gap:6px;">
                <input id="ai-chat-input" type="text" placeholder="Bạn cần tư vấn gì?" style="flex:1;padding:10px 14px;border-radius:8px;border:1px solid #ccc;outline:none;font-size:15px;" autocomplete="off" />
                <button type="submit" style="background:linear-gradient(135deg, #667eea 0%, #764ba2 100%);color:#fff;border:none;border-radius:8px;padding:0 18px;font-weight:bold;font-size:15px;">Gửi</button>
            </form>
        `;
        document.body.appendChild(chatPopup);

        // Sự kiện mở/đóng popup
        aiBtn.onclick = () => {
            const isVisible = chatPopup.style.display === 'flex';
            chatPopup.style.display = isVisible ? 'none' : 'flex';
            if (!isVisible) {
                // Focus vào input khi mở
                setTimeout(() => {
                    document.getElementById('ai-chat-input').focus();
                }, 100);
            }
        };
        
        chatPopup.querySelector('#ai-chat-close').onclick = () => {
            chatPopup.style.display = 'none';
        };

        // Xử lý gửi câu hỏi
        const chatForm = chatPopup.querySelector('#ai-chat-form');
        const chatInput = chatPopup.querySelector('#ai-chat-input');
        const chatMessages = chatPopup.querySelector('#ai-chat-messages');

        chatForm.onsubmit = async function(e) {
            e.preventDefault();
            const question = chatInput.value.trim();
            if (!question) return;
            
            addMessage('Bạn', question, true);
            chatInput.value = '';
            addMessage('AI', 'Đang trả lời...', false, true);
            
            try {
                const url = window.contextPath + '/ai/ask';
                console.log('[AI-Widget] Fetching:', url, 'question:', question);
                const res = await fetch(url, {
                    method: 'POST',
                    headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
                    body: 'question=' + encodeURIComponent(question)
                });
                console.log('[AI-Widget] Response status:', res.status);
                const data = await res.json();
                console.log('[AI-Widget] Response data:', data);
                removeTyping();
                
                if (data.answer) {
                    addMessage('AI', data.answer, false);
                } else {
                    addMessage('AI', data.error || 'Xin lỗi, tôi chưa có câu trả lời.', false);
                }
            } catch (err) {
                removeTyping();
                console.error('[AI-Widget] Lỗi kết nối AI:', err);
                addMessage('AI', 'Lỗi kết nối AI.', false);
            }
        };

        function addMessage(sender, text, isUser, isTyping) {
            const msg = document.createElement('div');
            msg.style.margin = '8px 0';
            msg.style.textAlign = isUser ? 'right' : 'left';
            msg.innerHTML = `<span style="display:inline-block;max-width:80%;padding:8px 12px;border-radius:10px;${isUser ? 'background:#e3f2fd;color:#222;' : 'background:#f1f1f1;color:#222;'}${isTyping ? 'font-style:italic;opacity:0.7;' : ''}">${text}</span>`;
            msg.className = isTyping ? 'ai-typing' : '';
            chatMessages.appendChild(msg);
            chatMessages.scrollTop = chatMessages.scrollHeight;
        }
        
        function removeTyping() {
            const typing = chatMessages.querySelector('.ai-typing');
            if (typing) typing.remove();
        }

        // Thêm tin nhắn chào mừng
        addMessage('AI', '🤖 Xin chào! Tôi là trợ lý AI thông minh của DK Store!\n\nTôi có thể giúp bạn:\n• Tìm kiếm và tư vấn sản phẩm\n• So sánh giá cả và tính năng\n• Hướng dẫn đặt hàng\n• Giải đáp thắc mắc về chính sách\n• Tư vấn khuyến mãi\n\nHãy hỏi tôi bất cứ điều gì bạn cần! 😊', false);
    }

    // Khởi tạo khi DOM ready
    if (document.readyState === 'loading') {
        document.addEventListener('DOMContentLoaded', initAIWidget);
    } else {
        initAIWidget();
    }
})(); 