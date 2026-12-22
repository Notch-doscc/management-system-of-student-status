<%@ page contentType="text/html;charset=UTF-8" %>
<head>
  <link rel="stylesheet" href="${pageContext.request.contextPath}/static/layui/css/layui.css">
</head>
<div class="course-add-container">
  <style>
    .course-add-container {
      padding: 20px;
      max-width: 600px;
      margin: 0 auto;
    }
    .layui-form-item {
      display: flex;
      align-items: center;
      margin-bottom: 15px;
    }
    .layui-form-label {
      width: 80px !important;  /* 减少标签宽度 */
      padding-right: 5px;      /* 调整标签与输入框间距 */
      text-align: right;
    }
    .layui-input-block {
      margin-left: 20px !important;  /* 与标签宽度保持10px间距 */
      flex: 1;
    }
    .action-btns {
      text-align: center;
      margin-top: 25px;
    }
    .datetime-container {
      display: flex;
      align-items: center;
    }
    .datetime-container select {
      width: 100px;
      height: 36px;
    }
    .datetime-container .time-input {
      width: 80px;
      margin: 0 5px;
      height: 36px;
    }
    .layui-form-mid {
      padding: 0 5px;
    }
  </style>

  <form class="layui-form" lay-filter="course-edit-form">
    <!-- 课程名称 -->
    <div class="layui-form-item">
      <label class="layui-form-label">课程名称</label>
      <div class="layui-input-block">
        <input type="text" name="course_name" lay-verify="required"
               placeholder="请输入课程名称" autocomplete="off" class="layui-input">
      </div>
    </div>

    <!-- 教师姓名 -->
    <div class="layui-form-item">
      <label class="layui-form-label">授课教师</label>
      <div class="layui-input-block">
        <input type="text" name="teacher_name"
               placeholder="留空表示未分配" autocomplete="off" class="layui-input">
      </div>
    </div>

    <!-- 上课时间 -->
    <div class="layui-form-item">
      <label class="layui-form-label">上课时间</label>
      <div class="layui-input-block">
        <div class="datetime-container">
          <select name="weekday" lay-verify="required" class="layui-input">
            <option value="">选择星期</option>
            <option value="1">周一</option>
            <option value="2">周二</option>
            <option value="3">周三</option>
            <option value="4">周四</option>
            <option value="5">周五</option>
            <option value="6">周六</option>
            <option value="7">周日</option>
          </select>
          <span class="layui-form-mid">时间:</span>
          <input type="text" name="start_time" placeholder="开始时间" autocomplete="off" class="layui-input time-input">
          <span class="layui-form-mid">至</span>
          <input type="text" name="end_time" placeholder="结束时间" autocomplete="off" class="layui-input time-input">
        </div>
      </div>
    </div>

    <!-- 上课地点 -->
    <div class="layui-form-item">
      <label class="layui-form-label">上课地点</label>
      <div class="layui-input-block">
        <input type="text" name="location"
               placeholder="请输入上课地点" autocomplete="off" class="layui-input">
      </div>
    </div>


    <!-- 提交按钮 -->
    <div class="action-btns">
      <button class="layui-btn layui-btn-normal" lay-submit lay-filter="save-btn">保存</button>
      <button type="button" class="layui-btn layui-btn-primary" id="cancel-btn">取消</button>
    </div>
  </form>

  <script src="${pageContext.request.contextPath}/static/layui/layui.js"></script>
  <script>
    // 存储当前课程数据
    var currentCourseData = {};

    // 课程表单初始化函数
    window.initCourseForm = function(data) {
      layui.use(['form','layer', 'jquery', 'laydate'], function(){
        var form = layui.form;
        var $ = layui.$;
        var laydate = layui.laydate;

        // 1. 准备课程基础数据
        var formData = {
          course_name: data.courseName,
          teacher_name: data.teacherName ?? "",
          location: data.location
        };

        // 添加星期转换函数
        function getWeekdayValue(weekdayStr) {
          var weekMap = {
            '周日': 0, '星期日': 0,
            '周一': 1, '星期一': 1,
            '周二': 2, '星期二': 2,
            '周三': 3, '星期三': 3,
            '周四': 4, '星期四': 4,
            '周五': 5, '星期五': 5,
            '周六': 6, '星期六': 6
          };
          return weekMap[weekdayStr] !== undefined ? weekMap[weekdayStr] : -1;
        }

        // 修改后的解析逻辑
        if(data.courseTime) {
          var timeParts = data.courseTime.trim().split(/\s+/);
          if(timeParts.length === 2) {
            formData.weekday = getWeekdayValue(timeParts[0]);
            var timeRange = timeParts[1].split('-');
            if(timeRange.length === 2 &&
                    /^([01]?[0-9]|2[0-3]):[0-5][0-9]$/.test(timeRange[0]) &&
                    /^([01]?[0-9]|2[0-3]):[0-5][0-9]$/.test(timeRange[1])) {
              formData.start_time = timeRange[0];
              formData.end_time = timeRange[1];
            } else {
              console.error('时间格式错误:', data.courseTime);
            }
          } else {
            console.error('课程时间格式错误:', data.courseTime);
          }
        }

        // 2. 填充基础表单
        form.val('course-edit-form', formData);

        // 3. 渲染时间选择器
        laydate.render({
          elem: '.time-input',
          type: 'time',
          format: 'HH:mm',
          btns: ['confirm']
        });

        // 4. 重新渲染表单元素
        form.render();
      });
    };




    layui.use(['form', 'layer', 'laydate', 'jquery'], function(){
      var form = layui.form;
      var layer = layui.layer;
      var laydate = layui.laydate;
      var $ = layui.jquery;

      // 渲染时间选择器（仅时间）
      laydate.render({
        elem: '.time-input',
        type: 'time',
        format: 'HH:mm',
        btns: ['confirm']
      });

      // 表单提交处理
      form.on('submit(save-btn)', function(data){
        // 组合上课时间格式：周四 14:00-15:00
        var courseTime = getWeekdayName(data.field.weekday) + ' ' +
                data.field.start_time + '-' + data.field.end_time;
        data.field.course_time = courseTime;



        $.ajax({
          url: '../course/edit',
          type: 'POST',
          contentType: 'application/json',
          data: JSON.stringify(data.field),
          success: function(res) {
            if(res.code === 0) {
              layer.msg('保存成功', {icon: 1});
              // 成功后关闭当前弹窗
              var index = parent.layer.getFrameIndex(window.name);
              parent.layer.close(index);
              parent.layui.table.reload('course-data-table');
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

      // 辅助函数：获取星期名称
      function getWeekdayName(value) {
        var weekdays = ['', '周一', '周二', '周三', '周四', '周五', '周六', '周日'];
        return weekdays[value] || '';
      }

      // 取消按钮
      $('#cancel-btn').on('click', function(){
        var index = parent.layer.getFrameIndex(window.name);
        parent.layer.close(index);
      });
    });
  </script>
</div>