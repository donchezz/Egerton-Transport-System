<%-- 
    VIEW REQUESTS PAGE - Shows all requests with trip type and priority
--%>
<%@ page import="java.sql.*, dao.Dbconnect" %>
<%@ page session="true" %>

<%
    response.setHeader("Cache-Control", "no-cache, no-store, must-revalidate");
    
    String role = (String) session.getAttribute("role");
    if(role == null) {
        response.sendRedirect("index.jsp");
        return;
    }
    
    Integer deptId = (Integer) session.getAttribute("dept_id");
    if(deptId == null) deptId = 0;
%>

<!DOCTYPE html>
<html>
<head>
    <title>View Requests - Egerton Transport</title>
    <link rel="stylesheet" href="style.css">
</head>
<body>
    <div class="sidebar">
        <div class="sidebar-header">
            <div style="font-size: 32px;">B</div>
            <h3>Egerton Transport Department</h3>
            <p><%= role %> Portal</p>
        </div>
        
        <% if(role.equals("HOD")) { %>
            <a href="dashboard_hod.jsp">Dashboard</a>
            <a href="newrequest.jsp">New Request</a>
            <a href="view.jsp" class="active">My Requests</a>
        <% } else if(role.equals("DISPATCHER")) { %>
            <a href="dashboard_dispatcher.jsp">Dashboard</a>
            <a href="assign.jsp">Assign Trip</a>
            <a href="view.jsp" class="active">All Requests</a>
        <% } else if(role.equals("MANAGER")) { %>
            <a href="dashboard_manager.jsp">Dashboard</a>
            <a href="dashboard_manager.jsp?view=users">Manage Staff</a>
            <a href="dashboard_manager.jsp?view=vehicles">Manage Vehicles</a>
            <a href="view.jsp" class="active">Reports</a>
        <% } %>
        <a href="logout">Logout</a>
    </div>
    
    <div class="content">
        <div class="top-bar">
            <h2>Transport Requests</h2>
            <a href="logout" class="logout-btn">Logout</a>
        </div>
        
        <div class="card">
            <h3>Request History</h3>
            <div class="table-container">
                <table>
                    <thead>
                        <tr>
                            <th>ID</th>
                            <th>Department</th>
                            <th>Destination</th>
                            <th>Pass</th>
                            <th>Request Date</th>
                            <th>Trip Type</th>
                            <th>Priority</th>
                            <th>Status</th>
                            <th>Rejection Reason</th>
                        </tr>
                    </thead>
                    <tbody>
                        <% 
                            Connection con = null;
                            Statement stmt = null;
                            ResultSet rs = null;
                            try {
                                con = Dbconnect.getConnection();
                                stmt = con.createStatement();
                                String sql = "";
                                
                                if(role.equals("HOD")) {
                                    sql = "SELECT r.*, d.name as dept FROM trip_request r JOIN department d ON r.dept_id=d.dept_id WHERE r.dept_id=" + deptId + " ORDER BY r.request_date DESC";
                                } else {
                                    sql = "SELECT r.*, d.name as dept FROM trip_request r JOIN department d ON r.dept_id=d.dept_id ORDER BY r.request_date DESC";
                                }
                                
                                rs = stmt.executeQuery(sql);
                                while(rs.next()) {
                                    String status = rs.getString("status");
                                    String badge = "";
                                    if(status.equals("PENDING")) badge = "badge-pending";
                                    else if(status.equals("APPROVED")) badge = "badge-approved";
                                    else if(status.equals("REJECTED")) badge = "badge-rejected";
                                    else if(status.equals("ASSIGNED")) badge = "badge-assigned";
                                    
                                    String priority = rs.getString("priority");
                                    String priorityStyle = priority.equals("HIGH") ? "color:red; font-weight:bold;" : "color:green;";
                        %>
                        <tr>
                            <td>#<%= rs.getInt("request_id") %></td>
                            <td><%= rs.getString("dept") %></td>
                            <td><%= rs.getString("destination") %></td>
                            <td><%= rs.getInt("passenger_count") %></td>
                            <td><%= rs.getTimestamp("request_date") %></td>
                            <td><%= rs.getString("trip_type") %></td>
                            <td><span style="<%= priorityStyle %>"><%= priority %></span></td>
                            <td><span class="badge <%= badge %>"><%= status %></span></td>
                            <td>
                                <% if(status.equals("REJECTED") && rs.getString("rejection_reason") != null) { %>
                                    <%= rs.getString("rejection_reason") %>
                                <% } else { %>-<% } %>
                             </td>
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