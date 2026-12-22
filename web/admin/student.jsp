<%@ page contentType="text/html;charset=UTF-8" %>
<div class="stu-manage-container">
    <style>
        /* 样式隔离 */
        .stu-manage-container {
            padding: 40px;
            background: #fff;
            justify-content: center;
        }
        /* 搜索区域 */
        .stu-search-area {
            padding: 15px;
            background: #f8f8f8;
            border-radius: 2px;
            box-shadow: 0 2px 5px rgba(0,0,0,0.1);
            overflow: hidden; /* 隐藏溢出内容 */
        }

        .layui-form-item {
            gap: 10px; /* 统一间距 */
            display: flex;
            flex-wrap: nowrap; /* 禁止换行 */
            align-items: center;
        }


        .student_text{
            white-space: nowrap;
        }

        .layui-inline {
            flex: 1 1 auto; /* 关键：弹性伸缩 */
            min-width: 120px; /* 最小宽度保障 */
            margin-right: 0 !important;
            display: flex;
            flex-wrap: nowrap;
            justify-content: center;
        }

        .stu-search.layui-input-inline {
            width: 100% !important; /* 宽度100%填充父容器 */
        }

        /* 搜索框动态调整 */
        .layui-input {
            min-width: 100px; /* 输入框最小宽度 */
            transition: all 0.3s; /* 平滑过渡效果 */
        }

        /* 按钮组固定宽度 */
        .layui-inline:last-child {
            flex: 0 0 auto;
            display: flex;
            gap: 10px;
        }





    </style>

    <!-- 搜索区域 -->
    <div class="stu-search-area layui-form">
        <div class="layui-form-item">
            <!-- 学号搜索 -->
            <div class="layui-inline">
                <label class="layui-form-label student_text">学号：</label>
                <div class="layui-input-inline stu-search">
                    <input type="text" id="stu-search-no" class="layui-input" placeholder="请输入学号">
                </div>
            </div>

            <!-- 姓名搜索 -->
            <div class="layui-inline">
                <label class="layui-form-label student_text">姓名：</label>
                <div class="layui-input-inline stu-search">
                    <input type="text" id="stu-search-name" class="layui-input" placeholder="请输入姓名">
                </div>
            </div>

            <!-- 班级搜索 -->
            <div class="layui-inline">
                <label class="layui-form-label student_text">班级：</label>
                <div class="layui-input-inline stu-search">
                    <input type="text" id="stu-search-class" class="layui-input" placeholder="请输入班级">
                </div>
            </div>

            <!-- 按钮组（右对齐） -->
            <div class="layui-inline">
                <button class="layui-btn layui-bg-green" id="stu-search-btn">筛选</button>
                <button class="layui-btn layui-btn-normal" id="stu-add-btn">添加学生</button>
            </div>
        </div>
    </div>

    <!-- 表格区域 -->
    <div class="stu-table-area">
        <table id="stu-data-table" lay-filter="stu-data-table"></table>
    </div>

    <script>
        layui.use(['table', 'form', 'jquery'], function(){
            var table = layui.table;
            var $ = layui.$;
            var form = layui.form;

            // 初始化表格（优化列宽）
            table.render({
                elem: '#stu-data-table',
                url: '../student/list',
                cols: [[
                    {field: 'student_id', title: '学号', flex: 1, sort: true},
                    {field: 'name', title: '姓名', flex: 1},
                    {field: 'age', title: '年龄', flex: 1, sort: true},
                    {field: 'className', title: '班级', flex: 1},
                    {field: 'status', title: '在籍状态', flex: 1, templet: function(d){
                            return d.status === '在籍' ?
                                '<span class="layui-badge layui-bg-green">在籍</span>' :
                                '<span class="layui-badge">非在籍</span>';
                        }},
                    {field: 'right', title: '操作', flex: 1, templet: '#stu-operation-bar', align: 'center'}
                ]],
                page: true,
                text: {
                    none: '暂无数据'
                },
                done: function(res, curr, count){
                    // 隐藏表头滚动条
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
            $('#stu-search-btn').on('click', function(){
                // 构建搜索条件对象
                var searchParams = {};

                // 只添加有值的搜索条件
                if($('#stu-search-no').val()) searchParams.studentNo = $('#stu-search-no').val();
                if($('#stu-search-name').val()) searchParams.name = $('#stu-search-name').val();
                if($('#stu-search-class').val()) searchParams.className = $('#stu-search-class').val();

                // 执行表格重载
                table.reload('stu-data-table', {
                    where: searchParams,
                    page: { curr: 1 }
                });
            });

            // 添加学生
            $('#stu-add-btn').on('click', function(){
                layer.open({
                    title: '添加学生',
                    type: 2,
                    area: ['600px', '500px'],
                    content: 'studentAdd.jsp'
                });
            });

            // 操作按钮事件
            table.on('tool(stu-data-table)', function(obj){
                var data = obj.data;
                if(obj.event === 'edit'){
                    layer.open({
                        title: '编辑学生 - ' + data.name,
                        type: 2,
                        area: ['600px', '500px'],
                        content: 'studentUpdate.jsp?id=' + data.student_id, // 关键修改：通过URL传参
                        success: function(layero, index){
                            // 获取iframe窗口对象
                            var iframeWin = window[layero.find('iframe')[0]['name']];
                            // 向子页面传递数据
                            iframeWin.initFormData(data);
                        }
                    });
                } else if(obj.event === 'delete'){
                    layer.confirm('确认删除学生：'+data.name+'？', {
                        icon: 3, // 问号图标
                        title: '删除确认',
                        btn: ['确定删除', '取消'] // 自定义按钮文本
                    }, function(index){ // 确定回调
                        $.ajax({
                            url: '../student/delete',
                            type: 'POST',
                            contentType: 'text/plain', // 明确指定内容类型
                            data: String(data.student_id), // 仅发送ID值
                            success: function(res) {
                                if (res.success) {
                                    layer.msg('删除成功', {icon: 1, time: 2000}, function () {
                                        table.reload('stu-data-table', {
                                            done: function(res, curr, count) {
                                                if (res.data.length === 0 && curr > 1) {
                                                    table.reload('stu-data-table', {
                                                        page: { curr: curr }
                                                    });
                                                }

                                                $('.layui-table-header').css('overflow', 'hidden');
                                                $('.layui-table-page').css({
                                                    'display': 'flex',
                                                    'justify-content': 'center'
                                                });
                                            }
                                        });
                                    });
                                } else {
                                    layer.msg(res.message || '删除失败', {icon: 2});
                                }
                            },
                            error: function(xhr, status, error) {
                                    // 根据错误类型显示不同提示
                                layer.msg('请求异常，请检查网络连接', {icon: 2});
                            }
                        })
                    }, function(index){ // 取消回调
                        layer.close(index);
                    });
                }
            });
        });
    </script>


    <script type="text/html" id="stu-operation-bar">
        <div class="stu-toolbar-btns">
            <a class="layui-btn layui-btn-xs layui-btn-normal" lay-event="edit">编辑</a>
            <a class="layui-btn layui-btn-xs layui-btn-danger" lay-event="delete">删除</a>
        </div>
    </script>
</div>