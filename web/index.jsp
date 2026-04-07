<%-- 
    LOGIN PAGE - Egerton University Transport System
    Users: HOD, Dispatcher, Manager
--%>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>

<%
    // Prevent back button after logout
    response.setHeader("Cache-Control", "no-cache, no-store, must-revalidate");
    response.setHeader("Pragma", "no-cache");
    response.setDateHeader("Expires", 0);
%>

<!DOCTYPE html>
<html>
<head>
    <title>Login - Egerton Transport Department</title>
    <link rel="stylesheet" href="style.css">
</head>
<body>
    <div class="auth-container">
        <div class="auth-box">
            <h2> Egerton University</h2>
            <h3>Transport Department</h3>
            
            <% if(request.getParameter("error") != null) { %>
            <div class="alert alert-danger"> Invalid email or password!</div>
            <% } %>
            
            <% if(request.getParameter("logout") != null) { %>
                <div class="alert alert-success">Logged out successfully!</div>
            <% } %>
            
            <form action="login" method="post">
                <input type="email" name="email" placeholder="Email Address" required>
                <input type="password" name="password" placeholder="Password" required>
                <button type="submit">Login</button>
            </form>
            
            <p style="text-align:center; margin-top:20px;">
                <a href="register.jsp"> New HOD? Register here</a>
            </p>
            <p style="text-align:center; margin-top:10px; font-size:12px; color:#999;">
                Manager: manager@egerton.ac.ke / admin123
            </p>
        </div>
    </div>
</body>
</html>