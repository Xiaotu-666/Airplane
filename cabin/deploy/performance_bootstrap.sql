-- 在首次建库时由本机 MySQL 管理员执行，保存 MySQL 返回的两个随机密码。
CREATE DATABASE IF NOT EXISTS performance_db
    CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_as_cs;

CREATE USER 'performance_app'@'localhost' IDENTIFIED BY RANDOM PASSWORD;
CREATE USER 'performance_migration'@'localhost' IDENTIFIED BY RANDOM PASSWORD;

GRANT SELECT, INSERT, UPDATE, DELETE ON performance_db.* TO 'performance_app'@'localhost';
GRANT ALL PRIVILEGES ON performance_db.* TO 'performance_migration'@'localhost';
