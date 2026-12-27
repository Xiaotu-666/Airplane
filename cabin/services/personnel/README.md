# Personnel 人员服务

按架构说明书组织代码：`api` 接收请求，`application` 编排业务与事务，`domain` 保存实体、枚举与规则，`infrastructure` 提供 JPA 持久化、安全配置和跨服务客户端。

## 启动配置

- `PERSONNEL_DB_URL`：默认连接本地 `personnel_db`。
- `PERSONNEL_DB_USER`：运行账号，默认 `personnel_app`。
- `PERSONNEL_DB_PASSWORD`：运行账号密码。
- `PERSONNEL_MIGRATION_USER`、`PERSONNEL_MIGRATION_PASSWORD`：独立数据库迁移账号及密码。

本地开发可在 IDEA Run Configuration 中启用 `dev` profile，并提供上述环境变量。Flyway 将管理 `db/migration` 下的版本化脚本，JPA 在启动时校验映射。数据库凭据保存在环境配置中。

## 首次建库与初始化

在 MySQL 管理员会话执行 [`deploy/personnel_bootstrap.sql`](../../deploy/personnel_bootstrap.sql)，保存 MySQL 为两个本地账号生成的随机密码，再填写 IDEA 的环境变量。此脚本适用于空库和首次创建账号的环境。已有库先检查表结构及 Flyway 历史，再决定如何接入迁移。

启动 `PersonnelApplication` 后，Flyway 顺序执行以下脚本：

| 迁移 | 内容 |
| --- | --- |
| `V1__create_personnel_tables.sql` | 组织、员工、派驻、派驻审核、考勤、考勤修订 6 张表 |
| `V2__create_runtime_tables.sql` | 范围水位和发布保护、快照元数据和明细、导入批次和错误、幂等、审计、导出任务 9 张表 |
| `V3__init_personnel_data.sql` | 转换 CABIN-1.1 的 17 个组织、240 名员工、48 条派驻、2880 条考勤及其初始修订，登记 48 条基地月份水位与四个种子批次 |
| `V4__publication_guard.sql` | 公示命令保护与恢复记录 |
| `V5__personnel_exports.sql` | 扩展导出任务，保存受控下载文件和人员范围 |

使用原始 CSV 的业务编码与 SHA-256 摘要，种子数据来源为 `SEED`。派驻和考勤种子的已审状态来自数据包，审核人和历史审核时刻未知，保持为空。实际审批和来源修订由应用在本地事务内处理。

检查初始化结果：

```sql
USE personnel_db;
SHOW TABLES;
SELECT version, description, success FROM flyway_schema_history ORDER BY installed_rank;
SELECT 'organizations' AS table_name, COUNT(*) AS row_count FROM organizations
UNION ALL SELECT 'employees', COUNT(*) FROM employees
UNION ALL SELECT 'assignments', COUNT(*) FROM assignments
UNION ALL SELECT 'attendance', COUNT(*) FROM attendance
UNION ALL SELECT 'attendance_revision', COUNT(*) FROM attendance_revision;
```

表与表之间的本地外键、唯一键和数值约束由迁移建立。组织父子类型、审批权限与闭区间重叠、实际考核周期天数、有效修订切换、快照不可变及发布保护依赖应用事务实现，跨服务引用通过接口校验。`period_id`、`actor_id`、`appeal_id` 等跨服务业务编码保留逻辑引用。

迁移成功后保留原版本脚本及其校验和。后续表结构变化通过新的版本化 SQL 迁移。

## 组织与员工管理

员工及派驻页面按已查询的筛选条件导出 CSV。进入 cabin 后运行 `node services/personnel/verify.mjs --exports` 验证权限、文件和审计。见 [FR-14 联调说明](../../contracts/personnel-fr14.md)和[核验记录](../../evidence/FR-14-personnel/README.md)。

员工与派驻的 CSV 导入入口在“批量导入”，考勤导入保留在“考勤汇总”。在 cabin 执行 `node services/personnel/verify.mjs --imports` 可核验员工和派驻批次。见 [FR-04 文档](../../contracts/personnel-fr04.md)。

派驻管理使用现有 assignments 与 assignment_reviews 表。运行 `node services/personnel/verify.mjs --assignments`（工作目录为 cabin）验证派驻业务。演示时用 team 提交，leader 审核。参见[权限和状态](../../contracts/personnel-fr03.md)及[核验记录](../../evidence/FR-03/README.md)。

已提供组织查询和新增、员工查询和新增、员工修改与停用。正式连接身份服务需要 PERSONNEL_IDENTITY_URL，见[联调约定](../../contracts/personnel-fr02.md)。独立演示和测试见[核验记录](../../evidence/FR-02/README.md)。

## FR-07 考勤与工作量

已提供授权分页、版本历史、完整性检查、CSV 预览和批次原子导入。见[接口与范围约定](../../contracts/personnel-fr07.md)及[测试和演示步骤](../../evidence/FR-07/README.md)。构建产物为 target/personnel-service.jar，演示脚本复制到临时目录后启动。

## FR-15 人员与考勤快照

在 cabin 目录执行 `node services/personnel/verify.mjs --snapshots` 可独立核验。生产对接需配置 CABIN_TOKEN_PERFORMANCE、CABIN_TOKEN_PERSONNEL 和 PERFORMANCE_URL。详情见[接口说明](../../contracts/personnel-snapshots.md)与[实测记录](../../evidence/FR-15-personnel/README.md)。
