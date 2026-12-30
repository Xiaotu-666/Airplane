# 航空客舱人员绩效与协同管理系统

工程包含人员服务和绩效服务。成员 B 的人员服务采用 Maven 父子模块结构，使用 JDK 21、Spring Boot 4.1.2、Spring Cloud 2025.1.2、Spring Data JPA 和 MySQL 8.4。

绩效服务采用 Java 21、Spring Boot 4.1.2、Spring Cloud 2025.1.2、MySQL 8.4。支持可执行 JAR 和 Docker Compose，前端页面随服务打包。参见[绩效服务与部署说明](services/performance/README.md)、[站点配置模板](deploy/performance-site.env.example)和[本地 Docker 配置](compose.performance.local.yaml)。

成员 A 已完成统一身份 `identity`、统一网关 `gateway`、`workflow` 中的队级预审/部门终审/公示/归档，以及统一 Vue 公共前端（登录、账号管理、审批待办、公示管理），并接入成员 B 的人员页面。`workflow`/`event` 复用成员 D 已在 `member-d/event-appeal` 提交的申诉与事件代码；`shared/technical-contracts` 一并纳入根工程。完整说明、运行配置、接口与实测记录见 [成员 A 实现说明](README-A.md) 和 [环境变量模板](deploy/member-a.env.example)。

统一前端使用 Vue 3 + TypeScript + Vite：在 `frontend` 下执行 `npm ci`、`npm run build` 生成 `dist/`，由网关的 `CABIN_FRONTEND_DIR` 静态目录提供；API 统一走 `http://127.0.0.1:8080/api/v1/**`。成员 C 的独立绩效页面保留在 `services/performance` 原入口；成员 D 的独立前端保留在其 `member-d/event-appeal` 分支，合并时可按 `README-A.md` 的说明接入公共壳。

Spring Cloud 与独立部署（成员 A 范围）：新增 Eureka 注册中心 `services/registry`，成员 A 的 `identity`、`workflow`、`gateway` 已接入 Spring Cloud Eureka Client，gateway 使用 Spring Cloud Gateway + LoadBalancer；A 的每个服务都有独立 Dockerfile，`compose.member-a.yaml` 只编排 MySQL（`identity_db`、`workflow_db`）、注册中心、identity、workflow 与 gateway（含统一前端）。成员 B 的 personnel 与团队整体部署编排、成员 C 的 performance、成员 D 的 event 仍由各自负责人维护，不在本文件中。A 的启动方式见 [README-A.md 第 7 节](README-A.md#7-spring-cloud-与独立部署)、[compose.member-a.yaml](compose.member-a.yaml) 和 [.env.member-a.example](.env.member-a.example)。

## IntelliJ IDEA 导入

打开本目录的 `pom.xml`，以 Maven 项目导入。Project SDK 选择 Java 21，Maven 使用 IDEA 自带版本。人员服务模块 `services/personnel` 的入口类为 `com.cabin.personnel.PersonnelApplication`，端口为 8082。只开发绩效服务时，可直接导入 `services/performance/pom.xml`。

## 开发目录

FR-04 员工和派驻 CSV 导入支持在线预览与整批提交，见[导入接口](contracts/personnel-fr04.md)与[演示文件和验收记录](evidence/FR-04/README.md)。

FR-03 派驻管理支持登记、冲突检查、审批与人员时间轴。参见[派驻接口说明](contracts/personnel-fr03.md)和[独立核验与演示](evidence/FR-03/README.md)。

成员 B 的人员与考勤快照提供 4 个内部接口。参见[给成员 C 的接入说明](contracts/personnel-snapshots.md)和[独立核验记录](evidence/FR-15-personnel/README.md)。

成员 B 的 FR-07 考勤管理已支持独立演示。参见[演示与核验](evidence/FR-07/README.md)及[接口说明](contracts/personnel-fr07.md)。

- `services/performance` 负责核算任务、版本、排名、来源解释和统计，前端位于 `frontend/src/api/performance` 和 `frontend/src/views/performance`。
- `services/personnel`：组织、员工、派驻、考勤、快照、导入导出与审计。
- `frontend/src/api/personnel` 与 `frontend/src/views/personnel`：成员 B 的前端接口调用及页面目录。接入团队统一前端工程时使用。
- `contracts`：团队接口约定与变更记录目录。
- `deploy`：团队部署配置目录。

人员库表结构与初始种子数据已整理为 Flyway 迁移。建库和启动步骤见 [人员服务说明](services/personnel/README.md)。组织与员工页面支持[独立演示和验收](evidence/FR-02/README.md)，正式环境请先核对[身份服务和网关约定](contracts/personnel-fr02.md)。
