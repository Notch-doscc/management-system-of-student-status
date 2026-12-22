package management_system;

import management_system.model.Teacher;

import javax.servlet.*;
import javax.servlet.http.*;
import javax.servlet.annotation.*;
import java.io.*;
import java.sql.*;
import java.util.*;

@WebServlet(name = "TeacherManageServlet", urlPatterns = {
        "/teacher/add",    // 添加教师API
        "/teacher/edit",   // 编辑教师API
        "/teacher/delete"  // 删除教师API
})
public class TeacherManageServlet extends HttpServlet {

    // 数据库操作接口
    public interface TeacherDao {
        boolean addTeacher(Teacher teacher) throws SQLException;
        boolean updateTeacher(Teacher teacher) throws SQLException;
        boolean deleteTeacher(String teacherId) throws SQLException;
        Teacher getTeacherById(String teacherId) throws SQLException;
    }

    // 数据库实现类
    public static class TeacherDaoImpl implements TeacherDao {
        private static final String ADD_TEACHER_SQL =
                "INSERT INTO teacher (teacher_id, teacher_name, courses_taught) VALUES (?, ?, ?)";
        private static final String UPDATE_TEACHER_SQL =
                "UPDATE teacher SET teacher_name=?, courses_taught=? WHERE teacher_id=?";
        private static final String DELETE_TEACHER_SQL =
                "DELETE FROM teacher WHERE teacher_id=?";
        private static final String GET_TEACHER_SQL =
                "SELECT * FROM teacher WHERE teacher_id=?";


        @Override
        public boolean addTeacher(Teacher teacher) throws SQLException {
            try (Connection conn = DatabaseConnectionTest.method();
                 PreparedStatement stmt = conn.prepareStatement(ADD_TEACHER_SQL)) {
                stmt.setString(1, teacher.getTeacher_id());
                stmt.setString(2, teacher.getTeacher_name());

                List<String> courses = teacher.getCourses_taught();
                StringBuilder sb = new StringBuilder("[");
                for (int i = 0; i < courses.size(); i++) {
                    sb.append("\"").append(courses.get(i)).append("\"");
                    if (i < courses.size() - 1) sb.append(",");
                }
                sb.append("]");
                stmt.setString(3, sb.toString());
                System.out.println(sb.toString());

                return stmt.executeUpdate() > 0;
            }
        }

        @Override
        public boolean updateTeacher(Teacher teacher) throws SQLException {
            try (Connection conn = DatabaseConnectionTest.method();
                 PreparedStatement stmt = conn.prepareStatement(UPDATE_TEACHER_SQL)) {
                stmt.setString(1, teacher.getTeacher_name());


                List<String> courses = teacher.getCourses_taught();
                StringBuilder sb = new StringBuilder("[");
                for (int i = 0; i < courses.size(); i++) {
                    sb.append("\"").append(courses.get(i)).append("\"");
                    if (i < courses.size() - 1) sb.append(",");
                }
                sb.append("]");
                stmt.setString(2, sb.toString());


                stmt.setString(3, teacher.getTeacher_id());
                return stmt.executeUpdate() > 0;
            }
        }

        @Override
        public boolean deleteTeacher(String teacherId) throws SQLException {
            try (Connection conn = DatabaseConnectionTest.method();
                 PreparedStatement stmt = conn.prepareStatement(DELETE_TEACHER_SQL)) {
                stmt.setString(1, teacherId);
                return stmt.executeUpdate() > 0;
            }
        }

        @Override
        public Teacher getTeacherById(String teacherId) throws SQLException {
            try (Connection conn = DatabaseConnectionTest.method();
                 PreparedStatement stmt = conn.prepareStatement(GET_TEACHER_SQL)) {
                stmt.setString(1, teacherId);
                ResultSet rs = stmt.executeQuery();
                if (rs.next()) {
                    Teacher teacher = new Teacher();
                    teacher.setTeacher_id(rs.getString("teacher_id"));
                    teacher.setTeacher_name(rs.getString("teacher_name"));
                    teacher.setCourses_taught(Arrays.asList(rs.getString("courses_taught").split(",")));
                    return teacher;
                }
                return null;
            }
        }
    }

