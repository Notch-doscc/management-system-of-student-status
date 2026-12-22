package management_system;
/*
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;

public class DatabaseConnectionTest {
    // MySQL 8.0+ 连接参数配置
    private static final String JDBC_URL = "jdbc:mysql://localhost:3306/login_system"
            + "?useSSL=false"
            + "&allowPublicKeyRetrieval=true"
            + "&serverTimezone=UTC";
    private static final String USERNAME = "root";
    private static final String PASSWORD = "123456";

    public static void main(String[] args) {
        // 1. 加载驱动（MySQL 8.0+可省略此步骤）
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
        } catch (ClassNotFoundException e) {
            System.err.println("JDBC驱动加载失败: " + e.getMessage());
            return;
        }


        // 2. 建立连接
        try (Connection connection = DriverManager.getConnection(JDBC_URL, USERNAME, PASSWORD)) {
            // 3. 验证连接
            if (connection.isValid(2)) {  // 2秒超时检测
                System.out.println("✅ 数据库连接成功");
                System.out.println("数据库版本: " + connection.getMetaData().getDatabaseProductVersion());
            } else {
                System.err.println("❌ 连接无效");
            }
        } catch (SQLException e) {
            System.err.println("数据库连接失败: " + e.getMessage());
            e.printStackTrace();
        }
    }
}*/

import java.sql.*;

public class DatabaseConnectionTest {
    // MySQL 8.0+ 连接参数配置
    private static final String JDBC_URL = "jdbc:mysql://localhost:3306/management_system"
            + "?useSSL=false"
            + "&allowPublicKeyRetrieval=true"
            + "&zeroDateTimeBehavior=convertToNull"
            + "&serverTimezone=UTC";
    private static final String USERNAME = "root";
    private static final String PASSWORD = "123456";

    public static void main(String[] args) throws SQLException {
        Connection c = method();


    }

    public static Connection method() throws SQLException {
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
        } catch (ClassNotFoundException e) {
            System.err.println("JDBC驱动加载失败: " + e.getMessage());

        }
        // 2. 建立连接
        Connection connection = DriverManager.getConnection(JDBC_URL, USERNAME, PASSWORD);
        System.out.println(connection);
        return connection;
    }
}