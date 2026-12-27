# FR-04 · 人员服务的 CSV 导入

成员 B 负责 employees、assignments 和 attendance。事件文件由 event 服务处理。沿用 [身份约定](personnel-fr02.md)。网关需按下表分别路由至 personnel，透传 Authorization、Idempotency-Key、X-Trace-Id、multipart boundary 和 X-Directory-Import、X-Attendance-Import 响应头。上传体限额需容纳 4 MiB 文件和表单开销。

| 方法和路径 | 当前授权 | 业务规则 |
|---|---|---|
| POST /api/v1/imports/employees | 管理员全公司，队助理限本队 | 只新增，员工号不可重复或复用。检查姓名、基地与队别、资格、入职日期、状态。重用 FR-02 公示保护，同一批次每个受影响基地的月份水位只推进一次 |
| POST /api/v1/imports/assignments | 队助理本队新增，管理员可回查已装载种子 | 仅新增 DRAFT。原属基地匹配员工，目的基地有效且不同，拒绝停用、早于入职、倒置、与生效记录或文件内闭区间重叠，以及同员工相同起止时间的已有草稿或待审记录 |
| POST /api/v1/imports/attendance | 管理员全公司，队助理限本队 | 仍从考勤汇总页面导入，见 [FR-07](personnel-fr07.md) |

当前角色分配是本服务的实现约定，待 A 统一确认。队助理跨队导入或引用不可见员工返回 403。普通用户无导入权。员工模板中的 status 为 ACTIVE、INACTIVE，资格及岗位均为 MANAGER、CABIN、CREW、PROBATION、TRAINEE。派驻按 FR-03 使用带时区的 ISO 时间。业务编号以字母或数字开头，允许英文字母、数字、下划线与连字符，长度最多 64。

## 调用顺序

1. 以 multipart/form-data 上传 file 和 mode=PREVIEW。UTF-8 可带 BOM，文件扩展名 .csv，表头严格按模板顺序，每批最多 10000 条数据，文件不超过 4 MiB。员工及派驻每条占一行，姓名可含加引号的逗号和双引号转义。预览不写业务表。
2. 首次提交须由同一主体在相同范围使用同一文件字节，mode=COMMIT 并更换 Idempotency-Key。提交时重新检查权限、业务引用、有效状态和冲突。员工导入按队编号锁定组织，派驻导入按员工编号加锁，与派驻审批共用员工行锁。执行批量写入、批次登记、审计及幂等记录的事务失败时一并回滚。
3. 201 返回 batch_id、status、total_rows、errors，扩展 existing 标识已装载文件。员工及派驻的 preview 最多 10 项，每项为 row_number 与原字段 values。成功状态为 VALIDATED 或 IMPORTED。已装载文件的预览标识 existing，确认返回原提交批次。重试相同请求时使用原键，返回首次结果。更换文件仍按业务键去重，未提供在线覆盖入口。
4. 422 REJECTED 返回批次号、原始行号、字段、错误码、说明和 traceId。表头计为第 1 行。超过 10000 行停止处理并报告第 10002 行。请求头、文件大小、扩展名、身份等入口错误在建批前返回。409 包含缺少预览、幂等冲突、公示保护等。幂等记录设置 30 天到期标记，暂不自动删除。
5. 导入派驻的 submitter_id 取自队助理身份。成功后同一队助理到“派驻管理”提交，另一名队负责人批准或驳回。数据包中的 48 条 APPROVED 来自 V3 初始化，原始文件按已登记 SHA-256 复用原批次，无新增、无伪造审批记录。

[员工模板](../frontend/public/employees-template.csv) · [派驻模板](../frontend/public/assignments-template.csv) · [核验与演示](../evidence/FR-04/README.md)
