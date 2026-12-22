<%@ page contentType="text/html;charset=UTF-8" %>
<div class="teacher-manage-container">
    <style>
        /* 样式隔离 */
        .teacher-manage-container {
            padding: 40px;
            background: #fff;
            justify-content: center;
        }
        /* 搜索区域 */
        .teacher-search-area {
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

        .teacher_text{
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

        .teacher-search.layui-input-inline {
            width: 100% !important;
        }

        .layui-input {
            min-width: 100px;
            transition: all 0.3s;
        }

        /* 按钮组固定宽度 */
        .layui-inline:last-child {
            flex: 0 0 auto;
            display: flex;
            gap: 10px;
        }

        /* 课程标签样式 */
        .course-tag {
            display: inline-block;
            margin: 2px;
            padding: 0 8px;
            background: #f2f2f2;
            border-radius: 3px;
            font-size: 12px;
        }
    </style>

    <!-- 搜索区域 -->
    <div class="teacher-search-area layui-form">
        <div class="layui-form-item">
            <!-- 教师ID搜索 -->
            <div class="layui-inline">
                <label class="layui-form-label teacher_text">教师ID：</label>
                <div class="layui-input-inline teacher-search">
                    <input type="text" id="teacher-search-id" class="layui-input" placeholder="请输入教师ID">
                </div>
            </div>

            <!-- 姓名搜索 -->
            <div class="layui-inline">
                <label class="layui-form-label teacher_text">姓名：</label>
                <div class="layui-input-inline teacher-search">
                    <input type="text" id="teacher-search-name" class="layui-input" placeholder="请输入姓名">
                </div>
            </div>

            <!-- 课程搜索 -->
            <div class="layui-inline">
                <label class="layui-form-label teacher_text">课程：</label>
                <div class="layui-input-inline teacher-search">
                    <input type="text" id="teacher-search-course" class="layui-input" placeholder="请输入课程名称">
                </div>
            </div>

            <!-- 按钮组（右对齐） -->
            <div class="layui-inline">
                <button class="layui-btn layui-bg-green" id="teacher-search-btn">筛选</button>
                <button class="layui-btn layui-btn-normal" id="teacher-add-btn">添加教师</button>
            </div>
        </div>
    </div>

    <!-- 表格区域 -->
    <div class="teacher-table-area">
        <table id="teacher-data-table" lay-filter="teacher-data-table"></table>
    </div>

    <script>
        layui.use(['table', 'form', 'jquery'], function(){
            var table = layui.table;
            var $ = layui.$;
            var form = layui.form;

            // 初始化表格
            table.render({
                elem: '#teacher-data-table',
                url: '../teacher/list',
                cols: [[
                    {field: 'teacher_id', title: '教师ID', flex: 1, sort: true},
                    {field: 'teacher_name', title: '教师姓名', flex: 1},
                    {field: 'courses', title: '教授课程', flex: 2, templet: function(d){
                            // 处理null/undefined/空数组三种情况
                            if(!d.courses || !Array.isArray(d.courses) || d.courses.length === 0||d.courses[0][0] === ""){
                                return '<span style="color:#999">未分配课程</span>';
                            }

                            // 正常课程数据处理
                            var html = '';
                            for(var i = 0; i < d.courses.length; i++) {
                                if(d.courses[i]) {  // 过滤掉空课程项
                                    for(var i1 = 0; i1 < d.courses[i]["length"]; i1++) {
                                        // html += d.courses[i][i1];
                                        html += '<span class="course-tag">' + d.courses[i][i1] + '</span>';
                                    }
                                }
                            }
                            return html || '<span style="color:#999">未分配课程</span>'; // 二次保障
                        }},
                    {field: 'right', title: '操作', flex: 1, templet: '#teacher-operation-bar', align: 'center'}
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
            $('#teacher-search-btn').on('click', function(){
                var searchParams = {};
                if($('#teacher-search-id').val()) searchParams.teacherId = $('#teacher-search-id').val();
                if($('#teacher-search-name').val()) searchParams.name = $('#teacher-search-name').val();
                if($('#teacher-search-course').val()) searchParams.courseName = $('#teacher-search-course').val();

                table.reload('teacher-data-table', {
                    where: searchParams,
                    page: { curr: 1 }
                });
            });

            // 添加教师
            $('#teacher-add-btn').on('click', function(){
                layer.open({
                    title: '添加教师',
                    type: 2,
                    area: ['600px', '500px'],
                    content: 'teacherAdd.jsp'
                });
            });

            // 操作按钮事件
            table.on('tool(teacher-data-table)', function(obj){
                var data = obj.data;
                if(obj.event === 'edit'){
                    layer.open({
                        title: '编辑教师 - ' + data.teacher_name,
                        type: 2,
                        area: ['700px', '550px'],  // 扩大面积以更好显示多课程
                        content: 'teacherUpdate.jsp',
                        success: function(layero, index){
                            var iframeWin = window[layero.find('iframe')[0]['name']];
                            // 转换数据结构后传递
                            iframeWin.initTeacherForm({
                                teacher_id: data.teacher_id,
                                teacher_name: data.teacher_name,
                                courses: data.courses || [] // 确保课程数据是数组格式
                            });
                        }
                    });
                } else if(obj.event === 'delete'){
                    layer.confirm('确认删除教师：'+data.teacher_name+'？', {
                        icon: 3,
                        title: '删除确认',
                        btn: ['确定删除', '取消']
                    }, function(index){
                        $.ajax({
                            url: '../teacher/delete',
                            type: 'POST',
                            contentType: 'text/plain',
                            data: String(data.teacher_id),
                            success: function(res) {
                                if (res.success) {
                                    layer.msg('删除成功', {icon: 1, time: 2000}, function () {
                                        table.reload('teacher-data-table', {
                                            done: function(res, curr, count) {
                                                if (res.data.length === 0 && curr > 1) {
                                                    table.reload('teacher-data-table', {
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
    </script>

    <script type="text/html" id="teacher-operation-bar">
        <div class="teacher-toolbar-btns">
            <a class="layui-btn layui-btn-xs layui-btn-normal" lay-event="edit">编辑</a>
            <a class="layui-btn layui-btn-xs layui-btn-danger" lay-event="delete">删除</a>
        </div>
    </script>
</div>