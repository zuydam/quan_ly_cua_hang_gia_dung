<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html>
<head>
    <title>Test Chat</title>
</head>
<body>
    <h1>Test Chat Functionality</h1>
    
    <h2>Session Info:</h2>
    <p>User ID: <%= session.getAttribute("userId") %></p>
    <p>Username: <%= session.getAttribute("username") %></p>
    <p>Role: <%= session.getAttribute("role") %></p>
    <p>Current User: <%= session.getAttribute("currentUser") != null ? "EXISTS" : "NULL" %></p>
    
    <h2>Test Chat Room Assignment:</h2>
    <button onclick="testAssign()">Test Assign Chat Room 1</button>
    
    <h2>Test Load Messages:</h2>
    <button onclick="testLoadMessages()">Test Load Messages for Room 1</button>
    
    <div id="result"></div>
    
    <script>
        function testAssign() {
            fetch('/FashionShop-main/chat-assign', {
                method: 'POST',
                headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
                body: 'chatRoomId=1',
                credentials: 'same-origin'
            })
            .then(response => {
                console.log('Response status:', response.status);
                return response.json();
            })
            .then(data => {
                console.log('Response data:', data);
                document.getElementById('result').innerHTML = '<pre>' + JSON.stringify(data, null, 2) + '</pre>';
            })
            .catch(error => {
                console.error('Error:', error);
                document.getElementById('result').innerHTML = '<p style="color: red;">Error: ' + error.message + '</p>';
            });
        }
        
        function testLoadMessages() {
            fetch('/FashionShop-main/admin-chat/messages?chatRoomId=1', {
                credentials: 'same-origin'
            })
            .then(response => {
                console.log('Messages response status:', response.status);
                return response.json();
            })
            .then(messages => {
                console.log('Messages:', messages);
                document.getElementById('result').innerHTML = '<pre>' + JSON.stringify(messages, null, 2) + '</pre>';
            })
            .catch(error => {
                console.error('Error:', error);
                document.getElementById('result').innerHTML = '<p style="color: red;">Error: ' + error.message + '</p>';
            });
        }
    </script>
</body>
</html> 