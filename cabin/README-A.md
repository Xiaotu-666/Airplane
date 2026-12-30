# 成员 A：身份权限、网关、预审终审公示与公共前端

本目录是成员 A 的实现说明。项目仍为 Java 21 + Maven 多模块，新增模块继承根 POM 的 Spring Boot 4.1.2 / Spring Cloud 2025.1.2，数据库目标为 MySQL 8.4（隔离测试使用 H2 MySQL 模式）。

## 1. 工作基线与集成方式

- 上游 `master` 已有成员 B 的人员/考勤服务和成员 C 的绩效服务。
- 成员 A 的队级预审、部门终审、公示与归档复用**成员 D 已提交的 `member-d/event-appeal` 服务端**：`shared/technical-contracts`、`services/event`、`services/workflow`（申诉、共享事务/幂等/审计）。只调整其 Maven 坐标为根工程 `com.cabin`，不改 D 的申诉业务流程。
- 在 `services/workflow` 中扩充 A 的审核与公示模块，与 D 的 `appeals` 共用同一个 workflow 自有数据库和事务锁。没有跨库查询或共享 DAO。
- 对 C 的绩效服务只做**增量集成**：新增内部审核候选投影接口、网关受信范围上下文；C 原有单操作员配置、核算、排名、基准、导出测试保持通过。
- `identity`、`gateway` 为新增服务。统一前端位于 `frontend`，同时保留并接入 B 的人员页面。
- 成员 D 的独立前端没有直接并入统一 SPA（其原 `App.vue` 独立保留在 `member-d/event-appeal` 分支，避免与公共 `App.vue` 冲突）；D 的事件工作台可按公共 `session.ts` + `api/workflow.ts` 的方式迁入。成员 B 的 `feature/personnel-deployment` 部署分支不在 `master`，其中 `gateway` 草稿应由本实现替代；团队整体部署编排由成员 B 负责，成员 A 只提供自己服务的部署文件（见第 7 节）。

## 2. 新增/接入的页面与功能

统一前端为 Vue 3 + TypeScript + Vite，入口 `frontend/src/App.vue`，哈希路由（无需额外 `vue-router`）。

| 路由 | 页面 | 角色 |
| --- | --- | --- |
| `#/`（默认） | 工作台：按角色显示待办、可见公示、账号统计与快捷入口 | 所有已登录账号 |
| 登录页 | 登录、会话级令牌保存、角色首页跳转、退出 | 未登录 |
| `#/accounts` | 账号管理：筛选分页、新建、编辑角色/范围/状态、重置密码；只读审计视图 | SYSTEM_ADMIN 可写；AUDITOR 只读 |
| `#/approvals` | 审批待办/审核记录：队级预审、部门终审、退回原因、审批轨迹、详情、只读审计 | TEAM_LEADER、DEPT_REVIEWER 可操作；TEAM_ASSISTANT、AUDITOR 只读 |
| `#/publications` | 公示管理：待发布终审结果、发布 48 小时公示、公示台账/状态筛选、归档；员工只看到本人公示 | 所有登录账号；DEPT_REVIEWER 发布/归档 |
| `#/personnel` | 成员 B 的人员与考勤模块，复用原 `Directory.vue` 及其子页面，公共框架传入登录令牌 | 非员工角色 |

前端入口 `frontend/src/main.ts` 已切换到公共壳；B 的独立挂载方式仍可通过 `Directory.vue` 的 `initialToken`、`embedded` 属性继续复用。成员 C/D 的新页面可按同样方式加入 `App.vue` 的 `navItems` 与内容区分支。

可直接在 `cabin/frontend` 下 `npm ci`、`npm run build`。网关静态目录由 `CABIN_FRONTEND_DIR` 指定（默认 `./frontend/dist`，Windows 下用正斜杠绝对路径最稳妥）；开发时也可直接 `npm run dev`，Vite 已将 `/api` 代理到 `CABIN_GATEWAY`（默认 `http://127.0.0.1:8080`）。构建后的 `dist/` 不提交（已在 `.gitignore`）。

