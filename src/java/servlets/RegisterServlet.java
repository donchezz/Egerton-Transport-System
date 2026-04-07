/**
 * REGISTER SERVLET - Handles HOD self-registration
 * HOD types department name - creates department if new
 */
package servlets;
import dao.Dbconnect;
import java.io.*;
import java.sql.*;
import jakarta.servlet.*;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
@WebServlet("/register")
public class RegisterServlet extends HttpServlet {
    
    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse res) throws IOException {
        
        // Get form data
        String firstname = req.getParameter("firstname");
        String lastname = req.getParameter("lastname");
        String email = req.getParameter("email");
        String password = req.getParameter("password");
        String phone = req.getParameter("phone");
        String deptName = req.getParameter("department"); // HOD types this
        
        // Validate
        if(firstname == null || firstname.isEmpty() ||
           lastname == null || lastname.isEmpty() ||
           email == null || email.isEmpty() ||
           password == null || password.isEmpty() ||
           deptName == null || deptName.isEmpty()) {
            res.sendRedirect("register.jsp?error=1");
            return;
        }
        
        Connection con = null;
        PreparedStatement ps = null;
        ResultSet rs = null;
        
        try {
            con = Dbconnect.getConnection();
            
            // Check if email exists
            ps = con.prepareStatement("SELECT user_id FROM users WHERE email = ?");
            ps.setString(1, email);
            rs = ps.executeQuery();
            if(rs.next()) {
                res.sendRedirect("register.jsp?error=1");
                return;
            }
            
            // Check if department exists, if not create it
            int deptId = 0;
            ps = con.prepareStatement("SELECT dept_id FROM department WHERE name = ?");
            ps.setString(1, deptName);
            rs = ps.executeQuery();
            
            if(rs.next()) {
                deptId = rs.getInt("dept_id");
            } else {
                // Create new department
                ps = con.prepareStatement("INSERT INTO department (name) VALUES (?)", Statement.RETURN_GENERATED_KEYS);
                ps.setString(1, deptName);
                ps.executeUpdate();
                
                rs = ps.getGeneratedKeys();
                if(rs.next()) {
                    deptId = rs.getInt(1);
                }
            }
            
            // Insert HOD user
            ps = con.prepareStatement("INSERT INTO users (firstname, lastname, email, password, phone, role, department_id) VALUES (?, ?, ?, ?, ?, 'HOD', ?)");
            ps.setString(1, firstname);
            ps.setString(2, lastname);
            ps.setString(3, email);
            ps.setString(4, password);
            ps.setString(5, phone);
            ps.setInt(6, deptId);
            ps.executeUpdate();
            
            res.sendRedirect("register.jsp?success=1");
            
        } catch(Exception e) {
            e.printStackTrace();
            res.sendRedirect("register.jsp?error=1");
        }
    }
}