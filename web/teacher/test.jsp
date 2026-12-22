<%@ page contentType="text/html;charset=UTF-8" %>
<div class="course-schedule-container">
    <style>
        /* 样式隔离 */
        .course-schedule-container {
            padding: 20px;
            background: #fff;
        }

        .course-table {
            width: 100%;
            border-collapse: collapse;
            margin-top: 20px;
        }

        .course-table th, .course-table td {
            border: 1px solid #e6e6e6;
            padding: 8px;
            text-align: center;
            height: 60px;
            position: relative;
        }

        .course-table th {
            background-color: #f8f8f8;
            font-weight: bold;
        }

        .time-header {
            background-color: #f2f2f2 !important;
            width: 100px;
        }

        .break-row {
            background-color: #f5f5f5 !important;
            height: 10px !important;
            font-size: 12px;
            color: #999;
        }

        .course-cell {
            height: 100%;
            display: flex;
            flex-direction: column;
            justify-content: center;
        }

        .course-name {
            font-weight: bold;
            margin-bottom: 3px;
        }

        .teacher-name {
            font-size: 12px;
            color: #666;
        }
    </style>

    <!-- 工具栏 -->
    <div class="layui-form toolbar">
        <div class="layui-form-item">
            <div class="layui-inline">
                <label class="layui-form-label">学期选择</label>
                <div class="layui-input-inline">
                    <select name="term" lay-filter="term-select">
                        <option value="">请选择学期</option>
                        <option value="2025-1">2025学年第一学期</option>
                        <option value="2025-2">2025学年第二学期</option>
                    </select>
                </div>
            </div>
            <div class="layui-inline">
                <button class="layui-btn layui-btn-normal" id="refresh-btn">刷新</button>
                <button class="layui-btn" id="print-btn">打印课表</button>
            </div>
        </div>
    </div>

    <!-- 课程表主体 -->
    <div class="course-table-wrapper">
        <table class="course-table">
            <thead>
            <tr>
                <th class="time-header">时间</th>
                <th>星期一</th>
                <th>星期二</th>
                <th>星期三</th>
                <th>星期四</th>
                <th>星期五</th>
                <th>星期六</th>
                <th>星期日</th>
            </tr>
            </thead>
            <tbody>
            <!-- 上午课程 -->
            <tr>
                <td class="time-header">8:30-9:15</td>
                <td><div class="course-cell"><span class="course-name">高等数学</span><span class="teacher-name">张老师</span></div></td>
                <td></td>
                <td><div class="course-cell"><span class="course-name">大学英语</span><span class="teacher-name">李老师</span></div></td>
                <td></td>
                <td><div class="course-cell"><span class="course-name">计算机基础</span><span class="teacher-name">王老师</span></div></td>
                <td></td>
                <td></td>
            </tr>
            <tr>
                <td class="time-header">9:20-10:05</td>
                <td><div class="course-cell"><span class="course-name">高等数学</span><span class="teacher-name">张老师</span></div></td>
                <td><div class="course-cell"><span class="course-name">线性代数</span><span class="teacher-name">赵老师</span></div></td>
                <td><div class="course-cell"><span class="course-name">大学英语</span><span class="teacher-name">李老师</span></div></td>
                <td></td>
                <td><div class="course-cell"><span class="course-name">计算机基础</span><span class="teacher-name">王老师</span></div></td>
                <td></td>
                <td></td>
            </tr>
            <tr>
                <td class="time-header">10:25-11:10</td>
                <td></td>
                <td><div class="course-cell"><span class="course-name">线性代数</span><span class="teacher-name">赵老师</span></div></td>
                <td></td>
                <td><div class="course-cell"><span class="course-name">体育</span><span class="teacher-name">刘老师</span></div></td>
                <td></td>
                <td></td>
                <td></td>
            </tr>
            <tr>
                <td class="time-header">11:15-12:00</td>
                <td></td>
                <td><div class="course-cell"><span class="course-name">线性代数</span><span class="teacher-name">赵老师</span></div></td>
                <td></td>
                <td><div class="course-cell"><span class="course-name">体育</span><span class="teacher-name">刘老师</span></div></td>
                <td></td>
                <td></td>
                <td></td>
            </tr>

            <!-- 午休 -->
            <tr>
                <td class="break-row" colspan="8">午休</td>
            </tr>

            <!-- 下午课程 -->
            <tr>
                <td class="time-header">13:40-14:25</td>
                <td><div class="course-cell"><span class="course-name">数据结构</span><span class="teacher-name">陈老师</span></div></td>
                <td></td>
                <td><div class="course-cell"><span class="course-name">操作系统</span><span class="teacher-name">吴老师</span></div></td>
                <td></td>
                <td></td>
                <td></td>
                <td></td>
            </tr>
            <tr>
                <td class="time-header">14:30-15:15</td>
                <td><div class="course-cell"><span class="course-name">数据结构</span><span class="teacher-name">陈老师</span></div></td>
                <td></td>
                <td><div class="course-cell"><span class="course-name">操作系统</span><span class="teacher-name">吴老师</span></div></td>
                <td></td>
                <td></td>
                <td></td>
                <td></td>
            </tr>
            <tr>
                <td class="time-header">15:35-16:20</td>
                <td></td>
                <td><div class="course-cell"><span class="course-name">数据库原理</span><span class="teacher-name">郑老师</span></div></td>
                <td></td>
                <td><div class="course-cell"><span class="course-name">计算机网络</span><span class="teacher-name">林老师</span></div></td>
                <td></td>
                <td></td>
                <td></td>
            </tr>
            <tr>
                <td class="time-header">16:25-17:10</td>
                <td></td>
                <td><div class="course-cell"><span class="course-name">数据库原理</span><span class="teacher-name">郑老师</span></div></td>
                <td></td>
                <td><div class="course-cell"><span class="course-name">计算机网络</span><span class="teacher-name">林老师</span></div></td>
                <td></td>
                <td></td>
                <td></td>
            </tr>

            <!-- 晚休 -->
            <tr>
                <td class="break-row" colspan="8">晚休</td>
            </tr>

            <!-- 晚上课程 -->
            <tr>
                <td class="time-header">18:20-19:05</td>
                <td></td>
                <td></td>
                <td></td>
                <td></td>
                <td><div class="course-cell"><span class="course-name">选修课</span><span class="teacher-name">周老师</span></div></td>
                <td></td>
                <td></td>
            </tr>
            <tr>
                <td class="time-header">19:10-19:55</td>
                <td></td>
                <td></td>
                <td></td>
                <td></td>
                <td><div class="course-cell"><span class="course-name">选修课</span><span class="teacher-name">周老师</span></div></td>
                <td></td>
                <td></td>
            </tr>
            <tr>
                <td class="time-header">20:15-21:00</td>
                <td></td>
                <td></td>
                <td></td>
                <td></td>
                <td></td>
                <td></td>
                <td></td>
            </tr>
            </tbody>
        </table>
    </div>


    <script>
        layui.use(['table', 'form', 'jquery'], function(){
            var table = layui.table;
            var $ = layui.$;
            var form = layui.form;

            // 学期选择
            form.on('select(term-select)', function(data){
                loadCourseSchedule(data.value);
            });

            // 刷新按钮
            $('#refresh-btn').on('click', function(){
                var term = $('select[name="term"]').val();
                if(term) {
                    loadCourseSchedule(term);
                } else {
                    layer.msg('请先选择学期', {icon: 2});
                }
            });

            // 打印按钮
            $('#print-btn').on('click', function(){
                window.print();
            });

            // 加载课程表数据
            function loadCourseSchedule(term) {
                layer.load(1);
                $.ajax({
                    url: '../course/schedule',
                    type: 'GET',
                    data: {term: term},
                    success: function(res) {
                        layer.closeAll('loading');
                        if(res.code === 0) {
                            // 这里应该根据返回的数据更新课程表
                            layer.msg('课表加载成功', {icon: 1});
                        } else {
                            layer.msg(res.msg || '课表加载失败', {icon: 2});
                        }
                    },
                    error: function() {
                        layer.closeAll('loading');
                        layer.msg('请求异常，请检查网络连接', {icon: 2});
                    }
                });
            }
        });
    </script>
</div>