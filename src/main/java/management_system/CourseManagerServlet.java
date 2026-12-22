package management_system;

import javax.servlet.*;
import javax.servlet.http.*;
import javax.servlet.annotation.*;
import java.io.*;
import java.sql.*;
import java.util.*;
import java.util.stream.Collectors;

@WebServlet(name = "CourseServlet", urlPatterns = {
        "/course/*"  // 统一路径前缀
})
public class CourseManagerServlet extends HttpServlet {

    @Override
    protected void service(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        resp.setContentType("application/json;charset=UTF-8");

        // 获取请求路径的最后部分作为操作类型
        String pathInfo = req.getPathInfo();
        String operation = pathInfo != null ? pathInfo.substring(1) : "";

        try {
            switch(operation) {
                case "add":
                    handleAddCourse(req, resp);
                    break;
                case "edit":
                    handleEditCourse(req, resp);
                    break;
                case "delete":
                    handleDeleteCourse(req, resp);
                    break;
                case "query":
                    handleQueryCourse(req, resp);
                    break;
                default:
                    sendJson(resp, "{\"success\":false,\"message\":\"无效的操作类型\"}");
            }
        } catch (SQLException e) {
            sendJson(resp, "{\"success\":false,\"message\":\"数据库错误: " + e.getMessage() + "\"}");
        }
    }

    // 添加课程
    private void handleAddCourse(HttpServletRequest req, HttpServletResponse resp)
            throws IOException, SQLException {
        Map<String, String> params = parseJsonRequest(req);

        try (Connection conn = DatabaseConnectionTest.method();
             PreparedStatement stmt = conn.prepareStatement(
                     "INSERT INTO courses (course_name, teacher_name, course_time, location) VALUES (?, ?, ?, ?)")) {

            stmt.setString(1, params.get("course_name"));
            stmt.setString(2, params.get("teacher_name"));
            stmt.setString(3, params.get("course_time"));
            stmt.setString(4, params.get("location"));

            boolean success = stmt.executeUpdate() > 0;
            sendJson(resp, String.format(
                    "{\"success\":%b, \"code\":%d, \"message\":\"%s\"}",
                    success,
                    success ? 0 : 1,
                    success ? "课程添加成功" : "课程添加失败"
            ));
        }
    }

    // 编辑课程
    private void handleEditCourse(HttpServletRequest req, HttpServletResponse resp)
            throws IOException, SQLException {
        Map<String, String> params = parseJsonRequest(req);

        try (Connection conn = DatabaseConnectionTest.method();
             PreparedStatement stmt = conn.prepareStatement(
                     "UPDATE courses SET teacher_name=?, course_time=?, location=? WHERE course_name=?")) {

            stmt.setString(1, params.get("teacher_name"));
            stmt.setString(2, params.get("course_time"));
            stmt.setString(3, params.get("location"));
            stmt.setString(4, params.get("course_name"));

            boolean success = stmt.executeUpdate() > 0;
            sendJson(resp, String.format(
                    "{\"success\":%b, \"code\":%d, \"message\":\"%s\"}",
                    success,
                    success ? 0 : 1,
                    success ? "课程更新成功" : "课程更新失败"
            ));
        }
    }

    // 删除课程
    private void handleDeleteCourse(HttpServletRequest req, HttpServletResponse resp)
            throws IOException, SQLException {

        try (Connection conn = DatabaseConnectionTest.method();
             PreparedStatement stmt = conn.prepareStatement(
                     "DELETE FROM courses WHERE course_name=?")) {
            String courseName = req.getReader().lines().collect(Collectors.joining());
            stmt.setString(1, courseName);

            boolean success = stmt.executeUpdate() > 0;
            sendJson(resp, String.format(
                    "{\"success\":%b, \"code\":%d, \"message\":\"%s\"}",
                    success,
                    success ? 0 : 1,
                    success ? "课程删除成功" : "课程删除失败"
            ));
        }
    }

    // 查询课程
    private void handleQueryCourse(HttpServletRequest req, HttpServletResponse resp)
            throws IOException, SQLException {
        Map<String, String> params = parseJsonRequest(req);
        String courseName = params.get("course_name");

        try (Connection conn = DatabaseConnectionTest.method();
             PreparedStatement stmt = conn.prepareStatement(
                     "SELECT * FROM courses WHERE course_name=?")) {

            stmt.setString(1, courseName);
            ResultSet rs = stmt.executeQuery();

            if (rs.next()) {
                Map<String, String> course = new HashMap<>();
                course.put("course_name", rs.getString("course_name"));
                course.put("teacher_name", rs.getString("teacher_name"));
                course.put("course_time", rs.getString("course_time"));
                course.put("location", rs.getString("location"));

                sendJson(resp, "{\"success\":true, \"data\":" +
                        new org.json.JSONObject(course).toString() + "}");
            } else {
                sendJson(resp, "{\"success\":false, \"message\":\"课程不存在\"}");
            }
        }
    }

    // 解析JSON请求体
    private Map<String, String> parseJsonRequest(HttpServletRequest req) throws IOException {
        StringBuilder jsonBuilder = new StringBuilder();
        try (BufferedReader reader = req.getReader()) {
            String line;
            while ((line = reader.readLine()) != null) {
                jsonBuilder.append(line);
            }
        }

        String json = jsonBuilder.toString();
        Map<String, String> map = new HashMap<>();

        // 更健壮的JSON解析（不依赖第三方库）
        json = json.substring(1, json.length() - 1); // 去除外层{}
        String[] pairs = json.split(",(?=(?:[^\"]*\"[^\"]*\")*[^\"]*$)"); // 处理含逗号的值

        for (String pair : pairs) {
            String[] keyValue = pair.split(":", 2); // 只分割第一个冒号
            if (keyValue.length == 2) {
                String key = keyValue[0].trim().replace("\"", "");
                String value = keyValue[1].trim().replace("\"", "");
                map.put(key, value);
            }
        }
        return map;
    }

    // 发送JSON响应
    private void sendJson(HttpServletResponse resp, String json) throws IOException {
        PrintWriter out = resp.getWriter();
        out.print(json);
        out.flush();
    }
}