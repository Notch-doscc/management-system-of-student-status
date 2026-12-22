package management_system;

import com.fasterxml.jackson.databind.ObjectMapper;
import management_system.dao.StudentDAO;
import management_system.model.Student;

import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.sql.SQLException;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

@WebServlet("/student/list")
public class StudentServlet extends HttpServlet {
    private static final ObjectMapper mapper = new ObjectMapper();
    private final StudentDAO studentDao = new StudentDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws IOException {

        response.setContentType("application/json;charset=UTF-8");

        try {
            // 获取分页参数（带默认值）
            int page = Integer.parseInt(request.getParameter("page") != null ?
                    request.getParameter("page") : "1");
            int limit = Integer.parseInt(request.getParameter("limit") != null ?
                    request.getParameter("limit") : "10");

            // 获取搜索条件（对应图片中的三个搜索框）
            String studentNo = request.getParameter("studentNo");
            String name = request.getParameter("name");
            String className = request.getParameter("className");

            // 查询数据（使用新的搜索方法）
            List<Student> students = studentDao.searchStudents(page, limit, studentNo, name, className);
            int totalCount = studentDao.getSearchCount(studentNo, name, className);

            // 构建响应（保持原有格式）
            Map<String, Object> result = new HashMap<>();
            result.put("code", 0);
            result.put("msg", "");
            result.put("count", totalCount);
            result.put("data", students);

            mapper.writeValue(response.getWriter(), result);

        } catch (SQLException e) {
            response.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
            sendJson(response, "{\"code\":500,\"msg\":\"数据库错误\"}");
        } catch (NumberFormatException e) {
            response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
            sendJson(response, "{\"code\":400,\"msg\":\"参数格式错误\"}");
        }
    }

    private void sendJson(HttpServletResponse response, String json) throws IOException {
        response.setContentType("application/json");
        response.getWriter().write(json);
    }
}