登录页按简洁版重做：仅保留左上“云岚航空”品牌、一句品牌文案“以数据记录每一份付出，让每一次飞行都有迹可循。”、全屏航空背景图与账号/密码登录卡片，无其他宣传文案、模拟账号、快速填充、验证码、顶部导航、客服电话或第三方标识。背景图 `frontend/public/login-bg.jpg` 使用 Unsplash 图片 `photo-1436491865332-7a61a109cc05`（Unsplash License），与参考截图无关。

## 3. 运行与初始化

### 3.1 identity

```powershell
$env:IDENTITY_DB_URL = 'jdbc:mysql://127.0.0.1:3306/identity_db?characterEncoding=UTF-8&connectionTimeZone=Asia/Shanghai'
$env:IDENTITY_DB_USER = 'identity_app'; $env:IDENTITY_DB_PASSWORD = '<secret>'
$env:IDENTITY_SEED_DIR = 'C:\...\航空客舱项目_最终发放版\02_数据包\01_业务数据' # 目录或 users.csv 完整路径
$env:IDENTITY_BOOTSTRAP_PASSWORD = '<仅用于首次装载的 8 位以上密码>'
java -jar services/identity/target/identity.jar
```

- 账号种子只读 `users.csv` 的 267 条合成账号；不保存密码。首次装载将 `IDENTITY_BOOTSTRAP_PASSWORD` 用 BCrypt 哈希后写入 `users.password_hash`，**仓库不保存明文密码**；再次启动同哈希种子为无操作。该统一初始密码仅用于本地合成演示，正式使用应由管理员逐个重置或接入独立初始化流程。
- `IDENTITY_BOOTSTRAP_PASSWORD` 只在首次装载需要，之后可移除。重置密码接口只接收新密码并立即哈希保存，响应和审计不包含密码。
- 会话令牌为 32 字节随机不透明串（`cbn_` 前缀），数据库仅保存 SHA-256 摘要；默认有效期 28800 秒（`IDENTITY_TOKEN_TTL_SECONDS`）。退出、停用、改角色/范围、重置密码会撤销已有会话；过期由数据库时间校验。
- `/internal/v1/session`（人员服务兼容）返回 `subject_id, role, scope, team_id, employee_id`；`/internal/v1/auth/introspect`（事件/流程/网关兼容）要求服务凭据，返回 `active, user_id, role_code, scope_type, scope_id, employee_id`。

### 3.2 gateway

```powershell
$env:GATEWAY_PORT = '8080'
$env:IDENTITY_URL = 'http://127.0.0.1:8081'
$env:PERSONNEL_URL = 'http://127.0.0.1:8082'; $env:EVENT_URL = 'http://127.0.0.1:8083'
$env:PERFORMANCE_URL = 'http://127.0.0.1:8084'; $env:WORKFLOW_URL = 'http://127.0.0.1:8085'
$env:CABIN_TOKEN_GATEWAY = '<随机、独立的网关服务凭据>'
$env:CABIN_GATEWAY_INTERNAL_SECRET = '<网关与绩效服务共享的受信范围头密钥>'
$env:PERFORMANCE_OPERATOR = 'performance-operator'
$env:PERFORMANCE_OPERATOR_PASSWORD = '<绩效服务同一操作员密码>'
$env:CABIN_FRONTEND_DIR = 'C:/.../cabin/frontend/dist'
java -jar gateway/target/gateway.jar
```

