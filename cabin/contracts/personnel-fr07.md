# 人员服务 FR-07 考勤接口

在 [FR-02 身份协议](personnel-fr02.md) 基础上，网关需将下列表格的四个路径转给 personnel，透传 Authorization、Idempotency-Key、Content-Type（含 multipart boundary）、X-Trace-Id 和响应头 X-Attendance-Import。前端按钮按最后一个响应头控制，服务端仍逐请求鉴权。暂按系统管理员全公司、队助理仅本队可导入，其他角色只读。正式接入需与 A 确认。

| 方法与路径 | 参数 | 结果 |
|---|---|---|
| GET /api/v1/attendance | period_id、base_id、team_id、employee_id 可选，page 从 1 开始，page_size 默认 20 最大 100 | 200，按考核月降序、员工编号升序，当前批准版本 |
| GET /api/v1/attendance/{attendance_id}/revisions | page、page_size | 200，按修订序号倒序列出已批准版本，active 表示当前指针 |
| GET /api/v1/attendance/completeness | period_id 必填，可选 base_id、team_id | 完整时 200；缺失时 422 MISSING_ATTENDANCE，ready=false，details 含员工编号、姓名和队别 |
| POST /api/v1/imports/attendance | multipart/form-data 中的 file 和 mode，必传 Idempotency-Key | 201 VALIDATED 或 IMPORTED，422 REJECTED 含批次、行号、字段、阶段、错误码与 traceId |

相对发放版 OpenAPI，扩展查询筛选、版本历史、完整性检查、授权响应头与预览样本。历史记录对应 attendance_revision.revision_no，列表 version 是主记录的乐观锁版本。禁止直接修改当前记录。更正审批见[考勤更正与公示保护](personnel-corrections.md)。

## 数据口径

- 按 CABIN-1.1 的 periods.csv 支持 2025-01 至 2025-12，上月 26 日至当月 25 日，两端均计入。周期归绩效服务管理，扩展到其他年度前须同步周期契约。数据库不跨库查询。
- 完整性以授权组织内、当前 ACTIVE 且入职日不晚于周期末的员工为应有集合。这是现阶段缺少历史生效区间时的人员范围假设。已停用员工的历史记录仍能查到。仅 active_revision_id 指向的 APPROVED 修订计入当前考勤。
- duty_days、absence_days、flight_minutes、flight_count 必须为非负整数，前两项合计不超过周期天数。eligible 表示工作天数大于零，full_attendance 表示参评且缺勤零天。标记仅供展示，绩效服务计算得分，不生成全勤奖励事件。
- 查询完整性检查只验证当前用户授权的所选范围。正式核算需要下一阶段由人员快照在同一读事务校验完整基地，存在缺失时中断，不能把普通用户的查询结果作为正式快照。跨服务核算阻断仍待联调。

## 导入

使用 [CSV 模板](../frontend/public/attendance-template.csv)，表头顺序固定，编码遵循 FR-02 编码约定，接受 UTF-8 和 UTF-8 BOM，每个值可用双引号包裹。模板只有编码、月份和整数，不支持单元格内换行或逗号。单文件最多 4 MiB、10000 条记录，行号从表头第 1 行开始。

1. 使用 PREVIEW，返回至多 10 行预览。预览落库批次、诊断与审计，不写考勤。文件扩展名、上传体、权限或请求头错误会在建立批次前拒绝。
2. 使用同一主体和授权范围、相同文件字节，以新的幂等键发起 COMMIT。服务重新校验，首次有效导入缺少成功预览则返回 409 PREVIEW_REQUIRED。初次新增直接建立有效汇总，source_kind 为 ONLINE，记录创建人，不伪造审核人。
3. 同键重试复用响应，换文件同键返回 409 IDEMPOTENCY_CONFLICT。成功文件按 SHA-256 复用原批次，包括 Flyway 已装载的种子。不同文件按 attendance_id 和员工月份双重校验。相同错误文件在同范围且错误相同时复用失败批次。幂等记录标记 30 天过期，当前无自动删除任务。
4. 一行失败则整批不写业务表。错误可在 errors 和 details 核对。队助理提交范围外或未知员工时整批返回 403，避免泄露他队档案。正常提交按员工编号锁定引用，按基地和月份顺序推进来源水位。存在发布保护时返回 409 SOURCE_BUSY。批次、考勤、来源水位、审计和幂等结果在同一事务内提交。
