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
    .code-group {
      display: flex;
    }
    .code-input {
      flex: 1;
      margin-right: 10px;
    }
    /* 不可编辑样式 */
    input[readonly] {
      background-color: #f5f5f5;
      color: #999;
      cursor: not-allowed;
      border-color: #e6e6e6;
    }
  </style>

  <form class="layui-form model-form" lay-filter="email-form-filter">
    <!-- 旧邮箱（不可编辑） -->
    <div class="layui-form-item">
      <label class="layui-form-label">旧邮箱</label>
      <div class="layui-input-block">
        <input type="text" id="oldEmail" class="layui-input" readonly value="${user.email}">
      </div>
    </div>

    <!-- 验证码（输入框和按钮同行） -->
    <div class="layui-form-item">
      <label class="layui-form-label">验证码</label>
      <div class="layui-input-block code-group">
        <div class="code-input">
          <input type="text" name="code" lay-verify="required" placeholder="请输入验证码" class="layui-input">
        </div>
        <button type="button" id="sendCodeBtn" class="layui-btn">发送验证码</button>
      </div>
    </div>

    <!-- 新邮箱 -->
    <div class="layui-form-item">
      <label class="layui-form-label">新邮箱</label>
      <div class="layui-input-block">
        <input type="text" name="newEmail" lay-verify="required|email" placeholder="请输入新邮箱" class="layui-input">
      </div>
    </div>

    <!-- 提交按钮 -->
    <div class="layui-form-item">
      <div class="layui-input-block">
        <button class="layui-btn" lay-submit lay-filter="email-submit">确认修改</button>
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


      // 取消按钮点击事件 - 关闭弹窗
      $('#cancelBtn').click(function(){
        var index = parent.layer.getFrameIndex(window.name); //获取当前弹窗索引
        parent.layer.close(index); //关闭弹窗
      });

      // 发送验证码倒计时
      $('#sendCodeBtn').click(function(){
        var $btn = $(this);
        var countdown = 60;

        // 禁用按钮并开始倒计时
        $btn.prop('disabled', true).addClass('layui-btn-disabled');

        // 发送验证码请求
        $.ajax({
          url: '../EmailServlet',
          type: 'POST',
          data: {
            email: $('#oldEmail').val(),
            type: 'change_email'
          },
          success: function(res){
            if(res.code === 0){
              layer.msg('验证码已发送至您的邮箱');
              // 启动倒计时
              var timer = setInterval(function(){
                $btn.text(countdown + '秒后重发');
                if(countdown <= 0){
                  clearInterval(timer);
                  $btn.text('获取验证码')
                          .removeClass('layui-btn-disabled')
                          .prop('disabled', false);
                  countdown = 60;
                }
                countdown--;
              }, 1000);
            } else {
              layer.msg(res.msg || '验证码发送失败');
              $btn.text('发送验证码')
                      .removeClass('layui-btn-disabled')
                      .prop('disabled', false);
            }
          },
          error: function(){
            layer.msg('请求失败，请稍后重试');
            $btn.text('发送验证码')
                    .removeClass('layui-btn-disabled')
                    .prop('disabled', false);
          }
        });
      });

      // 表单提交
      form.on('submit(email-submit)', function(data){

        $.ajax({
          url: '../update-email',
          type: 'POST',
          data: {
            oldEmail: $('#oldEmail').val(),
            newEmail: data.field.newEmail,
            code: data.field.code  // 保持字段名一致
          },
          success: function(res){
            if(res.code === 0){
              layer.msg('邮箱修改成功', {icon: 1}, function(){
                // 关闭当前弹层并刷新父页面
                var index = parent.layer.getFrameIndex(window.name);
                parent.layer.close(index);
                parent.postMessage('refreshParent', '*'); // 通知父页面
                var index = parent.layer.getFrameIndex(window.name);
                parent.layer.close(index);
              });
            } else {
              layer.msg(res.msg || '邮箱修改失败', {icon: 2});
            }
          },
          error: function(){
            layer.msg('请求失败，请稍后重试', {icon: 2});
          }
        });
        return false;
      });

      function setEmail(email) {
        document.getElementById('oldEmail').value = email;
      }

      // 强制渲染表单元素
      $(function(){
        form.render();
      });
    });
  </script>
</div>