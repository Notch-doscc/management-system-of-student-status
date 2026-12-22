<%@ page contentType="text/html;charset=UTF-8" %>
<div class="user-manage-container">
    <style>
        /* 样式隔离 */
        .user-manage-container {
            padding: 40px;
            background: #fff;
            justify-content: center;
        }
        /* 搜索区域 */
        .user-search-area {
            padding: 15px;
            background: #f8f8f8;
            border-radius: 2px;
            box-shadow: 0 2px 5px rgba(0,0,0,0.1);
            overflow: hidden;
        }

        .layui-form-item {
            gap: 10px;
            display: flex;
            flex-wrap: nowrap;
            align-items: center;
        }

        .user-text {
            white-space: nowrap;
        }

        .layui-inline {
            flex: 1 1 auto;
            min-width: 120px;
            margin-right: 0 !important;
            display: flex;
            flex-wrap: nowrap;
            justify-content: center;
        }

        .user-search.layui-input-inline {
            width: 100% !important;
        }

        .layui-input {
            min-width: 100px;
            transition: all 0.3s;
        }

        .layui-inline:last-child {
            flex: 0 0 auto;
            display: flex;
            gap: 10px;
        }


        /* 用户组颜色 */
        .user-group-admin {
            color: #FF5722 !important;
        }
        .user-group-teacher {
            color: #FFB800 !important;
        }
        .user-group-student {
            color: #1E9FFF !important;
        }
    </style>

    <!-- 搜索区域 -->
    <div class="user-search-area layui-form">
        <div class="layui-form-item">
            <!-- ID搜索 -->
            <div class="layui-inline">
                <label class="layui-form-label user-text">用户ID：</label>
                <div class="layui-input-inline user-search">
                    <input type="text" id="user-search-id" class="layui-input" placeholder="请输入用户ID">
                </div>
            </div>

            <!-- 用户名搜索 -->
            <div class="layui-inline">
                <label class="layui-form-label user-text">用户名：</label>
                <div class="layui-input-inline user-search">
                    <input type="text" id="user-search-name" class="layui-input" placeholder="请输入用户名">
                </div>
            </div>

            <!-- 邮箱搜索 -->
            <div class="layui-inline">
                <label class="layui-form-label user-text">邮箱：</label>
                <div class="layui-input-inline user-search">
                    <input type="text" id="user-search-email" class="layui-input" placeholder="请输入邮箱">
                </div>
            </div>

            <!-- 按钮组 -->
            <div class="layui-inline">
                <button class="layui-btn layui-bg-green" id="user-search-btn">筛选</button>
                <button class="layui-btn layui-btn-normal" id="user-add-btn">添加用户</button>
            </div>
        </div>
    </div>

    <!-- 表格区域 -->
    <div class="user-table-area">
        <table id="user-data-table" lay-filter="user-data-table"></table>
    </div>

    <script>
        layui.use(['table', 'form', 'jquery'], function(){
            var table = layui.table;
            var $ = layui.$;
            var form = layui.form;

            // 初始化表格
            table.render({
                elem: '#user-data-table',
                url: '../user/list',
                cols: [[
                    {field: 'user_id', title: '用户ID', flex: 1, sort: true},
                    {field: 'username', title: '用户名', flex: 1},
                    {field: 'email', title: '邮箱', flex: 1},
                    {field: 'user_group', title: '用户组', flex: 1, templet: function(d){
                            var cls = '';
                            if(d.user_group === '管理员') cls = 'user-group-admin';
                            else if(d.user_group === '教师') cls = 'user-group-teacher';
                            else if(d.user_group === '学生') cls = 'user-group-student';
                            return '<span class="'+cls+'">'+d.user_group+'</span>';
                        }},
                    {field: 'right', title: '操作', flex: 1, templet: '#user-operation-bar', align: 'center'}
                ]],
                page: true,
                text: {
                    none: '暂无数据'
                },
                done: function(res, curr, count){
                    $('.layui-table-header').css('overflow', 'hidden');
                    $('.layui-table-page').css({
                        'display': 'flex',
                        'justify-content': 'center'
                    });
                },
                error: function(){
                    layer.msg('请求异常，请检查网络连接', {icon: 2});
                }
            });

            // 搜索功能
            $('#user-search-btn').on('click', function(){
                var searchParams = {};
                if($('#user-search-id').val()) searchParams.user_id = $('#user-search-id').val();
                if($('#user-search-name').val()) searchParams.username = $('#user-search-name').val();
                if($('#user-search-email').val()) searchParams.email = $('#user-search-email').val();

                table.reload('user-data-table', {
                    where: searchParams,
                    page: { curr: 1 }
                });
            });

            // 添加用户
            $('#user-add-btn').on('click', function(){
                layer.open({
                    title: '添加用户',
                    type: 2,
                    area: ['600px', '500px'],
                    content: 'userAdd.jsp'
                });
            });

            // 操作按钮事件
            table.on('tool(user-data-table)', function(obj){
                var data = obj.data;
                if(obj.event === 'edit'){
                    layer.open({
                        title: '编辑用户 - ' + data.username,
                        type: 2,
                        area: ['600px', '500px'],
                        content: 'userUpdate.jsp',
                        success: function(layero, index){
                            var iframeWin = window[layero.find('iframe')[0]['name']];
                            // 转换数据结构后传递
                            iframeWin.initUserForm({
                                username: obj.data.username,
                                user_id: obj.data.user_id,
                                email: obj.data.email,
                                user_group: obj.data.user_group // 保持英文值
                            });
                        }
                    });
                } else if(obj.event === 'delete'){
                    layer.confirm('确认删除用户：'+data.username+'？', {
                        icon: 3,
                        title: '删除确认',
                        btn: ['确定删除', '取消']
                    }, function(index){
                        $.ajax({
                            url: '../user/delete',
                            type: 'POST',
                            contentType: 'text/plain',
                            data: String(data.user_id),
                            success: function(res) {
                                if (res.success) {
                                    layer.msg('删除成功', {icon: 1, time: 2000}, function () {
                                        table.reload('user-data-table', {
                                            done: function(res, curr, count) {
                                                if (res.data.length === 0 && curr > 1) {
                                                    table.reload('user-data-table', {
                                                        page: { curr: curr }
                                                    });
                                                }
                                            }
                                        });
                                    });
                                } else {
                                    layer.msg(res.message || '删除失败', {icon: 2});
                                }
                            },
                            error: function() {
                                layer.msg('请求异常，请检查网络连接', {icon: 2});
                            }
                        })
                    }, function(index){
                        layer.close(index);
                    });
                }
            });
        });

        // 父页面添加（在打开弹窗的代码附近）
        window.addEventListener('message', function(e) {
            if(e.data === 'closeLayer') {
                layer.closeAll();
            }
        });
    </script>

    <!-- 操作按钮模板 -->
    <script type="text/html" id="user-operation-bar">
        <div class="user-toolbar-btns">
            <a class="layui-btn layui-btn-xs layui-btn-normal" lay-event="edit">修改</a>
            <a class="layui-btn layui-btn-xs layui-btn-danger" lay-event="delete">删除</a>
        </div>
    </script>
</div>