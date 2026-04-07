<%-- 
    ASSIGN TRIP PAGE - Dispatcher assigns vehicles and driver
    Shows priority so dispatcher knows which requests to prioritize first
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
    <title>Assign Trip - Egerton</title>
    <link rel="stylesheet" href="style.css">
    <script>
        function checkCapacity() {
            var select = document.getElementById('requestSelect');
            var opt = select.options[select.selectedIndex];
            var pax = opt.getAttribute('data-pax');
            if(!pax) return;
            
            var vehSelect = document.getElementById('vehicleSelect');
            var total = 0;
            for(var i=0; i<vehSelect.options.length; i++) {
                if(vehSelect.options[i].selected) {
                    total += parseInt(vehSelect.options[i].getAttribute('data-cap'));
                }
            }
            
            var msg = document.getElementById('capMsg');
            if(total >= parseInt(pax)) {
                msg.innerHTML = 'Capacity OK: ' + total + ' seats for ' + pax + ' passengers';
                msg.style.color = 'green';
            } else {
                msg.innerHTML = 'Need ' + (parseInt(pax)-total) + ' more seats. Have ' + total + ', need ' + pax;
                msg.style.color = 'red';
            }
        }
        
        function showDetails() {
            var select = document.getElementById('requestSelect');
            var opt = select.options[select.selectedIndex];
            var dest = opt.getAttribute('data-dest');
            var date = opt.getAttribute('data-date');
            var priority = opt.getAttribute('data-priority');
            var tripType = opt.getAttribute('data-triptype');
            document.getElementById('reqDetails').innerHTML = 'Destination: ' + dest + ' | Requested: ' + date + ' | Trip Type: ' + tripType + ' | Priority: ' + priority;
            checkCapacity();
        }
    </script>
</head>
<body>
    <div class="sidebar">
        <div class="sidebar-header">
            <div style="font-size: 32px;">B</div>
            <h3>Egerton Transport Department</h3>
            <p>Dispatcher Portal</p>
        </div>
        <a href="dashboard_dispatcher.jsp">Dashboard</a>
        <a href="assign.jsp" class="active">Assign Trip</a>
        <a href="view.jsp">All Requests</a>
        <a href="logout">Logout</a>
    </div>
    
    <div class="content">
        <div class="top-bar">
            <h2>Assign Trip</h2>
            <a href="logout" class="logout-btn">Logout</a>
        </div>
        
        <div class="card">
            <h3>Trip Assignment</h3>
            
            <% if(request.getParameter("error") != null) { %>
                <div class="alert alert-danger"><%= request.getParameter("error") %></div>
            <% } %>
            
            <form action="assign" method="post">
                <label>Select Approved Request (HIGH priority shown in red):</label>
                <select id="requestSelect" name="request_id" required onchange="showDetails()">
                    <option value="">-- Select --</option>
                    <%
                        Connection con = null;
                        Statement stmt = null;
                        ResultSet rs = null;
                        try {
                            con = Dbconnect.getConnection();
                            stmt = con.createStatement();
                            rs = stmt.executeQuery("SELECT r.*, d.name as dept FROM trip_request r JOIN department d ON r.dept_id=d.dept_id WHERE r.status='APPROVED' ORDER BY CASE WHEN r.priority='HIGH' THEN 0 ELSE 1 END");
                            while(rs.next()) {
                                String priority = rs.getString("priority");
                                String style = priority.equals("HIGH") ? "color:red; font-weight:bold;" : "color:green;";
                    %>
                    <option value="<%= rs.getInt("request_id") %>" 
                            data-pax="<%= rs.getInt("passenger_count") %>"
                            data-dest="<%= rs.getString("destination") %>"
                            data-date="<%= rs.getTimestamp("request_date") %>"
                            data-priority="<%= priority %>"
                            data-triptype="<%= rs.getString("trip_type") %>">
                        <span style="<%= style %>">#<%= rs.getInt("request_id") %> - <%= rs.getString("dept") %> to <%= rs.getString("destination") %> 
                        (<%= rs.getInt("passenger_count") %> pax) - <%= rs.getString("trip_type") %> - Priority: <%= priority %> - Requested: <%= rs.getTimestamp("request_date") %></span>
                    </option>
                    <%      }
                        } catch(Exception e) { e.printStackTrace(); }
                    %>
                </select>
                
                <div id="reqDetails" style="margin:10px 0; padding:10px; background:#e8f4f8; border-radius:5px;"></div>
                
                <label>Select Driver:</label>
                <select name="driver_id" required>
                    <option value="">-- Select --</option>
                    <%
                        try {
                            con = Dbconnect.getConnection();
                            stmt = con.createStatement();
                            rs = stmt.executeQuery("SELECT user_id, firstname, lastname FROM users WHERE role='DRIVER'");
                            while(rs.next()) {
                    %>
                    <option value="<%= rs.getInt("user_id") %>"><%= rs.getString("firstname") %> <%= rs.getString("lastname") %></option>
                    <%      }
                        } catch(Exception e) { e.printStackTrace(); }
                    %>
                </select>
                
                <label>Select Vehicles (Hold Ctrl for multiple):</label>
                <select id="vehicleSelect" name="vehicles" multiple size="5" onchange="checkCapacity()">
                    <%
                        try {
                            con = Dbconnect.getConnection();
                            stmt = con.createStatement();
                            rs = stmt.executeQuery("SELECT * FROM vehicle WHERE status='AVAILABLE'");
                            while(rs.next()) {
                    %>
                    <option value="<%= rs.getString("vehicle_id") %>" data-cap="<%= rs.getInt("capacity") %>">
                        <%= rs.getString("vehicle_id") %> - <%= rs.getString("model") %> (<%= rs.getString("type") %>) Capacity: <%= rs.getInt("capacity") %>
                    </option>
                    <%      }
                        } catch(Exception e) { e.printStackTrace(); }
                    %>
                </select>
                
                <div id="capMsg" style="margin:10px 0; padding:10px;"></div>
                
                <label>Departure Date:</label>
                <input type="date" name="departure_date" required>
                
                <label>Departure Time:</label>
                <input type="time" name="departure_time" required>
                
                <label>Route Details:</label>
                <textarea name="route" rows="3" placeholder="Route details" required></textarea>
                
                <button type="submit">Assign Trip</button>
            </form>
        </div>
    </div>
</body>
</html>