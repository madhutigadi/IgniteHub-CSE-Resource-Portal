<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
<head>
    <title>IgniteHub - Login</title>
    <style>
        body { font-family: Arial, sans-serif; background: #f4f7f6; display: flex; justify-content: center; align-items: center; height: 100vh; }
        .box { background: white; padding: 30px; border-radius: 8px; box-shadow: 0 0 10px rgba(0,0,0,0.1); width: 320px; }
        input, button { width: 100%; padding: 10px; margin: 8px 0; box-sizing: border-box; }
        button { background: #007bff; color: white; border: none; cursor: pointer; font-weight: bold; }
        button:hover { background: #0056b3; }
        .msg { color: red; font-size: 14px; }
    </style>
</head>
<body>
<div class="box">
    <h2>IgniteHub Login</h2>
    <% if(request.getParameter("error") != null) { %>
        <p class="msg">Invalid email or password!</p>
    <% } %>
    <% if(request.getParameter("registered") != null) { %>
        <p style="color:green; font-size:14px;">Registration successful! Please login.</p>
    <% } %>
    <form action="LoginServlet" method="post">
        <input type="email" name="email" placeholder="College Email" required>
        <input type="password" name="password" placeholder="Password" required>
        <button type="submit">Login</button>
    </form>
    <p style="font-size: 14px;">New student? <a href="register.jsp">Register here</a></p>
</div>
</body>
</html>