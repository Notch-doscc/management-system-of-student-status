package management_system.dao;

import management_system.DatabaseConnectionTest;
import management_system.dao.TeacherDAO;
import management_system.model.Teacher;
import java.sql.*;
import java.util.*;

public class TeacherDAOImpl implements TeacherDAO {

    // 以下是已实现的方法
    @Override
    public int getTeacherCount(Map<String, Object> params) {
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;
        int count = 0;

        try {
            conn = DatabaseConnectionTest.method();
            StringBuilder sql = new StringBuilder("SELECT COUNT(*) FROM teacher WHERE 1=1");

            // 动态构建查询条件
            if (params.containsKey("teacherId")) {
                sql.append(" AND teacher_id LIKE ?");
            }
            if (params.containsKey("name")) {
                sql.append(" AND teacher_name LIKE ?");
            }
            if (params.containsKey("courseName")) {
                sql.append(" AND courses_taught LIKE ?");
            }

            ps = conn.prepareStatement(sql.toString());
            int paramIndex = 1;

            if (params.containsKey("teacherId")) {
                ps.setString(paramIndex++, "%" + params.get("teacherId") + "%");
            }
            if (params.containsKey("name")) {
                ps.setString(paramIndex++, "%" + params.get("name") + "%");
            }
            if (params.containsKey("courseName")) {
                ps.setString(paramIndex++, "%" + params.get("courseName") + "%");
            }

            rs = ps.executeQuery();
            if (rs.next()) {
                count = rs.getInt(1);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            closeResources(conn, ps, rs);
        }
        return count;
    }

    @Override
    public List<Teacher> getTeachersByPage(Map<String, Object> params, int page, int pageSize) {
        List<Teacher> teachers = new ArrayList<>();
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            conn = DatabaseConnectionTest.method();
            StringBuilder sql = new StringBuilder("SELECT teacher_id, teacher_name, courses_taught FROM teacher WHERE 1=1");

            // 动态构建查询条件
            if (params.containsKey("teacherId")) {
                sql.append(" AND teacher_id LIKE ?");
            }
            if (params.containsKey("name")) {
                sql.append(" AND teacher_name LIKE ?");
            }
            if (params.containsKey("courseName")) {
                sql.append(" AND courses_taught LIKE ?");
            }

            // 添加分页
            sql.append(" LIMIT ?, ?");

            ps = conn.prepareStatement(sql.toString());
            int paramIndex = 1;

            // 设置查询条件参数
            if (params.containsKey("teacherId")) {
                ps.setString(paramIndex++, "%" + params.get("teacherId") + "%");
            }
            if (params.containsKey("name")) {
                ps.setString(paramIndex++, "%" + params.get("name") + "%");
            }
            if (params.containsKey("courseName")) {
                ps.setString(paramIndex++, "%" + params.get("courseName") + "%");
            }

            // 设置分页参数
            ps.setInt(paramIndex++, (page - 1) * pageSize); // OFFSET
            ps.setInt(paramIndex, pageSize); // LIMIT

            rs = ps.executeQuery();
            while (rs.next()) {
                Teacher teacher = new Teacher();
                teacher.setTeacher_id(rs.getString("teacher_id"));
                teacher.setTeacher_name(rs.getString("teacher_name"));
                // 处理课程字符串
                String coursesStr = rs.getString("courses_taught");
                teacher.setCourses_taught(coursesStr != null ?
                        Arrays.asList(coursesStr.split(",")) : new ArrayList<>());
                teachers.add(teacher);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            closeResources(conn, ps, rs);
        }
        return teachers;
    }

    private void closeResources(Connection conn, PreparedStatement ps, ResultSet rs) {
        try {
            if (rs != null) rs.close();
            if (ps != null) ps.close();
            if (conn != null) conn.close();
        } catch (SQLException e) {
            e.printStackTrace();
        }
    }
}