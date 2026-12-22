# 学籍管理系统

一个基于 Java Web 技术栈实现的学籍信息管理系统。系统采用经典的三层架构（Servlet + JSP + DAO），支持管理员、教师、学生三种角色，提供学籍、教师、课程等信息的在线管理与维护，并集成邮箱验证码用于注册、找回密码与账号安全设置。

## 功能特性

- **用户体系**：登录、注册、退出登录，基于 Session 的会话管理（有效期 6 小时）
- **邮箱验证**：注册、找回密码、修改邮箱 / 密码均通过邮箱验证码校验，验证码 1 分钟有效且带发送频率限制
- **角色权限**：管理员、教师、学生三种角色，登录后进入各自独立的角色首页与功能页面
- **学生管理**：学生信息的增删改查，支持按学号、姓名、班级条件筛选与分页查询
- **教师管理**：教师信息的增删改查
- **课程管理**：课程信息的分页查询与条件筛选（课程名、教师、时间、地点）
- **个人中心**：查看和修改个人资料、密码、邮箱
- **前后端交互**：基于 Ajax + JSON 的异步请求，前端使用 Layui 框架构建界面

## 技术栈

| 分类 | 技术 |
| --- | --- |
| 编程语言 | Java 8 |
| Web 层 | Servlet 4.0、JSP |
| 构建工具 | Maven |
| 数据库 | MySQL 8.0 |
| 持久层 | JDBC、MyBatis 3.5.6 |
| 前端 | Layui、HTML、JavaScript、Ajax、JSON |
| 邮件服务 | JavaMail（SMTP over SSL） |
| JSON 处理 | Jackson、org.json |
| 开发工具 | IntelliJ IDEA |

## 项目结构

```
management_system_of_student_status/
├── pom.xml                          # Maven 依赖配置
├── src/
│   └── main/
│       ├── java/management_system/
│       │   ├── model/               # 实体类：Student、Teacher、Course、User
│       │   ├── dao/                 # 数据访问层：StudentDAO、CourseDAO、TeacherDAO
│       │   ├── *Servlet.java        # 控制层：登录、注册、邮件、各信息管理接口
│       │   └── DatabaseConnectionTest.java  # 数据库连接工具
│       └── resources/
├── web/
│   ├── index.jsp                    # 系统入口（角色选择）
│   ├── login.jsp / register.jsp / forgot.jsp
│   ├── admin/                       # 管理员页面
│   ├── teacher/                     # 教师页面
│   ├── student/                     # 学生页面
│   └── static/                      # Layui 静态资源
└── environment/                     # 配套运行环境
    ├── Apache Tomcat 8.5/           # 绿色版 Tomcat，无需安装
    │   ├── bin/startup.bat          # Windows 启动脚本
    │   ├── conf/                    # 配置文件（端口 8080）
    │   ├── lib/                     # 运行依赖的 jar 包
    │   └── webapps/                 # 应用部署目录
    └── management_system.sql        # 数据库建表 + 初始数据脚本
```

## 数据库设计

数据库名为 `management_system`，主要数据表如下：

| 表名 | 说明 | 主要字段 |
| --- | --- | --- |
| `users` | 用户账号 | `user_id`、`username`、`password`、`email`、`user_group`、`created_at`、`updated_at` |
| `student` | 学生信息 | `student_id`、`name`、`gender`、`age`、`class`、`status` |
| `teacher` | 教师信息 | `teacher_id`、`teacher_name`、`courses_taught` |
| `courses` | 课程信息 | `course_name`、`teacher_name`、`course_time`、`location` |

其中 `user_group` 用于区分角色，取值为 `admin`、`teacher`、`student`。

## 环境要求

- JDK 1.8 及以上
- Maven 3.x
- MySQL 8.0
- Tomcat 8.5（项目 `environment` 目录已附带绿色版，无需单独安装）
- IntelliJ IDEA（可选）

## 配套运行环境

