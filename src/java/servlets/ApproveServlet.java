/**
 * APPROVE SERVLET - Handles request approval and rejection
 */
package servlets;

import dao.Dbconnect;
import jakarta.servlet.annotation.WebServlet;
import java.io.*;
import java.sql.*;
import jakarta.servlet.http.*;
@WebServlet("/approve")
public class ApproveServlet extends HttpServlet {
    
    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse res) throws IOException {
        
        int id = Integer.parseInt(req.getParameter("id"));
        String action = req.getParameter("action");
        
        Connection con = null;
        PreparedStatement ps = null;
        
        try {
            con = Dbconnect.getConnection();
            
            if(action.equals("approve")) {
                ps = con.prepareStatement("UPDATE trip_request SET status='APPROVED' WHERE request_id=?");
                ps.setInt(1, id);
                ps.executeUpdate();
            } else {
                String reason = req.getParameter("reason");
                ps = con.prepareStatement("UPDATE trip_request SET status='REJECTED', rejection_reason=? WHERE request_id=?");
                ps.setString(1, reason);
                ps.setInt(2, id);
                ps.executeUpdate();
            }
            
            res.sendRedirect("dashboard_dispatcher.jsp");
            
        } catch(Exception e) {
            e.printStackTrace();
            res.sendRedirect("dashboard_dispatcher.jsp");
        }
    }
}