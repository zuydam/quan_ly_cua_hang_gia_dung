<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%-- Hãy chắc chắn file này được lưu với encoding UTF-8 (không phải ANSI hay UTF-8 BOM) để hiển thị tiếng Việt đúng! --%>
<%
    String userIdStr = request.getParameter("userId");
    String usernameStr = request.getParameter("username");
    if (userIdStr == null) userIdStr = "";
    if (usernameStr == null) usernameStr = "";
%>

<div class="chat-widget">
    <!-- Nút Chat với nhân viên -->
    <button class="chat-widget-toggle" id="chatToggleBtn" title="Chat với nhân viên">
        <i class="bi bi-headset"></i>
        <span class="notification-badge" id="chatNotificationBadge" style="display: none;">0</span>
    </button>
    <!-- Chat Container -->
    <div class="chat-widget-container" id="chatContainer" style="display:none;">
        <!-- Chat Header -->
        <div class="chat-widget-header d-flex align-items-center justify-content-between">
            <div class="d-flex align-items-center gap-2">
                <i class="bi bi-headset" style="font-size: 1.5rem;"></i>
                <span class="fw-bold" style="font-size: 1.1rem; letter-spacing: 0.5px;">Chat với nhân viên</span>
            </div>
            <button class="chat-widget-close" id="chatCloseBtn"><i class="bi bi-x"></i></button>
        </div>
        <!-- Chat Messages -->
        <div class="chat-widget-messages" id="chatMessages">
            <div class="chat-widget-welcome">
                <i class="bi bi-headset"></i>
                <h6>Xin chào! Nhân viên DKShop luôn sẵn sàng hỗ trợ bạn 👩‍💼</h6>
                <p>Bạn có thể hỏi về đơn hàng, sản phẩm, hỗ trợ kỹ thuật hoặc các vấn đề khác.</p>
                <ul style="text-align: left; margin: 10px 0; padding-left: 20px;">
                    <li>Hỗ trợ trực tiếp, nhanh chóng</li>
                    <li>Giải đáp thắc mắc về đơn hàng</li>
                    <li>Hỗ trợ đổi trả, bảo hành</li>
                </ul>
                <p style="margin-top: 15px; font-weight: 500; color: #2563eb;">Hãy nhập nội dung bạn cần hỗ trợ!</p>
            </div>
        </div>
        <!-- Chat Input -->
        <div class="chat-widget-input">
            <div class="chat-input-group">
                <input type="text" id="chatInput" placeholder="Nhập tin nhắn..." maxlength="500">
                <button class="chat-send-btn" id="chatSendBtn">
                    <i class="bi bi-send"></i>
                </button>
            </div>
        </div>
    </div>
</div>

<script>
  window.contextPath = '<%= request.getContextPath() %>';