- 只对外转发 `/api/v1/**`，不配置 `/internal/**` 路由。`/actuator/health/readiness` 可用。
- 入口先使用 `CABIN_TOKEN_GATEWAY` 调 identity 的 `/internal/v1/auth/introspect` 校验 Bearer；无令牌/失效 401；身份依赖不可用或下游连接失败统一 503 JSON 错误包（`code,message,traceId,details`）。
- 清理客户端伪造的 `X-Service-Name / X-Subject-Id / X-Role* / X-Scope* / X-Cabin-*` 等头，设置并透传 `X-Trace-Id`。
- identity/personnel/event/workflow 路由透传原 Bearer，由下游再校验。绩效路由按配置的操作员密码改为 HTTP Basic，并附加 `X-Cabin-Gateway-Secret + X-Cabin-Actor-Id/Role + X-Cabin-Scope-Type/Id` 受信范围头；绩效服务校验共享密钥后才使用该用户范围，否则 fail-closed。
- `POST /api/v1/exports/results` 对 SYSTEM_ADMIN/AUDITOR 在网关直接 403；其他角色由绩效服务按自身范围过滤并固定导出范围。管理员不取得业务审核权，审核/发布/归档接口在 workflow 服务端再次校验 DEPT_REVIEWER。
- 受信头密钥只用于服务间调用，必须独立随机生成，不要写入仓库/日志。性能路由缺密钥或操作员密码时返回 503，不退回成无限范围。

### 3.3 workflow（A 模块 + D 申诉）

沿用成员 D 的 `WORKFLOW_DB_*`、`CABIN_TOKEN_WORKFLOW`、`CABIN_TOKEN_EVENT`、`CABIN_TOKEN_PERFORMANCE`、`IDENTITY_URL / EVENT_URL / PERSONNEL_URL / PERFORMANCE_URL` 等配置。另需：

- `PERFORMANCE_URL` 指向真实绩效服务；`CABIN_TOKEN_WORKFLOW` 与绩效服务的 `CABIN_TOKEN_WORKFLOW` 相同（绩效内部接口校验 `X-Service-Name: workflow` 的 Bearer）。
- `IDENTITY_URL` 指向真实身份服务；identity 侧对应配置 `CABIN_TOKEN_WORKFLOW`（与 workflow 出自己的令牌一致）、`CABIN_TOKEN_EVENT` 等。
- 可选 `CABIN_FIXED_CLOCK`（例如 `2025-04-02T10:00:00+08:00`）用于隔离验收 48 小时窗口和历史审核时间；普通运行不要设置。
- 新表由 `workflow-review-schema.sql` 在启动时建表：`workflow_review`、`workflow_pre_review`、`workflow_review_action`、`workflow_outbox`；`publications`、`appeals` 仍为 D 的原始 schema。未改动 D 的申诉接口、表结构及事件服务。

说明：D 的 `AppealSeed` 仍按历史数据文件初始化；A 的审核/公示从真实绩效计算结果产生，不能用核对基准 CSV 构造审批结果。

## 4. 审核与公示接口（A 新增；公开前缀 `/api/v1`）

| 方法/路径 | 说明 |
| --- | --- |
| `GET /reviews` | 授权范围内审核任务/历史；可按 `status,period_id,scope_type,scope_id,version_id,page,page_size` 过滤。合并绩效不可变版本与 workflow 审核状态。TEAM 用户只返回包含其乘务队的版本 |
| `GET /reviews/{version_id}` | 详情：`status, version(乐观锁), round_no, teams, approved_teams, pending_teams, pre_reviews, final_*, history, publication, available_actions` |
| `POST /reviews/{version_id}/pre-review` | TEAM_LEADER 本队预审；`Idempotency-Key`；体 `{decision:APPROVE|REJECT, comment, expected_version}`。同一队本轮只可一次；REJECT 必填原因并退回新一轮；全部相关队 APPROVE 才 `PRE_REVIEWED` |
| `POST /reviews/{version_id}/final-review` | DEPT_REVIEWER 终审；体同上。仅 `PRE_REVIEWED`；不得由该结果提交/预审人本人终审（`SEPARATION_OF_DUTIES`）；REJECT 退回并开启新一轮；APPROVE → `APPROVED` |
| `POST /publications` | DEPT_REVIEWER 发布；`Idempotency-Key`；体 `{period_id,scope_type:ALL|BASE,scope_id,version_id,start_at,expected_version}`。仅 `APPROVED` 且绩效来源复核通过；`start_at` 必须含时区，按 Asia/Shanghai 规范化为 `+08:00`，`end_at = start_at + 48h` |
| `GET /publications`、`GET /publications/{id}` | 授权可见公示。`page,page_size,status,period_id,scope_type,scope_id,version_id,publication_id` 过滤；员工只返回本人结果所在版本的公示，本队用户只返回包含该队的版本；返回 `appeal_open`（基于注入业务时钟） |
| `POST /publications/{id}/finalize` | DEPT_REVIEWER 归档；`Idempotency-Key`；体 `{expected_version,comment?}`。仅 `PUBLICIZED` 且 `now >= end_at`；存在 `appeals.active_key IS NOT NULL` 的未结申诉时 409 `OPEN_APPEALS`（details 列出单号）；成功 `FINALIZED`，状态版本 +1 |
| `GET /audits` | 只读 workflow 审计投影（审核/公示/申诉本地审计）；支持 `object_type,object_id,traceId,page,page_size`。D 的 `/appeal-audits` 保留 |

