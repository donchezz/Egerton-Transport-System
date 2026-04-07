<%-- 
    DISPATCHER DASHBOARD - Shows pending requests with priority
--%>
<%@ page import="java.sql.*, dao.Dbconnect" %>
<%@ page session="true" %>

<%
    response.setHeader("Cache-Control", "no-cache, no-store, must-revalidate");
    
    String role = (String) session.getAttribute("role");
    if(role == null || !role.equals("DISPATCHER")) {
        response.sendRedirect("index.jsp");
        return;
    }
%>

<!DOCTYPE html>
<html>
<head>
    <title>Dispatcher - Egerton Transport</title>
    <link rel="stylesheet" href="style.css">
</head>
<body>
    <div class="sidebar">
        <div class="sidebar-header">
            <div style="font-size: 32px;"></div>
            <h3>Egerton Transport</h3>
            <p>Dispatcher Portal</p>
        </div>
        <a href="dashboard_dispatcher.jsp" class="active">Dashboard</a>
        <a href="assign.jsp">Assign Trip</a>
        <a href="view.jsp">All Requests</a>
        <a href="logout">Logout</a>
    </div>
    
    <div class="content">
        <div class="top-bar">
            <h2>Welcome, <%= session.getAttribute("name") %>!</h2>
            <a href="logout" class="logout-btn">Logout</a>
        </div>
        
        <div class="card">
            <h3>Pending Requests (Sorted by Priority - HIGH first)</h3>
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
                            <th>Action</th>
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
                                rs = stmt.executeQuery("SELECT r.*, d.name as dept FROM trip_request r JOIN department d ON r.dept_id=d.dept_id WHERE r.status='PENDING' ORDER BY CASE WHEN r.priority='HIGH' THEN 0 ELSE 1 END, r.request_date ASC");
                                while(rs.next()) {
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
                            <td>
                                <form action="approve" method="post" style="display:inline;">
                                    <input type="hidden" name="id" value="<%= rs.getInt("request_id") %>">
                                    <input type="hidden" name="action" value="approve">
                                    <button style="background:green;">Approve</button>
                                </form>
                                <button onclick="showReject(<%= rs.getInt("request_id") %>)" style="background:red;">Reject</button>
                         </tr>
                    <%      }
                        } catch(Exception e) { e.printStackTrace(); }
                    %>
                </tbody>
            </table>
        </div>
    </div>
    
    <div id="rejectModal" style="display:none; position:fixed; top:50%; left:50%; transform:translate(-50%,-50%); background:white; padding:25px; border-radius:10px; width:400px; z-index:1000;">
        <h3>Reject Request</h3>
        <form action="approve" method="post">
            <input type="hidden" name="action" value="reject" id="rejectId">
            <textarea name="reason" rows="4" style="width:100%; margin:10px 0; padding:10px;" required placeholder="Reason for rejection..."></textarea>
            <button type="submit" style="background:red;">Submit</button>
            <button type="button" onclick="closeModal()" style="background:gray;">Cancel</button>
        </form>
    </div>
    
    <script>
        function showReject(id) {
            document.getElementById('rejectId').value = id;
            document.getElementById('rejectModal').style.display = 'block';
        }
        function closeModal() {
            document.getElementById('rejectModal').style.display = 'none';
        }
    </script>
</body>
</html>