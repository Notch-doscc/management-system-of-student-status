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
import java.util.Map;
import java.util.stream.Collectors;

@WebServlet("/student/update")
public class StudentUpdateServlet extends HttpServlet {
    private static final ObjectMapper mapper = new ObjectMapper();
    private final StudentDAO studentDao = new StudentDAO();

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws IOException {

        System.out.println("1234");
        response.setContentType("application/json;charset=UTF-8");
        Map<String, Object> result = new HashMap<>();

        try {
            // 获取JSON格式的请求体
            request.setCharacterEncoding("UTF-8");
            String jsonData = request.getReader().lines().collect(Collectors.joining());
            Student student = mapper.readValue(jsonData, Student.class);

            // 数据验证
            if (student.getStudent_id() == null || student.getStudent_id().isEmpty()) {
                result.put("success", false);
                result.put("message", "学号不能为空");
                response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
                mapper.writeValue(response.getWriter(), result);
                return;
            }

            // 检查学生是否存在
            if (!studentDao.studentExists(student.getStudent_id())) {
                result.put("success", false);
                result.put("message", "学号不存在");
                response.setStatus(HttpServletResponse.SC_NOT_FOUND);
                mapper.writeValue(response.getWriter(), result);
                return;
            }

            // 调用DAO更新学生信息
            boolean isSuccess = studentDao.updateStudent(student);

            if (isSuccess) {
                result.put("success", true);
                result.put("message", "更新成功");
            } else {
                result.put("success", false);
                result.put("message", "更新失败");
            }

            mapper.writeValue(response.getWriter(), result);

        } catch (SQLException e) {
            response.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
            result.put("success", false);
            result.put("message", "数据库错误");
            mapper.writeValue(response.getWriter(), result);
        } catch (Exception e) {
            response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
            result.put("success", false);
            result.put("message", "参数格式错误");
            mapper.writeValue(response.getWriter(), result);
        }
    }
}