</script>
<script>
// Chat Widget JavaScript - Phiên bản JSP
(function() {
    const chatToggleBtn = document.getElementById('chatToggleBtn');
    const chatContainer = document.getElementById('chatContainer');
    const chatCloseBtn = document.getElementById('chatCloseBtn');
    const chatMessages = document.getElementById('chatMessages');
    const chatInput = document.getElementById('chatInput');
    const chatSendBtn = document.getElementById('chatSendBtn');
    let currentRoomId = null;
    let currentUserId = '<%= userIdStr != null ? userIdStr : "" %>';
    console.log('currentUserId:', currentUserId, typeof currentUserId);

    // Mở chat: load lịch sử
    chatToggleBtn.onclick = function() {
        chatContainer.style.display = 'flex';
        chatContainer.classList.add('active');
        chatContainer.style.zIndex = '9999';
        loadChatHistory();
    };
    // Đóng chat
    chatCloseBtn.onclick = function() {
        chatContainer.style.display = 'none';
        chatContainer.classList.remove('active');
    };

    // Gửi tin nhắn
    chatSendBtn.onclick = sendMessage;
    chatInput.addEventListener('keypress', function(e) {
        if (e.key === 'Enter') sendMessage();
    });

    function loadChatHistory() {
        fetch(window.contextPath + '/chat/room', { credentials: 'same-origin' })
        .then(res => res.json())
        .then(room => {
            if (room && room.id) {
                currentRoomId = room.id;
                fetch(window.contextPath + '/chat/messages?chatRoomId=' + room.id, { credentials: 'same-origin' })
                .then(res => res.json())
        .then(messages => {
                    console.log('Lịch sử tin nhắn:', messages);
                    messages.forEach((msg, idx) => {
                        console.log('USER load msg', idx, msg, 'content:', msg.content, 'typeof:', typeof msg.content, 'senderId:', msg.senderId, 'currentUserId:', currentUserId);
        });
                    chatMessages.innerHTML = '';
                    if (messages.length === 0) {
                        chatMessages.innerHTML = welcomeHtml();
                    } else {
                        messages.forEach(msg => {
                            addMessageToChat(msg, String(msg.senderId) == String(currentUserId));
                        });
                    }
                });
            } else {
                chatMessages.innerHTML = welcomeHtml();
            }
        });
    }
    function welcomeHtml() {
        return `<div class="chat-widget-welcome">
                    <i class="bi bi-headset"></i>
            <h6>Xin chào! Nhân viên DKShop luôn sẵn sàng hỗ trợ bạn 👩‍💼</h6>
            <p>Bạn có thể hỏi về đơn hàng, sản phẩm, hỗ trợ kỹ thuật hoặc các vấn đề khác.</p>
                    <ul style="text-align: left; margin: 10px 0; padding-left: 20px;">
                <li>Hỗ trợ trực tiếp, nhanh chóng</li>
                <li>Giải đáp thắc mắc về đơn hàng</li>
                <li>Hỗ trợ đổi trả, bảo hành</li>
                    </ul>
            <p style="margin-top: 15px; font-weight: 500; color: #2563eb;">Hãy nhập nội dung bạn cần hỗ trợ!</p>
        </div>`;
        }
    function sendMessage() {
        const content = chatInput.value.trim();
        if (!content) return;
        console.log('USER gửi mới:', content, 'currentUserId:', currentUserId);
        fetch(window.contextPath + '/chat/send', {
            method: 'POST',
            headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
            body: 'content=' + encodeURIComponent(content) + (currentRoomId ? ('&chatRoomId=' + currentRoomId) : '')
        })
        .then(res => res.json())
        .then(data => {
            console.log('USER gửi mới response:', data);
            if (data.success) {
                if (chatMessages.querySelector('.chat-widget-welcome')) chatMessages.innerHTML = '';
                addMessageToChat({ content: content, senderId: currentUserId }, true);
                chatInput.value = '';
            } else {
                alert('Không gửi được tin nhắn!');
            }
        })
        .catch(() => alert('Lỗi kết nối!'));
    }
    function addMessageToChat(msg, isUser) {
        if (typeof msg === 'string') {
            msg = { content: msg, senderId: currentUserId };
    }
        let content = msg.content;
        if (!content) content = '[Không có nội dung]';
        const isUserMsg = String(msg.senderId) === String(currentUserId);
        console.log('addMessageToChat | msg:', msg, '| content:', content, '| typeof:', typeof content, '| isUserMsg:', isUserMsg);
        const msgDiv = document.createElement('div');
        msgDiv.className = 'message ' + (isUserMsg ? 'user' : 'employee');
        msgDiv.innerHTML = '<div class="message-bubble">' + content + '</div>';
        console.log('addMessageToChat | HTML:', msgDiv.innerHTML, '| textContent:', msgDiv.textContent, '| className:', msgDiv.className);
        chatMessages.appendChild(msgDiv);
        chatMessages.scrollTop = chatMessages.scrollHeight;
    }
})();
</script> 