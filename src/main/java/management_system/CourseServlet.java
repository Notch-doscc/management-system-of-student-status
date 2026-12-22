package management_system;

import management_system.dao.CourseDAO;
import management_system.dao.CourseDAOImpl;
import management_system.model.Course;

import javax.servlet.*;
import javax.servlet.http.*;
import javax.servlet.annotation.*;
import java.io.IOException;
import java.util.List;

@WebServlet("/course/list")
public class CourseServlet extends HttpServlet {
    private CourseDAO courseDAO = new CourseDAOImpl();

    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        // 获取搜索参数
        String courseName = request.getParameter("courseName");
        String teacherName = request.getParameter("teacherName");
        String courseTime = request.getParameter("courseTime");
        String location = request.getParameter("location");

        // 获取分页参数
        int page = Integer.parseInt(
                request.getParameter("page") == null ? "1" : request.getParameter("page"));
        int pageSize = Integer.parseInt(
                request.getParameter("pageSize") == null ? "10" : request.getParameter("pageSize"));
        int offset = (page - 1) * pageSize;

        try {
            // 获取分页数据和总数
            List<Course> courses = courseDAO.searchCoursesByConditions(
                    courseName, teacherName, courseTime, location, offset, pageSize);
            int total = courseDAO.countCoursesByConditions(
                    courseName, teacherName, courseTime, location);

            // 构建JSON响应
            response.setContentType("application/json;charset=UTF-8");
            StringBuilder json = new StringBuilder();
            json.append("{")
                    .append("\"code\":0,")
                    .append("\"msg\":\"success\",")
                    .append("\"count\":").append(total).append(",")
                    .append("\"data\":[");

            for (int i = 0; i < courses.size(); i++) {
                Course c = courses.get(i);
                json.append("{")
                        .append("\"courseName\":\"").append(c.getCourseName()).append("\",")
                        .append("\"teacherName\":\"").append(c.getTeacherName()).append("\",")
                        .append("\"courseTime\":\"").append(c.getCourseTime()).append("\",")
                        .append("\"location\":\"").append(c.getLocation()).append("\"")
                        .append("}");
                if (i < courses.size() - 1) json.append(",");
            }

            json.append("]}");
            response.getWriter().print(json.toString());

        } catch (Exception e) {
            response.sendError(HttpServletResponse.SC_INTERNAL_SERVER_ERROR,
                    "数据库访问错误: " + e.getMessage());
        }
    }
}