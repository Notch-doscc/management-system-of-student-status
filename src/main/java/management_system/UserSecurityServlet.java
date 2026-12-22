package management_system;

import javax.servlet.*;
import javax.servlet.http.*;
import javax.servlet.annotation.*;
import java.io.*;
import java.sql.*;

@WebServlet(name = "UserSecurityServlet", urlPatterns = {
        "/update-email",  // 邮箱更新API
        "/update-password" // 密码修改API
})
public class UserSecurityServlet extends HttpServlet {

    // 数据库操作接口
    public interface UserDao {
        boolean updatePassword(String email, String newPassword) throws SQLException;
        boolean updateEmail(String oldEmail, String newEmail) throws SQLException;
        boolean verifyPassword(String email, String oldPassword) throws SQLException;
    }

    // 数据库实现类
    public static class UserDaoImpl implements UserDao {
        private static final String UPDATE_PWD_SQL =
                "UPDATE users SET password=?, updated_at=? WHERE username=?";
        private static final String UPDATE_EMAIL_SQL =
                "UPDATE users SET email=?, updated_at=? WHERE email=?";
        private static final String VERIFY_PWD_SQL =
                "SELECT password FROM users WHERE username=?";

        @Override
        public boolean updatePassword(String username, String newPassword) throws SQLException {
            try (Connection conn = DatabaseConnectionTest.method();
                 PreparedStatement stmt = conn.prepareStatement(UPDATE_PWD_SQL)) {
                stmt.setString(1, newPassword);
                stmt.setTimestamp(2, new Timestamp(System.currentTimeMillis()));
                stmt.setString(3, username);
                return stmt.executeUpdate() > 0;
            }
        }

        @Override
        public boolean updateEmail(String oldEmail, String newEmail) throws SQLException {
            try (Connection conn = DatabaseConnectionTest.method();
                 PreparedStatement stmt = conn.prepareStatement(UPDATE_EMAIL_SQL)) {
                stmt.setString(1, newEmail);
                stmt.setTimestamp(2, new Timestamp(System.currentTimeMillis()));
                stmt.setString(3, oldEmail);
                return stmt.executeUpdate() > 0;
            }
        }

        @Override
        public boolean verifyPassword(String username, String oldPassword) throws SQLException {
            try (Connection conn = DatabaseConnectionTest.method();
                 PreparedStatement stmt = conn.prepareStatement(VERIFY_PWD_SQL)) {
                stmt.setString(1, username);
                ResultSet rs = stmt.executeQuery();
                return rs.next() && rs.getString("password").equals(oldPassword);
            }
        }
    }

    // 主处理方法
    protected void service(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String path = request.getServletPath();
        response.setContentType("application/json;charset=UTF-8");

        try {
            switch(path) {
                case "/update-email":
                    handleEmailUpdate(request, response);
                    break;
                case "/update-password":
                    handlePasswordUpdate(request, response);
                    break;
                default:
                    response.sendError(HttpServletResponse.SC_NOT_FOUND);
            }
        } catch (SQLException e) {
            sendJson(response,
                    "{\"success\":false,\"message\":\"数据库错误: " + e.getMessage() + "\"}");
        }
    }

    // 邮箱更新逻辑
    private void handleEmailUpdate(HttpServletRequest request, HttpServletResponse response)
            throws SQLException, IOException {

        String oldEmail = request.getParameter("oldEmail");
        String newEmail = request.getParameter("newEmail");
        String code = request.getParameter("code");
        String sessionCode = (String) request.getSession().getAttribute("emailVerificationCode");
        System.out.println(oldEmail);
        System.out.println(newEmail);
        System.out.println(code);
        System.out.println(sessionCode);

        if (!code.equals(sessionCode)) {
            sendJson(response, "{\"success\":false,\"message\":\"验证码错误\"}");
            return;
        }

        boolean success = new UserDaoImpl().updateEmail(oldEmail, newEmail);
        sendJson(response, String.format(
                "{\"success\":%b, \"code\":%d, \"message\":\"%s\"}",
                success,
                success ? 0 : 1,  // 成功为0，失败为1
                success ? "邮箱更新成功" : "邮箱更新失败"
        ));
    }

    // 密码修改逻辑
    private void handlePasswordUpdate(HttpServletRequest request, HttpServletResponse response)
            throws SQLException, IOException {


        String username = (String) request.getSession().getAttribute("username");
        String oldPassword = request.getParameter("oldPassword");
        String newPassword = request.getParameter("newPassword");

        System.out.println(username);
        System.out.println(oldPassword);
        System.out.println(newPassword);
        if (!new UserDaoImpl().verifyPassword(username, oldPassword)) {
            sendJson(response, "{\"success\":false,\"message\":\"旧密码错误\"}");
            return;
        }

        boolean success = new UserDaoImpl().updatePassword(username, newPassword);
        sendJson(response, String.format(
                "{\"success\":%b, \"code\":%d, \"message\":\"%s\"}",
                success,
                success ? 0 : 1,  // 成功为0，失败为1
                success ? "密码修改成功" : "密码修改失败"
        ));
    }

    private void sendJson(HttpServletResponse response, String json) throws IOException {
        try (PrintWriter out = response.getWriter()) {
            out.print(json);
        }
    }
}