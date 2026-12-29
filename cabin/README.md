# 航空客舱人员绩效与协同管理系统

## 运行统一集成环境

在 `cabin` 目录使用 Node.js 24 和 Docker Compose。首次启动会创建五个逻辑数据库及分别授权的服务账号，装载合成身份、人员、考勤、规则与事件。网关提供统一前端，业务服务从各自数据库提供数据。

```sh
node deploy/prepare-team-env.mjs
docker compose --env-file .env.team.local -f compose.team.yaml build gateway
docker compose --env-file .env.team.local -f compose.team.yaml up -d --wait
```

打开 [客舱协同工作台](http://127.0.0.1:8080/)，使用发放版的模拟账号登录，例如 `sim_dept_reviewer` 或 `sim_emp_0001`。首次登录密码为本地 `.env.team.local` 中的 `IDENTITY_BOOTSTRAP_PASSWORD`。需要修改端口时可在本地环境文件中设置 `CABIN_HOST_PORT`。

员工可从有效公示直接提交申诉。审核人可进入事件与申诉工作台处理来源更正。绩效看板的待审事件、未结申诉与在岗派驻人数按当前结果范围从三个所属服务读取。审计员在「跨服务审计」中按追踪 ID 查看身份、人员、事件、绩效和流程记录。

使用独立的空库运行验收脚本。CI 将验收时钟固定在 `2025-12-30T12:00:00+08:00`，执行真实网关下的全量核算、CSV 下载、考勤更正复算、公示替代、依赖中断恢复与归档。查询和导入性能的原始样本随 `target/team-acceptance.json` 保存。[整体验收工作流](../.github/workflows/cabin-team.yml) · [Windows 本地整体验收样本](evidence/team-acceptance.json)

工程包含身份、人员、事件、绩效、流程服务及统一网关。人员服务采用 Maven 父子模块结构，使用 JDK 21、Spring Boot 4.1.2、Spring Cloud 2025.1.2、Spring Data JPA 和 MySQL 8.4。

绩效服务采用 Java 21、Spring Boot 4.1.2、Spring Cloud 2025.1.2、MySQL 8.4。支持可执行 JAR 和 Docker Compose，前端页面随服务打包。参见[绩效服务与部署说明](services/performance/README.md)、[站点配置模板](deploy/performance-site.env.example)和[本地 Docker 配置](compose.performance.local.yaml)。

成员 A 已完成统一身份 `identity`、统一网关 `gateway`、`workflow` 中的队级预审/部门终审/公示/归档，以及统一 Vue 公共前端（登录、账号管理、审批待办、公示管理），并接入成员 B 的人员页面。`workflow`/`event` 复用成员 D 已在 `member-d/event-appeal` 提交的申诉与事件代码；`shared/technical-contracts` 一并纳入根工程。完整说明、运行配置、接口与实测记录见 [成员 A 实现说明](README-A.md) 和 [环境变量模板](deploy/member-a.env.example)。

统一前端使用 Vue 3 + TypeScript + Vite：在 `frontend` 下执行 `npm ci`、`npm run build` 生成 `dist/`，由网关的 `CABIN_FRONTEND_DIR` 静态目录提供；API 统一走 `http://127.0.0.1:8080/api/v1/**`。成员 C 的独立绩效页面保留在 `services/performance` 原入口；成员 D 的独立前端保留在其 `member-d/event-appeal` 分支，合并时可按 `README-A.md` 的说明接入公共壳。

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
