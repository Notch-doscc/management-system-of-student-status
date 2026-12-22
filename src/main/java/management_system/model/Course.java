package management_system.model;

public class Course {
    private String courseName;   // 课程名称
    private String teacherName;  // 教师姓名
    private String courseTime;   // 上课时间
    private String location;     // 上课地点

    // 无参构造
    public Course() {}

    // 全参构造
    public Course(String courseName, String teacherName,
                  String courseTime, String location) {
        this.courseName = courseName;
        this.teacherName = teacherName;
        this.courseTime = courseTime;
        this.location = location;
    }

    // Getter和Setter
    public String getCourseName() { return courseName; }
    public void setCourseName(String courseName) { this.courseName = courseName; }
    public String getTeacherName() { return teacherName; }
    public void setTeacherName(String teacherName) { this.teacherName = teacherName; }
    public String getCourseTime() { return courseTime; }
    public void setCourseTime(String courseTime) { this.courseTime = courseTime; }
    public String getLocation() { return location; }
    public void setLocation(String location) { this.location = location; }
}