<%-- 
    HOD REGISTRATION PAGE - Head of Department signs up
    HOD TYPES their department name (NO DROPDOWN)
    Department is created automatically if new
--%>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>

<%
    response.setHeader("Cache-Control", "no-cache, no-store, must-revalidate");
    response.setHeader("Pragma", "no-cache");
    response.setDateHeader("Expires", 0);
%>

<!DOCTYPE html>
<html>
<head>
    <title>HOD Registration - Egerton</title>
    <link rel="stylesheet" href="style.css">
</head>
<body>
    <div class="auth-container">
        <div class="auth-box">
            <h2>HOD Registration</h2>
            <h3>Register as Head of Department</h3>
            
            <% if(request.getParameter("success") != null) { %>
                <div class="alert alert-success">✅ Registration successful! <a href="index.jsp">Login here</a></div>
            <% } %>
            
            <% if(request.getParameter("error") != null) { %>
                <div class="alert alert-danger"> Registration failed! Email may already exist.</div>
            <% } %>
            
            <form action="register" method="post">
                <input type="text" name="firstname" placeholder="First Name" required>
                <input type="text" name="lastname" placeholder="Last Name" required>
                <input type="email" name="email" placeholder="Email Address" required>
                <input type="password" name="password" placeholder="Password" required>
                <input type="text" name="phone" placeholder="Phone Number" required>
                
                <!-- HOD TYPES department name - NO DROPDOWN -->
                <input type="text" name="department" placeholder="Your Department Name (e.g., Computer Science, Mathematics)" required>
                
                <button type="submit">Register as HOD</button>
            </form>
            
            <p style="text-align:center; margin-top:20px;">
                <a href="index.jsp">← Back to Login</a>
            </p>
        </div>
    </div>
</body>
</html>