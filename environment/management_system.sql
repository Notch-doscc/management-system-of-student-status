/*
 Navicat Premium Dump SQL

 Source Server         : mysql
 Source Server Type    : MySQL
 Source Server Version : 80042 (8.0.42)
 Source Host           : localhost:3306
 Source Schema         : management_system

 Target Server Type    : MySQL
 Target Server Version : 80042 (8.0.42)
 File Encoding         : 65001

 Date: 10/06/2025 22:41:19
*/

SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;

-- ----------------------------
-- Table structure for courses
-- ----------------------------
DROP TABLE IF EXISTS `courses`;
CREATE TABLE `courses`  (
  `course_name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '课程名称',
  `teacher_name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '授课教师',
  `course_time` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '上课时间（如\"周一 9:00-11:00\"）',
  `location` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '上课地点'
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of courses
-- ----------------------------
INSERT INTO `courses` VALUES ('高级人才课程', '王伟', '周三 14:00-16:00', '教2-101');
INSERT INTO `courses` VALUES ('世界史', '李华', '周一 07:00-11:00', '教3-305');
INSERT INTO `courses` VALUES ('大学物理', '李华', '周二 13:30-15:30', '实1-101');
INSERT INTO `courses` VALUES ('量子力学', '李华', '周五 10:00-12:00', '实2-203');
INSERT INTO `courses` VALUES ('中国近代史', '王建国', '周四 08:00-10:00', '教3-412');
INSERT INTO `courses` VALUES ('马克思主义原理', '王建国', '周三 13:00-15:00', '教1-107');
INSERT INTO `courses` VALUES ('英语精读', '陈晓雯', '周一 14:00-16:00', '教2-206');
INSERT INTO `courses` VALUES ('英美文学', '陈晓雯', '周二 09:00-11:00', '教3-305');
INSERT INTO `courses` VALUES ('有机化学', '刘芳', '周四 10:00-12:00', '教3-102');
INSERT INTO `courses` VALUES ('分析化学', '刘芳', '周五 14:00-16:00', '教3-201');
INSERT INTO `courses` VALUES ('计算机基础', '赵志强', '周一 13:00-15:00', '计算机中心301');
INSERT INTO `courses` VALUES ('数据结构', '赵志强', '周三 09:00-11:00', '计算机中心412');
INSERT INTO `courses` VALUES ('微观经济学', '周婷婷', '周二 10:00-12:00', '教1-105');
INSERT INTO `courses` VALUES ('宏观经济学', '周婷婷', '周四 14:00-16:00', '教2-203');
INSERT INTO `courses` VALUES ('体育教育', '吴伟', '周五 08:00-10:00', '户外操场');
INSERT INTO `courses` VALUES ('篮球专项', '吴伟', '周一 16:00-18:00', '体育馆副馆');
INSERT INTO `courses` VALUES ('艺术设计', '郑秀英', '周三 10:00-12:00', '教4-501');
INSERT INTO `courses` VALUES ('色彩构成', '郑秀英', '周五 13:00-15:00', '教3-307');
INSERT INTO `courses` VALUES ('人工智能基础', NULL, '周五 13:00-15:00', '教1-101');

-- ----------------------------
-- Table structure for student
-- ----------------------------
DROP TABLE IF EXISTS `student`;
CREATE TABLE `student`  (
  `student_id` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '学号',
  `name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '姓名',
  `gender` enum('男','女') CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '性别',
  `age` int NULL DEFAULT NULL COMMENT '年龄',
  `class` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '班级',
  `status` enum('在籍','非在籍') CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '在籍' COMMENT '状态',
  PRIMARY KEY (`student_id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of student
-- ----------------------------
INSERT INTO `student` VALUES ('20230001', '张武', '女', 20, '数学2班', '在籍');
INSERT INTO `student` VALUES ('20230002', '李四', '女', 19, '数学2班', '在籍');
INSERT INTO `student` VALUES ('20230003', '王芳', '女', 20, '数学1班', '非在籍');
INSERT INTO `student` VALUES ('20230004', '赵强', '男', 21, '数学2班', '在籍');
INSERT INTO `student` VALUES ('20230005', '刘洋', '男', 19, '物理1班', '非在籍');
INSERT INTO `student` VALUES ('20230006', '陈晨', '女', 20, '物理2班', '在籍');
INSERT INTO `student` VALUES ('20230007', '杨光', '男', 22, '化学1班', '在籍');
INSERT INTO `student` VALUES ('20230008', '周慧', '女', 18, '化学2班', '非在籍');
INSERT INTO `student` VALUES ('20230009', '吴迪', '男', 21, '英语1班', '在籍');
INSERT INTO `student` VALUES ('20230010', '郑爽', '女', 20, '英语2班', '在籍');
INSERT INTO `student` VALUES ('20230011', '孙鹏', '男', 19, '计算机3班', '非在籍');
INSERT INTO `student` VALUES ('20230012', '朱琳', '女', 18, '数学3班', '在籍');
INSERT INTO `student` VALUES ('20230013', '高飞', '男', 21, '物理3班', '在籍');
INSERT INTO `student` VALUES ('20230014', '林小', '女', 20, '化学3班', '非在籍');
INSERT INTO `student` VALUES ('20230015', '徐杰', '男', 19, '英语3班', '在籍');
INSERT INTO `student` VALUES ('20230016', '黄蓉', '女', 22, '计算机4班', '在籍');
INSERT INTO `student` VALUES ('20230017', '曹阳', '男', 18, '数学4班', '非在籍');
INSERT INTO `student` VALUES ('20230018', '谢娜', '女', 21, '物理4班', '在籍');
INSERT INTO `student` VALUES ('20230019', '董浩', '男', 20, '化学4班', '在籍');
INSERT INTO `student` VALUES ('20230020', '袁泉', '女', 19, '英语4班', '非在籍');
INSERT INTO `student` VALUES ('20230021', '邓超', '男', 22, '计算机5班', '在籍');
INSERT INTO `student` VALUES ('20230022', '许晴', '女', 18, '数学5班', '在籍');
INSERT INTO `student` VALUES ('20230023', '韩梅', '女', 21, '物理5班', '非在籍');
INSERT INTO `student` VALUES ('20230024', '冯坤', '男', 20, '化学5班', '在籍');
INSERT INTO `student` VALUES ('20230025', '曾华', '女', 19, '英语5班', '在籍');
INSERT INTO `student` VALUES ('20230027', '潘婷', '女', 18, '数学6班', '在籍');
INSERT INTO `student` VALUES ('20230028', '蒋欣', '女', 21, '物理6班', '在籍');
INSERT INTO `student` VALUES ('20230029', '蔡康', '男', 20, '化学6班', '非在籍');
INSERT INTO `student` VALUES ('20230030', '余华', '女', 19, '英语6班', '在籍');
INSERT INTO `student` VALUES ('20230031', '杜江', '男', 22, '计算机7班', '在籍');
INSERT INTO `student` VALUES ('20230032', '叶青', '女', 18, '数学7班', '非在籍');
INSERT INTO `student` VALUES ('20230033', '程龙', '男', 21, '物理7班', '在籍');
INSERT INTO `student` VALUES ('20230034', '苏明', '女', 20, '化学7班', '在籍');
INSERT INTO `student` VALUES ('20230035', '魏晨', '男', 19, '英语7班', '非在籍');
INSERT INTO `student` VALUES ('20230036', '吕燕', '女', 22, '计算机8班', '在籍');
INSERT INTO `student` VALUES ('20230037', '丁一', '男', 18, '数学8班', '在籍');
INSERT INTO `student` VALUES ('20230038', '任静', '女', 21, '物理8班', '非在籍');
INSERT INTO `student` VALUES ('20230039', '卢伟', '男', 20, '化学8班', '在籍');
INSERT INTO `student` VALUES ('20230040', '钟欣', '女', 19, '英语8班', '在籍');
INSERT INTO `student` VALUES ('20230041', '邱毅', '男', 22, '计算机9班', '非在籍');
INSERT INTO `student` VALUES ('20230042', '谭晶', '女', 18, '数学9班', '在籍');
INSERT INTO `student` VALUES ('20230043', '范冰', '女', 21, '物理9班', '在籍');
INSERT INTO `student` VALUES ('20230044', '毛宁', '男', 20, '化学9班', '非在籍');
INSERT INTO `student` VALUES ('20230045', '宋佳', '女', 19, '英语9班', '在籍');
INSERT INTO `student` VALUES ('20230046', '方芳', '女', 22, '计算机10班', '在籍');
INSERT INTO `student` VALUES ('20230047', '崔健', '男', 18, '数学10班', '在籍');
INSERT INTO `student` VALUES ('20230048', '康辉', '男', 21, '物理10班', '非在籍');
INSERT INTO `student` VALUES ('20230099', '张思', '女', 99, '计算机1班', '在籍');
INSERT INTO `student` VALUES ('20230306', 'zjx', '男', 188, '高端人才培养', '在籍');
INSERT INTO `student` VALUES ('20250401', '张三我', '男', 20, '计算机1班', '在籍');

-- ----------------------------
-- Table structure for teacher
-- ----------------------------
DROP TABLE IF EXISTS `teacher`;
CREATE TABLE `teacher`  (
  `teacher_id` varchar(4) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `teacher_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `courses_taught` json NULL,
  PRIMARY KEY (`teacher_id`) USING BTREE,
  CONSTRAINT `chk_teacher_id_format` CHECK ((`teacher_id` like _utf8mb4'T%') and (length(`teacher_id`) = 4)),
  CONSTRAINT `teacher_chk_1` CHECK (regexp_like(`teacher_id`,_utf8mb4'^T[0-9]{3}$'))
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of teacher
-- ----------------------------
INSERT INTO `teacher` VALUES ('T001', '王伟', '[\"\"]');
INSERT INTO `teacher` VALUES ('T002', '李华', '[\"计算机原理\"]');
INSERT INTO `teacher` VALUES ('T003', '王建国', '[\"中国近代史\", \"马克思主义原理\"]');
INSERT INTO `teacher` VALUES ('T004', '陈晓雯', '[\"英语精读\", \"英美文学\"]');
INSERT INTO `teacher` VALUES ('T005', '刘芳', '[\"有机化学\", \"分析化学\"]');
INSERT INTO `teacher` VALUES ('T006', '赵志强', '[\"计算机基础\", \"数据结构\"]');
INSERT INTO `teacher` VALUES ('T007', '周婷婷', '[\"微观经济学\", \"宏观经济学\"]');
INSERT INTO `teacher` VALUES ('T008', '吴伟', '[\"体育教育\", \"篮球专项\"]');
INSERT INTO `teacher` VALUES ('T009', '郑秀英', '[\"艺术设计\", \"色彩构成\"]');
INSERT INTO `teacher` VALUES ('T010', '孙宇航', '[\"机械原理\", \"自动控制\"]');
INSERT INTO `teacher` VALUES ('T011', '林志强', NULL);
INSERT INTO `teacher` VALUES ('T012', '吴晓霞', '[\"计算机组成原理\", \"操作系统\"]');
INSERT INTO `teacher` VALUES ('T013', '黄建国', NULL);
INSERT INTO `teacher` VALUES ('T014', '徐美玲', '[\"数字电路\", \"模拟电子技术\"]');
INSERT INTO `teacher` VALUES ('T015', '高伟', '[]');
INSERT INTO `teacher` VALUES ('T016', '周慧敏', '[\"音乐欣赏\", \"声乐基础\"]');
INSERT INTO `teacher` VALUES ('T017', '郑小龙', NULL);
INSERT INTO `teacher` VALUES ('T018', '冯丽华', '[\"心理学\", \"教育心理学\"]');
INSERT INTO `teacher` VALUES ('T019', '董志强', '[]');
INSERT INTO `teacher` VALUES ('T020', '韩雪', '[\"影视鉴赏\", \"戏剧表演\"]');

-- ----------------------------
-- Table structure for users
-- ----------------------------
DROP TABLE IF EXISTS `users`;
CREATE TABLE `users`  (
  `user_id` int UNSIGNED NOT NULL AUTO_INCREMENT,
  `username` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '用户名',
  `password` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '存储加密后的密码',
  `email` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '绑定邮箱',
  `user_group` enum('admin','teacher','student') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '用户组',
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `updated_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`user_id`) USING BTREE,
  UNIQUE INDEX `username`(`username` ASC) USING BTREE,
  UNIQUE INDEX `email`(`email` ASC) USING BTREE,
  INDEX `idx_username`(`username` ASC) USING BTREE,
  INDEX `idx_email`(`email` ASC) USING BTREE,
  INDEX `idx_user_group`(`user_group` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 10000 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '系统用户表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of users
-- ----------------------------
INSERT INTO `users` VALUES (1, 'admin', '123456', '2263468751@qq.com', 'admin', '2025-05-26 06:25:55', '2025-06-10 22:40:15');
INSERT INTO `users` VALUES (2, 'teacher', '123456', '715609182@qq.com', 'teacher', '2025-05-28 14:58:02', '2025-06-10 22:40:04');
INSERT INTO `users` VALUES (3, 'student', '123456', '3253504228@qq.com', 'student', '2025-05-28 15:02:53', '2025-06-10 22:40:01');

-- ----------------------------
-- Procedure structure for Insert50Students
-- ----------------------------
DROP PROCEDURE IF EXISTS `Insert50Students`;
delimiter ;;
CREATE PROCEDURE `Insert50Students`()
BEGIN
    DECLARE i INT DEFAULT 1;
    WHILE i <= 50 DO
        INSERT INTO students 
        VALUES(
            CONCAT('2023', LPAD(i,4,'0')),
            CONCAT('学生', i),
            FLOOR(18 + RAND() * 5),
            IF(RAND() > 0.5, '男', '女'),
            CONCAT('班级', FLOOR(1 + RAND() * 10), '班'),
            IF(RAND() > 0.2, '在籍', IF(RAND() > 0.5, '休学', '退学'))
        );
        SET i = i + 1;
    END WHILE;
END
;;
delimiter ;

-- ----------------------------
-- Procedure structure for Insert50Students1
-- ----------------------------
DROP PROCEDURE IF EXISTS `Insert50Students1`;
delimiter ;;
CREATE PROCEDURE `Insert50Students1`()
BEGIN
    DECLARE i INT DEFAULT 1;
    WHILE i <= 50 DO
        INSERT INTO student 
        VALUES(
            CONCAT('2023', LPAD(i,4,'0')),
            CONCAT('学生', i),
            FLOOR(18 + RAND() * 5),
            IF(RAND() > 0.5, '男', '女'),
            CONCAT('班级', FLOOR(1 + RAND() * 10), '班'),
            IF(RAND() > 0.2, '在籍', IF(RAND() > 0.5, '休学', '退学'))
        );
        SET i = i + 1;
    END WHILE;
END
;;
delimiter ;

SET FOREIGN_KEY_CHECKS = 1;
