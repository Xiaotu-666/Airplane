# FR-14 人员端核验

本地隔离 MySQL、真实人员服务、模拟身份及 workflow 调用方。测试使用合成数据，未操作日常开发库。

## 手动演示

在 IDEA 的 cabin 项目内执行 Maven package。终端进入 cabin，设置本机 JAVA_HOME 和 MYSQL_HOME，确认前端依赖已安装，执行 `node services/personnel/verify.mjs --demo`。

1. 打开终端显示的网址，用 team 临时令牌登录。进入“组织与员工”，填写 SIM-E0001，点击“查询”，再点击“导出人员 CSV”。
2. 确认文件条数为 1，点击“下载 CSV”。进入“派驻管理”，同样查询 SIM-E0001 并导出派驻。文件包含全部筛选结果，翻页不改变范围。
3. 断开后使用 audit 令牌重登，检查页面隐藏导出按钮。终端按回车销毁临时库。

## 自动验证

```powershell
node services/personnel/verify.mjs --exports
node services/personnel/verify.mjs --corrections
npm.cmd --prefix frontend run build
node services/personnel/verify-ui.mjs
```

Edge 自动化使用 services/personnel/target/ui-test 下的 playwright-core，缺失时可运行 `npm.cmd install --prefix services/personnel/target/ui-test playwright-core`。浏览器测试先生成模拟派驻 AS-F4-UI，再校验两份下载的文件名、行数及内容。

| 验收点 | 人员端核验 |
|---|---|
| AC-02 | 本人、本队、跨队拒绝、非所有者拒绝、角色变化及员工调队后再次授权 |
| AC-34 | CSV 文本公式前缀、前导空白、逗号和双引号。Maven 的 PersonnelCsvTest 另测负数与同形文本 |
| AC-35 | 按任务、主体、版本、时间和 traceId 追查生成与下载。核对人员创建、考勤修订审核前后版本 |
| I09 | 重试同键、并发创建、重启后原文件一致、过期及内容变化拒绝下载 |

[导出专项 44 次请求记录](exports-evidence.json) · [人员导出](fr14-employees.png) · [派驻导出](fr14-assignments.png) · [联调说明](../../contracts/personnel-fr14.md)

跨服务审计、事件和正式结果导出、真实网关及身份服务尚需团队集成验证。人员端记录不代表全系统 FR-14 已验收。
