package management_system.model;

public class Student {
    private String student_id;  // 学号
    private String name;      // 姓名
    private String gender;    // 性别（枚举：男/女）
    private String age;          // 年龄
    private String className; // 班级
    private String status;    // 状态（枚举：在籍/非在籍）

    // 无参构造
    public Student() {}

    // 全参构造
    public Student(String student_id, String name, String gender,
                   String age, String className, String status) {
        this.student_id = student_id;
        this.name = name;
        this.gender = gender;
        this.age = age;
        this.className = className;
        this.status = status;
    }

    // Getter和Setter方法
    public String getStudent_id() {
        return student_id;
    }

    public void setStudent_id(String student_id) {
        this.student_id = student_id;
    }

    public String getName() {
        return name;
    }

    public void setName(String name) {
        this.name = name;
    }

    public String getGender() {
        return gender;
    }

    public void setGender(String gender) {
        this.gender = gender;
    }

    public String getAge() {
        return age;
    }

    public void setAge(String age) {
        this.age = age;
    }

    public String getClassName() {
        return className;
    }

    public void setClassName(String className) {
        this.className = className;
    }

    public String getStatus() {
        return status;
    }

    public void setStatus(String status) {
        this.status = status;
    }

    @Override
    public String toString() {
        return "Student{" +
                "student_id='" + student_id + '\'' +
                ", name='" + name + '\'' +
                ", gender='" + gender + '\'' +
                ", age=" + age +
                ", className='" + className + '\'' +
                ", status='" + status + '\'' +
                '}';
    }
}