<%@ page contentType="text/html;charset=UTF-8" %>
<head>
  <link rel="stylesheet" href="${pageContext.request.contextPath}/static/layui/css/layui.css">
</head>
<div class="stu-form-isolation">
  <style>
    .stu-form-isolation {
      width: 80%;
      max-width: 600px;
      padding: 20px;
      background: #fff;
    }
  </style>

  <form class="layui-form model-form" lay-filter="password-form-filter">
    <!-- 旧密码 -->
    <div class="layui-form-item">
      <label class="layui-form-label">旧密码</label>
      <div class="layui-input-block">
        <input type="password" name="oldPassword" lay-verify="required" placeholder="请输入旧密码" class="layui-input">
      </div>
    </div>

    <!-- 新密码 -->
    <div class="layui-form-item">
      <label class="layui-form-label">新密码</label>
      <div class="layui-input-block">
        <input type="password" name="newPassword" lay-verify="required" placeholder="请输入新密码" class="layui-input">
      </div>
    </div>

    <!-- 确认密码 -->
    <div class="layui-form-item">
      <label class="layui-form-label">确认密码</label>
      <div class="layui-input-block">
        <input type="password" name="confirmPassword" lay-verify="required|confirmPassword" placeholder="请再次输入新密码" class="layui-input">
      </div>
    </div>

    <!-- 提交按钮 -->
    <div class="layui-form-item">
      <div class="layui-input-block">
        <button class="layui-btn" lay-submit lay-filter="password-submit">确认修改</button>
        <button type="button" id="cancelBtn" class="layui-btn layui-btn-primary">取消</button>
      </div>
    </div>
  </form>

  <script src="${pageContext.request.contextPath}/static/layui/layui.js"></script>
  <script>
    layui.use(['form', 'jquery', 'layer'], function(){
      var form = layui.form;
      var $ = layui.jquery;
      var layer = layui.layer;

      // 自定义验证规则 - 确认密码
      form.verify({
        confirmPassword: function(value){
          if($('input[name=newPassword]').val() !== value){
            return '两次输入的密码不一致';
          }
        }
      });

      // 取消按钮点击事件 - 关闭弹窗
      $('#cancelBtn').click(function(){
        var index = parent.layer.getFrameIndex(window.name);
        parent.layer.close(index);
      });

      // 表单提交
      form.on('submit(password-submit)', function(data){

        $.ajax({
          url: '../update-password',
          type: 'POST',
          data: {
            oldPassword: data.field.oldPassword,
            newPassword: data.field.newPassword,
          },
          success: function(res){
            if(res.code === 0){
              layer.msg('密码修改成功', {icon: 1}, function(){
                // 关闭当前弹层并刷新父页面
                var index = parent.layer.getFrameIndex(window.name);
                parent.layer.close(index);
              });
            } else {
              layer.msg(res.msg || '密码修改失败', {icon: 2});
            }
          },
          error: function(){
            layer.msg('请求失败，请稍后重试', {icon: 2});
          }
        });
        return false;
      });

      // 强制渲染表单元素
      $(function(){
        form.render();
      });
    });
  </script>
</div>