错误沿用 D 的统一结构：`{code,message,traceId,details}`。关键错误码：`VERSION_CONFLICT`(409)、`IDEMPOTENCY_CONFLICT`(409)、`INVALID_STATE`(409)、`REQUIRED_FIELD`(422)、`SOURCE_STALE`(409 来源复核失败)、`VERSION_NOT_FOUND`(404)、`PUBLICATION_SCOPE_MISMATCH`(422)、`PUBLICATION_ACTIVE`(409)、`OPEN_APPEALS`(409)、`SEPARATION_OF_DUTIES`(403)、`SCOPE_FORBIDDEN`(403)。

### 状态与版本

- 审核资源：`CALCULATED → PRE_REVIEWED → APPROVED → PUBLICIZED → FINALIZED`；被新版本替代的已公示版本为 `SUPERSEDED`；绩效 `calc_status=STALE` 时不可审核/发布，来源校验返回 `SOURCE_STALE`。
- `workflow_review.version` 是该审核资源的乐观锁，调用方必须使用最近查询得到的 `expected_version`；每次动作版本 +1。`workflow_review.round_no` 每次退回/驳回 +1，旧轮预审记录保留用于审计。`publications.version` 是公示状态的独立乐观锁（发布=1，归档/替代递增）。
- `publication_id` 有稳定编号；相同 `(period_id, scope_type, scope_id, version_id)` 重复发布返回**原公示**（不重算窗口、不新增通知），不论使用相同还是新的幂等键；相同幂等键不同载荷返回 409 `IDEMPOTENCY_CONFLICT`。
- 新版本发布时，同周期重叠范围的旧 `PUBLICIZED/FINALIZED` 公示更新为 `SUPERSEDED`（ALL 覆盖整个周期；BASE 覆盖 ALL 与同基地），旧结果、旧公示、原申诉、旧版本明细保留。
- 归档在 workflow 同一事务中锁公示行，检查窗口和 `appeals` 未结申诉；需要申诉已结。被拒绝/退回及每一轮审批原因都写入 `workflow_review_action` 并进入 `business_audit`。

### 给绩效与申诉模块的增量

- `services/performance` 新增仅服务可读：
  - `GET /internal/v1/review-candidates`、`GET /internal/v1/review-candidates/{version_id}`：返回版本元数据 + `teams`（来自 `result_detail` 的不可变队归属）。不返回分数或事件明细。
  - `GatewayScope` / `GatewayScopeFilter`：校验 `CABIN_GATEWAY_INTERNAL_SECRET` 后，以本次受信用户的 `ALL/TEAM/SELF` 范围驱动 `ResultAccess`、导出、任务列表、上下文与计数；无受信头时完全保持 C 原单操作员行为。受信范围不匹配时 403。
  - `CalculationService` 对带范围的网关请求再次校验角色：TEAM_ASSISTANT 只能申请本队 TEAM；DEPT_REVIEWER 为 ALL；其余角色不能申请核算。`ResultAccess` 会在 SQL 行过滤中再次强制范围，不能仅靠前端隐藏按钮。
