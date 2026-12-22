package management_system;

import javax.mail.*;
import javax.mail.internet.*;
import javax.servlet.*;
import javax.servlet.http.*;
import javax.servlet.annotation.*;
import java.io.*;
import java.util.Properties;
import java.util.Random;

@WebServlet(name = "EmailServlet", urlPatterns = "/EmailServlet")
public class EmailServlet extends HttpServlet {

    public static String message = "";

    public interface EmailService {
        boolean sendEmail(String toEmail, String subject, String content) throws MessagingException;
    }

    public static class EmailServiceImpl implements EmailService {
        private final String emailHost = "smtp.qq.com";
        private final String transportType = "smtp";
        private final String fromEmail = "715609182@qq.com";//邮箱
        private final String authCode = "";//邮箱授权码
        private final String fromName = "学籍管理系统 管理员";

        @Override
        public boolean sendEmail(String toEmail, String subject, String content) throws MessagingException {
            // 配置邮件服务器

            Properties props = new Properties();
            props.put("mail.transport.protocol", transportType);
            props.put("mail.smtp.host", emailHost);
            props.put("mail.smtp.port", "465");
            props.put("mail.smtp.auth", "true");
            props.put("mail.smtp.socketFactory.class", "javax.net.ssl.SSLSocketFactory");
            props.put("mail.smtp.socketFactory.fallback", "false");
            props.put("mail.smtp.ssl.enable", "true");

            try {
                // 创建会话
                Session session = Session.getInstance(props);

                // 创建邮件
                MimeMessage mimeMessage = new MimeMessage(session);
                String encodedFrom = MimeUtility.encodeWord(fromName) + " <" + fromEmail + ">";
                mimeMessage.setFrom(new InternetAddress(encodedFrom));
                mimeMessage.setRecipient(Message.RecipientType.TO, new InternetAddress(toEmail));
                mimeMessage.setSubject(subject);
                mimeMessage.setContent(content, "text/html;charset=UTF-8");

                // 发送邮件
                Transport transport = session.getTransport();
                transport.connect(emailHost, fromEmail, authCode);
                transport.sendMessage(mimeMessage, mimeMessage.getAllRecipients());
                transport.close();

                return true;
            } catch (Exception e) {
                message = "邮件发送失败: " + e.getMessage();
                return false;
            }
        }
    }

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {


        // 获取请求参数
        String toEmail = request.getParameter("email");
        String subject = "验证码";
        String verificationCode = generateVerificationCode();
        //String content = "<body>学籍管理系统 管理员：<br>您的验证码是：" + verificationCode+"<br>该验证码1分钟有效</body>";
        String content = "<div style=\"max-width:600px; margin:0 auto;\">\n" +
                "    <main style=\"padding:20px;\">\n" +
                "        <h2 style=\"color:#333; font-size:20px;\">您的验证码</h2>\n" +
                "        <p style=\"line-height:1.6;\">尊敬的用户，您正在执行邮箱验证操作，验证码如下：</p>\n" +
                "        \n" +
                "        <div class=\"verification-code\" style=\"font-size:36px;\">\n" +
                "            <span id=\"verificationCode\">"+verificationCode+"</span>\n" +
                "        </div>\n" +
                "        \n" +
                "        <p style=\"color:#888; font-size:12px;\">(该验证码1分钟内有效，请勿泄露给他人)</p>\n" +
                "    </main>\n" +
                "</div>";

        boolean isSuccess = false;


        try {
            isSuccess = new EmailServiceImpl().sendEmail(toEmail, subject, content);
        } catch (MessagingException e) {
            response.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
            sendJson(response, "{\"success\":false,\"message\":\"邮件服务配置错误\"}");
            return;
        }

        response.setContentType("application/json;charset=UTF-8");
        if (isSuccess) {
            HttpSession session = request.getSession();

            Long expirationTime = (Long) session.getAttribute("codeExpiration");
            if (expirationTime != null && System.currentTimeMillis() < expirationTime) {
                long remainingSeconds = (expirationTime - System.currentTimeMillis()) / 1000;
                sendJson(response, String.format("{\"success\":false,\"message\":\"请等待%d秒后再获取新验证码\"}", remainingSeconds));
                return;
            }
            else {
                session.setAttribute("emailVerificationCode", verificationCode);
                // 设置验证码有效期（可选）
                session.setAttribute("codeExpiration", System.currentTimeMillis() + 1 * 60 * 1000);//1分钟
                sendJson(response, "{\"success\":true,\"code\":0}");
            }
        } else {
            sendJson(response, "{\"success\":false,\"message\":\"" + message + "\"}");
        }
    }

    private void sendJson(HttpServletResponse response, String json) throws IOException {
        try (PrintWriter out = response.getWriter()) {
            out.print(json);
        }
    }

    private String generateVerificationCode() {
        Random random = new Random();
        // 生成100000-999999范围的随机数
        int code = 100000 + random.nextInt(900000);
        return String.valueOf(code);
    }
}