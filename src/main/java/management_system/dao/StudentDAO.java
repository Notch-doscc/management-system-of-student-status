package management_system.dao;

import management_system.model.Student;
import management_system.DatabaseConnectionTest;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

public class StudentDAO {
    private static final String TABLE_NAME = "student";



    public List<Student> searchStudents(int pageNum, int pageSize, String studentNo, String name, String className) throws SQLException {
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;
        List<Student> students = new ArrayList<>();

        try {
            conn = DatabaseConnectionTest.method();
            StringBuilder sql = new StringBuilder("SELECT student_id, name, gender, age, class, status FROM " + TABLE_NAME + " WHERE 1=1");

            // 动态构建查询条件
            if (studentNo != null && !studentNo.isEmpty()) {
                sql.append(" AND student_id LIKE ?");
            }
            if (name != null && !name.isEmpty()) {
                sql.append(" AND name LIKE ?");
            }
            if (className != null && !className.isEmpty()) {
                sql.append(" AND class = ?");
            }

            sql.append(" LIMIT ?, ?");

            ps = conn.prepareStatement(sql.toString());

            // 设置参数
            int paramIndex = 1;
            if (studentNo != null && !studentNo.isEmpty()) {
                ps.setString(paramIndex++, "%" + studentNo + "%");
            }
            if (name != null && !name.isEmpty()) {
                ps.setString(paramIndex++, "%" + name + "%");
            }
            if (className != null && !className.isEmpty()) {
                ps.setString(paramIndex++, className);
            }

            ps.setInt(paramIndex++, (pageNum - 1) * pageSize);
            ps.setInt(paramIndex, pageSize);

            rs = ps.executeQuery();
            while (rs.next()) {
                students.add(mapRowToStudent(rs));
            }
        } finally {
            // 保持原有资源关闭逻辑
            if (rs != null) try { rs.close(); } catch (SQLException e) { e.printStackTrace(); }
            if (ps != null) try { ps.close(); } catch (SQLException e) { e.printStackTrace(); }
            if (conn != null) try { conn.close(); } catch (SQLException e) { e.printStackTrace(); }
        }
        return students;
    }

    /**
     * 新增：带条件的总数统计
     */
    public int getSearchCount(String studentNo, String name, String className) throws SQLException {
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            conn = DatabaseConnectionTest.method();
            StringBuilder sql = new StringBuilder("SELECT COUNT(*) FROM " + TABLE_NAME + " WHERE 1=1");

            // 动态构建查询条件（与searchStudents保持一致）
            if (studentNo != null && !studentNo.isEmpty()) {
                sql.append(" AND student_id LIKE ?");
            }
            if (name != null && !name.isEmpty()) {
                sql.append(" AND name LIKE ?");
            }
            if (className != null && !className.isEmpty()) {
                sql.append(" AND class = ?");
            }

            ps = conn.prepareStatement(sql.toString());

            // 设置参数
            int paramIndex = 1;
            if (studentNo != null && !studentNo.isEmpty()) {
                ps.setString(paramIndex++, "%" + studentNo + "%");
            }
            if (name != null && !name.isEmpty()) {
                ps.setString(paramIndex++, "%" + name + "%");
            }
            if (className != null && !className.isEmpty()) {
                ps.setString(paramIndex, className);
            }

            rs = ps.executeQuery();
            return rs.next() ? rs.getInt(1) : 0;
        } finally {
            // 保持原有资源关闭逻辑
            if (rs != null) rs.close();
            if (ps != null) ps.close();
            if (conn != null) conn.close();
        }
    }


    public boolean deleteStudent(String studentId) throws SQLException {
        String sql = "DELETE FROM student WHERE student_id = ?";
        try (Connection conn = DatabaseConnectionTest.method();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setString(1, studentId);
            return pstmt.executeUpdate() > 0;
        }
    }

    public boolean updateStudent(Student student) throws SQLException {
        String sql = "UPDATE student SET name = ?, gender = ?, age = ?, class = ?, status = ? WHERE student_id = ?";
        try (Connection conn = DatabaseConnectionTest.method();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {

            pstmt.setString(1, student.getName());
            pstmt.setString(2, student.getGender());
            pstmt.setString(3, student.getAge());
            pstmt.setString(4, student.getClassName());
            pstmt.setString(5, student.getStatus());
            pstmt.setString(6, student.getStudent_id());

            int affectedRows = pstmt.executeUpdate();
            return affectedRows > 0;  // 返回是否成功更新
        }
    }


    public boolean studentExists(String studentId) throws SQLException {
        String sql = "SELECT COUNT(*) FROM student WHERE student_id = ?";
        try (Connection conn = DatabaseConnectionTest.method();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {

            pstmt.setString(1, studentId);
            try (ResultSet rs = pstmt.executeQuery()) {
                if (rs.next()) {
                    return rs.getInt(1) > 0;  // 如果计数>0则表示存在
                }
            }
        }
        return false;
    }


    public boolean addStudent(Student student) throws SQLException {
        Connection conn = null;
        PreparedStatement ps = null;

        try {
            conn = DatabaseConnectionTest.method();
            String sql = "INSERT INTO student (student_id, name, gender, age, class, status) " +
                    "VALUES (?, ?, ?, ?, ?, ?)";

            ps = conn.prepareStatement(sql);
            ps.setString(1, student.getStudent_id());
            ps.setString(2, student.getName());
            ps.setString(3, student.getGender());
            ps.setString(4, student.getAge());
            ps.setString(5, student.getClassName());
            ps.setString(6, student.getStatus());

            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            System.out.println(e.getErrorCode());
            // 处理学号重复的情况
            if(e.getErrorCode() == 1062) { // MySQL duplicate key error code

                return false;
            }
            throw e;
        } finally {
            if (ps != null) ps.close();
            if (conn != null) conn.close();
        }
    }

    private Student mapRowToStudent(ResultSet rs) throws SQLException {
        Student student = new Student();
        student.setStudent_id(rs.getString("student_id"));
        student.setName(rs.getString("name"));
        student.setGender(rs.getString("gender"));
        student.setAge(rs.getString("age"));
        student.setClassName(rs.getString("class"));
        student.setStatus(rs.getString("status"));
        return student;
    }
}