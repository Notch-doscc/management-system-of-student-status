package management_system;

import management_system.dao.TeacherDAO;
import management_system.dao.TeacherDAOImpl;
import management_system.model.Teacher;

import javax.servlet.*;
import javax.servlet.http.*;
import javax.servlet.annotation.*;
import java.io.IOException;
import java.util.*;

@WebServlet("/teacher/list")
public class GetTeacherListServlet extends HttpServlet {
    private TeacherDAO teacherDAO = new TeacherDAOImpl();

    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        // 获取请求参数
        String teacherId = request.getParameter("teacherId");
        String name = request.getParameter("name");
        String courseName = request.getParameter("courseName");
        int page = Integer.parseInt(
                request.getParameter("page") == null ? "1" : request.getParameter("page"));
        int pageSize = Integer.parseInt(
                request.getParameter("pageSize") == null ? "10" : request.getParameter("pageSize"));

        // 构建查询参数
        Map<String, Object> params = new HashMap<>();
        if (teacherId != null && !teacherId.isEmpty()) params.put("teacherId", teacherId);
        if (name != null && !name.isEmpty()) params.put("name", name);
        if (courseName != null && !courseName.isEmpty()) params.put("courseName", courseName);

        // 获取分页数据
        List<Teacher> teachers = teacherDAO.getTeachersByPage(params, page, pageSize);
        int total = teacherDAO.getTeacherCount(params);

        // 构建JSON响应（保持手动拼接，仅修改关键字段名）
        response.setContentType("application/json;charset=UTF-8");
        StringBuilder json = new StringBuilder();
        json.append("{")
                .append("\"code\":0,")
                .append("\"msg\":\"success\",")  // Layui要求msg字段
                .append("\"count\":").append(total).append(",")  // 关键修改：Layui需要count字段
                .append("\"data\":[");

        for (int i = 0; i < teachers.size(); i++) {
            Teacher t = teachers.get(i);
            json.append("{")
                    .append("\"teacher_id\":\"").append(t.getTeacher_id()).append("\",")
                    .append("\"teacher_name\":\"").append(t.getTeacher_name()).append("\",")
                    .append("\"courses\":").append(t.getCourses_taught())
                    .append("}");
            if (i < teachers.size() - 1) json.append(",");
        }

        json.append("]}");  // 移除冗余分页参数

        response.getWriter().print(json.toString());
    }
}