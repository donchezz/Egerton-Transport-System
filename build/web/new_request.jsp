<%-- 
    CREATE REQUEST PAGE - HOD submits transport request
    Priority is set automatically based on trip type
    - ACADEMIC or SPECIAL = HIGH Priority
    - OFFICIAL = NORMAL Priority
--%>
<%@ page session="true" %>

<%
    response.setHeader("Cache-Control", "no-cache, no-store, must-revalidate");
    
    String role = (String) session.getAttribute("role");
    if(role == null || !role.equals("HOD")) {
        response.sendRedirect("index.jsp");
        return;
    }
%>

<!DOCTYPE html>
<html>
<head>
    <title>New Request - Egerton Transport</title>
    <link rel="stylesheet" href="style.css">
</head>
<body>
    <div class="sidebar">
        <div class="sidebar-header">
            <div style="font-size: 32px;">B</div>
            <h3>Egerton Transport Department</h3>
            <p>HOD Portal</p>
        </div>
        <a href="dashboard_hod.jsp">Dashboard</a>
        <a href="new_request.jsp" class="active">New Request</a>
        <a href="view.jsp">My Requests</a>
        <a href="logout">Logout</a>
    </div>
    
    <div class="content">
        <div class="top-bar">
            <h2>Create Trip Request</h2>
            <a href="logout" class="logout-btn">Logout</a>
        </div>
        
        <div class="card">
            <h3>Request Details</h3>
            <p style="margin-bottom: 15px; color: #666;">Request date will be recorded automatically when you submit.</p>
            <p style="margin-bottom: 15px; color: #1a3c34; background: #e8f4f8; padding: 10px; border-radius: 5px;">
            <% if(request.getParameter("error") != null) { %>
                <div class="alert alert-danger">Failed to create request!</div>
            <% } %>
            
            <form action="request" method="post">
                <input type="text" name="destination" placeholder="Destination" required>
                
                <select name="trip_type" required>
                    <option value="">Select Trip Type</option>
                    <option value="ACADEMIC">Academic (Lectures & Research)</option>
                    <option value="SPECIAL">Special (Field trips, Events, Conferences)</option>
                    <option value="OFFICIAL">Official (Administrative, Meetings)</option>
                </select>
                
                <input type="number" name="passengers" placeholder="Number of Passengers" required min="5">
                
                <button type="submit">Submit Request</button>
            </form>
        </div>
    </div>
</body>
</html>