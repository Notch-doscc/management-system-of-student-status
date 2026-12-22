package management_system;

import javax.servlet.*;
import javax.servlet.http.*;
import javax.servlet.annotation.*;
import java.io.*;
import java.sql.*;

@WebServlet(name = "GetEmailServlet", urlPatterns = "/info/getEmail")
public class infoServlet extends HttpServlet {

    public interface EmailDao {
        String getEmailByUsername(String username) throws SQLException;
    }

    public static class EmailDaoImpl implements EmailDao {
        private static final String SQL = "SELECT email FROM users WHERE username = ?";

        @Override
        public String getEmailByUsername(String username) throws SQLException {
            Connection conn = DatabaseConnectionTest.method();
            try (PreparedStatement stmt = conn.prepareStatement(SQL)) {
                stmt.setString(1, username);
                ResultSet rs = stmt.executeQuery();
                return rs.next() ? rs.getString("email") : null;
            }
        }
    }

    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        String username = session != null ? (String) session.getAttribute("username") : null;
        if (username == null || username.trim().isEmpty()) {
            sendErrorResponse(response, "用户名参数缺失");
            return;
        }

        try {
            String email = new EmailDaoImpl().getEmailByUsername(username);
            sendJsonResponse(response, email);
        } catch (SQLException e) {
            sendErrorResponse(response, "数据库查询错误");
        }
    }

    private void sendJsonResponse(HttpServletResponse response, String email) throws IOException {
        response.setContentType("application/json;charset=UTF-8");
        PrintWriter out = response.getWriter();
        out.print(email != null ?
                String.format("{\"success\":true, \"email\":\"%s\"}", email) :
                "{\"success\":false, \"message\":\"用户不存在\"}");
        out.flush();
    }

    private void sendErrorResponse(HttpServletResponse response, String message) throws IOException {
        response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
        response.setContentType("application/json");
        response.getWriter().print(String.format("{\"success\":false, \"message\":\"%s\"}", message));
    }

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        // 调用doGet实现统一处理
        doGet(request, response);
    }
}