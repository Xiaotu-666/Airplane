# 成员 B → C · 人员与考勤快照交接

对照 Airplane master 的 a6ad8da 版本，核对文件包括 performance 下的 SourceClient、RemoteInputs、CalculationService、ServiceAuthentication。B 提供以下 4 个内部接口。C 负责集成，当前证据来自隔离的人员服务和模拟任务授权端。

## 1. 运行配置

沿用 [人员服务数据库配置](../services/personnel/README.md)。两个服务的环境变量分别在 IDEA 运行配置或部署环境注入。每种令牌单独生成，调用方与接收方对应的值保持一致。禁止在仓库、请求示例、截图、日志中写入真实令牌。

| 变量 | B 人员服务 | C 绩效服务 |
|---|---|---|
| CABIN_TOKEN_PERFORMANCE | 验证调用方 performance | 请求人员服务时使用 |
| CABIN_TOKEN_PERSONNEL | 回查任务时使用 | 验证调用方 personnel |
| PERFORMANCE_URL | 默认 http://127.0.0.1:8084 | 本服务地址 |
| PERSONNEL_URL | 本服务地址 | 默认 http://127.0.0.1:8082 |
| PERFORMANCE_REMOTE_SOURCES | 无需设置 | 真实调用设为 true，事件来源另行配置 |

回环地址仅适用于同机运行。跨主机使用受保护网络与 HTTPS。内部路径限服务网络，不经公开网关。所有调用带 Authorization（Bearer 调用方令牌）、X-Service-Name（调用方服务名）、X-Trace-Id。人员服务验证 performance，回调时以 personnel 身份发出，沿用相同 traceId。业务用户不具备内部接口权限。模拟脚本的随机令牌仅在脚本进程内有效。

## 2. 调用顺序

1. C 通过 GET /internal/v1/employee-references 取 items，每名 ACTIVE 员工返回 employee_id、base_id、team_id、qualification。按原绩效基地，临时派驻不改变归属。TEAM 请求由 C 解析为完整 BASE。
2. C 在 calc_task 提交任务授权，进入 RUNNING / SNAPSHOTS，保持有效租约。发送 POST /internal/v1/personnel-snapshots，请求头 Idempotency-Key 建议取 task_id 加 -personnel。请求体示例如下。

```json
{
  "task_id": "TASK-01",
  "operator_id": "performance-operator",
  "period_id": "2025-03",
  "scope_type": "BASE",
  "scope_id": "BASE-01",
  "rule_set_version": "CABIN-1.1"
}
```

3. B 以 GET /internal/v1/calculation-tasks/{task_id}/authorization 回查 C。校验 authorized 为 true、operator_id 和 period_id 相同、base_ids 与完整所选基地集合相等。BASE 仅一个基地，ALL 的 scope_id 固定 CO-SIM。任务失效或授权不符返回 403，回查中断返回 503。示例任务需由绩效服务真实创建。
4. 创建返回 201，字段为 snapshot_id、count、hash、source_version、watermarks。count 为员工数。任务与请求键分别幂等。相同任务同参数在授权有效时返回原快照；相同键或任务改参数返回 409 IDEMPOTENCY_CONFLICT。失败回滚，不保留半成品。
5. C 在任务授权有效期内读取 GET /internal/v1/personnel-snapshots/{snapshot_id}?page=1&page_size=100。B 每页回查授权，直到全部读完前请保持任务处于 SNAPSHOTS。页码从 1 开始，默认 20，最大 100。响应含 items、page、page_size、total。items 为名册字段加 attendance 对象，其中有 employee_id、period_id、attendance_revision_id、duty_days、absence_days、flight_minutes、flight_count。
6. C 写入结果前请求 GET /internal/v1/input-versions?period_id=2025-03&scope_type=BASE&scope_id=BASE-01。对比 period_id 和 source_version，不一致则按过期输入处理。watermarks 为各基地的月份水位。重新核算须使用新任务和新键。

## 3. 一致性和异常

- 在 MySQL REPEATABLE READ 的同一视图内读取人员、考勤和水位，主表、逐基地版本、明细、审计与幂等记录同事务提交。分页只读持久化明细。hash 对全部 items 数组计算 SHA-256，小写十六进制。对象键递归按名称升序，数组按 employee_id 数据库升序，紧凑 UTF-8 JSON。source_version 对考核月、范围类型、范围编号、按基地排序的水位构成的数组计算摘要。
- 当前使用 2025 年发放版周期。期末前已入职（含期末）且当前 ACTIVE 为应有人员。零工作日保留。缺失生效考勤返回 422 MISSING_ATTENDANCE 和 details 员工编号列表。C 当前 SourceClient 将来源 422 统一转换为 INVALID_SNAPSHOT；联调时如需面向授权用户展示具体缺员，可在 B 的考勤页按组织检查，或由 C 安全传递经过范围过滤的业务错误。
- **年中入职边界**。C 当前名册请求未带考核月，取当前所有 ACTIVE 人员。发放版 240 人均在 2025 年之前入职，12 个月已逐页验证。若有新入职人员再核算早期月份，请 C 在月度名册请求追加 period_id，例如 GET /internal/v1/employee-references?period_id=2025-03，并与 D 确认相同口径。否则 C 校验名册时可能认为早期快照缺人。未保存历史在职区间，不能从当前状态还原过去的所有人员变动。
- 本阶段没有新增 Flyway 迁移，也没有新增公开页面。公示保护的服务间命令、受控更正审批和整链路联调单独验收。
