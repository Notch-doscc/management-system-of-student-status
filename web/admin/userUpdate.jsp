<%@ page contentType="text/html;charset=UTF-8" %>
<head><link rel="stylesheet" href="${pageContext.request.contextPath}/static/layui/css/layui.css"></head>
<div class="user-edit-container">
    <style>
        /* 样式隔离 */
        .user-edit-container {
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

        .password-tip {
            color: #999;
            font-size: 12px;
            margin-top: 5px;
        }

        .action-btns {
            text-align: center;
            margin-top: 30px;
        }
    </style>

        <form class="layui-form" lay-filter="user-edit-form">

            <div class="layui-form-item">
                <label class="layui-form-label">用户ID</label>
                <div class="layui-input-block">
                    <input type="text" name="user_id" value=""
                           disabled class="layui-input">
                </div>
            </div>


            <div class="layui-form-item">
                <label class="layui-form-label">用户名</label>
                <div class="layui-input-block">
                    <input type="text" name="username" lay-verify="required"
                           placeholder="请输入用户名" autocomplete="off" class="layui-input">
                </div>
            </div>

            <div class="layui-form-item">
                <label class="layui-form-label">密码</label>
                <div class="layui-input-block">
                    <input type="password" name="password" placeholder="留空则不修改密码"
                           autocomplete="new-password" class="layui-input">
                    <div class="password-tip">如需修改密码请填写，否则留空保持原密码</div>
                </div>
            </div>

            <div class="layui-form-item">
                <label class="layui-form-label">邮箱</label>
                <div class="layui-input-block">
                    <input type="text" name="email" lay-verify="required"
                           placeholder="请输入绑定邮箱" autocomplete="off" class="layui-input">
                </div>
            </div>

            <div class="layui-form-item">
                <label class="layui-form-label">用户组</label>
                <div class="layui-input-block">
                    <select name="user_group" lay-verify="required">
                        <option value="">请选择用户组</option>
                        <option value="admin">管理员</option>
                        <option value="teacher">老师</option>
                        <option value="student">学生</option>
                    </select>
                </div>
            </div>

            <div class="action-btns">
                <button class="layui-btn layui-btn-normal" lay-submit lay-filter="save-btn">保存</button>
                <button type="button" class="layui-btn layui-btn-primary" id="cancel-btn">取消</button>
            </div>
        </form>


    <script src="${pageContext.request.contextPath}/static/layui/layui.js"></script>
    <script>
        var currentUserData = {}; // 存储当前用户数据

        window.initUserForm = function(data) {
            layui.use(['form'], function(){
                var form = layui.form;

                // 1. 建立角色映射关系

                // 2. 准备表单数据
                var formData = {
                    user_id:data.user_id,
                    username: data.username,
                    email: data.email,
                    user_group: data.user_group // 转换为中文
                };

                // 3. 填充表单
                form.val('user-edit-form', formData);

                // 4. 必须重新渲染选择框
                form.render('select');
            });
        };


        layui.use(['form', 'layer', 'jquery'], function(){
            var form = layui.form;
            var layer = layui.layer;
            var $ = layui.$;



            // 表单提交
            form.on('submit(save-btn)', function(data){

                $.ajax({
                    url: '../user/update',
                    type: 'POST',
                    contentType: 'application/json',
                    data: JSON.stringify(data.field),
                    success: function(res) {
                        if(res.code === 0) {
                            layer.msg('保存成功', {icon: 1});
                            // 保存成功后关闭当前弹窗（如果是弹窗形式）
                            var index = parent.layer.getFrameIndex(window.name);
                            parent.layer.close(index);
                            parent.layui.table.reload('user-data-table');
                        } else {
                            layer.msg(res.msg || '保存失败', {icon: 2});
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
        });
    </script>
</div>