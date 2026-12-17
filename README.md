# 微博超话自动签到

自动签到自己关注的微博超话，支持多个账号、定时执行、邮件和 PushPlus 通知。

**[直接使用网页版 →](https://weibo.breathai.shop/)**　·　[本地运行](#本地运行)　·　[Docker 自部署](#docker-自部署)　·　[GitHub Actions](#github-actions)

## 选一种使用方式

| 方式 | 适合谁 | 在哪里运行 |
| --- | --- | --- |
| [微博自动签到网页版](https://weibo.breathai.shop/) | 希望扫码绑定，在手机上查看结果 | 网站服务器 |
| [GitHub Actions](#github-actions) | 已有 GitHub 账号，希望定时执行 | 自己仓库的 Actions 运行器 |
| [Docker 自部署](#docker-自部署) | 有 NAS 或常开服务器，希望自己保管登录状态 | 自己的设备 |
| [本地运行](#本地运行) | 想先试跑一次，或通过本地浏览器扫码 | 当前电脑 |

### 网页版

在 [weibo.breathai.shop](https://weibo.breathai.shop/) 注册或登录，打开 **微博账号 → 添加账号**，使用微博 App 扫码确认。随后在 **签到中心** 选择每天的执行时间和要签到的超话。网站会在后台运行，关闭页面后也能继续。

可以在网页上管理多个账号、查看签到记录和配置通知。登录过期时点击对应账号的 **重新绑定**，用原账号扫码即可保留签到设置。

[打开签到网站](https://weibo.breathai.shop/)　·　[注册](https://weibo.breathai.shop/register)　·　[登录](https://weibo.breathai.shop/login)

本仓库提供独立的 Python 签到工具、Docker 配置和 Actions 工作流。网站托管版单独维护。请为同一微博账号选择一种执行方式，避免同一天重复请求。

## 本地运行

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
