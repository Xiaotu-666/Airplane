# FR-03 派驻管理 · 成员 B 核验

[接口说明](../../contracts/personnel-fr03.md) · [后端核验脚本](../../services/personnel/verify-assignments.mjs) · [浏览器脚本](../../services/personnel/verify-ui.mjs) · [接口实测数据](fr03-evidence.json)

## 复现

打开 cabin，使用 Java 21、Node 24、MySQL 8.4 与 Edge。设置 JAVA_HOME，MySQL 安装目录默认 D:/mysql，可用 MYSQL_HOME 更改。默认从 cabin 上级目录读取 02_数据包；其他位置设置 CABIN_DATA_DIR 指向 02_数据包。保留两个子目录及文件 01_业务数据/assignments.csv、03_异常与边界/assignment_cases.csv。脚本每次从 V1 至 V3 初始化独立临时 MySQL，使用模拟身份和绩效任务授权，正常退出时自动清理。

```powershell
mvn -B -pl services/personnel -am package
npm.cmd --prefix frontend ci
npm.cmd --prefix frontend run build
node services/personnel/verify.mjs --assignments
npm.cmd install --prefix services/personnel/target/ui-test --ignore-scripts playwright-core@1.56.1
node services/personnel/verify-ui.mjs
```

IDEA 也可在 Maven 面板执行人员服务 package。实测输出位于 services/personnel/target。记录 tests 中的 name 对应下表操作，input、status、trace、result 分别记录输入、HTTP 状态、追踪编号与结果。performance 记录真实人员快照和数据库校验值。

| 需求 | 服务或页面 | 负责人 | 编号 | 证据及结果 | 缺陷编号 |
|---|---|---|---|---|---|
| FR-03 | personnel 清单 | B | FR03-Q | seed 对照 48 条派驻的所有 CSV 字段，date intersection、next day 验证北京时间日期边界 | 无 |
| FR-03 | POST assignments | B | AC-05 | AS-BOUND-01 与 AS-0003 在 5 月 9 日 23:59:59 共享端点，409 OVERLAP；02 相隔一秒返回 201；03 倒置返回 422 INVALID_RANGE | 无 |
| FR-03 | 绩效来源 | B | AC-06 人员部分 | 在线批准后实际创建 2025-05 原基地快照。SIM-E0001 仍归 BASE-01，人数 60。员工、考勤和范围水位前后校验值相同 | 无 |
| FR-01 | 对象与审批授权 | B | AC-01～03 派驻部分 | 匿名 401，跨队查询、跨队审批、本人审核、管理员审核及普通员工写入均 403 | 无 |
| FR-03 | /review | B | FR03-C | race 两条相交申请并发批准，只有一条生效。same row 同一申请并发批准与驳回，一条成功，另一条 VERSION_CONFLICT | 无 |
| FR-03 | /cancel、/reviews | B | FR03-H | 提交、批准、取消按版本留痕，取消后冲突消失。验证驳回、终态拒绝、重启后同键响应复用 | 无 |
| FR-02、FR-03 | 停用保护 | B | FR03-I | 提交后在临时库模拟员工停用，新增与审批被拒绝，可撤回原申请 | 无 |
| FR-03 | Vue 页面 | B | FR03-UI | [冲突明细](fr03-conflict.png)、[异人审批](fr03-approval.png)、[时间轴](fr03-timeline.png) | 无 |

派驻脚本共 49 个具名 HTTP 检查，另核对数据库、原始 CSV 与快照数据。AC-06 最终绩效结果和排名需成员 C 接入真实绩效服务后验证。本轮不宣称通过整系统核验。

## 手动演示

在 cabin 执行 `node services/personnel/verify.mjs --demo`。用 team 令牌进入派驻管理，登记 SIM-E0003，目的基地 BASE-02。选择 2025-05-09 23:59:59 至 2025-05-12 10:00:00 检查冲突。将开始时间改为 2025-05-10 00:00:00 后保存、提交。使用页面的断开连接按钮切换到 leader，筛选待审核，填写意见后批准。重置筛选，点击员工编号查看时间轴，点击审批记录查看操作人和意见。切换身份期间保持演示终端运行，按回车将销毁临时数据。
