# 绩效核算服务

使用 Java 21、Spring Boot 4.1.2 和 MySQL 8.4，提供异步核算、结果版本、来源快照与更正复算。默认监听 `127.0.0.1:8084`。外部请求沿用独立操作员和 HTTP Basic，部署时配置操作员授权范围。内部接口使用独立服务凭据。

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

## 启动和测试

1. 在独立空库环境用 MySQL 管理员执行 [performance_bootstrap.sql](../../deploy/performance_bootstrap.sql)，保存随机生成的两个账号密码。
2. 设置 `PERFORMANCE_DB_PASSWORD`、`PERFORMANCE_MIGRATION_PASSWORD` 和 `PERFORMANCE_OPERATOR_PASSWORD`。默认应用账号为 `performance_app`，迁移账号为 `performance_migration`，操作员为 `performance-operator`。可用 `PERFORMANCE_DB_USER`、`PERFORMANCE_MIGRATION_USER` 和 `PERFORMANCE_OPERATOR` 覆盖。默认数据库为本机 `performance_db`，可通过 `PERFORMANCE_DB_URL` 修改。
3. 在 `cabin` 目录运行以下命令。启动时 Flyway 创建表并登记 2025 年 12 个考核月。

```shell
mvn -pl services/performance spring-boot:run -Dspring-boot.run.profiles=local
```

集成测试会提交任务、写入快照和版本。使用专用空测试库，显式设置 `PERFORMANCE_DB_URL` 为该库的 JDBC 地址及对应账号密码，再运行以下命令。未设置该地址时只执行内核和全量基准测试。

