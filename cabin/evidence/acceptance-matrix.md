# CABIN-1.1 验收矩阵

验收以发放版的 15 类功能和 40 条用例为准。使用合成种子，月度和周期结果由实际服务计算，再按业务键与外部基准逐字段比对。浏览器用例使用真实登录和接口，分别检查员工、队助理、部门审核人的工作区。

[发放版验收清单](../../航空客舱项目_最终发放版/03_技术与验收/验收清单.md) · [技术接口与一致性说明](../../航空客舱项目_最终发放版/03_技术与验收/接口与一致性说明.md) · [整套联测记录](team-acceptance.json) · [网关联测脚本](../tests/team_acceptance.py) · [浏览器联测脚本](../tests/team_browser.mjs)

联测使用干净提交 `3f8fc9f`、JDK 21.0.10 和 MySQL 8.4.7。Maven 通过 54 项测试，包含 26 项真实数据库集成测试。网关联测验证 2,880 条月度结果和 720 条汇总结果，差异为 0。50 并发分页查询 P95 为 0.312 秒，失败 0 次，240 人 3 月核算为 0.953 秒，10,000 行事件导入为 12.797 秒。

| 用例 | 需求与负责人 | 实现及验证依据 |
| --- | --- | --- |
| AC-01 | FR-01 · A | 网关匿名查询 `/results` 返回 401，见联测脚本基线阶段。 |
| AC-02 | FR-01 · A、B、C | 员工的跨人来源查询、队助理的跨队人员查询、看板与导出均返回 403，见 `authorization`。 |
| AC-03 | FR-01 · A | 管理员携带伪造审核身份头提交公示返回 403，原分值保持一致，见 `authorization`。 |
| AC-04 | FR-02 · B | 人员服务检查员工编号、组织引用和队别归属，使用 [人员校验脚本](../services/personnel/verify.mjs) 及 [FR-02 样本](FR-02/fr02-evidence.json)。 |
| AC-05 | FR-03 · B | 相接区间冲突、下一秒可接续和起止倒置由 [派驻校验脚本](../services/personnel/verify-assignments.mjs) 对照发放版夹具。 |
| AC-06 | FR-03 · B、C | 人员快照保留员工原绩效基地，见 [快照校验](../services/personnel/verify-snapshots.mjs) 及 [月度集成脚本](../tests/performance_integration.py)。 |
| AC-07 | FR-04 · A、B、D | 基线计算实际读取空库装载的种子。历史公示和申诉各 12 条逐字段校验，并映射到实际核算版本，见 `workflow_history`。 |
| AC-08 | FR-04 · D | 事件导入六条非法记录的行号和错误码与夹具一致，整批拒绝，事件数保持一致，见 `csv.invalid`。 |
| AC-09 | FR-04 · D | 同一文件提交复用原批次，变更文件但重复引用同一来源号时拒绝，见 `csv`。 |
| AC-10 | FR-05 · D | 规则新版本与旧快照隔离，重叠生效区间拒绝，见 [事件与流程回归脚本](../tests/member_d_local.py)。 |
| AC-11 | FR-06 · D | 提交者的审核请求返回 403，见 `stale_publication.self_review`。同一账号更换角色的场景见事件回归脚本。 |
| AC-12 | FR-06 · D、C | 草稿、提交和驳回不计分。纯算法夹具和 2,880 条月度网关结果均比对已审事件数及事件分。 |
| AC-13 | FR-06、FR-08 · D、C | 四条日期夹具由 `PeriodTest` 和 `PerformanceBoundaryTest` 对照业务归期。 |
| AC-14 | FR-07 · B、C | 缺失、负数及超出月份天数的考勤阻断核算，见 [考勤校验脚本](../services/personnel/verify-attendance.mjs) 和 `PerformanceBoundaryTest`。 |
| AC-15 | FR-08 · C | 计分、全勤和未审核事件边界由 `PerformanceBoundaryTest` 校验，着重核对 102 分场景。 |
| AC-16 | FR-08 · C | 同键同载荷返回原任务，变更载荷返回冲突，见 `calculation_idempotency`。 |
| AC-17 | FR-08、FR-15 · A、C、D | 停止真实事件服务后失败任务无结果版本，正式已公示结果可读。事件恢复后原任务条件用新键核算成功，见 `source_outage`。 |
| AC-18 | FR-09 · C | `PerformanceBoundaryTest` 验证各基地 34 人合并、35 人保留独立群体。 |
| AC-19 | FR-09 · C | 同一测试逐条核对排名夹具的名次、等级和群体人数。 |
| AC-20 | FR-09 · C | 同分比较飞行分钟，分钟相同竞争排名并列且跨界从优，见排名边界测试。 |
| AC-21 | FR-08、FR-09 · C | 12 个月共 2,880 条实际核算结果逐字段对账，见 `baseline_months` 和 `monthly_rows`。 |
| AC-22 | FR-10 · C | 上半年、下半年和全年共 720 条结果逐字段对账，见 `baseline_cycles` 和 `cycle_rows`。 |
| AC-23 | FR-10 · C | 周期完整但工作月为零不参评，得分为空，见 `PerformanceBoundaryTest` 的周期夹具。 |
| AC-24 | FR-10 · C | 部分工作月分母正确，缺月阻断，见周期夹具与 `CalculationIntegrationTest`。 |
| AC-25 | FR-10 · C | 全勤奖励和 102.33 分边界由 `PerformanceBoundaryTest` 校验。 |
| AC-26 | FR-11 · A、C | 未终审候选禁止发布，新的来源审批使已终审候选返回 `SOURCE_STALE`，见 `publication_retry` 与 `stale_publication`。 |
| AC-27 | FR-11 · A | 两个真实队负责人以相同预期版本同时预审，只产生一项成功，另一项返回 409，见 `publication_retry.concurrent_reviews`。 |
| AC-28 | FR-11 · A | 客户端模拟丢失真实公示的成功响应，同键重试保留原公示且无重复，流程重启后仍可重放，见 `publication_retry`。 |
| AC-29 | FR-11、FR-12 · A、D | `PublicationClockTest` 对照发放版四个时钟样例；真实联测也检查到期后拒绝提交。 |
| AC-30 | FR-12 · D、A | 驳回申诉保存调查及理由，分值保持一致，见 `archive_blocker`。 |
| AC-31 | FR-12 · D、B、C、A | 考勤与跨月事件更正后按受影响的月份和基地复算。全司 V1 公示仅在 A 基地切换为 V2、V3，B 基地保留 V1，两边的原申诉均保留原公示和结果引用。见 [跨基地专项](../tests/team_cross_base.py)。 |
| AC-32 | FR-11、FR-12 · A、D | 跨基地切换后，原全司公示到期仍能处理此前受理的 B 基地申诉。未结时返回 `OPEN_APPEALS`，处理完毕后归档成功。见 [跨基地专项](../tests/team_cross_base.py)。 |
| AC-33 | FR-09、FR-13 · C、A | 基地、队别、周期和版本筛选与明细、CSV 对账。未来基地新版到时生效，其他基地保留旧 ALL 版。已创建任务沿用发起时版本，见 `views` 与 `scheduled_scope`。 |
| AC-34 | FR-14 · B、C、D | 四类 CSV 经网关下载。文本公式前缀被转义，负数仍可按数值读取，见 `csv`。 |
| AC-35 | FR-14 · A、B、C、D | 真实事件更正、终审和公示审计含操作者、时间、对象、版本和追踪 ID，见 `audit.correction_chain`。 |
| AC-36 | FR-15 · A、B、C、D | 使用 JDK 21 从独立 MySQL 空库启动全部业务组件及网关，实测单服务重启。Docker Compose v2.40.3 通过配置校验。容器引擎下的实际启动仍待验收。 |
| AC-37 | FR-15 · A、B、C、D | 各服务 JDBC 配置指向分别授权的数据库，通过受控接口交换业务引用。见 [团队编排](../compose.team.yaml) 和 [数据库授权](../deploy/team-init-db.sh)。 |
| AC-38 | FR-15 · A、B、C、D | 使用独立的核算请求追踪 ID，验证绩效、人员快照和事件快照链路，见 `calculation_trace`。 |
| AC-39 | 非功能 · A、B、C、D | 保留 50 并发样本、12 个月核算耗时及 10,000 行导入耗时，见 `metrics`。 |
| AC-40 | 数据保护 · A、B、C、D | 发放版种子和浏览器账号均为合成数据。镜像构建排除本地凭据文件、日志和验收产物，见 [数据来源说明](../../航空客舱项目_最终发放版/03_技术与验收/业务来源映射与脱敏说明.md) 和 [构建排除规则](../.dockerignore)。 |

## 需求分析第 6.2 节补充复验

- 12 秒慢依赖返回 HTTP 503 和追踪 ID。网关测试验证鉴权与导入共享同一个十秒上限，普通查询超时保留重试提示。见 [网关集成测试](../gateway/src/test/java/com/cabin/gateway/GatewayPolicyIntegrationTest.java)。
- 看板下钻、绩效核算、审批、公示及账号分页均从第 1 页开始，每页 20 条。浏览器联测通过真实网关和发放版合成数据执行，另覆盖重复全勤规则被拒、队助理登记事件、队负责人审核以及 CSV 下载。见 [浏览器验收脚本](../tests/team_browser.mjs)。
- 10,000 行导入保留预览、来源去重、整批事务和逐事件审计。Windows 隔离 MySQL 的网关联测耗时约 3.70 秒。见 [整栈验收脚本](../tests/team_acceptance.py)。
