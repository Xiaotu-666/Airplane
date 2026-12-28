# Spring Cloud Gateway 与 Compose 本机演示

## 团队首次运行

在 Windows 上准备 Java 21、Maven、Node.js 22+ 和支持 Linux 容器的 Docker Compose v2。确认本机 80 和 8080 端口空闲。从仓库根目录打开 PowerShell，新电脑首次运行以下命令。

```powershell
cd cabin
.\deploy\New-CabinEnv.ps1
.\deploy\Cabin.ps1 build
docker compose -f compose.yaml -f compose.demo.yaml --profile performance up -d --build --wait
node deploy/check.mjs
.\deploy\Cabin.ps1 token team
```

打开 [本机人员管理](http://127.0.0.1/)，粘贴剪贴板中的队助理演示令牌。再次启动时保留原 .env，直接从 compose 命令开始。停止时执行 `docker compose -f compose.yaml -f compose.demo.yaml --profile performance stop`。团队仓库同时包含人员和绩效源码。使用已有 Docker 的电脑无须安装下面的专用发行版。

## 成员 B 的 WSL 环境

本机 WSL 2 发行版名为 CabinCompose，内有 Docker Engine 和 Docker Compose。Windows 终端的 docker 命令没有安装。所有命令从 IDEA 的 cabin 目录执行。启动脚本会在此专用发行版里检查并启动引擎。不要在日常开发库中执行容器的 init-db.sh。

## 日常运行

```powershell
.\deploy\Cabin.ps1 up
.\deploy\Cabin.ps1 status
.\deploy\Cabin.ps1 health
.\deploy\Cabin.ps1 check
.\deploy\Cabin.ps1 token team
```

打开 [本机人员管理](http://127.0.0.1/)，把最后一条命令复制到剪贴板的令牌粘贴到访问令牌框。用完清空剪贴板。可将 team 改为 self、leader、dept 或 admin。界面的“断开连接”可切换身份。本机模拟身份仅识别 .env 中的随机令牌，不能作为正式登录服务。

```powershell
.\deploy\Cabin.ps1 restart
.\deploy\Cabin.ps1 stop
```

restart 只重启人员容器，待就绪后再执行 check。stop 保留数据。重启 Windows 后可重新执行 up。切勿使用带 -v 的 down 删除数据库卷。现有数据卷与 .env 中的初始账号密码绑定，不能通过覆盖 .env 改密。数据库不映射主机端口，Windows 的 3306 及现有账号不变。

## 重新构建与迁移

1. 从仓库根目录进入 cabin。使用 Java 21、Maven、Node.js 22+ 和 Docker Compose v2。从零配置时执行一次 `.\deploy\New-CabinEnv.ps1` 生成本地 .env，切勿提交、打印或分享该文件。新环境需要自己创建独立凭据。
2. 修改源码后执行 `.\deploy\Cabin.ps1 build`，再执行 up。build 使用 PATH 中的 Maven 或本机 IDEA 的 Maven。网关以独立 pom 引用根项目的依赖管理。未安装前端依赖时先执行 npm ci。构建目标是人员 JAR、网关 JAR、前端 dist，以及在 services/performance 存在时复制其 JAR 到 deploy/target/performance.jar。脚本不会替换其他成员源代码。
3. 此工作区只有人员源码，首次演示从团队提交 dadd7d7 的独立仓库副本编译了绩效包。脚本检测到该包时启用 performance 配置。仅有人员源码时不要随意清理 deploy/target，否则需从团队仓库重新取得绩效模块并构建。
4. 已安装常规 Docker 的其他电脑无需使用 CabinCompose。完成上述初始化和构建后，在 cabin 运行 `docker compose -f compose.yaml -f compose.demo.yaml --profile performance up -d --build --wait`，没有绩效包则去掉 --profile performance。运行 `node deploy/check.mjs` 做只读自检。可选的浏览器检查为 `node deploy/check-ui.mjs`，依赖本机 Edge 及人员测试目录下的 playwright-core。
5. 新的空数据库卷首次启动时，由官方 MySQL 入口执行 deploy/init-db.sh，分别建立 personnel_db 和 performance_db，每库有应用账号与迁移账号。Flyway 分别执行各服务已有迁移。使用 UTF-8，初始化脚本使用 LF。

## 拓扑和边界

- 浏览器只需访问本机 80 端口。Nginx 提供 Vue 文件及 /api/v1 代理。网关同时在 127.0.0.1:8080 提供受控路由及 [就绪检查](http://127.0.0.1:8080/actuator/health/readiness)。端口占用时先检查其他本机应用。
- 网关通过 Compose 网络名称访问 personnel:8082 和 performance:8084。只转发已配置的公开路径，清理身份声明头并设置 X-Trace-Id。人员端回查令牌，网关不签发令牌。内部接口不配置公开路由。此环境没有 Nacos。
- 绩效模块沿用团队的 HTTP Basic 认证。事件服务未接入，不能完成正式跨来源核算。流程服务未接入，申诉核验和公示保护释放会按现有设计拒绝未核实的状态。本阶段只验证已有服务。
- compose.demo.yaml 启用 identity-demo，使用独立的 cabin-demo 项目及数据卷。正式联调应先停止演示环境，使用独立环境文件和 compose.yaml，将 PERSONNEL_IDENTITY_URL 指向受信任的身份校验端点，并由团队增加 identity、event、workflow 的镜像和网关路由。切勿把演示配置挂到正式库或公开到局域网。
- 部署命令的 check 不会创建或更改业务数据。容器日志可在 cabin 用 `wsl -d CabinCompose -u root --exec docker compose -f compose.yaml -f compose.demo.yaml --profile performance logs --tail 40 personnel` 查看。不要公开含凭据的完整配置或日志。
