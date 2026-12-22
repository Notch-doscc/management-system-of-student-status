package management_system;

import javax.servlet.*;
import javax.servlet.http.*;
import javax.servlet.annotation.*;
import java.io.*;
import java.sql.*;

@WebServlet(name = "RegisterServlet", urlPatterns = "/RegisterServlet")
public class RegisterServlet extends HttpServlet {

    public static String message = "";

    public interface UserDao {
        boolean registerUser(String username, String password, String email, String user_group) throws SQLException;
    }

    public static class UserDaoImpl implements UserDao {
        private static final String SQL = "INSERT INTO users (user_id,username, password,email,user_group,created_at,updated_at) VALUES\n" +
                "(?,?,?,?,?,?,?);";
        private static final String SQL1 = "SELECT 1 FROM users WHERE username=? OR email=?";

        @Override
        public boolean registerUser(String username, String password, String email, String user_group) throws SQLException {
            Connection conn = DatabaseConnectionTest.method();

            PreparedStatement chk = conn.prepareStatement(SQL1);
            chk.setString(1, username);
            chk.setString(2, email);
            ResultSet rs = chk.executeQuery();
            if (rs.next()) {
                message = "用户名或邮箱被占用";
                return false;
            }
            PreparedStatement stmt = conn.prepareStatement(SQL);
            stmt.setNull(1, Types.INTEGER);
            stmt.setString(2, username);
            stmt.setString(3, password);
            stmt.setString(4, email);
            stmt.setString(5, user_group);
            stmt.setTimestamp(6, new Timestamp(System.currentTimeMillis()));
            stmt.setTimestamp(7, new Timestamp(System.currentTimeMillis()));


            int affectedRows = stmt.executeUpdate();
            return affectedRows > 0;
        }
    }

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String username = request.getParameter("username");
        String password = request.getParameter("password");
        String email = request.getParameter("email");
        String user_group = "student";
        String code = request.getParameter("code");
        String sessionCode = (String) request.getSession().getAttribute("emailVerificationCode");
        boolean isSuccess = false;
        if (code.equals(sessionCode)&& code != null) {
            try {
                isSuccess = new UserDaoImpl().registerUser(username, password, email, user_group);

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
            sendJson(response, "{\"success\":false,\"message\":\"Not Equal\"}");
            System.out.println(code+"//"+sessionCode);
        }
    }

    private void sendJson(HttpServletResponse response, String json) throws IOException {
        try (PrintWriter out = response.getWriter()) {
            out.print(json);
        }
    }
}