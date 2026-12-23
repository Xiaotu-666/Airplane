# 航空客舱人员绩效与协同管理系统

当前工程为成员 B 的开发骨架。采用 Maven 父子模块结构，JDK 21、Spring Boot 4.1.2、Spring Cloud 2025.1.2、Spring Data JPA 和 MySQL 8.4。具体补丁版本待团队统一确认。

## IntelliJ IDEA 导入

打开本目录的 `pom.xml`，以 Maven 项目导入。Project SDK 选择 Java 21，Maven 使用 IDEA 自带版本。`services/personnel` 是当前唯一已配置的 Maven 子模块，入口类为 `com.cabin.personnel.PersonnelApplication`，端口为 8082。

## 开发目录

- `services/personnel`：组织、员工、派驻、考勤、快照、导入导出与审计。
- `frontend/src/api/personnel` 与 `frontend/src/views/personnel`：成员 B 的前端接口调用及页面目录。接入团队统一前端工程时使用。
- `contracts`：团队接口约定与变更记录目录。
- `deploy`：团队部署配置目录。

人员库表结构与初始种子数据已整理为 Flyway 迁移。当前 Spring Boot 入口需要先准备 `personnel_db`、迁移及应用账号，并配置相应环境变量才能启动连接数据库。建库、配置及初始化步骤见 `services/personnel/README.md`。业务代码、前端构建和部署编排将在后续开发阶段完成。
