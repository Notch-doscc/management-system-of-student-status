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

@WebServlet("/student/add")
public class StudentAddServlet extends HttpServlet {
    private static final ObjectMapper mapper = new ObjectMapper();
    private final StudentDAO studentDao = new StudentDAO();

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        response.setContentType("application/json;charset=UTF-8");
        Map<String, Object> result = new HashMap<>();


        try {
            // 获取表单数据
            request.setCharacterEncoding("UTF-8");
            String ObjectJson = request.getReader().lines().collect(Collectors.joining());
            Student student = mapper.readValue(ObjectJson, Student.class);


            // 数据验证
            if(student.getStudent_id() == null || student.getStudent_id().isEmpty()) {
                result.put("success", false);
                result.put("message", "学号不能为空");
                response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
                mapper.writeValue(response.getWriter(), result);
                return;
            }


            // 调用DAO添加学生
            boolean isSuccess = studentDao.addStudent(student);

            if(isSuccess) {
                result.put("success", true);
                result.put("message", "添加成功");
            } else {
                result.put("success", false);
                result.put("message", "学号已存在");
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