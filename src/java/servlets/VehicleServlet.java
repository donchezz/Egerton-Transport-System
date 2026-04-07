/**
 * VEHICLE SERVLET - Manager adds/deletes vehicles
 * ALL TEXT FIELDS - manager types model and type freely
 */
package servlets;

import java.io.*;
import java.sql.*;
import dao.Dbconnect;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
@WebServlet("/vehicle")
public class VehicleServlet extends HttpServlet {
    
    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse res) throws IOException {
        
        String action = req.getParameter("action");
        
        Connection con = null;
        PreparedStatement ps = null;
        
        try {
            con = Dbconnect.getConnection();
            
            if(action == null) {
                // ADD VEHICLE - manager types everything
                String vehicleId = req.getParameter("vehicle_id");
                String model = req.getParameter("model");      // Manager types: Toyota, Isuzu, Nissan, Mercedes, etc.
                String type = req.getParameter("type");        // Manager types: Minibus, Bus, Van, Saloon, SUV, Lorry, etc.
                int capacity = Integer.parseInt(req.getParameter("capacity"));
                String status = req.getParameter("status");
                
                ps = con.prepareStatement("INSERT INTO vehicle (vehicle_id, model, type, capacity, status) VALUES (?,?,?,?,?)");
                ps.setString(1, vehicleId);
                ps.setString(2, model);
                ps.setString(3, type);
                ps.setInt(4, capacity);
                ps.setString(5, status);
                ps.executeUpdate();
                
            } else if(action.equals("delete")) {
                // DELETE VEHICLE
                String id = req.getParameter("id");
                ps = con.prepareStatement("DELETE FROM vehicle WHERE vehicle_id=?");
                ps.setString(1, id);
                ps.executeUpdate();
            }
            
            res.sendRedirect("dashboard_manager.jsp?view=vehicles");
            
        } catch(Exception e) {
            e.printStackTrace();
            res.sendRedirect("dashboard_manager.jsp?view=vehicles&error=1");
        }
    }
}