# FR-02 人员服务联调约定

## 身份服务与网关

以下为人员服务与 A 待确认的适配约定。独立验收用本机临时身份服务，正式环境不能使用演示令牌。

1. 在 IDEA 的 PersonnelApplication 运行配置中保留原数据库环境变量，增加 PERSONNEL_IDENTITY_URL。它是受信任身份校验端点的完整 URL，例如本机联调可约定 http://127.0.0.1:8081/internal/v1/session。跨主机部署使用受保护的内部网络及 HTTPS。该端点不走公开网关。
2. personnel 每次以 GET 请求该地址，透传 Authorization（Bearer 令牌）与 X-Trace-Id。身份服务检查令牌、退出和账号状态。有效时返回 200 和下述 JSON，失效返回 401，禁止访问返回 403。连接超时 2 秒，读取超时 3 秒。未设置 URL 或依赖不可用时，携带令牌调用返回 503。客户端自行填写的角色、员工和队别请求头无效。
3. 网关保留路径，将下表路径转发至 personnel:8082，本机可用 127.0.0.1:8082。保留 Authorization、Idempotency-Key、X-Trace-Id 请求头以及 X-Trace-Id、X-Personnel-Write 响应头。后者仅控制页面按钮，后端独立授权。
4. 从 cabin/frontend 运行 npm.cmd run dev，开发代理默认连接 http://127.0.0.1:8080，可在启动前用 CABIN_GATEWAY 更换。页面输入 access_token 原值，不加 Bearer。团队统一登录接入后由登录模块传入令牌。

```json
{"subject_id":"user-17","role":"TEAM_ASSISTANT","scope":"TEAM","team_id":"TEAM-01-01","employee_id":null}
```

暂按单个有效角色处理。SYSTEM_ADMIN + ALL 可读写，AUDITOR、DEPT_REVIEWER + ALL 只读。TEAM_ASSISTANT、TEAM_LEADER + TEAM 必须带 team_id。EMPLOYEE + SELF 必须带 employee_id，以当前员工档案解析所属队。范围受限时组织树只返回所属公司、基地与队。该角色映射及身份端点须由 A 确认。

## 路径与差异

| 方法和路径 | 输入 | 成功结果 |
|---|---|---|
| GET /api/v1/organizations | page、page_size | 200，按 org_id 分页，受限范围按公司、基地、队展示 |
| POST /api/v1/organizations | org_id、org_type、org_name、parent_id | 201，公司无父级，基地属于公司，队属于基地 |
| GET /api/v1/employees | base_id、team_id、qualification、status、employee_id、page、page_size | 200，按 employee_id 升序 |
| POST /api/v1/employees | Employee | 201，返回 version |
| PUT /api/v1/employees/{employee_id} | Employee 加 expected_version | 200，修改后返回新 version |

Employee 字段为 employee_id、display_name、base_id、team_id、qualification、hire_date、status。参照发放版 OpenAPI，增补按编号精确筛选、修改必填 expected_version、响应权限头与内部身份校验。编码限 1 至 64 个英文字母、数字、下划线或连字符，首字符为字母或数字。日期格式 YYYY-MM-DD。每页默认 20、最多 100，从第 1 页开始。分页返回 items、total、page、page_size。

写操作必须带 Idempotency-Key。按主体、操作和键存储规范化 DTO 的 SHA-256 与响应，同键同内容重放原结果，同键不同内容返回 409。失败事务回滚。当前保留成功记录，不自动清理，待团队约定重试窗口后再归档超期记录。禁止物理删除员工。有效档案变动会更新新旧基地已经登记的所有月份水位，遇发布保护则拒绝修改。新建基地尚无月份水位，后续快照功能须在首次使用前建立相应记录。

组织仅提供参考接口的查询与新增。派驻、考勤、事件等新业务入口仍须在提交时校验员工 ACTIVE，停用后历史记录仍允许查询。