项目 `environment` 目录里附带了开箱即用的运行资源，方便直接部署：

- **Apache Tomcat 8.5**：绿色版，解压即用，默认端口 `8080`，启动脚本为 `bin/startup.bat`（Windows）。其 `lib` 目录已放入项目所需的 MySQL 驱动、Jackson、JavaMail 等 jar 包。
- **management_system.sql**：由 Navicat 导出的数据库脚本（MySQL 8.0），包含四张表的建表语句和初始数据。

## 快速开始

### 1. 导入数据库

用 MySQL 图形化工具（如 Navicat）或命令行，先创建名为 `management_system` 的数据库（字符集建议 `utf8mb4`），再导入 `environment/management_system.sql`：

```bash
# 命令行方式示例
mysql -u root -p -e "CREATE DATABASE management_system DEFAULT CHARACTER SET utf8mb4;"
mysql -u root -p management_system < environment/management_system.sql
```

脚本会自动建表并写入初始数据。

### 2. 修改配置

在 `src/main/java/management_system/DatabaseConnectionTest.java` 中，将数据库连接密码修改为你自己的 MySQL 密码（库名 `management_system`、用户名 `root` 一般无需改动）：

```java
private static final String JDBC_URL = "jdbc:mysql://localhost:3306/management_system"
        + "?useSSL=false&allowPublicKeyRetrieval=true"
        + "&zeroDateTimeBehavior=convertToNull&serverTimezone=UTC";
private static final String USERNAME = "root";
private static final String PASSWORD = "你的数据库密码";
```

如需使用邮箱验证码功能，还需要在 `src/main/java/management_system/JavaxJavaMailClient.java` 中配置发件邮箱、SMTP 服务器和邮箱授权码（当前代码使用 QQ 邮箱 SMTP，端口 465；授权码已移除，需自行填入）。

### 3. 构建与部署

```bash
# 使用 Maven 打包
mvn clean package
```

将项目部署到配套 Tomcat，二选一：

- **方式一**：把生成的 war 包复制到 `environment/Apache Tomcat 8.5/webapps/` 目录；
- **方式二**：在 IDEA 中配置 Tomcat，指向 `environment` 里的 Tomcat 目录运行项目。

双击 `environment/Apache Tomcat 8.5/bin/startup.bat` 启动 Tomcat，访问 `http://localhost:8080/student-manager/`（具体路径以你的部署上下文为准）即可进入系统。

### 4. 初始账号

SQL 脚本内置了三个测试账号，密码均为 `123456`：

| 用户名 | 角色 | 说明 |
| --- | --- | --- |
| `admin` | 管理员 | 可管理学生、教师、课程、用户 |
| `teacher` | 教师 | 可查看和管理教学相关信息 |
| `student` | 学生 | 可查看个人信息与课程 |

## 使用说明

1. 打开首页后选择对应角色入口，或直接进入登录页。
2. 使用上方初始账号登录，或在注册页面创建新账号（需填写邮箱验证码；注册用户默认角色为 `student`）。
3. 若需要新的管理员账号，可在数据库 `users` 表中将该用户的 `user_group` 设置为 `admin`。
4. 登录成功后，不同角色会进入各自的首页，可使用对应的管理功能。
5. 忘记密码时可在登录页点击"忘记密码"，通过邮箱验证码重置。

## 注意事项

> **上传仓库前请务必检查敏感信息！**
>
> 当前源码中数据库连接密码、邮箱地址及邮箱授权码是直接写在 Java 文件中的。将代码公开到 GitHub 前，建议：
> 1. 删除或修改上述文件中的真实密码、邮箱和授权码，避免账号泄露；
> 2. 更推荐的做法是把这些配置抽取到配置文件或环境变量中，并在 `.gitignore` 中忽略该文件；
> 3. 若密码曾经提交过，请及时修改对应密码 / 授权码。

## 许可证

本项目仅用于学习与课程实践，未经许可请勿用于商业用途。