    // 主处理方法
    protected void service(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String path = request.getServletPath();
        response.setContentType("application/json;charset=UTF-8");
        response.setCharacterEncoding("UTF-8");

        try {
            switch(path) {
                case "/teacher/add":
                    handleAddTeacher(request, response);
                    break;
                case "/teacher/edit":
                    handleEditTeacher(request, response);
                    break;
                case "/teacher/delete":
                    handleDeleteTeacher(request, response);
                    break;
                default:
                    response.sendError(HttpServletResponse.SC_NOT_FOUND);
            }
        } catch (SQLException e) {
            sendJson(response,
                    "{\"success\":false,\"message\":\"数据库错误: " + e.getMessage() + "\"}");
        }
    }

    // 添加教师逻辑
    private void handleAddTeacher(HttpServletRequest request, HttpServletResponse response)
            throws SQLException, IOException {
        request.setCharacterEncoding("UTF-8");  // 必须添加[1,9](@ref)

        // 读取JSON请求体
        StringBuilder jsonBuilder = new StringBuilder();
        String line;
        BufferedReader reader = request.getReader();
        while ((line = reader.readLine()) != null) {
            jsonBuilder.append(line);
        }
        String json = jsonBuilder.toString();

        // 解析JSON数据（简化处理，实际项目建议使用Jackson/Gson）
        Map<String, Object> params = parseJsonToMap(json);

        // 构建Teacher对象
        Teacher teacher = new Teacher();
        teacher.setTeacher_id((String) params.get("teacher_id"));
        teacher.setTeacher_name((String) params.get("teacher_name"));

        // 处理课程数据
        if (params.containsKey("courses") && !Boolean.parseBoolean((String)params.get("no_assign"))) {

            try {
                // 提取originalData部分
                int originalDataStart = json.indexOf("\"originalData\":") + 15;
                String originalDataStr = json.substring(originalDataStart, json.indexOf("}", originalDataStart) + 1);

                // 提取field部分
                int fieldStart = originalDataStr.indexOf("\"field\":") + 8;
                String fieldStr = originalDataStr.substring(fieldStart, originalDataStr.indexOf("}", fieldStart) + 1);

                // 提取courses数组
                int coursesStart = fieldStr.indexOf("\"courses\":[") + 11;
                int coursesEnd = fieldStr.indexOf("]", coursesStart);
                String coursesStr = fieldStr.substring(coursesStart, coursesEnd);

                // 3. 分割数组元素
                List<String> courses = new ArrayList<>();
                for (String item : coursesStr.split(",")) {
                    courses.add(item.replace("\"", "").trim()); // 去除引号和空格
                }

                // 4. 验证结果
                //System.out.println("解析结果: " + courses); // 输出示例: [语文, 数学, 英语]
                teacher.setCourses_taught(courses);

            } catch (Exception e) {
                throw new RuntimeException("手动解析JSON失败，请检查数据结构", e);
            }
        } else {
            teacher.setCourses_taught(new ArrayList<>());
        }

        boolean success = new TeacherDaoImpl().addTeacher(teacher);
        sendJson(response, String.format(
                "{\"success\":%b, \"code\":%d, \"message\":\"%s\"}",
                success,
                success ? 0 : 1,
                success ? "教师添加成功" : "教师添加失败"
        ));
    }

