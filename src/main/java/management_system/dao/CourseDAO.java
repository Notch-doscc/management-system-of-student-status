package management_system.dao;

import management_system.model.Course;
import java.sql.SQLException;
import java.util.List;

public interface CourseDAO {
    // 多条件分页查询课程
    List<Course> searchCoursesByConditions(String courseName, String teacherName,
                                           String courseTime, String location,
                                           int offset, int limit) throws SQLException;

    // 多条件总数统计
    int countCoursesByConditions(String courseName, String teacherName,
                                 String courseTime, String location) throws SQLException;
}