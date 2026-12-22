package management_system;

import javax.servlet.*;
import javax.servlet.http.*;
import javax.servlet.annotation.*;
import java.io.*;

@WebServlet(name = "LogoutServlet", urlPatterns = "/LogoutServlet")
public class LogoutServlet extends HttpServlet {

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        response.setContentType("application/json;charset=UTF-8");

        try {

            // 获取当前session（不创建新session）
            HttpSession session = request.getSession(false);

            if (session != null) {
                // 销毁session
                session.invalidate();
                sendJson(response, "{\"success\":true,\"message\":\"注销成功\"}");
            } else {
                sendJson(response, "{\"success\":false,\"message\":\"用户未登录\"}");
            }
        } catch (Exception e) {
            e.printStackTrace();
            response.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
            sendJson(response, "{\"success\":false,\"message\":\"注销异常: " + e.getMessage() + "\"}");
        }
    }

    // 复用相同的JSON输出方法
    private void sendJson(HttpServletResponse response, String json) throws IOException {
        try (PrintWriter out = response.getWriter()) {
            out.print(json);
        }
    }
}