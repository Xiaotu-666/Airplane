# 成员 D：事件与申诉更正

## 开发依据与范围

项目任务说明、课程任务书、附件一与 CABIN-1.1 为规则依据，系统架构设计说明书第 6、7、8 章为工程和协作依据。本目录实现 event 服务及 workflow 中的申诉功能。两个 Java 服务分别构建和启动，持有各自的数据。前端提供规则、事件、导入、申诉工作台，依赖身份、人员、绩效和公示模块的接口。

本次按团队最新架构 7.3、7.4 的范围互斥方案实现复算委托，原 ALL 公示发生申诉更正仍以 ALL 范围复算。若原 BASE 公示出现来源跨月或跨基地变更，相应影响域也需复算。原申诉保存 publication_id 与目标 version_id，另一张未结申诉继续有效。公示成功前待办持续保留。

技术栈为 Java 21、Spring Boot 4.1.2、Spring JDBC/Security、MySQL 配置及 Vue 3/TypeScript。H2 仅供隔离本地测试。Boot 版本按团队选定的 4.1.x 固定，网关成员需要与 Spring Cloud 2025.1.2 或同列车的兼容补丁协调。

## 本地检查

在 `cabin` 目录运行：

```powershell
mvn -B package
Push-Location frontend
npm ci
npm run build
Pop-Location
python tests/member_d_local.py
```

终端会打印一个本机浏览器地址。隔离演示使用真实 event 和 workflow 应用、独立的 H2 文件数据库、合成业务种子及固定业务时间 2025-12-30 12:00（+08:00）。identity、personnel、performance 与公示接口由测试夹具提供，用于本阶段检查 D 成员的 HTTP 调用和业务状态。模拟登录密码为 `demo`：

| 模拟账号 | 可检查操作 |
|---|---|
| sim_team_assistant_01_01 | 新建、编辑草稿、提交事件，CSV 预览/提交，登记及提交来源更正 |
| sim_team_leader_01_01 | 审核本队已提交事件、调查本队申诉 |
| sim_dept_reviewer | 建规则新版本、决定申诉、批准异人提交的更正 |
| sim_emp_0001 | 选择本人 PUB-12 公示，提交与跟踪申诉 |
| sim_auditor | 授权只读查询 |

浏览器页面由前端构建产物提供，业务请求经本机测试代理送达 Java 服务。检查完成后 Ctrl+C 停止演示，数据保留在被 Git 忽略的 `.demo/` 下。

自动化执行：

```powershell
python tests/member_d_local.py --test
python tests/member_d_local.py --test --perf
```

该脚本创建独立测试数据库，验证真实 Java HTTP 接口和跨服务命令。它把性能服务与后续公示模块作为测试替身，不能替代团队完整计算及发布验收。基准 CSV 在测试脚本中只用于比较，Java 应用不读取核对基准。

## 独立服务部署与初始化

生成的两个可执行 JAR 分别位于 `services/event/target` 和 `services/workflow/target`。默认端口 8083、8085，默认绑定本机。正式运行时使用 `EVENT_DB_URL/USER/PASSWORD`、`WORKFLOW_DB_URL/USER/PASSWORD`、其他服务 URL 及独立的 `CABIN_TOKEN_<SERVICE>` 环境变量配置。各服务的数据库账号只访问所属 Schema。两个 SQL 文件及共享技术表脚本在独立空库初始化运行表。提供 `EVENT_SEED_DIR` 时以 CSV 方式授权离线装载规则、历史事件和审核，使用文件摘要避免重复初始化。workflow 仅在绩效服务生成真实 v1 并提供版本映射后设置 `WORKFLOW_SEED_DIR` 装载历史公示和申诉。

正式环境的业务时钟默认 Asia/Shanghai。隔离测试时可配置 `CABIN_FIXED_CLOCK`。生产或普通演示不要配置固定历史时钟。

## 联调契约

本成员实际入口整理在 [member-d.openapi.json](contracts/member-d.openapi.json)。沿用原参考路径的请求字段、错误结构、分页规则，并扩展草稿编辑、来源修订状态查询、审核、快照水位、发布保护及申诉处理状态。resource_id、事件/修订号及 version 为状态操作返回字段。普通 CSV 导入只生成草稿，历史已审事实通过专用离线装载。规则维护权限授权给 DEPT_REVIEWER。TEAM_ASSISTANT 提交、TEAM_LEADER 异人审核，来源更正由部门审核人批准。

