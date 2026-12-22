<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%
    //检查session中的登录状态
    String username = (String) session.getAttribute("username");
    String role = (String) session.getAttribute("role");
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="utf-8">
    <title>学籍管理系统</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/static/layui/css/layui.css">
    <style>
        .main-container {
            height: 100vh;
            display: flex;
            flex-direction: column;
        }

        /* 修改左侧导航栏整体样式 */
        .layui-side {
            width: 220px;
            position: fixed;
            top: 60px;
            bottom: 0;
            left: 0;
            z-index: 999;
            overflow-y: auto;
            background-color: #393D49;
            padding: 0 !important; /* 移除内边距 */
        }

        /* 修改导航菜单项样式 */
        .layui-nav-tree {
            width: 100% !important;
        }

        .layui-nav-tree .layui-nav-item {
            width: 100% !important;
            margin: 0 !important;
        }

        /* 重点修改：用户管理按钮样式 */
        .layui-nav-tree .layui-nav-item a,
        .layui-nav-tree .layui-nav-itemed > a,
        .layui-nav-tree .layui-this > a {
            width: 100% !important;
            padding-left: 30px !important;
            margin-right: 0 !important;
            border-radius: 0 !important;
            box-sizing: border-box !important;
            display: flex;
            height: 50px;
        }

        /* 青绿色选中状态 */
        .layui-nav-tree .layui-this > a {
            background-color: #009688 !important;
            color: #fff !important;
        }

        /* 修复下拉菜单文字居中问题 */
        .layui-nav-child {
            padding: 0 !important; /* 清除默认内边距 */
        }

        .layui-nav-child dd {
            line-height: 40px !important;
        }

        .layui-nav-child a {
            display: flex !important;
            align-items: center !important;
            height: 40px !important;
            padding: 0 15px !important;
        }

        .layui-body {
            margin-left:20px;
            height: calc(100vh - 60px);
            overflow-y: auto;
        }

        .layui-layout-admin .layui-side {
            width: 220px;
        }

        .content-area {
            display: none;
            height: 100%;
        }

        .content-active {
            display: block;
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
                    <dd><a href="javascript:showPersonalInfo();">个人信息</a></dd>
                    <dd><a href="javascript:logout();">退出登录</a></dd>
                </dl>
                <% }else{ %>
                <dl class="layui-nav-child" id="user-menu">
                    <dd><a href="../login.jsp">登录</a></dd>
                </dl>
                <% } %>
            </li>
        </ul>
    </div>

    <!-- 左侧菜单栏 -->
    <div class="layui-side">
        <div class="layui-side-scroll">
            <ul class="layui-nav layui-nav-tree" lay-filter="side-menu">
                <li class="layui-nav-item layui-nav-itemed">
                    <a href="javascript:;">学籍管理</a>
                    <dl class="layui-nav-child">
                        <dd id="nav-student"><a href="javascript:loadContent('student.jsp','学生信息管理');">学生信息管理</a></dd>
                        <dd id="nav-teacher"><a href="javascript:loadContent('teacher.jsp','教师信息管理');">教师信息管理</a></dd>
                        <dd id="nav-course"><a href="javascript:loadContent('course.jsp','课程信息管理');">课程信息管理</a></dd>
                    </dl>
                </li>
                <li class="layui-nav-item layui-nav-itemed">
                    <a href="javascript:;">用户管理</a>
                    <dl class="layui-nav-child">
                        <dd id="nav-info"><a href="javascript:loadContent('info.jsp','个人信息');">个人信息</a></dd>
                        <dd id="nav-admin"><a href="javascript:loadContent('admin.jsp','用户管理');">用户管理</a></dd>
                    </dl>
                </li>
            </ul>
        </div>
    </div>

    <!-- 主体内容区域 -->
    <div class="layui-body">
        <div id="welcome-content" class="content-area"></div>
        <div id="student-content" class="content-area"></div>
        <div id="teacher-content" class="content-area"></div>
        <div id="course-content" class="content-area"></div>
        <div id="info-content" class="content-area"></div>
        <div id="admin-content" class="content-area"></div>
    </div>
</div>

