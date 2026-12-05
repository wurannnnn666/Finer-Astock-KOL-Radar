# Finer A-Share KOL Radar

面向 A 股研究的本机 KOL 证据与复盘系统。项目组合 Finer 的可追溯投资意图流水线、TradingAgents-Astock 的多 Agent 研究、Horizon 的多源日报，以及 Obsidian 的本地知识图谱。

系统记录“谁在何时说了什么、对应哪只证券、发布时市场状态如何、后来表现如何”。所有判断保留原文链接、字符级证据和解析版本。系统不自动荐股、不下单。

> 仅供研究辅助，不构成投资建议。

## 能力

- 抖音作者配置采集，复用本机 DouYin_Spider；支持文案、高赞评论、可选视频下载与 faster-whisper 本地 ASR。
- CSV、JSONL、手工文本导入，SHA-256 内容哈希与来源链接幂等去重。
- Finer F0–F5 canonical trace：标准化内容、证据锚定、确定性 intent 抽取、policy 映射、canonical TradeAction。Finer intent/policy/action/evidence sidecar 入 KOL SQLite。
- F6 人工复核、F7 作者/个股时间线、F8 1/3/5/20 日表现与透明作者评分。
- 复用 A 股 `get_stock_data` 绑定发布日收盘快照。分钟级行情不可用时明确标记 `daily_close`，行情缺失保留空值。
- TradingAgents `social` Analyst 查询 KOL 摘要；独立 `kol` Analyst 可选接入并将报告传递给研究、辩论、交易、组合管理和 Web/PDF 报告路径。
- Horizon 从同一 SQLite 读取已确认 KOL source，由 Horizon 自己完成统一去重、评分和日报生成。
- 财经快讯通过固定版本的 China Finance RSS Bridge 接入财联社、东方财富、同花顺、金十、华尔街见闻；Horizon 复用 RSS 管线，日报可与 GitHub、KOL 情报并列输出。
- Obsidian 从 SQLite 幂等生成信号、作者、个股 MOC、Daily、复盘、Dataview 热度/买入加仓/风险集中面板和热点 Canvas。
- 本机 Streamlit 控制台提供导入、信号审核、作者查询与同步操作。Obsidian 是知识浏览与复盘入口。

## 仓库结构

```text
Finer-Astock-KOL-Radar/
  modules/Finer/                 # Finer 上游子模块
  modules/TradingAgents-astock/  # A 股 Agent 与 SQLite KOL 数据服务
  modules/Horizon/               # 多源采集和 KOL ContentItem source
  modules/china-finance-rss/     # 固定提交的财经网站 RSS bridge
  docs/                          # 架构、运行、阶段状态
  scripts/                       # 本机启动与集成 smoke
```

上游子模块分别保留原许可证。根项目 Apache-2.0，Finer 为 MIT，TradingAgents-Astock 与 Horizon 按各自仓库声明。

新用户请从 [中文使用指南](docs/USER_GUIDE.zh-CN.md) 开始。指南覆盖子模块克隆、财经快讯日报、KOL 导入、DouYin_Spider、Obsidian 配置和常见问题。

## Windows 快速开始

```powershell
git clone --recurse-submodules https://github.com/wurannnnn666/Finer-Astock-KOL-Radar.git Finer-Astock-KOL-Radar
cd Finer-Astock-KOL-Radar
cd modules\TradingAgents-astock
py -3.11 -m venv .venv
.venv\Scripts\Activate.ps1
pip install -e .
$env:OBSIDIAN_VAULT_PATH = 'D:\path\to\your\Obsidian Vault'
$env:DOUYIN_SPIDER_ROOT = 'D:\path\to\your\DouYin_Spider'
```

`DouYin_Spider` 自己的登录配置保留在 Spider 项目。采集仅使用其现有认证与原生搜索 API；Spider 登录状态有效时，系统按关键词自动搜索近期公开视频，不需要先维护作者白名单。开启 ASR 前安装可选依赖 `pip install faster-whisper`。

启用 `config/kol_authors.yaml` 中的作者并填写 `sec_uid` / `profile_url` 后运行：

```powershell
tradingagents kol collect --since-hours 24
tradingagents kol collect --since-hours 24 --download-media --asr
tradingagents kol discover --lookback-days 7
tradingagents kol discover --query "A股 龙头" --query "股票 风险" --lookback-days 3
tradingagents kol ingest --jsonl .\examples\kol\local_smoke_posts.jsonl --bind-market
tradingagents kol daily-run --phase premarket
tradingagents kol daily-run --phase intraday
tradingagents kol daily-run --phase postmarket
tradingagents kol sync-obsidian --full
```

