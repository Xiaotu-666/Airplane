# FR-07 考勤与工作量汇总核验

成员 B 负责 personnel 和考勤页面。核验使用隔离 MySQL 8.4.7、JDK 21、Node 24.15.0、Windows 11、i7-14650HX、本机临时身份服务和 Edge。每次从 V1 至 V3 初始化新库。[接口实测记录](fr07-evidence.json) 包含构建摘要、输入样例、文件摘要、HTTP 状态、traceId、结果与耗时。tests 中的 name 对应下表记录名。[FR-02 回归](fr02-regression.json) 共 29 项通过。

| 需求 | 服务或页面 | 负责人 | 编号 | 证据及实测结果 | 缺陷编号 |
|---|---|---|---|---|---|
| FR-01 | personnel 考勤查询、版本及导入 | B | AC-01、02 人员部分 | anonymous 返回 401，cross-team、other、history access、other team file、employee denied 均为 403 | 无 |
| FR-04 | personnel 初始化与导入 | B | AC-07 考勤部分 | seed 共 2880 行，按 employee_id 和 period_id 对照原始 CSV 的编号、工作日、缺勤日、分钟和班次，全部相同。seed replay 返回原始批次 | 无 |
| FR-04 | POST /api/v1/imports/attendance | B | AC-09 考勤部分 | team commit 与 same file other key 并发提交返回同一批次，水位仅增 1，重启后同键复用。existing business key 换编号仍被拒绝 | 无 |
| FR-04 | 导入预览与提交 | B | FR07-IMPORT | recheck after preview 在预览后停用员工，提交返回 422。publication guard 返回 409。original 和 unchanged 三表校验值一致 | 无 |
| FR-07 | 考勤导入 | B | AC-14 | atomic rejection 第 3 行 28+1 超过考核月 28 天，第 4 行四个负数，第 8 行空值，整批拒绝并记录原始行号。见[错误截图](fr07-rejected.png) | 无 |
| FR-07 | GET /api/v1/attendance/completeness | B | AC-14 人员端 | missing 返回 422 MISSING_ATTENDANCE 并指出 NEW1。补入零工作日后 ready=true，eligible=false。见[缺失名单](fr07-missing.png)和[成功补录](fr07-imported.png) | 无 |
| FR-07 | 考勤汇总及历史 | B | FR07-HISTORY | revision fixture 在测试库构造两版已批准记录，只有第 2 版当前有效。full attendance 工作 28 天缺勤 0 天，全勤标记成立 | 无 |
| FR-15 | 人员服务 | B | AC-39 查询与导入部分 | metrics 中 50 并发 3 轮，150 个 HTTP 样本，P95 64 ms，失败 0。独立构造 834 名员工，10000 行预览 326 ms，实际提交 4706 ms，数据库确认 10000 条生效指针。10001 行拒绝 | 无 |

本轮 42 个 HTTP 用例通过。负载测试计时从本机请求发出至收到并解析响应，P95 取有序样本第 143 个。导入预览及提交各测一次，未含网络网关成本。完整性检查缺失时失败，真实核算任务中止及 240 人核算耗时需要与 C 联调；实际身份、路由需与 A 联调。受控更正审批、不可变快照另行验收。AC-08 针对事件服务。

## 复现与演示

在 cabin 目录执行。设置 JAVA_HOME，MySQL 默认 D:/mysql，可通过 MYSQL_HOME 指定。IDEA 可在 Maven 面板运行人员服务 package。原始数据文件预期为项目根目录下 02_数据包/01_业务数据/attendance.csv，其他位置请设置 ATTENDANCE_CSV 为绝对路径。未提供该文件时脚本略过 CSV 逐条比对及种子重传，完整复验须确认 matchedByEmployeePeriod 为 2880。

```powershell
mvn -B -pl services/personnel -am package
npm.cmd --prefix frontend ci
npm.cmd --prefix frontend run build
node services/personnel/verify.mjs --attendance
node services/personnel/verify.mjs
npm.cmd install --prefix services/personnel/target/ui-test --ignore-scripts playwright-core@1.56.1
node services/personnel/verify-ui.mjs
```

[接口脚本](../../services/personnel/verify-attendance.mjs) 与 [浏览器脚本](../../services/personnel/verify-ui.mjs) 输出到 services/personnel/target。浏览器流程先通过 FR-02 新增 UI-001，再检查缺失、模拟超范围、修正并导入，最后核对员工只读。演示使用 `node services/personnel/verify.mjs --demo`，进入新终端给出的网址，选 admin 令牌，点击“考勤汇总”。回到终端按回车会销毁演示库。

示例为 2025-03。若手动使用下面的 CSV，请先在同一演示库新增 UI-001，入职日期填 2025-01-01，状态为在职。把 28 改成 29 可演示拒绝。

```csv
attendance_id,employee_id,period_id,duty_days,absence_days,flight_minutes,flight_count
UI-AT,UI-001,2025-03,28,0,130,4
```
