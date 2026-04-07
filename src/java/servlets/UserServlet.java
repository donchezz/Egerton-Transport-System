/**
 * USER SERVLET - Manager adds/deletes staff (Dispatcher, Driver, Mechanic)
 */
package servlets;

import java.io.*;
import java.sql.*;
import dao.Dbconnect;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
@WebServlet("/user")
public class UserServlet extends HttpServlet {
    
    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse res) throws IOException {
        
        String action = req.getParameter("action");
        
        Connection con = null;
        PreparedStatement ps = null;
        
        try {
            con = Dbconnect.getConnection();
            
            if(action == null) {
                // ADD NEW STAFF
                String firstname = req.getParameter("firstname");
                String lastname = req.getParameter("lastname");
                String email = req.getParameter("email");
                String password = req.getParameter("password");
                String phone = req.getParameter("phone");
                String role = req.getParameter("role");
                
                ps = con.prepareStatement("INSERT INTO users (firstname, lastname, email, password, phone, role) VALUES (?,?,?,?,?,?)");
                ps.setString(1, firstname);
                ps.setString(2, lastname);
                ps.setString(3, email);
                ps.setString(4, password);
                ps.setString(5, phone);
                ps.setString(6, role);
                ps.executeUpdate();
                
            } else if(action.equals("delete")) {
                // DELETE STAFF
                int id = Integer.parseInt(req.getParameter("id"));
                ps = con.prepareStatement("DELETE FROM users WHERE user_id=? AND role != 'MANAGER'");
                ps.setInt(1, id);
                ps.executeUpdate();
            }
            
            res.sendRedirect("dashboard_manager.jsp?view=users");
            
        } catch(Exception e) {
            e.printStackTrace();
            res.sendRedirect("dashboard-manager.jsp?view=users&error=1");
        }
    }
}