    // 编辑教师逻辑
    private void handleEditTeacher(HttpServletRequest request, HttpServletResponse response)
            throws SQLException, IOException {
        request.setCharacterEncoding("UTF-8");  // 必须添加[1,9](@ref)
















        // 1. 读取原始JSON字符串
        BufferedReader reader = request.getReader();
        StringBuilder jsonBuilder = new StringBuilder();
        String line;
        while ((line = reader.readLine()) != null) {
            jsonBuilder.append(line);
        }
        String json = jsonBuilder.toString();


















        // 解析JSON数据
        Map<String, Object> params = parseJsonToMap(json);

        // 构建Teacher对象
        Teacher teacher = new Teacher();
        teacher.setTeacher_id((String) params.get("teacher_id"));
        teacher.setTeacher_name((String) params.get("teacher_name"));






        if (params.containsKey("courses") && !Boolean.parseBoolean((String)params.get("no_assign"))) {

            try {
                // 提取originalData部分
                int originalDataStart = json.indexOf("\"originalData\":") + 15;
                String originalDataStr = json.substring(originalDataStart, json.indexOf("}", originalDataStart) + 1);

                // 提取field部分
                int fieldStart = originalDataStr.indexOf("\"field\":") + 8;
                String fieldStr = originalDataStr.substring(fieldStart, originalDataStr.indexOf("}", fieldStart) + 1);

                // 提取courses数组
                int coursesStart = fieldStr.indexOf("\"courses\":[") + 11;
                int coursesEnd = fieldStr.indexOf("]", coursesStart);
                String coursesStr = fieldStr.substring(coursesStart, coursesEnd);

                // 3. 分割数组元素
                List<String> courses = new ArrayList<>();
                for (String item : coursesStr.split(",")) {
                    courses.add(item.replace("\"", "").trim()); // 去除引号和空格
                }

                // 4. 验证结果
                //System.out.println("解析结果: " + courses); // 输出示例: [语文, 数学, 英语]
                teacher.setCourses_taught(courses);

            } catch (Exception e) {
                throw new RuntimeException("手动解析JSON失败，请检查数据结构", e);
            }

        } else {
            teacher.setCourses_taught(new ArrayList<>());
        }

        // 处理课程数据
        if (params.containsKey("courses") && !Boolean.parseBoolean((String)params.get("no_assign"))) {

            try {
                // 提取originalData部分
                int originalDataStart = json.indexOf("\"originalData\":") + 15;
                String originalDataStr = json.substring(originalDataStart, json.indexOf("}", originalDataStart) + 1);

                // 提取field部分
                int fieldStart = originalDataStr.indexOf("\"field\":") + 8;
                String fieldStr = originalDataStr.substring(fieldStart, originalDataStr.indexOf("}", fieldStart) + 1);

                // 提取courses数组
                int coursesStart = fieldStr.indexOf("\"courses\":[") + 11;
                int coursesEnd = fieldStr.indexOf("]", coursesStart);
                String coursesStr = fieldStr.substring(coursesStart, coursesEnd);

                // 3. 分割数组元素
                List<String> courses = new ArrayList<>();
                for (String item : coursesStr.split(",")) {
                    courses.add(item.replace("\"", "").trim()); // 去除引号和空格
                }

                // 4. 验证结果
                //System.out.println("解析结果: " + courses); // 输出示例: [语文, 数学, 英语]
                teacher.setCourses_taught(courses);

            } catch (Exception e) {
                throw new RuntimeException("手动解析JSON失败，请检查数据结构", e);
            }

        } else {
            teacher.setCourses_taught(new ArrayList<>());
        }

        System.out.println("success?");
        boolean success = new TeacherDaoImpl().updateTeacher(teacher);
        sendJson(response, String.format(
                "{\"success\":%b, \"code\":%d, \"message\":\"%s\"}",
                success,
                success ? 0 : 1,
                success ? "教师信息更新成功" : "教师信息更新失败"
        ));
    }

    // 删除教师逻辑
    private void handleDeleteTeacher(HttpServletRequest request, HttpServletResponse response)
            throws SQLException, IOException {

        // 从请求体读取纯文本teacher_id
        BufferedReader reader = request.getReader();
        String teacherId = reader.readLine(); // 直接读取请求体内容
        if (teacherId == null || teacherId.isEmpty()) {
            sendJson(response, "{\"success\":false,\"message\":\"参数错误: teacherId不能为空\"}");
            return;
        }

        boolean success = new TeacherDaoImpl().deleteTeacher(teacherId);
        sendJson(response, String.format(
                "{\"success\":%b, \"code\":%d, \"message\":\"%s\"}",
                success,
                success ? 0 : 1,
                success ? "教师删除成功" : "教师删除失败"
        ));
    }

    // 简化版JSON解析（实际项目建议使用Jackson/Gson）
    private Map<String, Object> parseJsonToMap(String json) {
        Map<String, Object> map = new HashMap<>();
        json = json.replaceAll("[{}\"]", "");
        String[] pairs = json.split(",");
        for (String pair : pairs) {
            String[] keyValue = pair.split(":");
            if (keyValue.length == 2) {
                String key = keyValue[0].trim();
                String value = keyValue[1].trim();
                map.put(key, value);
            }
        }
        return map;
    }

    private void sendJson(HttpServletResponse response, String json) throws IOException {
        response.setHeader("Content-Type", "application/json;charset=UTF-8");  // 双重保障[1,10](@ref)
        response.setCharacterEncoding("UTF-8");
        try (PrintWriter out = response.getWriter()) {
            out.print(json);
        }
    }
}