- workflow 的 `WorkflowPerformanceClient` 保留上游错误码（尤其 `SOURCE_STALE`）；发布/归档/替代状态通过**持久化 outbox** `workflow_outbox` 异步重试推送到绩效服务 `PUT /internal/v1/result-versions/{version_id}/publication`（`{publication_id,status,version}`）。发布/归档请求提交后先同步排空一次 outbox，失败保留 pending，由 `@Scheduled`（`WORKFLOW_OUTBOX_POLL_MS` 默认 2000ms）重试；绩效端按相同 revision/status 幂等。服务重启不会丢待发送通知。
- D 的申诉 `AppealWorker` 仍可使用其原 `publications` 表读取公示与新版本；A 的发布/归档/替代会更新同一表并保留 D 所需的列顺序与字段，D 的 `AppealService.blockers` 与 A 归档检查使用同一行锁/事务顺序。

## 5. 验证记录（当前工作区实测）

在 `cabin` 使用 JDK 21、Maven 3.9.9 执行：

```powershell
mvn -B test
```

结果（2026-12-28 首次验证；2026-12-30 加入 Spring Cloud Eureka 依赖后重新验证）：

- 全反应堆 `BUILD SUCCESS`，9 个模块（含 `technical-contracts`、`registry`）全部成功。
- identity：6 个测试全部通过（真实 267 行 `users.csv` 装载、BCrypt 哈希不落明文、登录/退出/过期/撤销、角色范围校验、本人/管理员/审计员边界、幂等冲突、乐观锁、服务凭据 introspect、人员 `/internal/v1/session` 兼容）。
- workflow：新增 1 个端到端 HTTP+真实 workflow JDBC 测试通过（桩仅模拟 identity/performance 协作端），并保留 D 的 2 个原有测试。覆盖：队级预审逐队通过、重复评审拒绝、无权限/跨队 403、退回及原因/轮次、提交人与终审人分离、乐观锁冲突、终审后才可发布、发布范围与版本匹配、来源过期 `SOURCE_STALE`、固定 48 小时 `[start,end)`、重复发布返回原单、员工/本队/全公司公示可见性、未结申诉阻断归档、归档后 FINALIZED、新版本替代旧公示并重新计时、持久审计、outbox 通知幂等与重试路径。
- gateway：1 个 HTTP 策略集成测试通过，验证无令牌 401、登录匿名路由、转发身份/绩效路由、伪造内部头清理、traceId 透传、操作员 Basic 转换、受信范围头替换、管理员/审计员导出限制、无效令牌 401、`/internal/**` 不经网关。
- performance：C 的 40 个测试全部通过（26 个 MySQL 集成测试因未提供 `PERFORMANCE_DB_*` 测试库按 C 原设计跳过；基线/边界/来源轮询/导出等非数据库测试通过）；personnel 1、event 2 个测试通过；D 的 workflow 原 2 个测试通过。
- 前端 `vue-tsc --noEmit` 与 `vite build` 成功。使用真实 identity + 真实 gateway（H2 内存库装载 267 个合成账号）进行无头 Edge UI 冒烟：真实登录→账号管理（读到 267 条、分页 1/18）、真实退出；以受信测试数据验证部门审核人审批待办/终审弹窗/详情轨迹/公示管理/发布弹窗/待发布视图，以及员工结果公示视图渲染，最终 `pageerror/console error = []`。截图位于工作区 `_tools/e2e/screens/`（不随仓库提交）。
- 注意：workflow 测试使用协作桩验证业务 Web 层与服务行为；真实五服务 + MySQL 的全链路最终联合验收由团队总体验收执行。C 的既有 26 个 MySQL 集成测试本次未运行。

## 6. 关键文件索引

