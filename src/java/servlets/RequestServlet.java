/**
 * REQUEST SERVLET - Handles HOD transport request submission
 * Priority is set automatically based on Trip Type:
 * - ACADEMIC or SPECIAL = HIGH priority
 * - OFFICIAL = NORMAL priority
 */
package servlets;

import java.io.*;
import java.sql.*;
import dao.Dbconnect;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
@WebServlet("/request")
public class RequestServlet extends HttpServlet {
    
    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse res) throws IOException {
        
        HttpSession session = req.getSession();
        Integer userId = (Integer) session.getAttribute("user_id");
        Integer deptId = (Integer) session.getAttribute("dept_id");
        
        if(userId == null || deptId == null || deptId == 0) {
            res.sendRedirect("new_request.jsp?error=1");
            return;
        }
        
        String destination = req.getParameter("destination");
        String tripType = req.getParameter("trip_type");
        String passengersStr = req.getParameter("passengers");
        
        if(destination == null || destination.isEmpty() ||
           tripType == null || tripType.isEmpty() ||
           passengersStr == null || passengersStr.isEmpty()) {
            res.sendRedirect("newrequest.jsp?error=1");
            return;
        }
        
        int passengers = Integer.parseInt(passengersStr);
        
        // Set priority based on trip type
        // ACADEMIC or SPECIAL = HIGH, OFFICIAL = NORMAL
        String priority = "NORMAL";
        if(tripType.equals("ACADEMIC") || tripType.equals("OFFICIAL")) {
            priority = "HIGH";
        }
        
        Connection con = null;
        PreparedStatement ps = null;
        
        try {
            con = Dbconnect.getConnection();
            ps = con.prepareStatement("INSERT INTO trip_request (dept_id, user_id, destination, trip_type, passenger_count, priority, status) VALUES (?, ?, ?, ?, ?, ?, 'PENDING')");
            ps.setInt(1, deptId);
            ps.setInt(2, userId);
            ps.setString(3, destination);
            ps.setString(4, tripType);
            ps.setInt(5, passengers);
            ps.setString(6, priority);
            ps.executeUpdate();
            
            res.sendRedirect("dashboard_hod.jsp");
            
        } catch(Exception e) {
            e.printStackTrace();
            res.sendRedirect("new_request.jsp?error=1");
        }
    }
}