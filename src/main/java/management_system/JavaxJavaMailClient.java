package management_system;

import org.junit.Test;

import javax.mail.*;
import javax.mail.internet.InternetAddress;
import javax.mail.internet.MimeMessage;
import javax.mail.internet.MimeUtility;
import java.util.Properties;

public class JavaxJavaMailClient {
    public String emailHost = "smtp.qq.com";       // 发送邮件的主机
    public String transportType = "smtp";          // 邮件发送的协议
    public String fromEmail = "715609182@qq.com";  // 发件人邮箱
    public String authCode = "cprhncdzhnkpbccc";   // 发件人邮箱授权码，替换成你自己的
    public String toEmail = "2263468751@qq.com";   // 收件人邮箱
    public String subject = "验证码";         // 主题信息

    @Test
    public void ClientTestA() throws AuthenticationFailedException, MessagingException {
        // 初始化默认参数
        Properties props = new Properties();
        props.setProperty("mail.transport.protocol", transportType); // SMTP协议
        props.setProperty("mail.smtp.host", emailHost);             // SMTP服务器
        props.setProperty("mail.smtp.port", "465");                 // 使用SSL端口465
        props.setProperty("mail.smtp.auth", "true");                // 需要认证
        props.setProperty("mail.smtp.socketFactory.class", "javax.net.ssl.SSLSocketFactory"); // 使用SSL加密
        props.setProperty("mail.smtp.socketFactory.fallback", "false");
        props.setProperty("mail.smtp.ssl.enable", "true");          // 启用SSL

        // 获取Session对象
        Session session = Session.getDefaultInstance(props, null);
        //session.setDebug(true); // 开启调试模式，查看详细日志

        try {
            // 创建MimeMessage对象
            MimeMessage message = new MimeMessage(session);

            // 设置发件人
            String formName = MimeUtility.encodeWord("学籍信息管理系统 管理员") + " <" + fromEmail + ">";
            InternetAddress from = new InternetAddress(formName);
            message.setFrom(from);

            // 设置收件人
            InternetAddress to = new InternetAddress(toEmail);
            message.setRecipient(Message.RecipientType.TO, to);

            // 设置邮件主题
            message.setSubject(subject);

            // 设置邮件内容（HTML格式）
            message.setContent("学籍信息管理系统 管理员：\n您的验证码是：0100", "text/html;charset=UTF-8");

            // 获取Transport对象
            Transport transport = session.getTransport("smtp");
            // 连接SMTP服务器并认证，注意：用户名为完整邮箱地址
            transport.connect(emailHost, fromEmail, authCode);
            // 发送邮件
            transport.sendMessage(message, message.getAllRecipients());
            System.out.println("邮件发送成功！");
        } catch (Exception e) {
            e.printStackTrace();
        }
    }
}