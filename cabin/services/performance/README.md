# 绩效核算服务

使用 Java 21、Spring Boot 4.1.2 和 MySQL 8.4。当前阶段提供异步核算、结果版本及本地输入快照。默认监听 `127.0.0.1:8084`，使用独立操作员账号和 HTTP Basic 认证。团队身份及来源服务接入安排在后续联调。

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

仅在 `local` 配置下，认证后可向 `POST /internal/v1/input-snapshots` 提交一份完整基地快照。每次修订使用新的快照 ID。示例中的人员、考勤及事件均为模拟数据。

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

同一操作者、操作和幂等键下，重复请求返回原任务，载荷变更返回 409。失败后用新键提交复算。后台任务每 250 毫秒轮询，按 60 秒租约恢复中断任务。写入版本、结果明细、来源、周期依赖及成功状态使用同一个事务。历史结果可按原版本查询。
