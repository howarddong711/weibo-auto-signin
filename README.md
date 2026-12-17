<div align="center">

<img src="docs/images/logo.png" alt="" width="72">

# 微博超话自动签到

每天按时签到，遇到异常再提醒你。

**[打开网页版](https://weibo.breathai.shop/)**　 · 　[注册](https://weibo.breathai.shop/register)　 · 　[登录](https://weibo.breathai.shop/login)　 · 　[使用说明](https://weibo.breathai.shop/guide)

[GitHub Actions](#github-actions)　 / 　[Docker 自部署](#docker-自部署)　 / 　[本地运行](#本地运行)　 / 　[通知设置](#可选通知)　 / 　[常见问题](#常见问题)

</div>

[![网页版工作台，查看今日已签超话、签到趋势和需要重新绑定的账号](docs/images/dashboard.png)](https://weibo.breathai.shop/)

<p align="center"><sub>网页版工作台 · 演示账号数据 · 点击图片打开网站</sub></p>

## 选一种使用方式

想在手机上管理多个账号，可以用网页版。如果更希望自己保管微博登录状态，可以在电脑、NAS 或自己的 GitHub 仓库运行签到工具。

| 方式 | 需要准备 | 第一次怎么做 |
| --- | --- | --- |
| **[网页版](https://weibo.breathai.shop/)** | 微博 App、常用邮箱 | 扫码绑定，在网页上选择时间和超话 |
| **[GitHub Actions](#github-actions)** | GitHub 账号、本地获取的登录状态 | Fork 仓库，配置 Secret，手动运行一次 |
| **[Docker](#docker-自部署)** | 安装 Docker Compose 的 NAS 或服务器 | 挂载登录配置，启动定时服务 |
| **[本地命令行](#本地运行)** | Python 3.13+、uv | 用本地浏览器扫码，运行一次签到 |

> 这个仓库包含 Python 签到工具、Docker 配置和 Actions 工作流。**下图的网页控制台由托管站点单独提供。** 自部署无需注册网站，登录状态也不会与网站同步。每个微博账号建议只选择一种执行方式。

## 网页版使用演示

<table>
<tr><th width="33%">① 绑定微博账号</th><th width="33%">② 设定签到时间</th><th width="33%">③ 查看运行结果</th></tr>
<tr>
<td valign="top"><img src="docs/images/accounts.png" alt="手机端微博账号列表，展示账号状态和重新绑定入口"></td>
<td valign="top"><img src="docs/images/checkins.png" alt="手机端签到中心，展示每日时间、超话范围和下次执行"></td>
<td valign="top"><img src="docs/images/records.png" alt="手机端运行记录，可按账号、状态和日期筛选"></td>
</tr>
</table>

1. **绑定一次。** 在 [微博账号](https://weibo.breathai.shop/accounts) 点「添加账号」，用微博 App 扫码并确认。核对昵称和 UID，看到「登录正常」即可。
2. **选好时间和范围。** 在 [签到中心](https://weibo.breathai.shop/checkins) 为账号单独设置时间。打开「管理超话」，同步关注后关掉想跳过的超话。关闭网页后，服务器仍会按计划执行。
3. **看懂结果。** [运行记录](https://weibo.breathai.shop/records) 可以按账号和日期筛选。遇到部分失败，展开「详情」并选「失败」，就能看到具体超话和原因。

### 只在需要处理时回来

- **不想每天刷新页面**　到 [个人设置](https://weibo.breathai.shop/settings) 开启邮箱或 PushPlus，选择只在失败时通知。
- **登录过期**　点「登录态异常」旁的「重新绑定」，用原微博账号扫码，签到时间、超话选择和历史记录都会保留。
- **只想重试未完成的超话**　签到中心出现「重试失败项」时，优先使用这个按钮，避免重复请求已经成功的项目。

<details>
<summary>展开示例 · 如何找到失败的两个超话？</summary>

![运行记录展开后的失败筛选，两个超话都提示网络暂时不可用](docs/images/failure.png)

本次有 30 个超话成功、2 个失败。两个失败项都提示网络暂时不可用，可以稍后重试。若提示微博需要安全验证，请先到微博 App 处理。

</details>

---

## 本地运行

第一次使用 Actions 或 Docker 时，也可以在这里先准备登录状态。扫码成功后，按需选择后续步骤。

准备 Git、[uv](https://docs.astral.sh/uv/) 和 Python 3.13 或更新版本。以下命令在仓库根目录执行。

```sh
git clone https://github.com/howarddong711/weibo-auto-signin.git
cd weibo-auto-signin
uv sync --extra login
uv run --extra login playwright install chromium
uv run --extra login weibo-checkin login --output data/cookies.txt
```

在打开的浏览器中用微博 App 扫码并确认。登录成功后工具会验证账号，并把登录状态写入本机的 `data/cookies.txt`。首次使用请选一个空路径，默认会替换已有文件。追加另一个账号时用 `--append`。

```sh
uv run --extra login weibo-checkin login --output data/cookies.txt --append
```

已有登录配置时可以跳过扫码。文件中每行放一个账号的完整 Cookie，不要加账号名、引号或说明文字。执行一次签到可运行

```sh
uv run weibo-checkin --config data/cookies.txt
```

普通本地模式会显示每个超话的结果。使用 `--summary-only` 只输出账号数量和成功、失败汇总。使用 `--strict` 时任一账号失败都会返回非零状态。

## Docker 自部署

在有 Docker Compose 的主机上克隆项目。按上面的本地扫码步骤准备 `data/cookies.txt`，或通过你信任的私密渠道将它放在部署目录中。容器会以只读方式挂载该目录。请勿在镜像中写入账号信息。

```sh
docker compose config --quiet
docker compose up -d --build
docker compose logs --tail=50 -f weibo-checkin
```

默认每天北京时间 **06:00** 运行。立刻试跑一次可执行

```sh
docker compose run --rm weibo-checkin weibo-checkin --config /app/data/cookies.txt --strict
```

| 配置项 | 默认值 | 含义 |
| --- | --- | --- |
| `TZ` | `Asia/Shanghai` | 容器内的时区 |
| `RUN_AT` | `06:00` | 24 小时制，小时和分钟均为两位数 |
| `RUN_ON_START` | `false` | 设为 `true` 时每次启动执行一次 |
| `SUMMARY_ONLY` | `false` | 设为 `true` 时隐藏逐账号和逐超话输出 |

可在项目目录自行创建本机专用的 `.env` 文件，每行填写一个配置项，例如 `RUN_AT=07:30`。未配置时使用表中的默认值。改动后再次执行 `docker compose up -d`。停止运行可用 `docker compose stop`。日志放在 `logs/` 目录。

## GitHub Actions

适合没有常开设备的用户。先按[本地运行](#本地运行)的扫码步骤准备登录状态，再到自己的仓库完成以下设置。

1. Fork 本仓库，在**自己的副本**里完成后续操作。先检查 [工作流](.github/workflows/checkin.yml) 和代码，再放入个人登录配置。
2. 打开 **Settings → Secrets and variables → Actions → New repository secret**。名称填写 `WEIBO_COOKIES`，值填写本机登录配置的内容，每个账号一行。请使用 Secret，避免填到 Variables、代码、Issue 或运行参数里。
3. 打开 **Actions**，若显示停用提示，先启用工作流。选择 **Weibo Check-in → Run workflow**，选默认分支并手动运行一次。
4. 查看运行汇总。默认隐藏账号、超话名及详细响应。任一账号签到失败会标记本次运行失败。需要具体明细时可配置私人通知或在本地排查。

默认计划是 `0 22 * * *`，即每天 UTC 22:00，对应北京时间次日 06:00。改时间时编辑自己仓库默认分支的 [checkin.yml](.github/workflows/checkin.yml)。例如北京时间 07:15 对应 `15 23 * * *`。高峰期可能延迟。公开仓库连续 60 天没有活动时，GitHub 会停用定时工作流，可在 Actions 中重新启用。

可参考 GitHub 官方的 [Secret 设置](https://docs.github.com/en/actions/how-tos/write-workflows/choose-what-workflows-do/use-secrets)、[手动运行](https://docs.github.com/en/actions/how-tos/manage-workflow-runs/manually-run-a-workflow) 和 [定时触发说明](https://docs.github.com/en/actions/reference/workflows-and-actions/events-that-trigger-workflows#schedule)。

## 可选通知

Docker 使用项目目录的本机配置，Actions 使用同名的仓库 Secrets，本地命令行读取进程环境变量。两种通知渠道可分别开启。开启后相应服务会收到签到明细。

| 渠道 | 配置项 |
| --- | --- |
| PushPlus | `PUSHPLUS_TOKEN` |
| 邮件 | `SMTP_HOST`、`SMTP_PORT`、`SMTP_USERNAME`、`SMTP_PASSWORD`、`SMTP_FROM`、`SMTP_TO` |
| 邮件加密 | `SMTP_USE_TLS=true` 使用 STARTTLS，请选择服务商的 STARTTLS 端口 |
| 标题前缀 | `NOTIFY_TITLE_PREFIX`，默认显示「微博超话签到汇总」 |

多个收件地址用英文逗号分隔。请使用服务商提供的授权码。发送通知失败时请检查端口和加密方式，当前邮件实现使用 STARTTLS。

## 常见问题

- **Docker 启动后为什么没有网页？**　容器执行定时任务，通过日志或通知查看结果。需要扫码管理和历史图表时，可以使用[托管网页版](https://weibo.breathai.shop/)。
- **网站设置的时间会影响 Actions 吗？**　不会。网站使用北京时间，工作流中的计划单独配置。换运行方式时，记得暂停原来的任务。

- **登录过期**　先在微博 App 确认账号可用，再重新扫码。自部署用户更新配置文件，Actions 用户更新自己仓库中的 Secret。多账号时注意保留其他有效账号。
- **网络异常或暂时无法验证登录**　稍后再试。如果微博要求安全验证，请先在官方 App 中完成。
- **不想维护运行环境**　可以直接在 [网页版](https://weibo.breathai.shop/) 配置自动签到。网页版与自部署工具的账号数据相互独立。

本项目供个人管理自己有权使用的账号，与微博官方无隶属关系。登录状态等同于账号访问权限。请勿公开上传登录文件、配置、原始日志或含个人信息的截图。

## 开发与验证

```sh
uv sync --extra dev
uv run --extra dev python -m pytest -q
```

测试使用模拟响应，无需提供真实账号。

---

[返回顶部](#微博超话自动签到)　·　[打开网页版](https://weibo.breathai.shop/)　·　[反馈问题](https://github.com/howarddong711/weibo-auto-signin/issues)

反馈时请注明运行方式、出现问题的步骤和脱敏后的错误信息。请勿发送登录凭据或验证码。
