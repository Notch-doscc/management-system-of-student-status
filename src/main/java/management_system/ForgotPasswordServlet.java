package management_system;

import javax.servlet.*;
import javax.servlet.http.*;
import javax.servlet.annotation.*;
import java.io.*;
import java.sql.*;

@WebServlet(name = "ForgotPasswordServlet", urlPatterns = "/ForgotPasswordServlet")
public class ForgotPasswordServlet extends HttpServlet {

    public static String message = "";

    public interface UserDao {
        boolean UpdatePassword(String password, String email) throws SQLException;
    }

    public static class UserDaoImpl implements UserDao {
        private static final String SQL = "UPDATE users SET password=?, updated_at=? WHERE email=?";

        @Override
        public boolean UpdatePassword(String password, String email) throws SQLException {
            Connection conn = DatabaseConnectionTest.method();
            PreparedStatement stmt = conn.prepareStatement(SQL);
            stmt.setString(1, password);
            stmt.setTimestamp(2, new Timestamp(System.currentTimeMillis()));
            stmt.setString(3, email);


            int affectedRows = stmt.executeUpdate();
            return affectedRows > 0;
        }
    }

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {


        String password = request.getParameter("password");
        String email = request.getParameter("email");
        String code = request.getParameter("code");
        String sessionCode = (String) request.getSession().getAttribute("emailVerificationCode");
        boolean isSuccess = false;
        if (code.equals(sessionCode)&& code != null) {
            try {
                isSuccess = new UserDaoImpl().UpdatePassword(password, email);
                String message;
            } catch (SQLException e) {
                response.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
                sendJson(response, "{\"success\":false,\"message\":\"数据库错误\"}");
                return;
            }
            response.setContentType("application/json;charset=UTF-8");
            if (isSuccess) {
                sendJson(response, "{\"success\":true,\"code\":0}");
            } else {
                sendJson(response, "{\"success\":false,\"message\":\"" + message + "\"}");
            }
        } else {
            sendJson(response, "{\"success\":false,\"message\":\"Error\"}");
            System.out.println(code+"//"+sessionCode);
        }
    }

    private void sendJson(HttpServletResponse response, String json) throws IOException {
        try (PrintWriter out = response.getWriter()) {
            out.print(json);
        }
    }
}