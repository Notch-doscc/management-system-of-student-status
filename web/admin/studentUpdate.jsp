<%@ page contentType="text/html;charset=UTF-8" %>
<head><link rel="stylesheet" href="${pageContext.request.contextPath}/static/layui/css/layui.css"></head>
<div class="stu-form-isolation">
  <style>
    /* 严格样式隔离 */
    .stu-form-isolation {
      padding: 20px;
      background: #fff;
    }
    .stu-form-isolation .layui-form-label {
      width: 120px;
      color: #333;
    }
    .stu-form-isolation .layui-input-block {
      margin-left: 150px;
    }
    /* 下拉框隔离样式 */
    .stu-form-isolation .layui-form-select dl {
      top: 42px;
      border-radius: 0;
      box-shadow: none;
    }
    /* 按钮组隔离 */
    .stu-form-isolation .layui-btn-container {
      padding-left: 150px;
    }
  </style>

  <form class="layui-form stu-form" lay-filter="stu-form-filter">
    <div class="layui-form-item">
      <label class="layui-form-label">学号</label>
      <div class="layui-input-block">
        <input type="text" name="student_id" required
               lay-verify="required|stuNo"
               placeholder="8位数字"
               autocomplete="off"
               class="layui-input">
      </div>
    </div>

    <div class="layui-form-item">
      <label class="layui-form-label">姓名</label>
      <div class="layui-input-block">
        <input type="text" name="name" required
               lay-verify="required"
               placeholder="请输入姓名"
               autocomplete="off"
               class="layui-input">
      </div>
    </div>

    <div class="layui-form-item">
      <label class="layui-form-label">性别</label>
      <div class="layui-input-block">
        <select name="gender" lay-verify="required" lay-search>
          <option value="">请选择</option>
          <option value="男">男</option>
          <option value="女">女</option>
        </select>
      </div>
    </div>

    <div class="layui-form-item">
      <label class="layui-form-label">年龄</label>
      <div class="layui-input-block">
        <input type="number" name="age"
               lay-verify="number"
               placeholder="请输入年龄"
               autocomplete="off"
               class="layui-input">
      </div>
    </div>

    <div class="layui-form-item">
      <label class="layui-form-label">班级</label>
      <div class="layui-input-block">
        <input type="text" name="className"
               lay-verify="required"
               placeholder="请输入班级"
               autocomplete="off"
               class="layui-input">
      </div>
    </div>

    <div class="layui-form-item">
      <label class="layui-form-label">在籍状态</label>
      <div class="layui-input-block">
        <select name="status" lay-verify="required">
          <option value="在籍">在籍</option>
          <option value="非在籍">非在籍</option>
        </select>
      </div>
    </div>

    <div class="layui-form-item">
      <div class="layui-input-block stu-btn-group">
        <button class="layui-btn" lay-submit lay-filter="stu-submit">修改</button>
        <button type="reset" class="layui-btn layui-btn-primary">重置</button>
      </div>
    </div>
  </form>

  <script src="${pageContext.request.contextPath}/static/layui/layui.js"></script>
  <script>
    var currentClassName = '';
    window.initFormData = function(data) {
      layui.use(['form'], function(){
        currentClassName = data.className;
        var form = layui.form;
        // 填充表单数据
        form.val('stu-form-filter', {
          "student_id": data.student_id,
          "name": data.name,
          "gender": data.gender,
          "age": data.age,
          "className": data.className,
          "status": data.status
        });
        // 重新渲染表单
        form.render();
      });
    };
    layui.use(['form', 'jquery', 'layer'], function(){
      var form = layui.form;
      var $ = layui.jquery;
      var layer = layui.layer;



      // 自定义验证规则
      form.verify({
        stuNo: function(value){
          if(!/^\d{8}$/.test(value)){
            return '学号必须为8位数字';
          }
        }
      });


      // 表单提交
      form.on('submit(stu-submit)', function(data){
        $.ajax({
          url: '../student/update',
          type: 'POST',
          contentType: 'application/json; charset=UTF-8',
          data: JSON.stringify(data.field),
          success: function(res){
            if(res.success){
              layer.msg(res.message, {icon: 1});
              // 关闭当前弹层并刷新父页面表格
              var index = parent.layer.getFrameIndex(window.name);
              parent.layer.close(index);
              parent.layui.table.reload('stu-data-table');
            } else {
              layer.msg(res.message || '修改失败', {icon: 2});
            }
          },
          error: function(res){
            layer.msg('修改失败', {icon: 2});
          }
        });
        return false;
      });

      // 强制渲染表单元素（解决下拉框问题）
      $(function(){
        form.render('select');
      });
    });
  </script>
</div>