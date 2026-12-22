package management_system;

import com.fasterxml.jackson.core.JsonProcessingException;
import com.fasterxml.jackson.databind.ObjectMapper;
import management_system.dao.StudentDAO;

import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.sql.SQLException;
import java.util.HashMap;
import java.util.Map;
import java.util.stream.Collectors;

@WebServlet("/student/delete")
public class StudentDelServlet extends HttpServlet {
    private static final ObjectMapper mapper = new ObjectMapper();
    private final StudentDAO studentDao = new StudentDAO();

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        response.setContentType("application/json;charset=UTF-8");
        Map<String, Object> result = new HashMap<>();

        try {
            // 获取JSON请求体
            request.setCharacterEncoding("UTF-8");
            String jsonInput = request.getReader().lines().collect(Collectors.joining());

            // 参数验证
            String studentId = jsonInput;
            if(studentId == null || studentId.isEmpty()) {
                result.put("success", false);
                result.put("message", "学号不能为空");
                mapper.writeValue(response.getWriter(), result);
                return;
            }

            // 调用DAO删除学生
            boolean isDeleted = studentDao.deleteStudent(studentId);

            if(isDeleted) {
                result.put("success", true);
                result.put("message", "删除成功");
            } else {
                result.put("success", false);
                result.put("message", "学生不存在");
            }

            mapper.writeValue(response.getWriter(), result);

        } catch (SQLException e) {
            response.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
            result.put("success", false);
            result.put("message", "数据库错误");
            mapper.writeValue(response.getWriter(), result);
        } catch (JsonProcessingException e) {
            response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
            result.put("success", false);
            result.put("message", "JSON格式错误");
            mapper.writeValue(response.getWriter(), result);
        } catch (Exception e) {
            response.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
            result.put("success", false);
            result.put("message", "系统错误");
            mapper.writeValue(response.getWriter(), result);
        }
    }
}