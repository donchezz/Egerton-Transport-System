/**
 * LOGOUT SERVLET - Destroys session and redirects to login
 */
package servlets;

import jakarta.servlet.annotation.WebServlet;
import java.io.*;
import jakarta.servlet.http.*;
@WebServlet("/logout")
public class LogoutServlet extends HttpServlet {
    
    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse res) throws IOException {
        HttpSession session = req.getSession(false);
        if(session != null) {
            session.invalidate();
        }
        res.setHeader("Cache-Control", "no-cache, no-store, must-revalidate");
        res.sendRedirect("index.jsp?logout=1");
    }
}