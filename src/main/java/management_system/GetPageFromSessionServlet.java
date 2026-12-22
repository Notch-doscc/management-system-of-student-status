package management_system;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;

@WebServlet("/getPageFromSession")
public class GetPageFromSessionServlet extends HttpServlet {
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        // 直接获取Session值并转为JSON
        Object value = request.getSession(false).getAttribute("savedParam");
        response.setContentType("application/json;charset=UTF-8");
        response.getWriter().print("{\"data\":\"" + (value != null ? value : "") + "\"}");
    }
}