### 财经网站快讯（可选）

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\start-finance-rss.ps1
```

在 `modules/Horizon/data/config.example.json` 中已配置五个本机 RSS 源。首次运行将它复制为 `config.json`（或把 `财经快讯` 的五项合并到现有配置），启动 Horizon 后财经快讯会进入同一套去重、评分和日报。Horizon 日报默认保存在 `modules/Horizon/data/summaries/`；KOL 信号则由 SQLite 投影到 Obsidian。上游健康状态：`http://127.0.0.1:8053/healthz?check=1`；停止服务：

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\stop-finance-rss.ps1
```

Bridge 默认缓存 300 秒，属于分钟级准实时。上游服务绑定所有网络接口，建议仅在本机或受信任网络运行，不要公开暴露 8053 端口。上游接口失效时，以健康检查结果为准。

`collect` 默认抓最近 24 小时、最多 100 条/作者，不下载媒体。`--download-media --asr` 使用 Spider 的 `download_work` 和 faster-whisper。Horizon 调度器可按 5–15 分钟频率调用 `daily-run --phase intraday`。

### 自动检索并导入观点（Windows）

1. 在 `config/kol_authors.yaml` 编辑 `discovery.queries`、`limit_per_query` 和 `douyin_publish_time`。搜索模式不要求填写作者；`authors` 白名单只供 `kol collect` 使用。Spider `.env` 中的登录态由 Spider 自行加载，不要复制到本项目。
2. 手动试跑：`py -3.12 -m cli.main kol discover --lookback-days 7`。每条新视频会保存标题/文案，抽取到的 A 股代码和观点进入 SQLite；无法确认证券代码的原帖留在待复核队列，并同步到 Obsidian。
3. 自动运行：在本目录执行 `powershell -ExecutionPolicy Bypass -File .\modules\TradingAgents-astock\scripts\install-kol-discovery-task.ps1 -EveryMinutes 15`。任务仅在当前 Windows 用户登录时运行，以便复用 Spider 登录态。日志位于 `%LOCALAPPDATA%\TradingAgents\logs\kol-discovery.log`。
4. 查看/移除任务：`Get-ScheduledTask -TaskName TradingAgents-KOL-Discovery`；停止并删除用 `Unregister-ScheduledTask -TaskName TradingAgents-KOL-Discovery -Confirm:$false`。

每轮会先跳过 SQLite 已有来源链接，避免重复评论/ASR处理。评论默认关闭；需要时把 `discovery.comments_limit` 设为 3–5。ASR/视频下载默认关闭，避免定时任务反复触碰媒体；要启用时可调整 `scripts/run-kol-discovery.ps1` 的参数并安装 `faster-whisper`。采集频率、搜索数量应保持克制，并遵守平台规则。

CSV 文件需包含 `author_id,published_at,source_url,content`，也可分别提供 `title,desc,transcript,comments`。发布时间缺失时导入会报出文件行号，不以采集时间代替。

## 数据与 Obsidian

- 默认 SQLite：`~/.tradingagents/kol/kol_radar.sqlite`。
- 覆盖数据库：`TRADINGAGENTS_KOL_DB_PATH`。
- Vault：优先读取 `OBSIDIAN_VAULT_PATH`；未设置时按 CLI 配置或程序默认路径处理。
- 投影目录：`<Vault>/KOL-Radar/`。重复同步覆盖稳定文件名，数据库可重建笔记。
- Obsidian 需启用 Dataview。Templater 模板放在 `KOL-Radar/_templates/`。Canvas 只对当日热点股票生成。
- 信号标签含 `action/*`、`horizon/*`、可用时的 `sector/*` 和 `risk/*`；信号笔记通过双向链接关联作者与股票。

## 测试

```powershell
cd modules\TradingAgents-astock
python -m pytest tests\test_kol_dataflow.py tests\test_kol_agent_integration.py tests\test_kol_web_panels.py -q
cd ..\Horizon
uv run pytest tests\test_kol_source.py -q
cd ..\Finer
uv run --extra dev pytest tests\test_kol_scorer.py tests\test_kol_registry.py tests\test_kol_registry_api.py tests\test_kol_profile.py -q
```

当前验证结果：TradingAgents KOL/Agent/Web 28 项、Horizon KOL source 7 项、Finer KOL scorer/registry/API/profile 73 项均通过。真实 DouYin_Spider 搜索需 Spider 自己的 `.env` 中登录态有效；系统从 Spider 根目录加载其配置，不会打印或复制凭据。搜索关键词开箱可用；作者白名单仅用于 `kol collect`，仓库作者是禁用示例。测试不会访问抖音。

## 数据与安全边界

- 每条结构化信号绑定发布时间、发布时行情快照和原始来源链接。
- 证券代码需由文本中的 A 股代码并经本地提供的名称映射确认；无代码原帖进待审队列。
- 所有结论保留 `extractor_version`、证据 span、Finer trace 与复核历史。
- 作者样本少于 10 条只显示“观察中”。
- 不绕过登录或风控，不复用不属于 Spider 配置的 Cookie/API 密钥。
- 所有页面、笔记、Agent 摘要带研究用途声明。
