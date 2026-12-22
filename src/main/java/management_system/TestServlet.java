package management_system;

import management_system.DatabaseConnectionTest;

import javax.servlet.*;
import javax.servlet.http.*;
import javax.servlet.annotation.*;
import java.io.*;
import java.sql.*;

@WebServlet(name = "CheckExistServlet", urlPatterns = "/CheckExistServlet")
public class TestServlet extends HttpServlet {

    public interface UserDao {
        boolean checkUserExist(String username, String email) throws SQLException;
    }

    public static class UserDaoImpl implements UserDao {
        private static final String SQL = "SELECT 1 FROM users WHERE username=? OR email=?";
        //SQL语句

        @Override
        public boolean checkUserExist(String username, String email) throws SQLException {
            Connection conn = DatabaseConnectionTest.method();
            PreparedStatement stmt = conn.prepareStatement(SQL);
            stmt.setString(1, username);
            stmt.setString(2, email);
            ResultSet rs = stmt.executeQuery();
            boolean exists = rs.next();
            return exists;
        }
    }

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String username = request.getParameter("username");
        String email = request.getParameter("email");
        boolean exists = false;
        try {
            exists = new UserDaoImpl().checkUserExist(
                    username != null ? username : "",
                    email != null ? email : "");
        } catch (SQLException e) {
            response.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
            response.getWriter().print("{\"success\":false,\"message\":\"数据库错误\"}");
            return;
        }

        System.out.print(exists);
        response.setContentType("application/json;charset=UTF-8");
        response.getWriter().print(
                exists ? "{\"exists\":true}" : "{\"exists\":false}");
    }
}