package management_system;

import javax.servlet.*;
import javax.servlet.http.*;
import javax.servlet.annotation.*;
import java.io.IOException;
import java.io.PrintWriter;
import java.sql.*;

@WebServlet(name = "CheckLoginStatusServlet", urlPatterns = "/CheckLoginStatus")
public class CheckLoginStatusServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        checkLoginStatus(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        checkLoginStatus(request, response);
    }

    private void checkLoginStatus(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        response.setContentType("application/json;charset=UTF-8");

        // 从session中获取username
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("username") == null) {
            sendJson(response, "{\"success\":false,\"message\":\"用户未登录\"}");
            return;
        }

        String username = (String) session.getAttribute("username");
        String userGroup = null;

        // 从数据库查询user_group
        try (Connection conn = DatabaseConnectionTest.method()) {
            String sql = "SELECT user_group FROM users WHERE username = ?";
            try (PreparedStatement stmt = conn.prepareStatement(sql)) {
                stmt.setString(1, username);
                try (ResultSet rs = stmt.executeQuery()) {
                    if (rs.next()) {
                        userGroup = rs.getString("user_group");
                    }
                }
            }
        } catch (SQLException e) {

            sendJson(response, "{\"success\":false,\"message\":\"数据库查询失败: " + e.getMessage() + "\"}");
            return;
        }

        if (userGroup != null) {

            sendJson(response, String.format("{\"success\":true,\"username\":\"%s\",\"user_group\":\"%s\"}",
                    username, userGroup));
        } else {
            sendJson(response, "{\"success\":false,\"message\":\"用户不存在或未分配用户组\"}");
        }
    }

    private void sendJson(HttpServletResponse response, String json) throws IOException {
        try (PrintWriter out = response.getWriter()) {
            out.print(json);
        }
    }
}