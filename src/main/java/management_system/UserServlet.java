package management_system;

import management_system.model.User;

import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.BufferedReader;
import java.io.IOException;
import java.sql.*;
import java.text.SimpleDateFormat;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

@WebServlet("/user/*")
public class UserServlet extends HttpServlet {

    // 处理用户列表查询
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws IOException {

        request.setCharacterEncoding("UTF-8");
        response.setContentType("application/json;charset=UTF-8");
        try {
            String action = request.getPathInfo();

            if (action == null || action.equals("/list")) {
                // 获取查询条件
                String userId = request.getParameter("user_id");
                String username = request.getParameter("username");
                String email = request.getParameter("email");

                // 查询用户列表
                List<User> users = getUserList(userId, username, email);


                // 返回JSON格式数据
                response.setContentType("application/json");
                response.setCharacterEncoding("UTF-8");
                response.getWriter().write(convertToJson(users));
            }
            else if (action != null && action.equals("/update")) {
                // 解析JSON请求体
                StringBuilder jsonBuilder = new StringBuilder();
                String line;
                try (BufferedReader reader = request.getReader()) {
                    while ((line = reader.readLine()) != null) {
                        jsonBuilder.append(line);
                    }
                }

                // 简化版JSON解析
                Map<String, String> params = new HashMap<>();
                String json = jsonBuilder.toString();
                json = json.substring(1, json.length() - 1); // 去除外层{}
                String[] pairs = json.split(",(?=(?:[^\"]*\"[^\"]*\")*[^\"]*$)");

                for (String pair : pairs) {
                    String[] keyValue = pair.split(":", 2);
                    if (keyValue.length == 2) {
                        String key = keyValue[0].trim().replace("\"", "");
                        String value = keyValue[1].trim().replace("\"", "");
                        params.put(key, value);
                    }
                }

                // 更新用户信息
                boolean success = updateUser(
                        Integer.parseInt(params.get("user_id")),
                        params.get("username"),
                        params.get("password"),
                        params.get("email"),
                        params.get("user_group")
                );

                response.setContentType("application/json");
                if (success) {
                    response.getWriter().write("{\"code\":0,\"msg\":\"更新成功\"}");
                } else {
                    response.getWriter().write("{\"code\":1,\"msg\":\"更新失败\"}");
                }
            }
            else if (action != null && action.equals("/add")) {
                // 解析JSON请求体
                StringBuilder jsonBuilder = new StringBuilder();
                String line;
                try (BufferedReader reader = request.getReader()) {
                    while ((line = reader.readLine()) != null) {
                        jsonBuilder.append(line);
                    }
                }

                // 简化版JSON解析
                Map<String, String> params = new HashMap<>();
                String json = jsonBuilder.toString();
                json = json.substring(1, json.length() - 1); // 去除外层{}
                String[] pairs = json.split(",(?=(?:[^\"]*\"[^\"]*\")*[^\"]*$)");

                for (String pair : pairs) {
                    String[] keyValue = pair.split(":", 2);
                    if (keyValue.length == 2) {
                        String key = keyValue[0].trim().replace("\"", "");
                        String value = keyValue[1].trim().replace("\"", "");
                        params.put(key, value);
                    }
                }

                // 更新用户信息
                boolean success = addUser(
                        Integer.parseInt(params.get("user_id")),
                        params.get("username"),
                        params.get("password"),
                        params.get("email"),
                        params.get("user_group")
                );

                response.setContentType("application/json");
                if (success) {
                    response.getWriter().write("{\"code\":0,\"msg\":\"更新成功\"}");
                } else {
                    response.getWriter().write("{\"code\":1,\"msg\":\"更新失败\"}");
                }
            }else if (action != null && action.equals("/delete")) {
                // 获取原始请求体
                BufferedReader reader = request.getReader();
                StringBuilder sb = new StringBuilder();
                String line;
                while ((line = reader.readLine()) != null) {
                    sb.append(line);
                }
                int userId = Integer.parseInt(sb.toString());
                boolean success = deleteUser(userId);

                if (success) {
                    response.getWriter().write("{\"success\":true}");
                } else {
                    response.getWriter().write("{\"success\":false}");
                }
            }

        } catch (Exception e) {
            response.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
            response.getWriter().write("{\"error\":\"服务器错误\"}");
        }
    }


    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        doGet(request, response);
    }



    private boolean addUser(int userId,String username, String password, String email, String userGroup)
            throws SQLException {
        String sql = "INSERT INTO users (user_id,username, password, email, user_group) VALUES (?,?, ?, ?, ?)";

        try (Connection conn = DatabaseConnectionTest.method();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            // 参数绑定（顺序需与SQL中的字段顺序一致）
            int paramIndex = 1;
            ps.setInt(paramIndex++, userId);
            ps.setString(paramIndex++, username);
            ps.setString(paramIndex++, password);
            ps.setString(paramIndex++, email);
            ps.setString(paramIndex, userGroup);

            return ps.executeUpdate() > 0;
        }
    }
    private boolean updateUser(int userId,String username, String password, String email, String userGroup)
            throws SQLException {
        String sql;
        if (password != null && !password.isEmpty()) {
            sql = "UPDATE users SET username=?, password=?, email=?, user_group=? WHERE user_id=?";
        } else {
            sql = "UPDATE users SET username=?, email=?, user_group=? WHERE user_id=?";
        }

        try (Connection conn = DatabaseConnectionTest.method();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            int paramIndex = 1;
            ps.setString(paramIndex++, username);
            if (password != null && !password.isEmpty()) {
                ps.setString(paramIndex++, password);
            }
            ps.setString(paramIndex++, email);
            ps.setString(paramIndex++, userGroup);
            ps.setInt(paramIndex, userId);

            return ps.executeUpdate() > 0;
        }
    }

    // 获取用户列表
    private List<User> getUserList(String userId, String username, String email)
            throws SQLException {

        List<User> users = new ArrayList<>();
        StringBuilder sql = new StringBuilder("SELECT * FROM users WHERE 1=1");


        if (userId != null && !userId.isEmpty()) {
            sql.append(" AND user_id = ?");
        }
        if (username != null && !username.isEmpty()) {
            sql.append(" AND username LIKE ?");
        }
        if (email != null && !email.isEmpty()) {
            sql.append(" AND email LIKE ?");
        }

        try (Connection conn = DatabaseConnectionTest.method();
             PreparedStatement ps = conn.prepareStatement(sql.toString())) {


            int paramIndex = 1;
            if (userId != null && !userId.isEmpty()) {
                ps.setInt(paramIndex++, Integer.parseInt(userId));
            }
            if (username != null && !username.isEmpty()) {
                ps.setString(paramIndex++, "%" + username + "%");
            }
            if (email != null && !email.isEmpty()) {
                ps.setString(paramIndex, "%" + email + "%");
            }

            ResultSet rs = ps.executeQuery();


            while (rs.next()) {
                User user = new User();
                user.setUserId(rs.getInt("user_id"));
                user.setUsername(rs.getString("username"));
                user.setEmail(rs.getString("email"));
                user.setUserGroup(rs.getString("user_group"));


                users.add(user);

            }
        }
        return users;
    }

    // 删除用户
    private boolean deleteUser(int userId) throws SQLException {
        String sql = "DELETE FROM users WHERE user_id = ?";

        try (Connection conn = DatabaseConnectionTest.method();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setInt(1, userId);
            return ps.executeUpdate() > 0;
        }
    }

    // 转换为JSON格式
    private String convertToJson(List<User> users) {
        StringBuilder json = new StringBuilder("{\"code\":0,\"msg\":\"\",\"count\":")
                .append(users.size()).append(",\"data\":[");

        for (int i = 0; i < users.size(); i++) {
            User user = users.get(i);
            json.append("{\"user_id\":").append(user.getUserId())
                    .append(",\"username\":\"").append(user.getUsername())
                    .append("\",\"email\":\"").append(user.getEmail())
                    .append("\",\"user_group\":\"").append(user.getUserGroup())
                    .append("\"}");

            if (i < users.size() - 1) {
                json.append(",");
            }
        }
        json.append("]}");
        return json.toString();
    }
}