- `services/identity/src/main/java/com/cabin/identity`：`application/AuthService.java`、`application/UserService.java`、`web/IdentityAuthFilter.java`、`infrastructure/IdentitySeed.java`、`api/InternalIdentityController.java`
- `services/workflow/src/main/java/com/airplane/workflow/application`：`ReviewService.java`、`PublicationService.java`、`PublicationNotifier.java`、`WorkflowPerformanceClient.java`
- `services/workflow/src/main/resources/workflow-review-schema.sql`
- `services/performance/src/main/java/com/cabin/performance/api/GatewayScopeFilter.java`、`WorkflowReviewController.java`、`application/GatewayScope.java`
- `gateway/src/main/java/com/cabin/gateway`：`AuthRoutingFilter.java`、`GatewayErrors.java`、`src/main/resources/application.yml`
- `frontend/src/App.vue`、`frontend/src/common/session.ts`、`frontend/src/api/workflow.ts`、`frontend/src/views/identity/*`、`frontend/src/views/workflow/*`、`frontend/src/views/common/Home.vue`
- `deploy/member-a.env.example`：本地直接运行 A 服务时的环境变量占位模板（无真实密钥）；`compose.member-a.yaml`、`.env.member-a.example`、`deploy/init-db-member-a.sh`：A 自己服务的容器独立部署文件。

## 7. Spring Cloud 与独立部署

部署分工：成员 A 只负责 `identity`、`gateway`、`workflow`（含成员 D 的申诉代码与统一 workflow 服务）和公共前端；`services/registry` 是 A 为实现 Spring Cloud 注册发现引入的共享基础设施，也由 A 维护。`personnel`（含其独立部署）由成员 B 负责，`performance` 由成员 C 负责，`event` 与 workflow 申诉业务由成员 D 负责；团队整体编排归成员 B。本分支不添加或修改 B/C/D 模块的部署配置，也不提供全栈 compose。

### 7.1 Spring Cloud 角色

根 POM 继续导入 Spring Cloud 2025.1.2 发布列车，新增 `services/registry` 服务注册中心（Spring Cloud Netflix Eureka Server）。成员 A 范围内的 `gateway`、`identity`、`workflow` 加入 `spring-cloud-starter-netflix-eureka-client`；`gateway` 另加 `spring-cloud-starter-loadbalancer`。

- `gateway` 是响应式 **Spring Cloud Gateway**。在 A 的 Compose 中，网关到 `identity`、`workflow` 的路由 URI 使用 `lb://identity`、`lb://workflow`，由 Spring Cloud LoadBalancer 从 Eureka 选择实例；`PERSONNEL_URI`、`EVENT_URI`、`PERFORMANCE_URI` 默认直连宿主机 `host.docker.internal` 上的其他成员服务，可通过环境变量改为 `lb://personnel`、`lb://event`、`lb://performance`。
- 成员 A 范围外的 `personnel`、`event`、`performance` 是否加入 Eureka、何时注册、使用什么服务名由各自负责人决定；本分支未修改它们的 POM、配置文件或 Dockerfile。若它们不注册 Eureka，网关按上面的直连地址访问它们即可。
- 作为兼容与本地开发手段，服务间内部调用仍可用受控内网 URL（`IDENTITY_URL`、`PERSONNEL_URL` 等），不把服务注册中心作为唯一通信方式。
- 本地演示/单测默认 `EUREKA_CLIENT_ENABLED=false`，所以不启动 registry 时原有直接 URL 行为不变；`compose.member-a.yaml` 中设为 `true`，Eureka URL 为 `http://registry:8761/eureka/`。Eureka 控制台为 `http://127.0.0.1:8761/`。
- 已实测：本地启动 `registry` + `identity`（开启 Eureka Client）后，`/eureka/apps/IDENTITY` 返回 1 个 `UP` 实例；`gateway` 以 `IDENTITY_URI=lb://identity` 经 Eureka 路由完成管理员登录返回 200；关闭开关时身份服务/工作流/网关原有集成测试继续通过。以上验证只涉及成员 A 范围内的服务。

