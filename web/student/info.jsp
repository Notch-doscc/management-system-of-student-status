<%@ page contentType="text/html;charset=UTF-8" %>
<div class="profile-card-container">
    <style>
        /* 样式隔离 */
        .profile-card-container {
            padding: 30px;
            max-width: 500px;
            margin: 0px auto;
            font-family: "Helvetica Neue", Helvetica, Arial, sans-serif;
        }

        .profile-card {
            background: #fff;
            border-radius: 8px;
            box-shadow: 0 5px 15px rgba(0,0,0,0.1);
            padding: 30px;
            position: relative;
            overflow: hidden;
        }

        .welcome-title {
            font-size: 24px;
            color: #333;
            margin-bottom: 20px;
            padding-bottom: 15px;
            border-bottom: 1px solid #f0f0f0;
        }

        .welcome-title strong {
            color: #1E9FFF;
        }

        .info-item {
            margin-bottom: 15px;
            display: flex;
            align-items: center;
        }

        .info-label {
            width: 80px;
            color: #666;
            font-weight: bold;
        }

        .info-value {
            flex: 1;
            color: #666;
        }

        .role-tag {
            display: inline-block;
            padding: 3px 10px;
            border-radius: 4px;
            font-size: 12px;
            margin-left: 10px;
        }

        .role-admin {
            background: #FF5722;
            color: white;
        }

        .role-teacher {
            background: #FFB800;
            color: white;
        }

        .role-student {
            background: #1E9FFF;
            color: white;
        }

        .action-btns {
            margin-top: 30px;
            display: flex;
            justify-content: space-between;
        }

        .layui-btn-radius {
            border-radius: 20px;
        }

        .card-decoration {
            position: absolute;
            width: 150px;
            height: 150px;
            background: rgba(30, 159, 255, 0.1);
            border-radius: 50%;
            right: -50px;
            top: -50px;
            z-index: 0;
        }

        .card-content {
            position: relative;
            z-index: 1;
        }
    </style>

    <div class="profile-card">
        <div class="card-decoration"></div>
        <div class="card-content">
            <div class="welcome-title">欢迎您，<strong>${sessionScope.username}</strong></div>

            <div class="info-item">
                <div class="info-label">身份</div>
                <div class="info-value">

                    <span class="role-tag">

                    </span>
                </div>
            </div>

            <div class="info-item">
                <div class="info-label">邮箱</div>
                <div class="info-value"></div>
            </div>

            <div class="action-btns">
                <button class="layui-btn layui-btn-normal layui-btn-radius" id="bind-email">
                    <i class="layui-icon">&#xe642;</i> 修改邮箱
                </button>
                <button class="layui-btn layui-btn-primary layui-btn-radius" id="change-pwd">
                    <i class="layui-icon">&#xe673;</i> 修改密码
                </button>
                <button class="layui-btn layui-btn-danger layui-btn-radius" id="logout">
                    <i class="layui-icon layui-icon-auz"></i> 退出登录
                </button>
            </div>
        </div>
    </div>

    <script>
        layui.use(['layer', 'jquery'], function(){
            var layer = layui.layer;
            var $ = layui.jquery;

            // 页面加载完成后执行
            $(document).ready(function() {
                getUserInfo();
            });

            // 获取用户信息函数
            function getUserInfo() {
                $.ajax({
                    url: '../GetInfoServlet', // 后端接口地址
                    type: 'GET',
                    dataType: 'json',
                    success: function(data) {
                        if(data.success) {
                            // 更新用户名
                            $('.welcome-title strong').text(data.username);

                            // 更新用户组和权限标签
                            var roleText = '';
                            var roleClass = '';
                            switch(data.user_group) {
                                case 'admin':
                                    roleText = '管理员';
                                    roleClass = 'role-admin';
                                    break;
                                case 'teacher':
                                    roleText = '老师';
                                    roleClass = 'role-teacher';
                                    break;
                                case 'student':
                                    roleText = '学生';
                                    roleClass = 'role-student';
                                    break;
                            }

                            $('.info-value').eq(0).html(roleText +
                                '<span class="role-tag ' + roleClass + '">' +
                                (data.user_group === 'admin' ? '管理员权限' :
                                    data.user_group === 'teacher' ? '教师权限' : '学生权限') +
                                '</span>');

                            // 更新邮箱
                            $('.info-value').eq(1).text(data.email);
                        } else {
                            layer.msg('无权访问，请重新登录', {icon: 2});
                            window.location.href = '../login.jsp';
                        }
                    },
                    error: function(xhr, status, error) {
                        layer.msg('请求用户信息出错: ' + error, {icon: 2});
                    }
                });
            }

            // 绑定邮箱
            $('#bind-email').on('click', function(){
                // 先获取旧邮箱数据
                $.get('../info/getEmail', function(response) {
                    if(response.success) {
                        layer.open({
                            title: '修改邮箱',
                            type: 2,
                            area: ['600px', '350px'],
                            content: 'changeEmail.jsp',
                            success: function(layero, index) {
                                // 获取iframe的DOM和window对象
                                var iframe = layero.find('iframe')[0];
                                var iframeWin = iframe.contentWindow || iframe.contentDocument.defaultView;

                                // 直接操作子页面DOM（同源情况下）
                                iframeWin.document.getElementById('oldEmail').value = response.email;

                                // 或通过子页面函数设置（推荐）
                                iframeWin.setEmail(response.email);
                            }
                        });
                    } else {
                        layer.msg(response.message || '获取邮箱失败');
                    }
                }).fail(function() {
                    layer.msg('服务器错误');
                });
            });

            // 修改密码
            $('#change-pwd').on('click', function(){
                layer.open({
                    title: '修改密码',
                    type: 2,
                    area: ['600px', '350px'],
                    content: 'changePwd.jsp'
                });
            });

            // 退出登录
            $('#logout').on('click', function(){
                layer.confirm('确定要退出登录吗？', {
                    icon: 3,
                    title: '退出确认',
                    btn: ['确定退出', '取消']
                }, function(index){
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
                });
            });
        });

        window.addEventListener('message', function(e) {
            if (e.data === 'refreshParent') {
                location.reload(true); // 强制从服务器刷新
            }
        });
    </script>
</div>