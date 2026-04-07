/**
 * LOGIN SERVLET - Authenticates user and creates session
 */
package servlets;
import dao.Dbconnect;
import java.io.*;
import java.sql.*;
import jakarta.servlet.*;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
@WebServlet("/login")
public class LoginServlet extends HttpServlet {
    
    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse res) throws IOException, ServletException {
        
        // Prevent caching
        res.setHeader("Cache-Control", "no-cache, no-store, must-revalidate");
        
        String email = req.getParameter("email");
        String password = req.getParameter("password");
        
        if(email == null || email.isEmpty() || password == null || password.isEmpty()) {
            res.sendRedirect("index.jsp?error=1");
            return;
        }
        
        Connection con = null;
        PreparedStatement ps = null;
        ResultSet rs = null;
        
        try {
            con = Dbconnect.getConnection();
            
            ps = con.prepareStatement("SELECT * FROM users WHERE email = ? AND password = ?");
            ps.setString(1, email);
            ps.setString(2, password);
            rs = ps.executeQuery();
            
            if(rs.next()) {
                HttpSession session = req.getSession();
                session.setAttribute("user_id", rs.getInt("user_id"));
                session.setAttribute("name", rs.getString("firstname") + " " + rs.getString("lastname"));
                session.setAttribute("role", rs.getString("role"));
                
                int deptId = rs.getInt("department_id");
                if(rs.wasNull()) deptId = 0;
                session.setAttribute("dept_id", deptId);
                
                String role = rs.getString("role");
                switch (role) {
                    case "MANAGER":
                        res.sendRedirect("dashboard_manager.jsp");
                        break;
                    case "DISPATCHER":
                        res.sendRedirect("dashboard_dispatcher.jsp");
                        break;
                    case "HOD":
                        res.sendRedirect("dashboard_hod.jsp");
                        break;
                    default:
                        res.sendRedirect("index.jsp?error=1");
                        break;
                }
            } else {
                res.sendRedirect("index.jsp?error=1");
            }
            
        } catch(Exception e) {
            e.printStackTrace();
            res.sendRedirect("index.jsp?error=1");
        }
    }
}