以下接口需要负责对应服务的成员共同实现，在隔离联调脚本中由测试替身提供。使用 Authorization: Bearer <服务凭据>、X-Service-Name 和 X-Trace-Id 进行内部调用。服务凭据和用户身份均独立验证。

| 所有者 | 请求 | 约定 |
|---|---|---|
| identity | POST /internal/v1/auth/introspect | 请求 token。返回 active、user_id、role_code、scope_type、scope_id、employee_id。由 identity 核验签名与持久会话有效性 |
| identity | GET /api/v1/auth/me | 返回当前已认证用户身份和范围，或登录接口附带 user |
| personnel | GET /internal/v1/employee-references | 受控人员查询，返回 items，每项含 employee_id、base_id、team_id、qualification、status。用于业务引用和授权，读接口禁止客户端调用 |
| performance | GET /internal/v1/calculation-tasks/{task_id}/authorization | 返回 authorized、operator_id、period_id、base_ids；event 校验完整计算域 |
| performance | GET /internal/v1/result-versions/{version_id}/employees/{employee_id} | 查询确定结果版本中的本人记录，至少返回 employee_id、version_id、period_id、base_id、team_id |
| performance | GET /internal/v1/result-versions/by-business-version | 按 period_id、scope_type、scope_id、result_version 查真实运行 version_id |
| performance | POST /internal/v1/correction-calculations | 请求 appeal_id、revision_id、period_id、scope_type、scope_id、rule_set_version、original_version_id。接受后返回 task_id。每个修订影响域的委托使用持久幂等键。绩效负责实际计算、依赖周期失效及候选登记 |
| performance | GET /internal/v1/calculation-tasks/{task_id} | 返回 task_id、status、version_id（成功时）、failure_code（失败时）；终态 FAILED 后流程服务保留重试记录并使用新尝试键 |
| personnel | GET /internal/v1/attendance-corrections?appeal_id=… | 考勤更正选择时返回已审核生效的修订 items；包含 revision_id、employee_id、status、old_period_id、new_period_id、old_base_id、new_base_id |
| workflow 公示模块 | GET /internal/v1/publication-commands/{command_id} | 返回 PREPARING、COMMITTED、ABORTED，event 根据终态释放持久化来源保护 |
| workflow 公示模块 | GET /api/v1/publications | 按授权返回可见公示及 publication_id、version、version_id、start_at、end_at、status |

workflow 公示模块与申诉模块使用同一 workflow 自有数据库。公示模块持有 `publications` 的审批及发布写权。归档事务应先锁住 publication_id 对应行，检查 `appeals.active_key IS NOT NULL` 且 publication_id 匹配的未结记录，只有窗口结束、待办均结案才更新。申诉创建也锁同一公示行，封闭并发竞态。内部 appeal-blockers 便于只读检测，归档应在同一数据库事务中完成最终校验。

## 需求与验收

| 需求 | 证据入口 |
|---|---|
| FR-04 (event) | 集成脚本校验 6 条无效记录、批次原子性、相同文件/来源去重；导入工作台 |
| FR-05 | 版本有效期重叠拒绝、旧快照保持；规则工作台 |
| FR-06 | 事件录入、编辑、提交、异人审核、日期归期测试、来源修订和审核记录 |
| FR-08、FR-15（event 协作） | 12 月度快照中 2880 条人员事件净分及数量对照；来源水位与保护；健康/就绪 |
| FR-12 | 申诉原公示绑定、调查及决定、待更正、跨服务复算、依赖恢复与新版发布后结案；申诉工作台 |
| FR-14（event、申诉协作） | CSV 公式保护、资源范围、下载权限与持久审计 |

本地 HTTP 测试使用 Spring Boot 4.1.2、Java 21、H2 MySQL 模式；真实 MySQL 8.4、团队网关、身份、人员、绩效及公示模块的最终 AC-31 / AT-06 仍需集成验证。当前代码仅实现本成员责任范围，测试替身不会被装入正式 Java 服务。

2026-12-23 本地隔离验收结果：后端 Maven 构建及 4 项单元测试、前端 TypeScript/Vite 构建、上述 HTTP 业务测试全部通过。实际快照逐条比对 2880 条月度员工记录，事件计数及净分一致。单轮 50 并发事件查询 P95 为 0.055 秒，50 次请求均成功；10000 条合法 CSV 记录整批导入耗时 0.717 秒。性能数据仅代表本地 H2 与隔离协作环境，正式部署后按任务书重新测量。
