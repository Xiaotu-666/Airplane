# 成员 B · 组织与员工核验

测试范围为人员服务、独立 Vue 页面与模拟身份服务。使用 MySQL 8.4 临时实例执行 V1 至 V3，未改原始数据包或本机业务库。接口和浏览器分别使用新库。[接口记录](fr02-evidence.json) 中 time 与 jarSha256 标识本次构建，evidence 按 name 记录操作、参数、响应摘要和 traceId。before 与 after 为失败组前后的 MySQL CHECKSUM TABLE 结果，audit 为成功创建与更新的数据库记录。

| 需求 | 服务及入口 | 负责人 | 测试 | 证据路径及记录名 | 实测结论 | 缺陷编号 |
|---|---|---|---|---|---|---|
| FR-01 | personnel /employees | B | AC-01 | fr02-evidence.json · AC01、invalid bearer | 未携带令牌和无效令牌均为 401 | 无 |
| FR-01 | personnel /employees、/organizations | B | AC-02 人员部分 | fr02-evidence.json · AC02 team、AC02 self、team tree、self | 跨队与查他人均为 403，本人共 1 行，组织 3 层 | 无 |
| FR-02 | personnel 组织与员工页 | B | FR02-Q | [管理员](fr02-admin.png)、[员工](fr02-self.png)、seed、tree、filters | 初始 17 组织、240 员工，首屏 20 行，组合筛选及翻页成功 | 无 |
| FR-02 | personnel POST /employees、/organizations | B | AC-04 | fr02-evidence.json · AC04 duplicate、unknown、cross base、qualification、hierarchy | SIM-E0001 重复返回 409，BASE-X、BASE-01 配 TEAM-02-01、非法资格及父级返回 422，五表校验值未变 | 无 |
| FR-02 | personnel POST、PUT /employees | B | FR02-W | fr02-evidence.json · create、immutable、update、stale、reuse、history、audit | TEST-1 新建版本 0，停用后版本 1，改编号 422，旧版本及复用编号 409，保留档案和两条审计 | 无 |
| FR-02 | personnel 写入保护 | B | FR02-R | fr02-evidence.json · guard、key conflict、replay after restart、identity offline | 发布保护与同键异参 409，重启重放返回原版本 0，当前档案仍停用，身份依赖中断 503 | 无 |
| FR-02 | Vue 组织与员工页 | B | FR02-UI | [浏览器脚本](../../services/personnel/verify-ui.mjs)、两张截图 | Edge 通过翻页、按编号查询、停用、创建队和员工、本人只读检查 | 无 |

AC-02 的导出、统计、其他来源查询，以及停用人员发起后续业务、跨服务历史绩效保留均待对应模块实现后核验。实际 gateway 和 identity 尚未联调。

## 复现

在 cabin 目录使用 PowerShell。准备 JDK 21 并设置 JAVA_HOME，MySQL 安装根目录默认 D:/mysql，其他位置设 MYSQL_HOME。使用 Node 24 和 Maven。IDEA 可在 Maven 工具栏运行 package。

```powershell
mvn -B -pl services/personnel -am package
npm.cmd --prefix frontend ci
npm.cmd --prefix frontend run build
node services/personnel/verify.mjs
npm.cmd install --prefix services/personnel/target/ui-test --ignore-scripts playwright-core@1.56.1
node services/personnel/verify-ui.mjs
```

需要本机安装 Edge。两类脚本分别输出 PASS 29 和 PASS UI。新结果写入 services/personnel/target，核对后可单独归档。浏览器验收使用本机 Vite 代理直连临时人员服务。

## 手动演示

完成打包和前端依赖安装后，在 cabin 运行 `node services/personnel/verify.mjs --demo`。打开终端输出的本地网址，复制 admin 对应的随机令牌进入页面。断开后可改用 team、self 或 audit。回到终端按回车结束并销毁临时库。演示期间数据仅在临时库有效。
