<%-- 
    MANAGER DASHBOARD - System admin
    Manager adds staff (Dispatcher/Driver/Mechanic) and vehicles
    ALL TEXT FIELDS - no dropdowns for vehicle type/model
--%>
<%@ page import="java.sql.*,dao.Dbconnect" %>
<%@ page session="true" %>

<%
    response.setHeader("Cache-Control", "no-cache, no-store, must-revalidate");
    
    String role = (String) session.getAttribute("role");
    if(role == null || !role.equals("MANAGER")) {
        response.sendRedirect("index.jsp");
        return;
    }
    
    String view = request.getParameter("view");
%>

<!DOCTYPE html>
<html>
<head>
    <title>Manager - Egerton</title>
    <link rel="stylesheet" href="style.css">
</head>
<body>
    <div class="sidebar">
        <div class="sidebar-header">
            <div style="font-size: 32px;"></div>
            <h3>Egerton Transport</h3>
            <p>Manager Portal</p>
        </div>
        <a href="dashboard_manager.jsp" <%= (view == null) ? "class='active'" : "" %>> Dashboard</a>
        <a href="dashboard_manager.jsp?view=users" <%= "users".equals(view) ? "class='active'" : "" %>> Manage Staff</a>
        <a href="dashboard_manager.jsp?view=vehicles" <%= "vehicles".equals(view) ? "class='active'" : "" %>> Manage Vehicles</a>
        <a href="view.jsp">Reports</a>
        <a href="logout"> Logout</a>
    </div>
    
    <div class="content">
        <div class="top-bar">
            <h2>Welcome, <%= session.getAttribute("name") %>!</h2>
            <a href="logout" class="logout-btn"> Logout</a>
        </div>
        
        <% if(view == null) { %>
            <div class="stats-grid">
                <div class="stat-card">
                    <h2>
                        <% 
                            Connection con = null;
                            Statement stmt = null;
                            ResultSet rs = null;
                            try {
                                con = Dbconnect.getConnection();
                                stmt = con.createStatement();
                                rs = stmt.executeQuery("SELECT COUNT(*) FROM users");
                                if(rs.next()) out.print(rs.getInt(1));
                            } catch(Exception e) { out.print("0"); }
                        %>
                    </h2>
                    <p>Total Staff</p>
                </div>
                <div class="stat-card">
                    <h2>
                        <% 
                            try {
                                con = Dbconnect.getConnection();
                                stmt = con.createStatement();
                                rs = stmt.executeQuery("SELECT COUNT(*) FROM vehicle");
                                if(rs.next()) out.print(rs.getInt(1));
                            } catch(Exception e) { out.print("0"); }
                        %>
                    </h2>
                    <p>Vehicles</p>
                </div>
            </div>
            
            <div class="stats-grid">
                <div class="stat-card">
                    <a href="dashboard_manager.jsp?view=users" style="text-decoration:none; color:inherit;">
                       
                        <p>Add Staff</p>
                    </a>
                </div>
                <div class="stat-card">
                    <a href="dashboard_manager.jsp?view=vehicles" style="text-decoration:none; color:inherit;">
                        <h2>?</h2>
                        <p>Add Vehicle</p>
                    </a>
                </div>
            </div>
            
        <% } else if("users".equals(view)) { %>
            <div class="card">
                <h3> Add Staff (Dispatcher/Driver/Mechanic)</h3>
                <form action="user" method="post">
                    <input type="text" name="firstname" placeholder="First Name" required>
                    <input type="text" name="lastname" placeholder="Last Name" required>
                    <input type="email" name="email" placeholder="Email" required>
                    <input type="password" name="password" placeholder="Password" required>
                    <input type="text" name="phone" placeholder="Phone">
                    <select name="role" required>
                        <option value="DISPATCHER">Dispatcher</option>
                        <option value="DRIVER">Driver</option>
                        <option value="MECHANIC">Mechanic</option>
                    </select>
                    <button type="submit">Add Staff</button>
                </form>
            </div>
            
            <div class="card">
                <h3>Staff List</h3>
                <table>
                    <thead><tr><th>Name</th><th>Email</th><th>Role</th><th>Action</th></tr></thead>
                    <tbody>
                        <% 
                            Connection con = null;
                            Statement stmt = null;
                            ResultSet rs = null;
                            try {
                                con = Dbconnect.getConnection();
                                stmt = con.createStatement();
                                rs = stmt.executeQuery("SELECT * FROM users WHERE role != 'MANAGER' AND role != 'HOD'");
                                while(rs.next()) {
                        %>
                        <tr>
                            <td><%= rs.getString("firstname") %> <%= rs.getString("lastname") %></td>
                            <td><%= rs.getString("email") %></td>
                            <td><%= rs.getString("role") %></td>
                            <td>
                                <form action="user" method="post" style="display:inline;">
                                    <input type="hidden" name="action" value="delete">
                                    <input type="hidden" name="id" value="<%= rs.getInt("user_id") %>">
                                    <button style="background:red;">Delete</button>
                                </form>
                            </td>
                        </tr>
                        <%      }
                            } catch(Exception e) { e.printStackTrace(); }
                        %>
                    </tbody>
                </table>
            </div>
            
        <% } else if("vehicles".equals(view)) { %>
            <div class="card">
                <h3>Add Vehicle</h3>
                <p style="margin-bottom:15px;">Manager types ANY model and ANY type (e.g., Toyota, Isuzu, Nissan, Mercedes - Saloon, SUV, Lorry)</p>
                <form action="vehicle" method="post">
                    <input type="text" name="vehicle_id" placeholder="Plate Number (e.g., KED1826)" required>
                    <input type="text" name="model" placeholder="Model (e.g., Toyota, Isuzu, Nissan, Mercedes)" required>
                    <input type="text" name="type" placeholder="Type (e.g., Minibus, Bus, Van, Saloon, SUV, Lorry)" required>
                    <input type="number" name="capacity" placeholder="Passenger Capacity" required>
                    <select name="status">
                        <option value="AVAILABLE">Available</option>
                        <option value="MAINTENANCE">Maintenance</option>
                    </select>
                    <button type="submit">Add Vehicle</button>
                </form>
            </div>
            
            <div class="card">
                <h3>Fleet List</h3>
                <table>
                    <thead><tr><th>Plate</th><th>Model</th><th>Type</th><th>Capacity</th><th>Status</th><th>Action</th></tr></thead>
                    <tbody>
                        <% 
                            Connection con = null;
                            Statement stmt = null;
                            ResultSet rs = null;
                            try {
                                con = Dbconnect.getConnection();
                                stmt = con.createStatement();
                                rs = stmt.executeQuery("SELECT * FROM vehicle");
                                while(rs.next()) {
                        %>
                        <tr>
                            <td><%= rs.getString("vehicle_id") %></td>
                            <td><%= rs.getString("model") %></td>
                            <td><%= rs.getString("type") %>
                             <td><%= rs.getInt("capacity") %></td>
                            <td><%= rs.getString("status") %></td>
                            <td>
                                <form action="vehicle" method="post" style="display:inline;">
                                    <input type="hidden" name="action" value="delete">
                                    <input type="hidden" name="id" value="<%= rs.getString("vehicle_id") %>">
                                    <button style="background:red;">Remove</button>
                                </form>
                            </td>
                        </tr>
                        <%      }
                            } catch(Exception e) { e.printStackTrace(); }
                        %>
                    </tbody>
                </table>
            </div>
        <% } %>
    </div>
</body>
</html>    