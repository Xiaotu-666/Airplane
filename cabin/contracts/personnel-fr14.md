# FR-14 人员与派驻导出、审计联调

人员服务负责 employees、assignments。事件、正式绩效分别归 event、performance。workflow 负责公开的 GET /api/v1/audits，按授权汇总各服务审计。以下为 B 端实现及待团队确认的路由约定。

## 网关与身份

沿用 [FR-02 身份协议](personnel-fr02.md)。A 需要保留 Authorization、Content-Type、Idempotency-Key 和 X-Trace-Id，透传响应的 X-Personnel-Export、X-Trace-Id、Content-Disposition、Content-Type 和 Cache-Control。跨域时暴露前两个响应头。前端通过 X-Personnel-Export 控制按钮。服务端每次请求均回查身份，忽略客户端自报角色和队别。

| 方法和路径 | 路由及响应 |
|---|---|
| POST /api/v1/exports/employees | personnel，202 Task |
| POST /api/v1/exports/assignments | personnel，202 Task |
| GET /api/v1/export-tasks/{task_id} | PER- 前缀转 personnel，200 Task |
| GET /api/v1/export-tasks/{task_id}/download | PER- 前缀转 personnel，200 text/csv，附件下载，no-store |
| GET /internal/v1/personnel-audits | 仅 workflow 服务直接调用，不开放浏览器路由 |

权限按现有列表范围实现。EMPLOYEE 仅本人，TEAM_ASSISTANT、TEAM_LEADER 仅本队，SYSTEM_ADMIN、DEPT_REVIEWER 按全公司查询。AUDITOR 默认为只读审计，未单独授予导出权。待团队确认此授权表及 PER- 路由规则。创建、查询和下载必须是同一主体和相同角色、范围，调队后旧任务中存在已失去权限的人员时，整个任务拒绝访问。

## 请求与版本

POST 请求头必传 Idempotency-Key。相同主体、键、资源及筛选条件返回原任务，修改参数返回 409。授权或有效期变化后重试仍受限制。使用新键生成新版文件。示例人员请求如下。

```json
{"format":"CSV","filters":{"team_id":"TEAM-01-01","status":"ACTIVE","qualification":"CABIN"}}
```

派驻请求按北京时间筛选与日期区间相交的记录。

```json
{"format":"CSV","filters":{"employee_id":"SIM-E0001","destination_base_id":"BASE-02","start_on":"2025-03-05","end_on":"2025-03-06","status":"APPROVED"}}
```

- filters 必填，空对象代表全部授权范围。人员支持 employee_id、base_id、team_id、qualification、status。派驻支持 employee_id、destination_base_id、status、start_on、end_on。各项均为字符串，未选项应省略。无效或不适用字段返回 422，避免误导出全部人员。
- 采用发放版 Task 结构，返回 task_id、status、status_url、download_url、version_id、expires_at、row_count、resource_type。当前在同一可重复读事务内每页读取 100 行并生成文件，返回时状态为 SUCCEEDED。失败整体回滚。version_id 是成品字节的 SHA-256，CSV 另含各行 version。下载按原文件校验摘要，不重新生成。
- 本阶段选用同步生成，每实例最多并行两次创建，繁忙返回 503 EXPORT_BUSY。每次最多 10000 行，超限返回 422 EXPORT_LIMIT。空结果仅含表头。文件存入本库 personnel_export_file，不暴露文件系统路径。24 小时后返回 410 EXPORT_EXPIRED，每小时清理过期文件及满 30 天的成功幂等记录。任务和业务审计保留。生产容量与保留期需联调确认。
- CSV 使用 UTF-8 BOM 和 CRLF。文本列双引号包裹，内部双引号转义。跳过开头空白、控制字符后遇到 =、+、-、@ 等公式前缀，增加单引号。数值列保留数值类型语义。负分由人员端单元测试验证通用写入逻辑，正式绩效导出需 performance 独立核验。
- 未登录返回 401，身份或范围不符返回 403，任务不存在返回 404，完整性失败返回 409 EXPORT_CHANGED。失败响应含 code、message、details、traceId。

## 只读审计汇总

workflow 使用独立 CABIN_TOKEN_WORKFLOW 作为 Bearer 凭据，发送 X-Service-Name=workflow 和 X-Trace-Id。接口面向受信任的聚合服务，可读取人员域审计元数据。workflow 必须先校验调用用户的审计权限，不能直接公开该内部路由。

按 object_type、object_id、traceId 精确过滤。page 从 1 开始，page_size 默认 20，最大 100，按 occurred_at 倒序。返回 items、page、page_size、total。每条投影包含 audit_id、actor_id、role、service、object_type、object_id、action、before_version、after_version、occurred_at、traceId、outcome。历史未记录的角色或不适用的版本允许为空。仅返回追踪字段，不转发前后原文、令牌及文件内容。

导出对象类型为 EXPORT_TASK，object_id 取 task_id。EXPORT_CREATE 对应原始生成，重放不重复记账。EXPORT_DOWNLOAD 表示已授权并准备返回文件，浏览器实际落盘由页面测试核对。考勤修订按修订版本追溯，派驻从审批记录取业务版本。事件更正、公示、申诉及身份权限变更由对应服务提供。参见[人员端证据](../evidence/FR-14-personnel/README.md)。
