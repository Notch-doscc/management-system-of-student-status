package management_system.model;

/**
 * 用户实体类
 * 对应数据库中的users表
 */
public class User {
    // 用户ID
    private int userId;
    // 用户名
    private String username;
    // 邮箱
    private String email;
    // 用户组（管理员/教师/学生）
    private String userGroup;

    // 无参构造器
    public User() {
    }

    // 带参构造器
    public User(int userId, String username, String email, String userGroup) {
        this.userId = userId;
        this.username = username;
        this.email = email;
        this.userGroup = userGroup;
    }

    // Getter和Setter方法
    public int getUserId() {
        return userId;
    }

    public void setUserId(int userId) {
        this.userId = userId;
    }

    public String getUsername() {
        return username;
    }

    public void setUsername(String username) {
        this.username = username;
    }

    public String getEmail() {
        return email;
    }

    public void setEmail(String email) {
        this.email = email;
    }

    public String getUserGroup() {
        return userGroup;
    }

    public void setUserGroup(String userGroup) {
        this.userGroup = userGroup;
    }


    @Override
    public String toString() {
        return "User{" +
                "userId=" + userId +
                ", username='" + username + '\'' +
                ", email='" + email + '\'' +
                ", userGroup='" + userGroup + '\'' +
        '}';
    }
}