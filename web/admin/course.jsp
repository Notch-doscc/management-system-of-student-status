<%@ page contentType="text/html;charset=UTF-8" %>
<div class="course-manage-container">
    <style>
        /* 样式隔离 */
        .course-manage-container {
            padding: 40px;
            background: #fff;
            justify-content: center;
        }
        /* 搜索区域 */
        .course-search-area {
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

        .course-text {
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

        .course-search.layui-input-inline {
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

        /* 课程时间标签样式 */
        .course-time-tag {
            display: inline-block;
            padding: 2px 6px;
            background: #f2f2f2;
            border-radius: 3px;
            font-size: 12px;
        }
    </style>

    <!-- 搜索区域 -->
    <div class="course-search-area layui-form">
        <div class="layui-form-item">
            <!-- 课程名搜索 -->
            <div class="layui-inline">
                <label class="layui-form-label course-text">课程名：</label>
                <div class="layui-input-inline course-search">
                    <input type="text" id="course-search-name" class="layui-input" placeholder="请输入课程名">
                </div>
            </div>

            <!-- 教师名搜索 -->
            <div class="layui-inline">
                <label class="layui-form-label course-text">教师名：</label>
                <div class="layui-input-inline course-search">
                    <input type="text" id="course-search-teacher" class="layui-input" placeholder="请输入教师名">
                </div>
            </div>

            <!-- 时间搜索 -->
            <div class="layui-inline">
                <label class="layui-form-label course-text">时间：</label>
                <div class="layui-input-inline course-search">
                    <input type="text" id="course-search-time" class="layui-input" placeholder="请输入时间">
                </div>
            </div>

            <!-- 地点搜索 -->
            <div class="layui-inline">
                <label class="layui-form-label course-text">地点：</label>
                <div class="layui-input-inline course-search">
                    <input type="text" id="course-search-location" class="layui-input" placeholder="请输入地点">
                </div>
            </div>

            <!-- 按钮组 -->
            <div class="layui-inline">
                <button class="layui-btn layui-bg-green" id="course-search-btn">筛选</button>
                <button class="layui-btn layui-btn-normal" id="course-add-btn">添加课程</button>
            </div>
        </div>
    </div>

    <!-- 表格区域 -->
    <div class="course-table-area">
        <table id="course-data-table" lay-filter="course-data-table"></table>
    </div>

    <script>
        layui.use(['table', 'form', 'jquery'], function(){
            var table = layui.table;
            var $ = layui.$;
            var form = layui.form;

            // 初始化表格
            table.render({
                elem: '#course-data-table',
                url: '../course/list',
                cols: [[
                    {field: 'courseName', title: '课程名', flex: 1},
                    {field: 'teacherName', title: '教师名', flex: 1, templet: function(d){
                            console.log(d.teacherName);
                            return d.teacherName == null || d.teacherName == 'null' || d.teacherName === '' ? '未分配' : d.teacherName;}},
                    {field: 'courseTime', title: '时间', flex: 1},
                    {field: 'location', title: '地点', flex: 1},
                    {field: 'right', title: '操作', flex: 1, templet: '#course-operation-bar', align: 'center'}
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
            $('#course-search-btn').on('click', function(){
                var searchParams = {};
                if($('#course-search-name').val()) searchParams.courseName = $('#course-search-name').val();
                if($('#course-search-teacher').val()) searchParams.teacherName = $('#course-search-teacher').val();
                if($('#course-search-time').val()) searchParams.courseTime = $('#course-search-time').val();
                if($('#course-search-location').val()) searchParams.location = $('#course-search-location').val();

                table.reload('course-data-table', {
                    where: searchParams,
                    page: { curr: 1 }
                });
            });

            // 添加课程
            $('#course-add-btn').on('click', function(){
                layer.open({
                    title: '添加课程',
                    type: 2,
                    area: ['700px', '550px'],
                    content: 'courseAdd.jsp'
                });
            });

            // 操作按钮事件
            table.on('tool(course-data-table)', function(obj){
                var data = obj.data;
                if(obj.event === 'edit'){
                    layer.open({
                        title: '编辑课程 - ' + data.courseName,
                        type: 2,
                        area: ['700px', '550px'],  // 保持适当大小以显示课程表单
                        content: 'courseUpdate.jsp',
                        success: function(layero, index){
                            var iframeWin = window[layero.find('iframe')[0]['name']];
                            // 转换数据结构后传递
                            iframeWin.initCourseForm({
                                courseName: data.courseName,
                                teacherName: data.teacherName || '', // 确保教师姓名字段
                                courseTime: data.courseTime || '', // 上课时间（格式：周四 14:00-15:00）
                                location: data.location || '' // 上课地点
                            });
                        }
                    });
                } else if(obj.event === 'delete'){
                    layer.confirm('确认删除课程：'+data.courseName+'？', {
                        icon: 3,
                        title: '删除确认',
                        btn: ['确定删除', '取消']
                    }, function(index){
                        $.ajax({
                            url: '../course/delete',
                            type: 'POST',
                            contentType: 'text/plain',
                            data: String(data.courseName),
                            success: function(res) {
                                if (res.success) {
                                    layer.msg('删除成功', {icon: 1, time: 2000}, function () {
                                        table.reload('course-data-table', {
                                            done: function(res, curr, count) {
                                                if (res.data.length === 0 && curr > 1) {
                                                    table.reload('course-data-table', {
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
    </script>

    <!-- 操作按钮模板 -->
    <script type="text/html" id="course-operation-bar">
        <div class="course-toolbar-btns">
            <a class="layui-btn layui-btn-xs layui-btn-normal" lay-event="edit">编辑</a>
            <a class="layui-btn layui-btn-xs layui-btn-danger" lay-event="delete">删除</a>
        </div>
    </script>
</div>