### 7.2 成员 A 的独立容器与 Compose

成员 A 负责的每个服务都有独立 Dockerfile 和独立 JAR：

| 模块 | Dockerfile | 端口 |
| --- | --- | ---: |
| registry | `services/registry/Dockerfile` | 8761 |
| identity | `services/identity/Dockerfile` | 8081 |
| workflow | `services/workflow/Dockerfile` | 8085 |
| gateway + 前端静态页面 | `gateway/Dockerfile` | 8080 |

gateway 的 Dockerfile 会在构建阶段先用 Node 22 构建统一前端双入口，再把 `dist` 放入网关镜像的 `/app/frontend-dist`（`CABIN_FRONTEND_DIR`）。每个 Java 镜像都使用多阶段 Maven 构建、Java 21 JRE、非 root 用户 `10001:10001`，各服务独立启动、独立重启、独立数据源配置。`performance` 的 Dockerfile 及 `personnel`、`event` 的部署由各自负责人维护，不在本分支的新增范围内。

成员 A 的 Compose 只启动自己负责的部分：`mysql-a`（只创建 `identity_db`、`workflow_db` 和对应账号，由 `deploy/init-db-member-a.sh` 在空库首次启动时执行）、`registry`、`identity`、`workflow`、`gateway`（含公共前端静态页面）。没有创建 personnel/event/performance 的库、账号或容器，也没有改动它们的部署配置。

workflow 与 gateway 通过 `host.docker.internal` 访问成员 B/C/D 已各自部署的服务，默认地址分别是 `personnel:8082`、`event:8083`、`performance:8084`；如果它们尚未启动，网关对应路由返回 503，workflow 的绩效通知保留在 outbox 中重试，A 自己的服务仍可独立启动。地址可在 `.env.member-a` 中覆盖；若其他成员的服务注册到同一 Eureka，也可以把网关的 `PERSONNEL_URI` 等改为 `lb://...`。

启动方式（需要 Docker Desktop / Docker Engine + Compose v2，在 `cabin` 目录执行）：

```powershell
Copy-Item .env.member-a.example .env.member-a
# 编辑 .env.member-a，把 replace_ 开头的密码/令牌替换为随机值；.env.member-a 已被 gitignore
docker compose --env-file .env.member-a -f compose.member-a.yaml up -d --build --wait
```

打开 `http://127.0.0.1:8080/` 登录，Eureka 控制台是 `http://127.0.0.1:8761/`。查看状态/日志/停止：

```powershell
docker compose --env-file .env.member-a -f compose.member-a.yaml ps
docker compose --env-file .env.member-a -f compose.member-a.yaml logs --tail 100 identity workflow gateway
docker compose --env-file .env.member-a -f compose.member-a.yaml down   # 保留数据库卷
```

A 的 Compose 启动顺序：`mysql-a` → `registry` → `identity` / `workflow` → `gateway`。identity 从只读挂载的合成种子目录 `/seed` 读取 `users.csv`；`CABIN_SEED_DIR` 可在 `.env.member-a` 中改成实际数据包路径。首次部署应替换 `.env.member-a.example` 中所有占位密钥；不要提交 `.env.member-a`。整体验收时还需成员 B 的 `personnel`、成员 C 的 `performance`、成员 D 的 `event` 就绪后由团队统一联调。

**验证范围说明**：当前工作机器没有 Docker 引擎，`compose.member-a.yaml` 及各 Dockerfile 只做了 YAML 语法、变量完整性和路径静态检查，未在本机实际执行镜像构建；Spring Cloud Eureka Server/Client 注册和网关 `lb://` 路由已用本机 JAR 实测（仅 A 的服务），完整 Maven 测试在撤回 B/C/D 改动后仍通过。真实 Docker 构建应在有 Docker 的环境或组长集成环境执行一次最终验收。
