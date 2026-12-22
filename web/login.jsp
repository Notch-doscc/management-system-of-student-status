<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%
    //检查session中的登录状态
    String username = (String)session.getAttribute("username");
    if(username != null && !username.isEmpty()) {
        String contextPath = request.getContextPath();
        String redirectURL = contextPath + "/student/home.jsp";
        response.sendRedirect(redirectURL);
        return;
    }
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="utf-8">
    <title>用户登录</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/static/layui/css/layui.css">
    <style>
        body {
            background:
                    url('${pageContext.request.contextPath}/static/images/bg.jpg')
                    no-repeat
                    center center/cover fixed;
            z-index: -1; /* 确保背景在内容层下方 */
        }
        .main-container {
            background-size: cover;
            background-blend-mode: overlay;
            height: 100vh;
        }

        .auth-card {
            width: 400px;
            margin: 0 auto;
            padding-top: 100px;
        }

        .auth-form {
            background: rgba(255, 255, 255, 0.8);
            border-radius: 5px;
            box-shadow: 0 3px 10px rgba(0, 0, 0, 0.2);
            padding: 30px;
        }

        .form-title {
            text-align: center;
            margin-bottom: 30px;
            font-size: 22px;
            color: #333;
        }

        .form-footer {
            margin-top: 20px;
            display: flex;
            justify-content: space-between;
        }

        .form-footer a {
            color: #1E9FFF;
        }
    </style>
</head>
<body>
<div class="main-container">
    <div class="auth-card">
        <div class="auth-form">
            <h2 class="form-title">用户登录</h2>
            <form class="layui-form">
                <div class="layui-form-item">
                    <i class="layui-icon layui-icon-username"></i>
                    <input type="text" name="username" required lay-verify="required" placeholder="用户名/邮箱"
                           autocomplete="off" class="layui-input">
                </div>
                <div class="layui-form-item">
                    <i class="layui-icon layui-icon-password"></i>
                    <input type="password" name="password" required lay-verify="required" placeholder="密码"
                           autocomplete="off" class="layui-input">
                </div>
                <div class="layui-form-item">
                    <button class="layui-btn layui-btn-fluid" lay-submit lay-filter="login">登录</button>
                </div>
                <div class="form-footer">
                    <a href="register.jsp">注册账号</a>
                    <a href="forgot.jsp">忘记密码?</a>
                </div>
            </form>
        </div>
    </div>
</div>

<script src="${pageContext.request.contextPath}/static/layui/layui.js"></script>
<script>
    layui.use(['form', 'jquery', 'layer'], function () {
        var form = layui.form;
        var $ = layui.jquery;
        var layer = layui.layer;




        form.on('submit(login)', function (data) {
            // AJAX请求配置[2,3,8](@ref)

            $.ajax({
                url: 'LoginServlet',
                type: 'POST',
                data: data.field,
                dataType: 'json',
                success: function (res) {
                    console.log(res.code)
                    console.log(res.status)
                    if (res.code === 0 || res.status === 'success') {
                        layer.msg('登录成功', {icon: 1});

                        setTimeout(function () {
                            window.location.href = 'admin/home.jsp';  // 跳转到主页
                        }, 1500);
                    } else {
                        layer.msg(res.message || '登录失败', {icon: 2});  // 显示错误信息[3](@ref)
                    }
                },
                error: function (xhr, status, error) {
                    layer.msg('请求失败', {icon: 2});
                }
            });
            return false;
        });
    });
</script>
</body>
</html>