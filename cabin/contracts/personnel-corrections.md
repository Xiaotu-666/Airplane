# 人员服务 · 考勤更正与公示保护

对应架构 7.2、8.3 的 I03、I06、I07、I08。人员端已实现。下列角色分配、申诉回查字段和服务参数为联调草案，需由 A 和流程、绩效负责人确认。

## 网关与身份

沿用 [FR-02](personnel-fr02.md) 身份协议和 [FR-07](personnel-fr07.md) 考勤查询。网关转发 /api/v1/attendance-corrections 及子路径，保留 Authorization、Content-Type、Idempotency-Key、X-Trace-Id。考勤列表的 X-Attendance-Corrections 响应头控制入口，跨域时需暴露此头。禁止网关向浏览器开放 /internal。

队助理 TEAM_ASSISTANT 在本队创建、提交本人草稿。部门审核人 DEPT_REVIEWER 可审核全公司申请，禁止与创建人使用相同 subject_id。AUDITOR 能读更正记录。其他角色继续按原范围查看已批准的考勤版本。身份服务须保持人员主体标识唯一、切换角色时不变。

## 更正接口

以下路径省略 /api/v1/attendance-corrections。POST 需要唯一 Idempotency-Key，重试同一请求复用原键。相同操作和键换请求体返回 409 IDEMPOTENCY_CONFLICT。失败修复后可重试。

| 方法 | 相对路径 | 用途 |
|---|---|---|
| GET | ?attendance_id=AT-03-0001 | 读取 can_create 和修订列表 items，含原值、替换值、理由、审核意见、允许操作 |
| GET | /{revision_id} | 单条修订，读取 status、version |
| POST | 根路径 | 创建草稿，201，expected_version 取自当前考勤主记录 version |
| POST | /{revision_id}/submit | 仅提交 expected_version，取自草稿 version |
| POST | /{revision_id}/review | expected_version 取自待审修订，decision 为 APPROVE 或 REJECT，comment 必填 |

示例草稿使用隔离演示库中 2025 年 3 月第一条考勤。

```json
{
  "attendance_id":"AT-03-0001","expected_version":0,
  "work":{"duty_days":19,"absence_days":0,"flight_minutes":4100,"flight_count":10},
  "reason":"核对飞行记录后补录漏记分钟","appeal_id":null
}
```

四项必须是非负整数，工作日和缺勤日合计不超过实际周期天数。全局禁用 JSON 浮点数向整数截断。草稿和驳回不影响核算。批准在同一事务切换 active_revision_id、推进主表版本和对应基地月份的 source_version，保留原修订和历史快照。并发旧请求返回 409 VERSION_CONFLICT 或 SOURCE_STALE。修订编号包括未生效记录，允许跳号，与绩效结果版本独立。

常规纠错允许不填申诉号。关联申诉时，创建、提交、批准前由人员服务 GET /internal/v1/appeals/{appeal_id}，要求返回同一 appeal_id、attendance_id、previous_revision_id 和 status=CORRECTION_PENDING。失联返回 503，状态或来源不匹配返回 409。流程服务需要在此期间保持待更正状态并协调结案，远程核验与本地提交不具备分布式原子性。流程端仍需接入修订生效确认、复算、重新审核、公示和归档控制。更正驳回不等同于申诉驳回。

## 公示保护

Flyway V4 新增 publication_guard。使用独立的 CABIN_TOKEN_WORKFLOW 入站服务凭据及 X-Service-Name=workflow。回查使用 CABIN_TOKEN_PERSONNEL 及 X-Service-Name=personnel。通过 WORKFLOW_URL 指向流程服务，默认 http://127.0.0.1:8085，WORKFLOW_TIMEOUT_MS 默认 2000，GUARD_RECOVERY_MS 默认 60000。测试仅在临时进程注入凭据。

1. workflow 向人员服务 POST /internal/v1/source-guards，传 command_id、period_id、scope_type、scope_id、expected_source_version。版本取核算时人员快照的 source_version 摘要，不能临时换成最新版本。范围支持 BASE 和 ALL/CO-SIM。
2. 按固定基地顺序保护该月，依据同一事务的最新水位校验。来源已变返回 409 SOURCE_STALE，其他命令占用返回 409 SOURCE_BUSY。全公司保护失败整笔回滚。相同 command_id 和参数重试返回原 guard_id、request、status、terminal_status。只允许 HELD 进入公示提交，RELEASED 不会再次加锁。GET /internal/v1/source-guards/{guard_id} 可读状态。
3. workflow 持久化命令终态后 POST /internal/v1/source-guards/{guard_id}/release，正文含 command_id。人员服务回查 GET /internal/v1/publication-commands/{command_id}，核对 command_id 和 status，只有 COMMITTED 或 ABORTED 才能释放。PREPARING、未知状态或失联保留保护。启动后定时重查，依赖故障记录警告，流程端也应持久重试。
4. 联调时须验证绩效端保存原水位、流程端协调人员和事件两个保护、发布响应丢失重试，及申诉成功后原结果留存与新版本再公示。人员端独立测试见[核验记录](../evidence/FR-12-personnel/README.md)。