<script src="${pageContext.request.contextPath}/static/layui/layui.js"></script>
<script>

    layui.use(['jquery', 'layer'], function(){
        var $ = layui.$; // 关键：通过layui获取$对象
        var layer = layui.layer;

        // 显示加载动画
        var loadIndex = layer.load(1, {shade: [0.5,'#000']});

        // 先获取Session中的页码数据
        $.ajax({
            url: '../getPageFromSession',  // 后端接口地址
            type: 'GET',
            dataType: 'json',
            success: function(res) {
                if (!res.data ||
                    (Array.isArray(res.data) && res.data.length === 0) ||
                    (typeof res.data === 'object' && Object.keys(res.data).length === 0)) {
                    window.loadContent('info.jsp', '个人信息');
                    $('.layui-nav dd').removeClass('layui-this');
                    $('#nav-info').addClass('layui-this');
                } else {
                    var result = res.data.split('-')[0];
                    var tit = res.data.split('-')[1];
                    $('.content-area').removeClass('content-active');
                    $('.layui-nav dd').removeClass('layui-this');
                    window.loadContent(result, tit);
                    var selectorBase = result.replace('.jsp',''); // 移除.jsp后缀
                    var dynamicSelector = '#' + selectorBase + '-content';
                    var Selector = '#nav-' + selectorBase;
                    $(dynamicSelector).addClass('content-active')
                    $(Selector).addClass('layui-this')
                    console.log(Selector)
                }
            },
            error: function() {
                window.loadContent('info.jsp', '个人信息');
                $('.layui-nav dd').removeClass('layui-this');
                $('#nav-info').addClass('layui-this');
            }
        });

    });

    layui.use(['element', 'jquery'], function () {
        var element = layui.element;
        var $ = layui.jquery;

        // 初始化用户状态
        updateLoginStatus();

        // 加载内容函数
        window.loadContent = function (url, title) {
            // 隐藏所有内容区域
            $('.content-area').removeClass('content-active');

            // 更新页面标题
            if(title != ""){
            document.title = title + " - 学籍管理系统";
            }
            var tmp = url.replace(".jsp", "");
            tmp += "-content";
            tmp = "#"+tmp;
            // 根据URL确定要显示的内容区域ID
            var content = tmp;
            console.log(content);
            console.log(url);
            if ($(content).length) {
                // 显示加载状态
                var loadIndex = layer.load(2, {shade: [0.5, '#000']});

                // 加载内容
                $(content).load(url, function(response, status, xhr) {
                    layer.close(loadIndex);
                    if (status == "error") {
                        layer.msg('加载失败: ' + xhr.statusText, {icon: 2});
                    } else {
                        $(content).addClass('content-active');
                        // 新增参数传递逻辑（使用原生AJAX）
                        var paramToSend = url+'-'+title; // 要传递的参数值
                        var xhr = new XMLHttpRequest();
                        xhr.open('POST', '../PageServlet', true);
                        xhr.setRequestHeader('Content-Type', 'application/x-www-form-urlencoded;charset=UTF-8');
                        xhr.send('param=' + encodeURIComponent(paramToSend));
                    }
                });
            } else {
                // 更新页面标题
                $('#info-content').addClass('content-active');
            }

        };

        // 更新登录状态


        function isInAdminFolder() {
            return window.location.pathname.includes('/admin/');
        }
        function isInTeacherFolder() {
            return window.location.pathname.includes('/teacher/');
        }
        function isInStudentFolder() {
            return window.location.pathname.includes('/student/');
        }

        function updateLoginStatus() {
            $.ajax({
                url: '../CheckLoginStatus',
                type: 'GET',
                success: function (res) {
                    if (res.username) {
                        $('#username').text(res.username);
                        $('#user-menu').hide();
                        if (res.user_group === 'admin' &&!isInAdminFolder()) {
                            window.location.href = '../admin/home.jsp';  // 管理员跳转[1,3](@ref)
                        } else if (res.user_group === 'teacher'&&!isInTeacherFolder()) {
                            window.location.href = '../teacher/home.jsp';  // 学生跳转[1,3](@ref)
                        }else if (res.user_group === 'student'&&!isInStudentFolder()) {
                            window.location.href = '../student/home.jsp';  // 学生跳转[1,3](@ref)
                        }else if(res.user_group === null){
                            window.location.href = '../index.jsp';  // 学生跳转[1,3](@ref)
                        }
                    } else {
                        $('#username').text('未登录');
                        $('#user-menu').hide();
                    }
                }
            });
        }

        // 显示个人信息
        window.showPersonalInfo = function () {
            loadContent('info.jsp', '个人信息');
            // 移除其他项的选中状态
            $('.layui-nav dd').removeClass('layui-this');
            $('#nav-info').addClass('layui-this');
            // 给目标dd添加选中状态（假设目标dd有id="personalDD"）
            $('#info-content').load("info.jsp", function(response, status) {
                if(status === "error")
                    console.error("加载失败");
                else{
                    $('#info-content').addClass('content-active');
                }
            });
        };

        // 退出登录
        window.logout = function () {
            $.ajax({
                url: '${pageContext.request.contextPath}/LogoutServlet',
                type: 'POST',
                success: function () {
                    location.reload();
                },
                error: function () {
                    layer.msg('请求失败', {icon: 2});
                }
            });
        };
    });
</script>
</body>
</html>