```shell
mvn -pl services/performance test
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
| `POST /api/v1/calculations/aggregate` | 传入 `cycle_id`、`scope_type`、`scope_id`、`monthly_version_ids`。H1 或 H2 指定 6 个版本，Y 指定 12 个。版本必须属于同一操作者、同一范围及对应月份。 |
| `GET /api/v1/calculations/{task_id}` | 查询状态、阶段、失败原因及成功后的版本 ID。 |
| `GET /api/v1/result-versions/{version_id}` | 查询版本元数据及业务序号。 |
| `GET /api/v1/result-versions/{version_id}/employees/{employee_id}` | 按任务归属与授权队别读取人员结果。越界返回 404。 |

同一操作者、操作和幂等键下，重复请求返回原任务，载荷变更返回 409。失败后用新键提交复算。后台任务每 250 毫秒轮询，按 60 秒租约恢复中断任务。写入版本、结果明细、来源、周期依赖及成功状态使用同一个事务。历史结果可按原版本查询。

## 来源服务与权限

设置 `PERFORMANCE_REMOTE_SOURCES=true`，配置 `PERSONNEL_URL`、`EVENT_URL`（默认回环地址的 8082、8083 端口），使用普通配置启动。人员、事件、流程服务的 `PERFORMANCE_URL` 应指向本实例。为各服务分别生成不同凭据，运行时注入 `CABIN_TOKEN_PERFORMANCE`、`CABIN_TOKEN_PERSONNEL`、`CABIN_TOKEN_EVENT`、`CABIN_TOKEN_WORKFLOW`。服务互调使用 `Authorization: Bearer <调用方凭据>`、`X-Service-Name` 和 `X-Trace-Id`。不要把凭据写进代码或日志。

`PERFORMANCE_OPERATOR_SCOPE` 由服务端设置，默认 `ALL:CO-SIM`，也可指定 `BASE:BASE-01` 或 `TEAM:TEAM-01-01`。当前每实例配置一个操作员，尚未接入统一身份服务。队级请求示例为 `{"period_id":"2025-03","scope_type":"TEAM","scope_id":"TEAM-01-01","rule_set_version":"CABIN-1.1"}`。任务从人员名册解析唯一归属基地，计算全基地各群体名次，结果按发起队别过滤。人员服务需提供下列数据。

1. `GET /internal/v1/employee-references` 返回 `items`，每人含 `employee_id`、`base_id`、`team_id` 和 `qualification`。使用原绩效基地。
2. `POST /internal/v1/personnel-snapshots` 接收任务、操作员、月份、范围、规则集，按任务幂等。返回 `snapshot_id`、`count`、`source_version`、`hash` 及可选 `watermarks`。摘要为字段名递归排序、保留数组顺序、无额外空白的完整 items 数组 UTF-8 JSON 的 SHA-256。
3. `GET /internal/v1/personnel-snapshots/{id}?page=1&page_size=100` 返回 `items`、`page`、`page_size`、`total`。人员行包含名册字段和 `attendance`，其中有员工、考核月、考勤修订标识、工作天数、缺勤天数、飞行分钟。缺考勤会使任务失败。事件服务对应路径为 `event-snapshots`，每人一行并带有 `events` 数组。两边的 count 均按人员计。
4. 两个来源的 `GET /internal/v1/input-versions?period_id=...&scope_type=...&scope_id=...` 返回 `period_id` 和 `source_version`。写库前复核两份版本。远程模式可传 `expected_input_version`，取两份来源版本依次构成的紧凑 JSON 数组的 SHA-256 十六进制小写摘要。

来源回查 `GET /internal/v1/calculation-tasks/{id}/authorization` 仅允许人员和事件服务调用。任务在获取快照阶段且租约有效时才返回已授权的基地清单。其余内部联调接口限流程服务调用。

| 内部路径，前缀为 `/internal/v1` | 用途 |
| --- | --- |
| `GET /result-versions/by-business-version` | 按 `period_id`、`scope_type`、`scope_id`、`result_version` 映射已公示的原版本。 |
| `GET /result-versions/{id}/employees/{employee_id}` | 读取指定版本的员工结果，包括后续被标为过期的历史版本。 |
| `POST /result-versions/{id}/verify` | 审核或发布前重新检查来源。来源变化返回 409 并标记月度及其依赖周期为 STALE，依赖不可用返回 503。 |
| `POST /correction-calculations` | 请求含 `appeal_id`、`revision_id`、`original_version_id`、`period_id`、`scope_type`、`scope_id`、`rule_set_version`，必传幂等键。 |
| `GET /calculation-tasks/{id}` | 轮询更正任务状态与版本 ID。 |

事件跨月更正时，流程服务为旧月和新月分别发命令，沿用原申诉与公示版本。成功生成新月度版本、保留旧结果、标记依赖过期和安排已存在的半年及年度汇总在同一事务完成。排队中同一原周期的重建任务会合并，执行时读取最新替代版本。手工提交的周期核算仍固定所选月度版本。复算成功后由流程服务决定是否审核与重新公示。

## 跨服务联调

在 `cabin` 目录执行 `mvn -pl services/performance -DskipTests package`。事件与流程服务使用 `member-d/event-appeal` 的 `c3ea1e9`，在该版本的独立 `cabin` 目录执行 `mvn -pl services/event,services/workflow -am -DskipTests package`，将 `PERFORMANCE_PEER_ROOT` 设为该目录的绝对路径。若三者处于同一工程，可省去此变量。

为每次联调创建本机独立空库，例如 `performance_e2e_test`。配置上面的 JDBC 地址和应用、迁移账号及密码，确保 `mysql` 命令可用或指定 `MYSQL_CLIENT`。使用 Python 3.10 以上执行 `python tests/performance_integration.py`。脚本只接受本机 `performance_*test` 空库，使用随机端口和临时凭据，退出时关闭子进程，保留测试库用于检查。

脚本启动绩效服务（MySQL）、事件和流程服务（各自独立 H2），人员快照和身份校验使用基于模拟 CSV 的测试替身。它核对 12 个月和 3 个周期的全部结果行，并覆盖服务中断、错误摘要、分页不一致、缺考勤、来源变化、越权、申诉跨月更正、重复命令、历史可读及依赖汇总。日志位于 `services/performance/target/integration-*.log`。
