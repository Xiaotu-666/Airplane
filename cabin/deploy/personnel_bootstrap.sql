-- 使用本机 MySQL 管理员在首次建库时执行。
-- MySQL 返回两个随机密码，分别用于应用及迁移账号的本地环境变量。
CREATE DATABASE IF NOT EXISTS personnel_db
    CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_as_cs;

CREATE USER 'personnel_app'@'localhost' IDENTIFIED BY RANDOM PASSWORD;
CREATE USER 'personnel_migration'@'localhost' IDENTIFIED BY RANDOM PASSWORD;

GRANT SELECT, INSERT, UPDATE, DELETE ON personnel_db.* TO 'personnel_app'@'localhost';
GRANT ALL PRIVILEGES ON personnel_db.* TO 'personnel_migration'@'localhost';
