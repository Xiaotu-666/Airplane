# FR-15 本机部署记录

2026-12-27，Windows 11、WSL 2 专用发行版 CabinCompose、Docker Engine 29.5.2、Compose 2.40.3。成员 B 的原始核验使用当时的独立部署配置。[当时的 Compose 文件](https://github.com/Xiaotu-666/Airplane/blob/6a388991aac0c40c979f60b6f26d9d5dee6785b3/cabin/compose.yaml) · [当时的操作手册](https://github.com/Xiaotu-666/Airplane/blob/6a388991aac0c40c979f60b6f26d9d5dee6785b3/cabin/deploy/README.md)

当前团队交付使用统一网关、五个业务服务及各自数据库。[团队 Compose 配置](../../compose.team.yaml) · [团队部署说明](../../README.md)

| 检查 | 实测结果 |
|---|---|
| 首次空卷部署 | MySQL 8.4.13，人员库和绩效库各 5 项迁移成功，版本均为 V5。未映射宿主机的 3306 |
| 数据库权限 | 两个应用账号仅有各自数据库的 4 项 DML 权限，两个迁移账号各自只获本库权限 |
| AC-36 独立重启 | 只重启人员容器，前后均为员工 240、派驻 48、考勤 2880，其他容器持续运行 |
| 故障反馈 | 访问 /api/v1/employees，人员重启时返回 503 DEPENDENCY_UNAVAILABLE，头和正文 traceId 均为 1603c177-a902-4688-9c6d-cff72bc713ac |
| 访问隔离 | 网关 /internal/v1/personnel-audits 返回 404。未认证员工查询 401，队助理跨队 403，本队 200，员工仅见 SIM-E0001 |
| 恢复后 | 网关就绪 200，本队人员查询 200，traceId 为 e3a84d21-b799-49bd-8b01-bbdb063e87cb。派驻及考勤接口均为 200 |
| 绩效路由 | /api/v1/calculations/UNKNOWN 无凭据 401，提供绩效操作员凭据后 404 TASK_NOT_FOUND |
| Edge 实测 | 通过 Nginx、网关、人员服务及内部演示身份，进入[人员目录](deployed-directory.png)和[考勤汇总](deployed-attendance.png) |

本次运行真实的 personnel 与 performance。performance 从团队提交 dadd7d7 构建，使用该服务现有的独立认证。身份为演示适配，事件和流程服务暂缺，未执行完整跨来源核算，AC-38 仍需团队联调。没有对全系统验收作结论。
