# 绩效核算服务

Java 21 微服务，使用团队父工程管理的 Spring Boot 4.1.2、Spring Cloud 2025.1.2、Spring Security、Spring JDBC 和 MySQL 8.4。Spring Cloud LoadBalancer 从站点配置的实例中选择人员与事件服务。外部请求采用站点配置的操作员及 HTTP Basic，内部接口使用各服务独立的凭据。
## Docker 部署

以下命令在 `cabin` 目录运行。Dockerfile 只复制绩效源码、页面及构建配置，多阶段构建的运行镜像使用 Java 21 JRE 和非 root 用户。配置文件中的密码和令牌应通过运行环境注入。

### 本地联调

将 [本地模板](../../deploy/performance-local.env.example) 复制为 `.env.local`，填写两个不同的随机密码。使用 Docker Compose v2 启动应用及独立的 MySQL 8.4 容器。

```shell
docker compose --env-file .env.local -f compose.performance.yaml -f compose.performance.local.yaml up -d --build --wait
```

打开 [绩效页面](http://127.0.0.1:8084/performance/index.html)，默认用户为 `performance-operator`。本地配置启用 `local`、关闭远程快照、允许导入模拟数据，应用账号兼作该测试库的迁移账号。MySQL 不映射宿主机端口。停止服务时保留数据卷。

```shell
docker compose --env-file .env.local -f compose.performance.yaml -f compose.performance.local.yaml down
```

### 站点部署

从[站点模板](../../deploy/performance-site.env.example)创建私有环境文件 `.env`，配置托管 MySQL、应用与迁移账号、操作员密码、人员与事件服务实例和服务间凭据。站点只使用主配置。

```shell
docker compose --env-file .env -f compose.performance.yaml up -d --build --wait
```

默认对宿主机监听 `127.0.0.1:8084`，由反向代理终止 TLS。同一 Docker 网络内的来源服务可将 `PERFORMANCE_URL` 配为 `http://performance:8084`。跨主机时使用可达的内网地址。存活和就绪探针分别为 `/actuator/health/liveness`、`/actuator/health/readiness`。就绪探针包含数据库连通性。

[GitHub Actions](../../../.github/workflows/performance-docker.yml) 使用独立的 Compose 项目和临时凭据运行[冒烟测试](../../tests/performance_smoke.py)，验证页面、鉴权、快照、幂等核算、看板及候选导出限制。工作流只构建并测试镜像，不发布镜像或部署站点。

## JAR 构建与数据库配置
## 乘务员积分口径

执行 [CABIN-1.1 项目规则](../../../航空客舱项目_最终发放版/03_技术与验收/业务来源映射与脱敏说明.md)。本服务计算乘务员积分、名次和等级，管理干部的薪酬二次分配不在本次范围。

| 项目 | 计算方法 |
| --- | --- |
| 考核月 | 上月 26 日至当月 25 日，含首尾两天。公文取发文日，通知取接收日。 |
| 月度 | 工作天数大于 0 才参评。裸分为归期内已审事件分之和加全勤分，月度总分为 100 加裸分。缺勤为 0 时加 1 分。 |
| 半年和年度 | 总分为 `100 + (参评月裸分之和 + 周期全勤奖励) / 工作月数`，最后四舍五入到小数点后两位。连续覆盖整个周期的全勤月分别奖励半年 2 分、全年 4 分，年度不叠加半年奖。 |
| 零工作月 | 已有考勤且工作天数为 0 的月份不计入分母。整个周期没有工作月时不计总分、不排名。缺失考勤会阻止核算。 |
| 分组 | 按原绩效基地、参评资格分群。学员不足 35 人并入见习，合并后见习仍不足 35 人并入乘务员。乘务长和两舱各自排名。 |
| 名次和等级 | 先按总分、再按飞行分钟降序，两者都相同则并列并跳号。A 至 D 累计人数上限为组人数乘 10%、30%、90%、95% 后分别向上取整，其余为 E。边界并列从优。 |

例如某人半年内 6 个月均全勤，每月只有 1 分全勤分。半年裸分合计 6 分，再加半年奖励 2 分，总分为 `100 + (6 + 2) / 6 = 101.33`。若第六个月工作天数为 0，前五个月仍为全勤，则不享受半年奖励，结果为 `100 + 5 / 5 = 101.00`。

发放版统一使用累计上限处理小样本。当前输入按工作天数和缺勤天数判定全勤，未引入按假种、节假日或特殊人员分别计算的企业扩展规则。对应测试见 [边界用例](src/test/java/com/cabin/performance/domain/PerformanceBoundaryTest.java) 和 [全量比对](src/test/java/com/cabin/performance/domain/FullBaselineTest.java)。

## 独立构建和站点部署

在 `cabin` 目录使用 JDK 21 或更高版本及 Maven 3.9 构建。构建包含 [页面](../../frontend/src/views/performance/) 和 [接口客户端](../../frontend/src/api/performance/)，无需额外启动前端服务。

```shell
mvn -f services/performance/pom.xml package
```

1. 准备独立绩效库和最小权限应用账号。使用同机 MySQL 时可参考 [建库脚本](../../deploy/performance_bootstrap.sql)。远程数据库的账号应授权给后端的实际内网来源，按托管平台要求设置网络访问和证书信任。
2. 按站点配置模板设置 Spring Boot 进程环境变量。启用 `PERFORMANCE_MIGRATE=true` 时提供独立迁移账号和密码，Flyway 执行 V1 至 V8。完成迁移后可改为 `false` 并移除迁移凭据。升级时先迁移，再开放流量。
3. 使用 `java -jar services/performance/target/performance.jar` 启动，默认监听 `127.0.0.1:8084`。通过 `PERFORMANCE_BIND_ADDRESS` 和 `PERFORMANCE_PORT` 调整进程监听地址。网关只转发授权页面和公开 API，`/internal/` 仅在服务网络开放。
4. 通过 `GET /api/v1/performance/context` 核对当前操作员范围、来源模式和考核周期。外部访问使用 HTTPS。只有在本地隔离开发时才设置 JVM 参数 `-Dspring.profiles.active=local` 并关闭远程来源。

集成测试写入任务、版本和审计记录。仅当 `PERFORMANCE_DB_URL` 的主机为 `localhost` 或 `127.0.0.1` 且库名匹配 `performance_[a-z0-9_]*test` 时，Maven 才运行数据库集成测试。其他情况下自动跳过该组测试，核算边界和全量比对照常执行。测试使用独立账号和测试库，例如 `jdbc:mysql://localhost:3306/performance_test?connectionTimeZone=UTC&forceConnectionTimeZoneToSession=true`。

```shell
mvn -f services/performance/pom.xml test
```

## 本地核算流程

仅在 `local` 配置且远程来源关闭时，认证后可向 `POST /internal/v1/input-snapshots` 提交一份完整基地快照。每次修订使用新的快照 ID。示例中的人员、考勤及事件均为模拟数据。

```json
{
  "snapshot_id": "SIM-2025-03-01",
  "period_id": "2025-03",
  "scope_type": "BASE",
  "scope_id": "BASE-01",
  "personnel_version": "P1",
  "event_version": "E1",
  "employees": [{"employee_id": "E1", "base_id": "BASE-01", "qualification": "CREW"}],
  "attendance": [{"employee_id": "E1", "period": "2025-03", "duty_days": 20, "absence_days": 0, "flight_minutes": 3000}],
  "events": [{"event_id": "EV-01", "employee_id": "E1", "source_type": "NOTICE", "received_on": "2025-03-25", "points": 1.00, "approved": true}]
}
```

提交核算时带 `Idempotency-Key`，可选 `X-Trace-Id`。范围支持 `BASE` 和 `ALL/CO-SIM`。月度任务在受理时固定输入，未指定 `expected_input_version` 时选取同月同范围最新快照。缺少匹配快照时任务失败。

| 接口 | 说明 |
| --- | --- |
| `POST /api/v1/calculations/monthly` | 传入 `period_id`、`scope_type`、`scope_id`、`rule_set_version`（CABIN-1.1）和可选快照 ID `expected_input_version`。 |
| `GET /api/v1/calculations/aggregate-inputs` | 按 `cycle_id`、`scope_type`、`scope_id` 获取当前账号可汇总的月度版本。例如 `?cycle_id=2025-H1&scope_type=BASE&scope_id=BASE-01`。 |
| `POST /api/v1/calculations/aggregate` | 传入 `cycle_id`、`scope_type`、`scope_id`、`monthly_version_ids`。H1 或 H2 指定 6 个版本，Y 指定 12 个。每月一个，实际核算范围和来源模式必须一致。 |
| `GET /api/v1/calculations/{task_id}` | 查询状态、阶段、失败原因及成功后的版本 ID。 |
| `GET /api/v1/result-versions/{version_id}` | 查询版本元数据及业务序号。 |
| `GET /api/v1/result-versions/{version_id}/employees/{employee_id}` | 按任务归属与授权队别读取人员结果。越界返回 404。 |

同一操作者、操作和幂等键下，重复请求返回原任务，载荷变更返回 409。失败后用新键提交复算。后台任务每 250 毫秒轮询，按 60 秒租约恢复中断任务。写入版本、结果明细、来源、周期依赖及成功状态使用同一个事务。历史结果可按原版本查询。

### 月度来源变化与周期汇总

交接后，接手人可在自己获授权的核算范围内引用他人已公示（`PUBLICIZED`）或已归档（`FINALIZED`）的有效月度版本。原任务仍归发起人，新汇总的任务、审计和幂等记录归接手人。未公示的候选版仅原操作员可在对应范围使用，流程更正的候选版沿用原任务的归属。历史公示（`SUPERSEDED`）和过期版本（`STALE`）不可用于新汇总。

队别汇总可引用包含该队的完整基地公示版，执行时会核对人员服务解析的基地。队别候选版仅能用于同一队别。结果保留全基地排名口径，队级账号只能查看本队。个人账号没有核算权限。超出授权范围的请求返回 403，手工指定不可用版本或计算期间公示被替代时任务以 `INVALID_MONTHLY_VERSION` 失败，不生成结果。

普通月度核算保存成功时，按月份、实际核算范围和来源模式比较人员及事件的版本号与内容摘要。两份输入都相同的重复核算可继续引用。输入有变化时，同一事务将旧月度版本及引用它的半年、年度版本标记为 `STALE`。例如一月换版只影响 H1 和全年。更正前的公示及历史明细仍可按原授权查询。

新汇总固定提交的月度版本。远程模式还会复核各月人员和事件来源，即使尚未生成新月度结果，也会阻止使用已确认过期的输入。任务失败码为 `SOURCE_STALE` 时，先核算受影响月份，再选择有效的月度版本并使用新幂等键提交汇总。来源暂时不可用返回 `DEPENDENCY_UNAVAILABLE`，保留原有效状态。普通重算不会替用户改选月份，申诉更正仍按流程自动重建依赖周期。

从旧库升级时，[V8 迁移](src/main/resources/db/migration/V8__retire_changed_monthly_inputs.sql) 会核对同一范围内仍有效的历史月度输入，本地取最新成功核算的登记快照，远程取最近成功提交的月度输入。迁移仅修正核算状态，保留所有历史版本、明细、依赖及公示记录。

## 来源服务与权限

Spring Cloud 的 `DiscoveryClient` 通过站点环境配置加载服务实例。设置 `PERSONNEL_INSTANCES` 和 `EVENT_INSTANCES`，同一服务的多个地址用逗号分隔，支持站点路径前缀。可使用内网 DNS 服务名。每个服务单独使用 `RoundRobinLoadBalancer` 轮询，创建快照和获取该快照所有分页固定到同一实例。实例清单在启动时读取，更新后重新部署。当前不要求独立注册中心。单地址方式兼容下面的两个 URL 变量。

设置 `PERFORMANCE_REMOTE_SOURCES=true`，配置 `PERSONNEL_URL`、`EVENT_URL`（默认回环地址的 8082、8083 端口），使用普通配置启动。人员、事件、流程服务的 `PERFORMANCE_URL` 应指向本实例。为各服务分别生成不同凭据，运行时注入 `CABIN_TOKEN_PERFORMANCE`、`CABIN_TOKEN_PERSONNEL`、`CABIN_TOKEN_EVENT`、`CABIN_TOKEN_WORKFLOW`。服务互调使用 `Authorization: Bearer <调用方凭据>`、`X-Service-Name` 和 `X-Trace-Id`。不要把凭据写进代码或日志。

`PERFORMANCE_OPERATOR_SCOPE` 由服务端设置，默认 `ALL:CO-SIM`，也可指定 `BASE:BASE-01` 或 `TEAM:TEAM-01-01`。当前每实例配置一个操作员，尚未接入统一身份服务。队级请求示例为 `{"period_id":"2025-03","scope_type":"TEAM","scope_id":"TEAM-01-01","rule_set_version":"CABIN-1.1"}`。任务从人员名册解析唯一归属基地，计算全基地各群体名次，结果按发起队别过滤。人员服务需提供下列数据。

1. 月度核算和更正按考核月调用 `GET /internal/v1/employee-references?period_id=2025-03`，避免把当月尚未入职的人员列为缺员。队别汇总使用不带月份的名册解析基地。返回 `items`，每人含 `employee_id`、`base_id`、`team_id` 和 `qualification`。使用原绩效基地。
2. `POST /internal/v1/personnel-snapshots` 接收任务、操作员、月份、范围、规则集，按任务幂等。返回 `snapshot_id`、`count`、`source_version`、`hash` 及可选 `watermarks`。摘要为字段名递归排序、保留数组顺序、无额外空白的完整 items 数组 UTF-8 JSON 的 SHA-256。
3. `GET /internal/v1/personnel-snapshots/{id}?page=1&page_size=100` 返回 `items`、`page`、`page_size`、`total`。人员行包含名册字段和 `attendance`，其中有员工、考核月、考勤修订标识、工作天数、缺勤天数、飞行分钟。缺考勤会使任务失败。事件服务对应路径为 `event-snapshots`，每人一行并带有 `events` 数组。两边的 count 均按人员计。
4. 两个来源的 `GET /internal/v1/input-versions?period_id=...&scope_type=...&scope_id=...` 返回 `period_id` 和 `source_version`。写库前复核两份版本。远程模式可传 `expected_input_version`，取两份来源版本依次构成的紧凑 JSON 数组的 SHA-256 十六进制小写摘要。

来源回查 `GET /internal/v1/calculation-tasks/{id}/authorization` 仅允许人员和事件服务调用。任务在获取快照阶段且租约有效时才返回已授权的基地清单。人员快照创建返回 422 `MISSING_ATTENDANCE` 时，绩效任务保留该错误码，避免将人员服务提供的缺员清单直接回传给操作员。

| 内部路径，前缀为 `/internal/v1` | 用途 |
| --- | --- |
| `GET /result-versions/by-business-version` | 按 `period_id`、`scope_type`、`scope_id`、`result_version` 映射已公示的原版本。 |
| `GET /result-versions/{id}/employees/{employee_id}` | 读取指定版本的员工结果，包括后续被标为过期的历史版本。 |
| `POST /result-versions/{id}/verify` | 审核或发布前重新检查来源。来源变化返回 409 并标记月度及其依赖周期为 STALE，依赖不可用返回 503。 |
| `POST /correction-calculations` | 请求含 `appeal_id`、`revision_id`、`original_version_id`、`period_id`、`scope_type`、`scope_id`、`rule_set_version`，必传幂等键。 |
| `GET /calculation-tasks/{id}` | 轮询更正任务状态与版本 ID。 |

事件跨月更正时，流程服务为旧月和新月分别发命令，沿用原申诉与公示版本。成功生成新月度版本、保留旧结果、标记依赖过期和安排已存在的半年及年度汇总在同一事务完成。排队中同一原周期的重建任务会合并，执行时读取最新替代版本。手工提交的周期核算仍固定所选月度版本。复算成功后由流程服务决定是否审核与重新公示。

## 查询、看板与导出

以下接口前缀为 `/api/v1`。页面默认按范围自动匹配，查到结果后，翻页、排名、明细下钻、看板和导出沿用返回的 `version_id`。切换周期或修改基地、队别、员工编号时重新匹配。手动选定版本后，筛选不会自动换版。筛选不改变原基地排名。员工授权使用 `PERFORMANCE_OPERATOR_SCOPE=SELF:员工编号`，只允许查看本人已登记公示的结果。

未指定 `version_id` 时，系统按月份或汇总周期查找可见版本。员工、队别、基地和授权范围必须同时匹配版本内的同一条人员记录。系统优先使用匹配的当前公示或归档结果，其次才是本人有权预览的有效候选。全公司用户未指定范围时优先使用同类结果中的全公司版本。如果仍有多个基地可选，接口返回 422 `AMBIGUOUS_SCOPE`，可填写基地、队别或员工编号，也可手动选择版本。资格、群体、等级和参评状态只过滤已选版本中的记录。

| 接口 | 用途 |
| --- | --- |
| `GET /calculations`、`GET /result-versions` | 分页查询任务和列出可见版本。 |
| `GET /results`、`GET /results/aggregate` | 传考核月 `period_id` 或周期 `cycle_id`，可指定版本。支持 `base_id`、`team_id`、`employee_id`、`qualification`、`group_code`、`grade`、`status`。分页从 1 开始，每页最多 100 条。 |
| `GET /results/{result_id}/sources` | 按固定结果 ID 查询公式、计分日期、事件与考勤修订、群体和名次。周期版列出各月所用的结果 ID 和版本。 |
| `GET /dashboard` | 复用筛选条件，返回参评人数、均分、最高和最低分、群体、趋势及等级和事件类别统计。当前授权范围没有上报数据时，外部指标返回 null。 |
| `POST /exports/results` | 携带幂等键，传 `{"format":"CSV","filters":{"version_id":"实际版本ID"}}`。仅导出有效公示版或归档版，固定版本及筛选范围，下载全部匹配行。 |
| `GET /export-tasks/{id}`、`GET /export-tasks/{id}/download` | 查询导出状态和下载。有效期 1 小时，下载时复核当前权限，创建和下载均写审计。 |

### 正式结果导出

创建、幂等重试、任务查询和下载均检查当前账号授权及版本状态。只有核算状态为 `CALCULATED` 且公示状态为 `PUBLICIZED` 或 `FINALIZED` 的版本可导出。无公示、过期或已被替代的版本仍按原权限提供查询，正式导出返回 409 `RESULT_NOT_EXPORTABLE`。旧链接不会自动改用新版。已过有效期的链接返回 410。

CSV 保留原有列，末尾追加 `publication_id` 和 `publication_status`，记录下载时的公示编号和状态。页面仅对可正式导出的版本显示导出按钮。没有收到流程服务公示通知时，请核对通知状态。

### 看板范围与发起队别

`GET /dashboard`、`GET /results` 和 `GET /results/aggregate` 在有匹配版本时返回 `scope`。`scope.version` 是读取本次结果时的版本信息，`scope.version.requested_team_id` 表示发起队别。`scope.base_id`、`scope.team_id` 和 `scope.employee_id` 表示实际生效的组织和人员限制。页面将发起队别单独列出，筛选、分页和排名下钻保留同一版本和账号授权。

例如 TEAM-01-01 发起的基地核算，未公示时只预览该队。公示后，全公司或本基地账号可查看 BASE-01，选择 TEAM-01-02 后只统计第二队。队级账号始终限于授权队别，个人账号始终限于本人。参评人数与平均分按所选人员统计，名次和群体人数保留原基地口径。

月度趋势按当前考核月和此前 11 个自然月查找相同核算范围的版本。当前月固定为所选版本。比较公示数据时，历史月份仅使用有效公示或归档版本，无需同一队别发起。预览时优先使用已公示版本，缺少公示时可使用有权查看的有效候选版。单队候选版只能计入同一队的趋势。半年、全年趋势仍使用该周期实际引用的月度版本。

公示状态及外部统计的接收端已实现。以下新增的服务间通知需要提供方配合发送，测试脚本用模拟通知验证。未收到公示通知的核算版本仅作授权操作员预览。

- 流程服务调用 `PUT /internal/v1/result-versions/{id}/publication`，示例为 `{"publication_id":"PUB-03","status":"FINALIZED","version":2}`。同一修订重复消息幂等，版本倒退返回 409。
- 事件、流程、人员分别调用 `PUT /internal/v1/result-versions/{id}/indicators`，上报各自的待审事件、待处理申诉和派驻人数。示例为 `{"scope_type":"TEAM","scope_id":"TEAM-01-01","count":5,"observed_at":"2025-04-01T01:00:00Z"}`。按已认证的服务身份区分指标，按版本、组织范围、观测时间保存，忽略过时通知。个人和非组织筛选不展示组织汇总值。

## 跨服务联调

先生成 `services/performance/target/performance.jar`。测试脚本使用回环地址和随机端口直接启动 JAR。事件与流程服务使用 `member-d/event-appeal` 的 `c3ea1e9`，在该版本的独立 `cabin` 目录执行 `mvn -pl services/event,services/workflow -am -DskipTests package`，将 `PERFORMANCE_PEER_ROOT` 设为该目录的绝对路径。若三者处于同一工程，可省去此变量。

设置 `PERFORMANCE_MEASURE=true` 可同时执行 3 轮、每轮 50 并发的 HTTP 分页查询。原始耗时、错误数、核算版本和 trace ID 写入 `services/performance/target/performance-timings.json`。计时包括认证、远程快照、排队、持久化及查询确认。性能数据仅代表测试环境。

为每次联调创建本机独立空库，例如 `performance_e2e_test`。配置上面的 JDBC 地址和应用、迁移账号及密码，确保 `mysql` 命令可用或指定 `MYSQL_CLIENT`。使用 Python 3.10 以上执行 `python tests/performance_integration.py`。脚本只接受本机 `performance_*test` 空库，使用随机端口和临时凭据，退出时关闭子进程，保留测试库用于检查。

默认模式启动绩效服务（MySQL）、事件和流程服务（各自独立 H2），使用基于模拟 CSV 的人员与身份测试替身。脚本核对 12 个月和 3 个周期的全部结果行，覆盖服务中断、错误摘要、分页不一致、缺考勤、来源变化、越权、申诉跨月更正、重复命令、历史可读、跨账号交接、看板筛选及正式导出。日志位于 `services/performance/target/integration-*.log`。

### 真实人员服务联调

1. 使用 `mvn -f services/personnel/pom.xml -DskipTests package` 生成独立的 `personnel-service.jar`。人员工程在其他目录时，将 `PERFORMANCE_PERSONNEL_ROOT` 设为它的 `cabin` 目录。两个服务使用各自的可执行 JAR 和独立数据库。
2. 为人员服务另建本机空库 `personnel_e2e_test`，按[人员服务说明](../personnel/README.md)配置 `PERSONNEL_DB_URL`、应用与迁移账号。设置 `PERFORMANCE_REAL_PERSONNEL=true` 后运行同一脚本。本模式核对两个库的快照清单、人员考勤修订、失效租约、全量基准、队别核算及跨月更正。身份认证和公示通知仍使用测试数据。
3. 在 `dadd7d7` 与事件服务 `c3ea1e9` 的组合中，人员服务的名册接口只接受绩效服务身份。事件服务以自己的身份读取名册时被拒，直连核算返回 `DEPENDENCY_FORBIDDEN`。双方需约定事件服务对 `GET /internal/v1/employee-references` 的只读授权和考核月口径。
4. 当前组合可在测试脚本中另设 `PERFORMANCE_EVENT_ROSTER_FIXTURE=true`，仅为事件服务提供 CSV 名册。脚本先比较真实名册与样本的员工编号、基地、队别和资格。绩效服务仍直连真实人员、考勤、事件和流程接口。该选项只用于隔离联调，双方完成接口对接后应关闭并重新验证直连。
