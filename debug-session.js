// Script debug session trên client-side
// Thêm vào product-detail.jsp để kiểm tra session

console.log('=== DEBUG SESSION ===');

// Kiểm tra session attributes
console.log('Session userId:', '<%= session.getAttribute("userId") %>');
console.log('Session username:', '<%= session.getAttribute("username") %>');
console.log('Session role:', '<%= session.getAttribute("role") %>');
console.log('Session currentUser:', '<%= session.getAttribute("currentUser") %>');

// Kiểm tra biến JSP
console.log('JSP userId:', '<%= userId %>');
console.log('JSP username:', '<%= username %>');

// Kiểm tra localStorage (nếu có)
console.log('localStorage userId:', localStorage.getItem('userId'));
console.log('localStorage username:', localStorage.getItem('username'));

// Kiểm tra cookies
console.log('Cookies:', document.cookie);

// Test function để kiểm tra session
function testSession() {
    console.log('=== TESTING SESSION ===');
    
    // Test fetch để kiểm tra session
    fetch('review?action=getUserReview&productId=102')
        .then(response => {
            console.log('Response status:', response.status);
            console.log('Response headers:', response.headers);
            return response.text();
        })
        .then(data => {
            console.log('Response data:', data);
            try {
                const jsonData = JSON.parse(data);
                console.log('Parsed JSON:', jsonData);
            } catch (e) {
                console.log('Not JSON data:', data);
            }
        })
        .catch(error => {
            console.error('Fetch error:', error);
        });
}

// Test function để kiểm tra login
function testLogin() {
    console.log('=== TESTING LOGIN ===');
    
    const loginData = {
        username: 'testuser',
        password: 'testpass'
    };
    
    fetch('LoginServlet', {
        method: 'POST',
        headers: {
            'Content-Type': 'application/x-www-form-urlencoded',
        },
        body: new URLSearchParams(loginData)
    })
    .then(response => {
        console.log('Login response status:', response.status);
        return response.text();
    })
    .then(data => {
        console.log('Login response:', data);
    })
    .catch(error => {
        console.error('Login error:', error);
    });
}

// Auto test khi page load
document.addEventListener('DOMContentLoaded', function() {
    console.log('=== PAGE LOADED ===');
    testSession();
});

// Export functions để test từ console
window.debugSession = testSession;
window.debugLogin = testLogin;

console.log('Debug functions available: debugSession(), debugLogin()'); 