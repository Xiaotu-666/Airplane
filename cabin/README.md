# 航空客舱人员绩效与协同管理系统

本机容器演示采用 Spring Cloud Gateway 和 Docker Compose。参见[部署、启动及自检](deploy/README.md)。

工程采用 Maven 父子模块结构。成员 B 的人员服务使用 JDK 21、Spring Boot 4.1.2、Spring Cloud 2025.1.2、Spring Data JPA 和 MySQL 8.4。

## IntelliJ IDEA 导入

打开本目录的 `pom.xml`，以 Maven 项目导入。Project SDK 选择 Java 21，Maven 使用 IDEA 自带版本。人员服务模块 `services/personnel` 的入口类为 `com.cabin.personnel.PersonnelApplication`，端口为 8082。

## 开发目录

FR-04 员工和派驻 CSV 导入支持在线预览与整批提交，见[导入接口](contracts/personnel-fr04.md)与[演示文件和验收记录](evidence/FR-04/README.md)。

FR-03 派驻管理支持登记、冲突检查、审批与人员时间轴。参见[派驻接口说明](contracts/personnel-fr03.md)和[独立核验与演示](evidence/FR-03/README.md)。

成员 B 的人员与考勤快照提供 4 个内部接口。参见[给成员 C 的接入说明](contracts/personnel-snapshots.md)和[独立核验记录](evidence/FR-15-personnel/README.md)。

成员 B 的 FR-07 考勤管理已支持独立演示。参见[演示与核验](evidence/FR-07/README.md)及[接口说明](contracts/personnel-fr07.md)。

- `services/personnel`：组织、员工、派驻、考勤、快照、导入导出与审计。
- `frontend/src/api/personnel` 与 `frontend/src/views/personnel`：成员 B 的前端接口调用及页面目录。接入团队统一前端工程时使用。
- `contracts`：团队接口约定与变更记录目录。
- `deploy`：团队部署配置目录。

人员库表结构与初始种子数据已整理为 Flyway 迁移。建库和启动步骤见 [人员服务说明](services/personnel/README.md)。组织与员工页面支持[独立演示和验收](evidence/FR-02/README.md)，正式环境请先核对[身份服务和网关约定](contracts/personnel-fr02.md)。
