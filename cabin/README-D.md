# 成员 D：事件与申诉更正

## 开发依据与范围

项目任务说明、课程任务书、附件一与 CABIN-1.1 为规则依据，系统架构设计说明书第 6、7、8 章为工程和协作依据。本目录实现 event 服务及 workflow 中的申诉功能。两个 Java 服务分别构建和启动，持有各自的数据。前端提供规则、事件、导入、申诉工作台，依赖身份、人员、绩效和公示模块的接口。

本次按团队最新架构 7.3、7.4 的范围互斥方案实现复算委托，原 ALL 公示发生申诉更正仍以 ALL 范围复算。若原 BASE 公示出现来源跨月或跨基地变更，相应影响域也需复算。原申诉保存 publication_id 与目标 version_id，另一张未结申诉继续有效。公示成功前待办持续保留。

技术栈为 Java 21、Spring Boot 4.1.2、Spring JDBC/Security、MySQL 配置及 Vue 3/TypeScript。H2 仅供隔离本地测试。Boot 版本按团队选定的 4.1.x 固定，网关成员需要与 Spring Cloud 2025.1.2 或同列车的兼容补丁协调。

## 本地检查

在 `cabin` 目录运行：

```powershell
mvn -B -pl services/event,services/workflow -am package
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

该脚本创建独立测试数据库，验证真实 Java HTTP 接口和跨服务命令。它把绩效服务与后续公示模块作为测试替身，不能替代团队完整计算及发布验收。基准 CSV 在测试脚本中只用于比较，Java 应用不读取核对基准。

## 独立服务部署与初始化

生成的两个可执行 JAR 分别位于 `services/event/target` 和 `services/workflow/target`。默认端口 8083、8085，默认绑定本机。正式运行时使用 `EVENT_DB_URL/USER/PASSWORD`、`WORKFLOW_DB_URL/USER/PASSWORD`、其他服务 URL 及独立的 `CABIN_TOKEN_<SERVICE>` 环境变量配置。各服务的数据库账号只访问所属 Schema。两个 SQL 文件及共享技术表脚本在独立空库初始化运行表。提供 `EVENT_SEED_DIR` 时以 CSV 方式授权离线装载规则、历史事件和审核，使用文件摘要避免重复初始化。workflow 仅在绩效服务生成真实 v1 并提供版本映射后设置 `WORKFLOW_SEED_DIR` 装载历史公示和申诉。

正式环境的业务时钟默认 Asia/Shanghai。隔离测试时可配置 `CABIN_FIXED_CLOCK`。生产或普通演示不要配置固定历史时钟。

## 联调契约

本成员实际入口整理在 [member-d.openapi.json](contracts/member-d.openapi.json)。沿用原参考路径的请求字段、错误结构、分页规则，并扩展草稿编辑、来源修订状态查询、审核、快照水位、发布保护及申诉处理状态。resource_id、事件/修订号及 version 为状态操作返回字段。CSV 预览和提交成功返回 201，行校验失败返回 422 并附带逐行报告。普通 CSV 导入只生成草稿，历史已审事实通过专用离线装载。规则维护权限授权给 DEPT_REVIEWER。TEAM_ASSISTANT 提交、TEAM_LEADER 异人审核，来源更正由部门审核人批准。

下表列出 D 的协作契约。主分支 `7e6856e` 已有绩效任务授权、结果查询与更正复算接口。隔离测试通过测试替身覆盖依赖故障，团队脚本 `tests/performance_integration.py` 可另外启动真实绩效、事件和流程服务。内部调用使用调用服务自己的 Bearer 凭据、X-Service-Name 和 X-Trace-Id。

| 所有者 | 请求 | 约定 |
|---|---|---|
| identity | POST /internal/v1/auth/introspect | 请求 token。返回 active、user_id、role_code、scope_type、scope_id、employee_id。由 identity 核验签名与持久会话有效性 |
| identity | GET /api/v1/auth/me | 返回当前已认证用户身份和范围，或登录接口附带 user |
| personnel | GET /internal/v1/employee-references，可带 period_id | 受控名册使用方式及返回字段见下方 B 接口交接 |
| performance | GET /internal/v1/calculation-tasks/{task_id}/authorization | 返回 authorized、operator_id、period_id、base_ids；event 校验完整计算域 |
| performance | GET /internal/v1/result-versions/{version_id}/employees/{employee_id} | 查询确定结果版本中的本人记录，至少返回 employee_id、version_id、period_id、base_id、team_id |
| performance | GET /internal/v1/result-versions/by-business-version | 按 period_id、scope_type、scope_id、result_version 查真实运行 version_id |
| performance | POST /internal/v1/correction-calculations | 请求 appeal_id、revision_id、period_id、scope_type、scope_id、rule_set_version、original_version_id。接受后返回 task_id。每个修订影响域的委托使用持久幂等键。绩效负责实际计算、依赖周期失效及候选登记 |
| performance | GET /internal/v1/calculation-tasks/{task_id} | 返回 task_id、status、version_id（成功时）、failure_code（失败时）；终态 FAILED 后流程服务保留重试记录并使用新尝试键 |
| personnel | GET /internal/v1/attendance-corrections?appeal_id=… | 考勤更正选择时返回已审核生效的修订 items；包含 revision_id、employee_id、status、old_period_id、new_period_id、old_base_id、new_base_id |
| workflow 公示模块 | GET /internal/v1/publication-commands/{command_id} | 返回 PREPARING、COMMITTED、ABORTED，event 根据终态释放持久化来源保护 |
| workflow 公示模块 | GET /api/v1/publications | 按授权返回可见公示及 publication_id、version、version_id、start_at、end_at、status |

workflow 公示模块与申诉模块使用同一 workflow 自有数据库。公示模块持有 `publications` 的审批及发布写权。归档事务应先锁住 publication_id 对应行，检查 `appeals.active_key IS NOT NULL` 且 publication_id 匹配的未结记录，只有窗口结束、待办均结案才更新。申诉创建也锁同一公示行，封闭并发竞态。内部 appeal-blockers 便于只读检测，归档应在同一数据库事务中完成最终校验。

### 需要成员 B 配合的接口

| 调用方及路径 | 已有行为 | B 需要补齐的行为及验收方式 |
|---|---|---|
| event → personnel，`GET /internal/v1/employee-references` | 人员服务校验 performance 专属凭据，仅返回在职员工 | 此 GET 路径单独接受 event 的凭据和服务名。返回员工编号、原绩效基地、队别、资格；历史事件台账还需要停用人员及其显式 status。验收时，event 能查名册、查询停用员工历史事件，新增该员工事件被拒绝；event 访问人员快照和写接口仍被拒绝。 |
| event → personnel，`GET /internal/v1/employee-references?period_id=YYYY-MM` | B 已按在职且入职日不晚于考核期末筛选 | 对 event 开放同一名册 GET 的带月份查询。仅含在职人员的精简响应可省略 status。验收时，25 日及之前入职者纳入当月，26 日入职者从下月纳入。D 的事件页与 B 的考勤页在相同计算域内应有相同员工集合。 |
| workflow → personnel，`GET /internal/v1/attendance-corrections?appeal_id=...` | 主分支尚无按申诉读取已生效考勤更正的内部入口 | 限 workflow 自身凭据读取。更正审核前返回空 items；生效后返回 revision_id、employee_id、status=APPROVED、old_period_id、new_period_id、old_base_id、new_base_id。B 登记更正时可用 personnel 凭据调用 D 已有的 `GET /internal/v1/appeals/{id}/correction-context` 核对员工、月份和更正类型。 |

### 成员 D 检查入口

共用前端构建同时输出人员首页 `/index.html` 与 D 的工作台 `/member-d.html`。启动 D 隔离脚本后，终端打印的本机地址直接进入 D 工作台。每次自动验收使用单独的 `.demo/<本次运行>/` 目录，`member-d-evidence.json` 记录真实返回的申诉号、修订号、审核 traceId、两个受影响月份的结果版本，以及分别在第一份和最后一份新版公示后的申诉状态。加 `--perf` 同时保存 `performance.json` 的原始响应时间样本。

## 需求与验收

| 需求 | 证据入口 |
|---|---|
| FR-04 (event) | 集成脚本校验 6 条无效记录、批次原子性、相同文件/来源去重；导入工作台 |
| FR-05 | 版本有效期重叠拒绝、旧快照保持；规则工作台 |
| FR-06 | 事件录入、编辑、提交、异人审核、日期归期测试、来源修订和审核记录 |
| FR-08、FR-15（event 协作） | 12 月度快照中 2880 条人员事件净分及数量对照；来源水位与保护；健康/就绪 |
| FR-12 | 申诉原公示绑定、调查及决定、待更正、跨服务复算、依赖恢复与新版发布后结案；申诉工作台 |
| FR-14（event、申诉协作） | CSV 公式保护、资源范围、下载权限与持久审计 |

### 2026-12-27 至 28 日复核

| 负责人 | 验收项 | 环境和输入 | 实测结果及证据 |
|---|---|---|---|
| D | FR-04／AC-08、09 | 原始 invalid_events.csv 六条错误，同文件先缺规则、后补齐规则 | 前端保留行号、字段、原因；新请求键可重新校验，同一成功文件重复提交复用原批次。[导入页面](evidence/member-d/import-errors.png) |
| D | FR-05、06、15／AC-10～13、26 | 新规则版本、25/26 日、失效授权重放及分页、员工调动后旧基地处于发布保护 | 旧快照保持，失效任务被拒，保护期间两地水位均保持；解除后旧、新基地水位各推进一次。[事件台账](evidence/member-d/event-list.png) |
| D | FR-12／AC-29～32、35 | event、workflow 分别用 H2 和本机独立 MySQL 9.5 空库执行同一组业务场景。人员、身份、绩效及公示协作用模拟接口或隔离数据 | 驳回有三步审计；跨月更正首月公示后仍待办，两个新版本均公示后结案；独立的未结申诉仍阻止归档。[H2 业务证据](evidence/member-d/h2-event-workflow.json) · [MySQL 业务证据](evidence/member-d/mysql-event-workflow.json) |
| D 与绩效接口 | FR-08、10、12、15／AC-21、22、31 | 团队脚本 tests/performance_integration.py 启动真实 performance（MySQL 9.5）、event 与 workflow（各自 H2）。人员和身份使用测试替身 | 2,880 条月度及 720 条汇总结果逐条对齐；6 月与 12 月来源更正分别触发复算，半年、年度依赖重建，旧版本可查。 |
| D | AC-39 本地事件查询与导入 | H2，50 个并发查询、10,000 行合法 CSV | 50 次全部成功，P95 0.392 秒，整批导入 9.046 秒。[原始样本](evidence/member-d/h2-performance.json) |
| D | 前端角色切换 | Edge、Vue 生产构建，交替使用队助理、部门审核人和员工，刻意延迟旧台账响应 | 新页面保持 12 条规则；员工可选择本人公示。前端静态目录同时包含人员和 D 两个入口。[申诉页面](evidence/member-d/employee-appeal.png) |

浏览器测试脚本为 `tests/member_d_ui.mjs`。启动 D 隔离演示后，在 `cabin` 下执行 `npm install --prefix .demo/ui-test playwright-core@1.55.0`，再执行 `node tests/member_d_ui.mjs <本机演示地址>`。测试通过本机 Edge 访问演示账号，截图保存在 `.demo/ui-test/evidence`。

本机可用的 MySQL 版本是 9.5。指定的 MySQL 8.4、团队网关、正式身份、真实人员接口及完整公示审批链仍需在团队环境验收。与主分支 7e6856e 比较，本次没有修改人员或绩效服务源码。
