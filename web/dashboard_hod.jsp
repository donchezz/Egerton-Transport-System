<%-- 
    HOD DASHBOARD - Head of Department Portal
    Shows statistics and request history
--%>
<%@ page import="java.sql.*, dao.Dbconnect" %>
<%@ page session="true" %>

<%
    response.setHeader("Cache-Control", "no-cache, no-store, must-revalidate");
    
    String role = (String) session.getAttribute("role");
    if(role == null || !role.equals("HOD")) {
        response.sendRedirect("index.jsp");
        return;
    }
    
    Integer deptIdObj = (Integer) session.getAttribute("dept_id");
    int deptId = (deptIdObj != null) ? deptIdObj : 0;
    String userName = (String) session.getAttribute("name");
    if(userName == null) userName = "HOD";
%>

<!DOCTYPE html>
<html>
<head>
    <title>HOD Dashboard - Egerton</title>
    <link rel="stylesheet" href="style.css">
</head>
<body>
    <div class="sidebar">
        <div class="sidebar-header">
            <div style="font-size: 32px;"></div>
            <h3>Egerton Transport Department</h3>
            <p>HOD Portal</p>
        </div>
        <a href="dashboard_hod.jsp" class="active"> Dashboard</a>
        <a href="new_request.jsp"> New Request</a>
        <a href="view.jsp"> My Requests</a>
        <a href="logout">Logout</a>
    </div>
    
    <div class="content">
        <div class="top-bar">
            <h2>Welcome, <%= userName %>!</h2>
            <a href="logout" class="logout-btn"> Logout</a>
        </div>
        
        <div class="stats-grid">
            <div class="stat-card">
                <h2>
                    <% 
                        Connection con = null;
                        PreparedStatement ps = null;
                        ResultSet rs = null;
                        try {
                            con = Dbconnect.getConnection();
                            ps = con.prepareStatement("SELECT COUNT(*) FROM trip_request WHERE dept_id = ?");
                            ps.setInt(1, deptId);
                            rs = ps.executeQuery();
                            if(rs.next()) out.print(rs.getInt(1));
                            else out.print("0");
                        } catch(Exception e) { out.print("0"); }
                    %>
                </h2>
                <p>Total Requests</p>
            </div>
            <div class="stat-card">
                <h2>
                    <% 
                        try {
                            con = Dbconnect.getConnection();
                            ps = con.prepareStatement("SELECT COUNT(*) FROM trip_request WHERE dept_id = ? AND status = 'PENDING'");
                            ps.setInt(1, deptId);
                            rs = ps.executeQuery();
                            if(rs.next()) out.print(rs.getInt(1));
                            else out.print("0");
                        } catch(Exception e) { out.print("0"); }
                    %>
                </h2>
                <p>Pending</p>
            </div>
            <div class="stat-card">
                <h2>
                    <% 
                        try {
                            con = Dbconnect.getConnection();
                            ps = con.prepareStatement("SELECT COUNT(*) FROM trip_request WHERE dept_id = ? AND status = 'ASSIGNED'");
                            ps.setInt(1, deptId);
                            rs = ps.executeQuery();
                            if(rs.next()) out.print(rs.getInt(1));
                            else out.print("0");
                        } catch(Exception e) { out.print("0"); }
                    %>
                </h2>
                <p>Assigned</p>
            </div>
        </div>
        
        <div class="card">
            <h3>Recent Requests</h3>
            <table>
                <thead>
                    <tr><th>ID</th><th>Destination</th><th>Passengers</th><th>Request Date</th><th>Status</th></tr>
                </thead>
                <tbody>
                    <% 
                        try {
                            con = Dbconnect.getConnection();
                            ps = con.prepareStatement("SELECT * FROM trip_request WHERE dept_id = ? ORDER BY request_date DESC LIMIT 10");
                            ps.setInt(1, deptId);
                            rs = ps.executeQuery();
                            while(rs.next()) {
                                String status = rs.getString("status");
                                String badge = "";
                                if(status.equals("PENDING")) badge = "badge-pending";
                                else if(status.equals("APPROVED")) badge = "badge-approved";
                                else if(status.equals("REJECTED")) badge = "badge-rejected";
                                else if(status.equals("ASSIGNED")) badge = "badge-assigned";
                    %>
                    <tr>
                        <td>#<%= rs.getInt("request_id") %></td>
                        <td><%= rs.getString("destination") %></td>
                        <td><%= rs.getInt("passenger_count") %></td>
                        <td><%= rs.getTimestamp("request_date") %></td>
                        <td><span class="badge <%= badge %>"><%= status %></span></td>
                    </tr>
                    <%      }
                        } catch(Exception e) { e.printStackTrace(); }
                    %>
                </tbody>
            </table>
        </div>
    </div>
</body>
</html>