# 考勤更正与公示保护 · B 端核验

范围覆盖 FR-07 的考勤修订及 FR-11、FR-12 的人员来源部分。使用 Java 21、临时 MySQL 8.4、模拟身份、绩效和流程服务。原始数据包、日常开发库均保持不变。

## 本机复现

在 cabin 目录配置 JAVA_HOME 和 MYSQL_HOME，用 IDEA Maven 执行 package，确保前端依赖已安装。在 PowerShell 运行以下命令。

```powershell
node services/personnel/verify.mjs --corrections
npm.cmd --prefix frontend run build
node services/personnel/verify-ui.mjs
```

浏览器自动化依赖本机 Edge 和 services/personnel/target/ui-test/node_modules/playwright-core。缺失时执行 `npm.cmd install --prefix services/personnel/target/ui-test playwright-core`。

手动演示运行 `node services/personnel/verify.mjs --demo`。用 team 令牌进入考勤汇总，选择 2025-03 的 SIM-E0002，打开考勤更正，将飞行分钟从 5231 改为 4101，填写理由，申诉号留空，保存并提交。断开连接后用同一终端的 dept 令牌重新登录，打开同一行填写审核意见并通过。关闭弹窗后查看版本记录。终端按回车销毁临时库。

## 核验范围

| 关联项 | 已验证 | 待联调 |
|---|---|---|
| FR-07、I07、I08 | 本队范围、同主体禁止自审、非负整数和周期限制、幂等、重试、驳回、并发批准互斥 | 网关响应头及正式身份角色 |
| AC-26、I03、I06 | 旧水位拒绝、保护阻止更正、整公司保护、重启保留、失联保留、终态释放、公示与更正竞争 | 流程端终审及事件端联合保护 |
| AC-30～32 | 核验申诉来源、原考勤与旧快照保留、生效水位推进 | 申诉裁定、绩效 v2、重审、公示、归档 |
| AC-35 | 修订批准、保护释放的审计条数及接口 traceId | 全链路审计串联 |

[请求和响应记录](corrections-evidence.json) · [异人审核页面](correction-review.png) · [批准版本记录](correction-history.png) · [接口约定](../../contracts/personnel-corrections.md)

并发测试中获得保护的一方不固定。若公示先成功，脚本模拟中止、释放后重试更正，因此请求数可能不同。每次执行的原始结果保存在 services/personnel/target。
