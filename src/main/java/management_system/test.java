package management_system;

import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.io.PrintWriter;

@WebServlet("/test")
public class test extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws IOException {

        // 1. 设置响应头
        response.setContentType("application/json;charset=UTF-8");
        response.setCharacterEncoding("UTF-8");

        // 2. 手动构建JSON字符串
        String json = "["
                + "{\"teacher_name\":\"王伟\",\"teacher_id\":\"T001\"},"
                + "{\"teacher_name\":\"李华\",\"teacher_id\":\"T002\"},"
                + "{\"teacher_name\":\"王建国\",\"teacher_id\":\"T003\"},"
                + "{\"teacher_name\":\"陈晓雯\",\"teacher_id\":\"T004\"},"
                + "{\"teacher_name\":\"刘芳\",\"teacher_id\":\"T005\"},"
                + "{\"teacher_name\":\"赵志强\",\"teacher_id\":\"T006\"},"
                + "{\"teacher_name\":\"周婷婷\",\"teacher_id\":\"T007\"},"
                + "{\"teacher_name\":\"吴伟\",\"teacher_id\":\"T008\"},"
                + "{\"teacher_name\":\"郑秀英\",\"teacher_id\":\"T009\"},"
                + "{\"teacher_name\":\"孙宇航\",\"teacher_id\":\"T010\"}"
                + "]";

        // 3. 输出JSON
        PrintWriter out = response.getWriter();
        out.print(json);
        out.flush();
    }
}