# FR-03 派驻管理与审批

人员服务端口 8082。网关需保留 /api/v1/assignments 及下级路径、Authorization、Idempotency-Key、X-Trace-Id。沿用 [FR-02 身份回查](personnel-fr02.md)，名册、考勤与派驻共用同一人员库。没有新增数据库迁移。以下角色分配是待 A 确认的业务实现选择。

## 权限和状态

- TEAM_ASSISTANT 在本队为在职人员建草稿，可提交或取消自己登记的草稿，可撤回自己提交的待审申请。
- TEAM_LEADER 只审核本队待审申请，可以批准、驳回或取消已批准的派驻。审核人与提交人的 subject_id 必须不同。管理员、部门审核人及审计员只读全部，员工只读本人。对象访问按当前档案队别复核。
- 新建为 DRAFT，提交为 SUBMITTED，批准为 APPROVED，驳回为 REJECTED，取消为 CANCELLED。驳回和取消是终态，重新申请使用新编号。数据包中既有通过记录标记为 SEED，原始审批历史不详，不补造审批记录。
- 身份服务需稳定返回 subject_id、role、scope，TEAM 需 team_id，SELF 需 employee_id。列表中的 actions 仅用于显示按钮，服务器重新验证每次操作。目的基地选项只提供基地编码与名称，不开放其他队的人员档案。

## 接口

以下均相对于 /api/v1/assignments。所有写操作要求 Idempotency-Key，同主体、操作、键和内容重放原结果，内容冲突返回 409。写入失败时业务、审批轨迹、幂等和审计记录一起回滚。

| 方法与子路径 | 输入或过滤 | 成功返回 |
|---|---|---|
| GET 根路径 | employee_id、destination_base_id、start_on、end_on、status、page、page_size | 200，按开始时刻倒序和派驻编号排序，附 actions、can_create、bases |
| POST 根路径 | 下方登记样例，assignment_id 可省略，expected_version 可省略或填 0 | 201，草稿及版本 |
| POST /{id}/submit | expected_version、可选 comment | 200，更新后记录 |
| POST /{id}/review | decision 为 APPROVE 或 REJECT，必填 comment 和 expected_version | 200，resource_id、status、version |
| POST /{id}/cancel | expected_version、可选 comment，页面要求填写说明 | 200，取消后记录 |
| GET /{id}/reviews | 路径中指定派驻编号 | 200，按版本排序的提交、审批、取消轨迹 |
| GET /timeline | employee_id、page、page_size | 200，指定员工按时间正序的派驻清单 |
| GET /conflicts | employee_id、start_at、end_at，时区加号须编码为 %2B | 200，items 列出已生效且相交的派驻 |

与参考 OpenAPI 的差异包括登记先形成草稿、显式提交，增加状态筛选、按钮权限、基地选项、时间轴、冲突及审批历史查询。分页默认每页 20，最多 100。日期查询按北京时间包含首尾日期，匹配有交集的记录。

```json
{
  "employee_id": "SIM-E0003",
  "home_base_id": "BASE-01",
  "destination_base_id": "BASE-02",
  "position_code": "MANAGER",
  "start_at": "2025-05-10T00:00:00+08:00",
  "end_at": "2025-05-12T10:00:00+08:00"
}
```

## 规则与一致性

时间戳带时区，按 UTC 保存至微秒，返回 +08:00。开始晚于结束返回 422 INVALID_RANGE。原属基地必须匹配员工档案，目的必须是其他有效基地。岗位使用现有五类编码。禁止早于入职日登记。停用后拒绝登记、提交或批准，允许撤回和查询历史。

登记、提交及批准时检查相同员工其他 APPROVED 记录，旧开始不晚于新结束且旧结束不早于新开始即重叠，409 OVERLAP 的 details 返回冲突明细。两个待审申请可以相交。变更先锁员工主行，READ COMMITTED 下重新读取当前状态及区间，更新同时限定编号、版本和状态。审批过程不修改员工基地、资格、考勤和核算水位。写操作记录角色、资源、版本、主体、traceId 和数据库时间。

派驻 CSV 批次导入见 [FR-04](personnel-fr04.md)，导出另按 FR-14 实现。
