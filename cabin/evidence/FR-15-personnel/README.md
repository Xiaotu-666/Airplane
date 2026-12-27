# 人员与考勤快照 · 第三阶段核验

成员 B 负责 personnel。测试启动真实 Spring Boot 服务和本机临时 MySQL 8.4，重跑 V1 至 V3，Node 模拟绩效调用方和任务授权接口。独立测试不依赖其他成员服务，不连接开发业务库。对应 [B 与 C 内部协议](../../contracts/personnel-snapshots.md)。

## 复现

在 cabin 目录使用 Java 21、Node 24、MySQL 8.4。配置 JAVA_HOME，MySQL 默认 D:/mysql，可设置 MYSQL_HOME。先用 IDEA Maven 面板对人员服务执行 package，或执行以下第一行。结果位于 services/personnel/target。

```powershell
mvn -B -pl services/personnel -am package
node services/personnel/verify.mjs --snapshots
node services/personnel/verify.mjs --attendance
node services/personnel/verify.mjs
```

[核验脚本](../../services/personnel/verify-snapshots.mjs) 中的断言核对完整数据。[接口记录](snapshot-evidence.json) 保存构建 SHA-256、请求、状态、耗时、traceId、回调与结果摘要。分页记录只保留首条样本及计数，不保存服务令牌。

| 需求 | 负责人及入口 | 测试编号 | 证据记录名 | 结论 | 缺陷编号 |
|---|---|---|---|---|---|
| FR-01、FR-15 | B 内部鉴权 | S01 | wrong token、user denied、wrong peer、expired task | 令牌错误及用户令牌 401，错误服务或租约过期 403 | 无 |
| FR-15 | B 任务回查 | S02 | no lease、dependency unavailable、wrong operator、partial ALL、page reauthorization | 范围与身份不符 403，依赖中断 503，回查 trace 与请求一致 | 无 |
| FR-15 | B 创建快照 | S03 | concurrent 0 至 4、changed key payload、restart replay | 5 次并发含不同键，只生成一个快照及一条创建审计，改参数 409，重启复用原快照 | 无 |
| FR-15 | B 快照分页 | S04 | ALL 2025-01 至 2025-12 与各月 3 页 | 12 个全公司快照，36 页，每月 100、100、40 人；共 2880 条。逐月核对完整名册及独立重算摘要 | 无 |
| FR-07、FR-15 | B 版本和历史 | S05 | changed version、frozen page、new task、revised page | 真实修改员工资格后版本变化，临时库模拟考勤修订，旧快照全部字段不变，新快照读取 T-R2 和零工作日 | 无 |
| FR-07 | B 缺失阻断 | AC-14 人员部分 | missing attendance、new base missing | 生效指针缺失返回 422 和员工编号，无失败快照及任务幂等残留 | 无 |
| FR-02 | B 月度名册 | S06 | undated references、before hire、after hire、new base version | 新增 6 月 26 日入职员工，6 月名册 240 人，7 月 241 人，新基地 12 个月均有水位 | 无 |
| FR-15 | B 独立运行 | AC-36、37 人员部分 | restart replay、counts | 空库初始化及重启可读，只使用人员库。最终 14 个快照，50 个基地范围，3000 条明细 | 无 |

本次快照脚本有 86 个带独立编号或名称的请求检查。最终数量由 12 份全公司、2 份单基地快照构成。回归记录见 [FR-02](fr02-regression.json) 和 [FR-07](fr07-regression.json)。

范围限制：真实网关、绩效服务和事件服务未参与本轮，不将模拟授权当作 AC-38 的真实跨服务证据。完整核算、跨服务授权与故障恢复由成员 C 统一联调。当前 C 未带月份请求名册，跨月入职需按交接说明协调。
