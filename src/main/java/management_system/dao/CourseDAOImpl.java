package management_system.dao;

import management_system.DatabaseConnectionTest;
import management_system.model.Course;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class CourseDAOImpl implements CourseDAO {

    @Override
    public int countCoursesByConditions(String courseName, String teacherName,
                                        String courseTime, String location) throws SQLException {
        Connection conn = DatabaseConnectionTest.method();
        StringBuilder sql = new StringBuilder("SELECT COUNT(*) FROM courses WHERE 1=1");

        // 动态拼接WHERE条件
        if (courseName != null && !courseName.isEmpty()) {
            sql.append(" AND course_name LIKE ?");
        }
        if (teacherName != null && !teacherName.isEmpty()) {
            sql.append(" AND teacher_name LIKE ?");
        }
        if (courseTime != null && !courseTime.isEmpty()) {
            sql.append(" AND course_time LIKE ?");
        }
        if (location != null && !location.isEmpty()) {
            sql.append(" AND location LIKE ?");
        }

        try (PreparedStatement pstmt = conn.prepareStatement(sql.toString())) {
            int paramIndex = 1;
            // 设置参数值
            if (courseName != null && !courseName.isEmpty()) {
                pstmt.setString(paramIndex++, "%" + courseName + "%");
            }
            if (teacherName != null && !teacherName.isEmpty()) {
                pstmt.setString(paramIndex++, "%" + teacherName + "%");
            }
            if (courseTime != null && !courseTime.isEmpty()) {
                pstmt.setString(paramIndex++, "%" + courseTime + "%");
            }
            if (location != null && !location.isEmpty()) {
                pstmt.setString(paramIndex++, "%" + location + "%");
            }

            try (ResultSet rs = pstmt.executeQuery()) {
                return rs.next() ? rs.getInt(1) : 0;
            }
        } finally {
            if (conn != null) conn.close();
        }
    }



    @Override
    public List<Course> searchCoursesByConditions(String courseName, String teacherName,
                                                  String courseTime, String location,
                                                  int offset, int limit) throws SQLException {
        Connection conn = DatabaseConnectionTest.method();
        StringBuilder sql = new StringBuilder(
                "SELECT course_name, teacher_name, course_time, location FROM courses WHERE 1=1");

        // 动态拼接WHERE条件
        if (courseName != null && !courseName.isEmpty()) {
            sql.append(" AND course_name LIKE ?");
        }
        if (teacherName != null && !teacherName.isEmpty()) {
            sql.append(" AND teacher_name LIKE ?");
        }
        if (courseTime != null && !courseTime.isEmpty()) {
            sql.append(" AND course_time LIKE ?");
        }
        if (location != null && !location.isEmpty()) {
            sql.append(" AND location LIKE ?");
        }
        sql.append(" ORDER BY course_name LIMIT ?, ?");

        List<Course> list = new ArrayList<>();
        try (PreparedStatement pstmt = conn.prepareStatement(sql.toString())) {
            int paramIndex = 1;
            // 设置搜索条件参数
            if (courseName != null && !courseName.isEmpty()) {
                pstmt.setString(paramIndex++, "%" + courseName + "%");
            }
            if (teacherName != null && !teacherName.isEmpty()) {
                pstmt.setString(paramIndex++, "%" + teacherName + "%");
            }
            if (courseTime != null && !courseTime.isEmpty()) {
                pstmt.setString(paramIndex++, "%" + courseTime + "%");
            }
            if (location != null && !location.isEmpty()) {
                pstmt.setString(paramIndex++, "%" + location + "%");
            }
            // 设置分页参数
            pstmt.setInt(paramIndex++, offset);
            pstmt.setInt(paramIndex++, limit);

            try (ResultSet rs = pstmt.executeQuery()) {
                while (rs.next()) {
                    Course course = new Course();
                    course.setCourseName(rs.getString("course_name"));
                    course.setTeacherName(rs.getString("teacher_name"));
                    course.setCourseTime(rs.getString("course_time"));
                    course.setLocation(rs.getString("location"));
                    list.add(course);
                }
            }
        } finally {
            if (conn != null) conn.close();
        }
        return list;
    }
}