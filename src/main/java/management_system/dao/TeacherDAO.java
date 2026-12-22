package management_system.dao;

import management_system.model.Teacher;
import java.util.List;
import java.util.Map;

public interface TeacherDAO {
    /**
     * 分页查询教师列表
     * @param params 查询参数(teacherId, name, courseName)
     * @param page 当前页码
     * @param pageSize 每页记录数
     * @return 教师列表
     */
    List<Teacher> getTeachersByPage(Map<String, Object> params, int page, int pageSize);

    /**
     * 获取符合条件的教师总数(用于分页)
     * @param params 查询参数
     * @return 总记录数
     */
    int getTeacherCount(Map<String, Object> params);
}