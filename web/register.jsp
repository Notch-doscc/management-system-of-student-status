<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="utf-8">
    <title>用户注册</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/static/layui/css/layui.css">
    <style>
        /* 保持与login.jsp相同的样式 */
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
            text-align: right;
        }

        .form-footer a {
            color: #1E9FFF;
        }

        .code-input {
            width: 60%;
            display: inline-block;
        }

        .code-btn {
            width: 35%;
            float: right;
            text-align: center;
            padding: 0 5px;
            box-sizing: border-box;
        }
    </style>
</head>
<body>
<div class="main-container">
    <div class="auth-card">
        <div class="auth-form">
            <h2 class="form-title">用户注册</h2>
            <form class="layui-form">
                <div class="layui-form-item">
                    <i class="layui-icon layui-icon-username"></i>
                    <input type="text" name="username" required lay-verify="required" placeholder="用户名"
                           autocomplete="off" class="layui-input">
                </div>
                <div class="layui-form-item">
                    <i class="layui-icon layui-icon-password"></i>
                    <input type="password" name="password" required lay-verify="required" placeholder="密码"
                           autocomplete="off" class="layui-input">
                </div>
                <div class="layui-form-item">
                    <i class="layui-icon layui-icon-password"></i>
                    <input type="password" name="repassword" required lay-verify="required|confirmPass"
                           placeholder="确认密码" autocomplete="off" class="layui-input">
                </div>
                <div class="layui-form-item">
                    <i class="layui-icon layui-icon-email"></i>
                    <input type="text" name="email" required lay-verify="required|email" placeholder="邮箱"
                           autocomplete="off" class="layui-input">
                </div>
                <div class="layui-form-item">
                    <input type="text" name="code" required lay-verify="required" placeholder="验证码"
                           autocomplete="off" class="layui-input code-input">
                    <button type="button" class="layui-btn code-btn" id="getRegCode">获取验证码</button>
                </div>
                <div class="layui-form-item">
                    <button class="layui-btn layui-btn-fluid" lay-submit lay-filter="register">注册</button>
                </div>
                <div class="form-footer">
                    <a href="login.jsp">已有账号? 立即登录</a>
                </div>
            </form>
        </div>
    </div>
</div>

<script src="${pageContext.request.contextPath}/static/layui/layui.js"></script>
<script>
    layui.use(['form'], function () {
        var form = layui.form;
        var $ = layui.jquery;

        form.verify({
            confirmPass: function (value) {
                var pass = $('input[name=password]').val();
                if (value !== pass) {
                    return '两次密码输入不一致';
                }
            },
            email: function (value) {
                var reg = /^([a-zA-Z0-9_\.\-])+\@(([a-zA-Z0-9\-])+\.)+([a-zA-Z0-9]{2,4})+$/;
                if (!reg.test(value)) {
                    return '邮箱格式不正确';
                }
            }
        });


        // 验证码发送按钮点击事件
        $('#getRegCode').click(function () {
            var email = $('input[name=email]').val();
            var emailReg = /^([a-zA-Z0-9_\.\-])+\@(([a-zA-Z0-9\-])+\.)+([a-zA-Z0-9]{2,4})+$/;

            if (!email || !emailReg.test(email)) {
                layer.msg('请输入有效的邮箱地址', {icon: 2});
                return false;
            }

            // 禁用按钮并开始倒计时
            var $btn = $(this);
            $btn.addClass('layui-btn-disabled').prop('disabled', true); // 关键修改：添加disabled属性
            var countdown = 60;
            var timer = setInterval(function () {
                $btn.text(countdown + '秒后重试');
                if (countdown-- <= 0) {
                    clearInterval(timer);
                    $btn.text('获取验证码').removeClass('layui-btn-disabled').prop('disabled', false); ;
                }
            }, 1000);

            // 发送AJAX请求
            $.ajax({
                url: 'EmailServlet',
                type: 'POST',
                data: {email: email},
                dataType: 'json',
                success: function (res) {
                    if (res.code === 0 || res.status === 'success') {
                        layer.msg('验证码已发送至您的邮箱', {icon: 1});
                    } else {
                        layer.msg(res.message || '验证码发送失败', {icon: 2});
                        clearInterval(timer);
                        $btn.text('获取验证码').removeClass('layui-btn-disabled').prop('disabled', false); ;
                    }
                },
                error: function () {
                    layer.msg('请求失败，请重试', {icon: 2});
                    clearInterval(timer);
                    $btn.text('获取验证码').removeClass('layui-btn-disabled').prop('disabled', false); ;
                }
            });
        });


        form.on('submit(register)', function (data) {
            // 注册逻辑

            $.ajax({
                url: 'RegisterServlet',
                type: 'POST',
                data: data.field,
                dataType: 'json',
                success: function (res) {
                    console.log(res.code)
                    console.log(res.status)
                    if (res.code === 0 || res.status === 'success') {
                        layer.msg('注册成功', {icon: 1});

                        setTimeout(function () {
                            window.location.href = 'admin/home.jsp';  // 跳转到主页
                        }, 1500);
                    } else {
                        layer.msg(res.message || '注册失败', {icon: 2});  // 显示错误信息[3](@ref)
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