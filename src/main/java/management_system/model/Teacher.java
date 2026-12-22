package management_system.model;

import java.util.List;

public class Teacher {
    private String teacher_id;
    private String teacher_name;
    private List<String> courses_taught;

    public Teacher() {}

    public Teacher(String teacher_id, String teacher_name, List<String> courses_taught) {
        this.teacher_id = teacher_id;
        this.teacher_name = teacher_name;
        this.courses_taught = courses_taught;
    }

    // Getters and Setters
    public String getTeacher_id() {
        return teacher_id;
    }

    public void setTeacher_id(String teacher_id) {
        this.teacher_id = teacher_id;
    }

    public String getTeacher_name() {
        return teacher_name;
    }

    public void setTeacher_name(String teacher_name) {
        this.teacher_name = teacher_name;
    }

    public List<String> getCourses_taught() {
        return courses_taught;
    }

    public void setCourses_taught(List<String> courses_taught) {
        this.courses_taught = courses_taught;
    }

    @Override
    public String toString() {
        return "Teacher{" +
                "teacher_id='" + teacher_id + '\'' +
                ", teacher_name='" + teacher_name + '\'' +
                ", courses_taught=" + courses_taught +
                '}';
    }
}