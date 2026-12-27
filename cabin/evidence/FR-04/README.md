# FR-04 员工与派驻导入核验

成员 B · personnel 及 Vue 批量导入页。使用隔离 MySQL 8.4.7、Java 21、Node 24.15.0、本机模拟身份、Edge 和 i7-14650HX。未修改原始数据包或开发业务库。

## 页面演示

在 cabin 目录运行 `node services/personnel/verify.mjs --demo`。打开终端给出的页面，用 team 临时令牌登录，进入“批量导入”。保持该终端运行，在同一临时库中按顺序演示。

1. 选择员工档案，上传 [错误示例](demo/00-invalid.csv)，预览会提示第 2 行日期无效，确认按钮不可用。
2. 更换为 [有效员工](demo/01-employees.csv)，预览后确认。在“组织与员工”查询 F4-UI。
3. 回到“批量导入”，选择派驻草稿，上传 [派驻示例](demo/02-assignments.csv)。确认后到“派驻管理”按 F4-UI 查询并提交。切换 leader 令牌进行审核。
4. 可重传同一文件查看原批次。不要在正式基准库中增加演示员工。终端按回车销毁临时库。

## 追踪矩阵

[接口记录](fr04-evidence.json) 的 tests 保存操作名、样例或摘要、身份、HTTP 状态、批次、错误、耗时和 trace。before 与 unchanged 为失败组前后四张表的 CHECKSUM TABLE 结果。[接口脚本](../../services/personnel/verify-imports.mjs) 中有逐项断言。

| 需求 | 入口 | 负责人 | 测试 | 证据和实测结论 | 缺陷编号 |
|---|---|---|---|---|---|
| FR-01 | 两个导入接口 | B | AC-01、02 | anonymous 401；readonly、leader denied、other team、outside team 403 | 无 |
| FR-04 | employees、assignments | B | AC-07 人员部分 | seed preview 和 seed replay 核对 manifest 的 SHA-256、V3 初始化行数与原批次号。240 名员工、48 条派驻，未重复装载 | 无 |
| FR-04 | 员工导入 | B | FR04-E | atomic employee 第 3 至 6 行重复、跨基地、日期、资格和状态错误，整批拒绝。错误表有原行号，四表校验相同。guarded employee 阻止公示保护期变更 | 无 |
| FR-04 | 派驻导入 | B | FR04-A | atomic assignments 第 3 至 7 行覆盖端点相同、越权指定批准状态、与种子冲突、时间倒置和同基地。revalidate 验证预览后停用会阻止提交。D-1 成功导入草稿后提交、异人批准，审批表两条 | 无 |
| FR-04 | 批次和业务键 | B | AC-09 人员部分 | parallel replay、duplicate draft 并发同文件只有一个提交批次。换文件同编号或同派驻时间拒绝，重启重放复用批次，已批准记录不回退 | 无 |
| FR-04 | 批量导入页 | B | FR04-UI | [错误定位](fr04-error.png)、[预览](fr04-preview.png)、[草稿归属](fr04-draft.png)。浏览器验证员工无入口，队助理可以导入并提交 | 无 |
| FR-15 | 批量写入 | B | AC-39 导入部分 | 两类各一次 10000 行有效批次，员工预览 141 ms、提交 2003 ms，派驻预览 258 ms、提交 1995 ms。分别查库核对 10000 条业务行与 accepted_rows。10001 条均拒绝 | 无 |

本阶段 41 项上传请求检查，另有两次真实派驻提交及审批请求。AC-08 的 invalid_events.csv、AC-09 的 source_no 与积分去重由事件和绩效模块核验。本地耗时包括 HTTP 往返与解析，未经过团队网关。

## 复现

在 cabin 目录运行。JAVA_HOME 指向 JDK 21，MYSQL_HOME 默认 D:/mysql，CABIN_DATA_DIR 默认指向 cabin 上级的 02_数据包，须含 manifest.json 和 01_业务数据。可用 IDEA 的 Maven 面板执行 package。

```powershell
mvn -B -pl services/personnel -am package
npm.cmd --prefix frontend ci
npm.cmd --prefix frontend run build
node services/personnel/verify.mjs --imports
npm.cmd install --prefix services/personnel/target/ui-test --ignore-scripts playwright-core@1.56.1
node services/personnel/verify-ui.mjs
```

输出在 services/personnel/target。回归入口依次为 verify.mjs --assignments、--snapshots、--attendance 及不带参数的 verify.mjs。浏览器脚本见 [verify-ui.mjs](../../services/personnel/verify-ui.mjs)，接口约定见 [FR-04](../../contracts/personnel-fr04.md)。
