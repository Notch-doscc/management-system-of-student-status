<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%
    //检查session中的登录状态
    String username = (String) session.getAttribute("username");
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="utf-8">
    <title>学籍管理系统</title>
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
            display: flex;
        }

        .role-card {
            background: rgba(255, 255, 255, 0.8);
            border-radius: 10px;
            padding: 20px;
            margin-top: 15%;
            box-shadow: 0 3px 10px rgba(0, 0, 0, 0.2);
        }


    </style>
</head>
<body class="layui-layout-body">
<div class="main-container layui-layout layui-layout-admin">
    <!-- 顶部导航栏 -->
    <div class="layui-header">
        <div class="layui-logo" style="font-size: 20px;margin-left:20px;display: flex;align-items: center;color: #fff">
            学籍管理系统
        </div>
        <ul class="layui-nav layui-layout-right">
            <li class="layui-nav-item">
                <a href="javascript:;"><i class="layui-icon layui-icon-user"></i>
                    <span id="username"><%= username != null ? username : "未登录" %></span>
                </a>
                <% if (username != null) { %>
                <dl class="layui-nav-child" id="user-menu">
                    <dd><a href="javascript:logout();">退出登录</a></dd>
                </dl>
                <% }else{ %>
                <dl class="layui-nav-child" id="user-menu">
                    <dd><a href="login.jsp">登录</a></dd>
                </dl>
                <% } %>
            </li>
        </ul>
    </div>



    <div class="layui-container">
        <div class="layui-row">
            <div class="layui-col-md-offset-3 layui-col-md-6">
                <div class="role-card">
                    <h2 style="text-align: center;margin-bottom: 30px;">请选择您的身份</h2>
                    <div class="layui-row">
                        <!-- 管理员入口 -->
                        <div class="layui-col-md4">
                            <button class="layui-btn layui-btn-danger layui-btn-fluid"
                                    onclick="location.href='login.jsp'">
                                <i class="layui-icon layui-icon-user"></i> 管理员
                            </button>
                            <div style="margin-top: 10px;text-align: center;">
                            </div>
                        </div>

                        <!-- 教师入口 -->
                        <div class="layui-col-md4">
                            <button class="layui-btn layui-btn-warm layui-btn-fluid"
                                    onclick="location.href='login.jsp'">
                                <i class="layui-icon layui-icon-form"></i> 教师
                            </button>
                            <div style="margin-top: 10px;text-align: center;">
                            </div>
                        </div>

                        <!-- 学生入口 -->
                        <div class="layui-col-md4">
                            <button class="layui-btn layui-btn-normal layui-btn-fluid"
                                    onclick="location.href='login.jsp'">
                                <i class="layui-icon layui-icon-face-smile"></i> 学生
                            </button>
                            <div style="margin-top: 10px;text-align: center;">
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>



</div>

<script src="${pageContext.request.contextPath}/static/layui/layui.js"></script>
<script>


    layui.use(['element', 'jquery'], function () {
        var element = layui.element;
        var $ = layui.jquery;

        // 初始化导航菜单
        element.init();
    });


</script>
</body>
</html>