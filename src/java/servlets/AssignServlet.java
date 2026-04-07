/**
 * ASSIGN SERVLET - Creates trip and assigns vehicles
 * Checks vehicle capacity against passenger count
 */
package servlets;

import dao.Dbconnect;
import jakarta.servlet.annotation.WebServlet;
import java.io.*;
import java.sql.*;
import jakarta.servlet.http.*;
@WebServlet("/assign")
public class AssignServlet extends HttpServlet {
    
    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse res) throws IOException {
        
        int requestId = Integer.parseInt(req.getParameter("request_id"));
        int driverId = Integer.parseInt(req.getParameter("driver_id"));
        String[] vehicles = req.getParameterValues("vehicles");
        String date = req.getParameter("departure_date");
        String time = req.getParameter("departure_time");
        String route = req.getParameter("route");
        
        Connection con = null;
        PreparedStatement ps = null;
        ResultSet rs = null;
        
        try {
            con = Dbconnect.getConnection();
            
            // Get passenger count
            ps = con.prepareStatement("SELECT passenger_count FROM trip_request WHERE request_id=?");
            ps.setInt(1, requestId);
            rs = ps.executeQuery();
            int pax = 0;
            if(rs.next()) pax = rs.getInt(1);
            
            // Calculate total vehicle capacity
            int totalCap = 0;
            if(vehicles != null) {
                for(String vid : vehicles) {
                    ps = con.prepareStatement("SELECT capacity FROM vehicle WHERE vehicle_id=?");
                    ps.setString(1, vid);
                    rs = ps.executeQuery();
                    if(rs.next()) totalCap += rs.getInt(1);
                }
            }
            
            // Check capacity
            if(totalCap < pax) {
                res.sendRedirect("assign.jsp?error=Not enough capacity! Need " + pax + " seats, have " + totalCap);
                return;
            }
            
            // Create trip
            ps = con.prepareStatement("INSERT INTO trip (request_id, driver_id, departure_date, departure_time, route, status) VALUES (?,?,?,?,?,'SCHEDULED')", Statement.RETURN_GENERATED_KEYS);
            ps.setInt(1, requestId);
            ps.setInt(2, driverId);
            ps.setString(3, date);
            ps.setString(4, time);
            ps.setString(5, route);
            ps.executeUpdate();
            
            rs = ps.getGeneratedKeys();
            int tripId = 0;
            if(rs.next()) tripId = rs.getInt(1);
            
            // Assign vehicles
            if(vehicles != null) {
                for(String vid : vehicles) {
                    ps = con.prepareStatement("INSERT INTO trip_vehicle (trip_id, vehicle_id) VALUES (?,?)");
                    ps.setInt(1, tripId);
                    ps.setString(2, vid);
                    ps.executeUpdate();
                }
            }
            
            // Update request status
            ps = con.prepareStatement("UPDATE trip_request SET status='ASSIGNED' WHERE request_id=?");
            ps.setInt(1, requestId);
            ps.executeUpdate();
            
            res.sendRedirect("dashboard_dispatcher.jsp");
            
        } catch(Exception e) {
            e.printStackTrace();
            res.sendRedirect("assign.jsp?error=" + e.getMessage());
        }
    }
}