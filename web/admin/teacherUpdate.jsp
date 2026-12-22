<%@ page contentType="text/html;charset=UTF-8" %>
<head>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/static/layui/css/layui.css">
</head>
<div class="teacher-add-container">
    <style>
        .teacher-add-container {
            padding: 20px;
            max-width: 600px;
            margin: 0 auto;
        }
        .layui-form-item .layui-form-label {
            width: 100px;
        }
        .layui-form-item .layui-input-block {
            margin-left: 130px;
        }
        .action-btns {
            text-align: center;
            margin-top: 30px;
        }
        .course-item {
            display: flex;
            margin-bottom: 10px;
        }
        .course-item .layui-input {
            flex: 1;
            margin-right: 10px;
        }
        .course-item .layui-btn {
            flex-shrink: 0;
        }
        .add-course-btn {
            margin-bottom: 15px;
        }
        .no-assign-checkbox {
            margin-top: 10px;
        }
    </style>

    <form class="layui-form" lay-filter="teacher-edit-form">
        <!-- 教师ID -->
        <div class="layui-form-item">
            <label class="layui-form-label">教师ID</label>
            <div class="layui-input-block">
                <input type="text" name="teacher_id" lay-verify="required"
                       placeholder="请输入教师ID" autocomplete="off" class="layui-input">
            </div>
        </div>

        <!-- 教师姓名 -->
        <div class="layui-form-item">
            <label class="layui-form-label">教师姓名</label>
            <div class="layui-input-block">
                <input type="text" name="teacher_name" lay-verify="required"
                       placeholder="请输入教师姓名" autocomplete="off" class="layui-input">
            </div>
        </div>

        <!-- 教授课程 -->
        <div class="layui-form-item" id="course-section">
            <label class="layui-form-label">教授课程</label>
            <div class="layui-input-block">
                <div id="course-container">
                    <div class="course-item">
                        <input type="text" name="courses[]" placeholder="请输入课程名称"
                               autocomplete="off" class="layui-input">
                        <button type="button" class="layui-btn layui-btn-danger remove-course">删除</button>
                    </div>
                </div>
                <button type="button" class="layui-btn add-course-btn">添加课程</button>
                <div class="no-assign-checkbox">
                    <input type="checkbox" name="no_assign" title="暂不分配课程" lay-skin="primary" lay-filter="no-assign">
                </div>
            </div>
        </div>

        <!-- 提交按钮 -->
        <div class="action-btns">
            <button class="layui-btn layui-btn-warm" lay-submit lay-filter="save-btn">保存</button>
            <button type="button" class="layui-btn layui-btn-primary" id="cancel-btn">取消</button>
        </div>
    </form>

    <script src="${pageContext.request.contextPath}/static/layui/layui.js"></script>
    <script>
        // 存储当前教师数据
        var currentTeacherData = {};

        // 教师表单初始化函数
        window.initTeacherForm = function(data) {
            layui.use(['form','layer', 'jquery'], function(){
                var form = layui.form;
                var $ = layui.$; // 统一使用layui的jQuery

                // 1. 准备教师基础数据
                var formData = {
                    teacher_id: data.teacher_id,
                    teacher_name: data.teacher_name,
                    no_assign: !(data.courses[0] && data.courses[0].length > 0 && data.courses[0][0] !== ""),
                };


                // 3. 填充基础表单
                form.val('teacher-edit-form', formData);

                console.log(data.courses[0]);
                // 4. 动态生成课程输入框

                $('#course-container').empty();

                if (data.courses[0] && data.courses[0].length > 0 && data.courses[0][0] !== "") {
                    data.courses[0].forEach(function(course){
                        $('#course-container').append(
                            '<div class="course-item">' +
                            '<input type="text" name="courses[]" value="' + course + '" class="layui-input">' +
                            '<button type="button" class="layui-btn layui-btn-danger remove-course">删除</button>' +
                            '</div>'
                        );
                    });
                    $('#course-container, .add-course-btn').show();
                } else {
                    $('#course-container').append(
                        '<div class="course-item">' +
                        '<input type="text" name="courses[]" placeholder="请输入课程名称" ' +
                        'autocomplete="off" class="layui-input">' +
                        '<button type="button" class="layui-btn layui-btn-danger remove-course">删除</button>' +
                        '</div>'
                    );
                    $('#course-container, .add-course-btn').hide();
                    $('#no_assign').prop('checked', true);
                }

                // 5. 重新渲染表单元素
                form.render();
            });
        };


        layui.use(['form', 'layer', 'jquery'], function(){
            var form = layui.form;
            var layer = layui.layer;
            var $ = layui.jquery;

            // 监听暂不分配复选框变化
            form.on('checkbox(no-assign)', function(data){
                if(data.elem.checked) {
                    $('#course-container, .add-course-btn').hide();
                } else {
                    $('#course-container, .add-course-btn').show();
                }
            });

            // 添加课程
            $('.add-course-btn').on('click', function(){
                var html = '<div class="course-item">' +
                    '<input type="text" name="courses[]" placeholder="请输入课程名称" ' +
                    'autocomplete="off" class="layui-input">' +
                    '<button type="button" class="layui-btn layui-btn-danger remove-course">删除</button>' +
                    '</div>';
                $('#course-container').append(html);
            });

            // 删除课程
            $(document).on('click', '.remove-course', function(){
                if($('.course-item').length > 1) {
                    $(this).parent().remove();
                } else {
                    layer.msg('至少保留一个课程', {icon: 0});
                }
            });

            // 表单提交
            form.on('submit(save-btn)', function(data){
                // 处理课程数据
                var courses = [];
                if(!data.field.no_assign) { // 如果没有勾选"暂不分配"
                    $('input[name="courses[]"]').each(function(){
                        if($(this).val().trim() !== '') {
                            courses.push($(this).val().trim());
                        }
                    });

                    if(courses.length === 0) {
                        layer.msg('请至少输入一个课程或选择"暂不分配"', {icon: 0});
                        return false;
                    }
                }

                data.field.courses = courses;

                $.ajax({
                    url: '../teacher/edit',
                    type: 'POST',
                    contentType: 'application/json',
                    data: (function(originalData){
                        // 仅修改courses字段处理逻辑
                        if (originalData.field.courses) {
                            originalData.field.courses =
                                typeof originalData.field.courses === 'string' ?
                                    originalData.field.courses.split(',') :
                                    originalData.field.courses;
                        }
                        return JSON.stringify(originalData.field);
                    })(data),
                    success: function(res) {
                        if(res.code === 0) {
                            layer.msg('修改成功', {icon: 1});
                            // 成功后关闭当前弹窗
                            var index = parent.layer.getFrameIndex(window.name);
                            parent.layer.close(index);
                            parent.layui.table.reload('teacher-data-table');
                        } else {
                            layer.msg(res.msg || '修改失败', {icon: 2});
                        }
                    },
                    error: function() {
                        layer.msg('请求异常，请检查网络', {icon: 2});
                    }
                });
                return false;
            });

            // 取消按钮
            $('#cancel-btn').on('click', function(){
                var index = parent.layer.getFrameIndex(window.name);
                parent.layer.close(index);
            });

            // 渲染表单元素
            form.render();
        });
    </script>
</div>