package management_system;

import javax.servlet.*;
import javax.servlet.http.*;
import javax.servlet.annotation.*;
import java.io.*;
import java.sql.*;

@WebServlet(name = "GetInfoServlet", urlPatterns = "/GetInfoServlet")
public class GetInfoServlet extends HttpServlet {

    public interface UserInfoDao {
        UserInfo getUserInfo(String username) throws SQLException;
    }

    public static class UserInfo {
        private String username;
        private String userGroup;
        private String email;

        // Getters and Setters
        public String getUsername() { return username; }
        public void setUsername(String username) { this.username = username; }
        public String getUserGroup() { return userGroup; }
        public void setUserGroup(String userGroup) { this.userGroup = userGroup; }
        public String getEmail() { return email; }
        public void setEmail(String email) { this.email = email; }
    }

    public static class UserInfoDaoImpl implements UserInfoDao {
        private static final String SQL = "SELECT username, user_group, email FROM users WHERE username = ?";

        @Override
        public UserInfo getUserInfo(String username) throws SQLException {
            Connection conn = DatabaseConnectionTest.method();
            PreparedStatement stmt = conn.prepareStatement(SQL);
            stmt.setString(1, username);
            ResultSet rs = stmt.executeQuery();

            if (rs.next()) {
                UserInfo userInfo = new UserInfo();
                userInfo.setUsername(rs.getString("username"));
                userInfo.setUserGroup(rs.getString("user_group"));
                userInfo.setEmail(rs.getString("email"));
                return userInfo;
            }
            return null;
        }
    }

    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        // 从session获取当前登录的用户名
        HttpSession session = request.getSession(false);
        if (session == null) {
            sendJson(response, "{\"success\":false,\"message\":\"用户未登录\"}");
            return;
        }

        String username = (String) session.getAttribute("username");
        if (username == null || username.isEmpty()) {
            sendJson(response, "{\"success\":false,\"message\":\"用户未登录\"}");
            return;
        }

        response.setContentType("application/json;charset=UTF-8");

        try {
            UserInfo userInfo = new UserInfoDaoImpl().getUserInfo(username);
            if (userInfo != null) {
                String json = String.format("{\"success\":true,\"username\":\"%s\",\"user_group\":\"%s\",\"email\":\"%s\"}",
                        userInfo.getUsername(), userInfo.getUserGroup(), userInfo.getEmail());
                sendJson(response, json);
            } else {
                sendJson(response, "{\"success\":false,\"message\":\"用户信息不存在\"}");
            }
        } catch (SQLException e) {
            response.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
            sendJson(response, "{\"success\":false,\"message\":\"数据库错误\"}");
        }
    }

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        doGet(request, response);
    }

    private void sendJson(HttpServletResponse response, String json) throws IOException {
        try (PrintWriter out = response.getWriter()) {
            out.print(json);
        }
    }
}