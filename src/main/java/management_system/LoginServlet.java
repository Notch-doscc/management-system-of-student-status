package management_system;

import javax.servlet.*;
import javax.servlet.http.*;
import javax.servlet.annotation.*;
import java.io.*;
import java.sql.*;

@WebServlet(name = "LoginServlet", urlPatterns = "/LoginServlet")
public class LoginServlet extends HttpServlet {


    public interface UserDao {
        boolean validateUser(String username, String password) throws SQLException;
    }
    private static final String EMAIL_REGEX =
            "^[a-zA-Z0-9_!#$%&'*+/=?`{|}~^-]+(?:\\.[a-zA-Z0-9_!#$%&'*+/=?`{|}~^-]+)*@[a-zA-Z0-9-]+(?:\\.[a-zA-Z0-9-]+)*$";

    public static boolean isValidEmail(String email) {
        return email != null && email.matches(EMAIL_REGEX);
    }

    public static class UserDaoImpl implements UserDao {
        private static final String SQL = "SELECT 1 FROM users WHERE username=? AND password=?";
        private static final String SQL2 = "SELECT 1 FROM users WHERE email=? AND password=?";
        private static final String SQL3 = "SELECT username FROM users WHERE email =? AND password =?";

        @Override
        public boolean validateUser(String username, String password) throws SQLException {
            Connection conn = DatabaseConnectionTest.method();
            PreparedStatement stmt;
            if(isValidEmail(username))
            {
                stmt = conn.prepareStatement(SQL2);
            }else {
                stmt = conn.prepareStatement(SQL);
            }
            stmt.setString(1, username);
            stmt.setString(2, password);
            ResultSet rs = stmt.executeQuery();
            return rs.next();
        }


        public String getUsername(String username, String password) throws SQLException {
            Connection conn = DatabaseConnectionTest.method();
            PreparedStatement stmt = conn.prepareStatement(SQL3);
            stmt.setString(1, username);
            stmt.setString(2, password);
            ResultSet rs = stmt.executeQuery();
            return rs.next() ? rs.getString("username") : null;
        }
    }


    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {


        String username = request.getParameter("username");
        String password = request.getParameter("password");

        boolean isValid = false;
        try {
            isValid = new UserDaoImpl().validateUser(username, password);
        } catch (SQLException e) {
            response.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
            sendJson(response, "{\"success\":false,\"message\":\"数据库错误\"}");
            return;
        }


        response.setContentType("application/json;charset=UTF-8");


        if (isValid) {
            if(isValidEmail(username)){
                try {
                    username = new UserDaoImpl().getUsername(username, password);
                } catch (SQLException e) {
                    throw new RuntimeException(e);
                }
            }
            // 销毁旧Session（如果存在）
            HttpSession oldSession = request.getSession(false);
            if (oldSession != null) {
                oldSession.invalidate();
            }


            // 创建新Session
            try {
                HttpSession newSession = request.getSession(true);
                newSession.setAttribute("username", username);
                // 设置Session过期时间（单位：秒）
                newSession.setMaxInactiveInterval(6 * 60 * 60);
            } catch (Exception ex) {
                ex.printStackTrace(); // 打印完整堆栈
                response.sendError(500, "Session创建失败: " + ex.getMessage());
            }
            sendJson(response, "{\"success\":true,\"code\":0}");
        } else {
            sendJson(response, "{\"success\":false,\"message\":\"用户名或密码错误\"}");
        }
    }

    private void sendJson(HttpServletResponse response, String json) throws IOException {
        try (PrintWriter out = response.getWriter()) {
            out.print(json);
        }
    }
}