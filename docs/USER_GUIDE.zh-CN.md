# Finer A-Share KOL Radar 使用指南

本指南面向首次使用者，按“财经快讯日报”和“A 股 KOL 观点雷达”两条工作流说明安装与运行。项目只用于研究辅助，不构成投资建议，不会自动荐股或下单。

## 1. 项目组成

- **TradingAgents-Astock**：A 股多 Agent 分析、KOL 导入与信号抽取、SQLite、评分和 Obsidian 笔记投影。
- **Horizon**：汇总 RSS、GitHub、KOL 等来源，完成去重、评分和 Markdown 日报。
- **China Finance RSS Bridge**：把财联社、东方财富、同花顺、金十、华尔街见闻快讯转换为 RSS。使用公开上游项目的固定提交，不复制其采集协议。
- **Finer**：KOL 观点的结构化证据和确定性处理组件。

财经快讯通过 Horizon 生成日报；日报默认保存在 `modules/Horizon/data/summaries/`。KOL Radar 从 SQLite 生成 Obsidian 笔记。Horizon 的财经日报目前不会自动写入 Obsidian，可在 Obsidian 中打开该 Markdown 文件，或自行复制到 Vault。

## 2. 环境要求

- Windows 10/11、macOS 或 Linux。仓库提供的 Bridge 启停脚本是 Windows PowerShell 脚本；macOS/Linux 可直接运行上游 Python 服务。
- Git，且支持 Git 子模块。
- Python 3.11 或更新版本。TradingAgents 最低支持 Python 3.10，Horizon 要求 Python 3.11，因此建议统一使用 3.11/3.12。
- `uv` 用于安装和运行 Horizon；也可使用 pip/venv。
- Horizon 和 TradingAgents 的 AI 功能需要可用的 LLM API Key。行情数据来自项目配置的数据源，不等于交易所授权实时行情。
- Obsidian 是可选项；若使用动态面板，请在 Obsidian 安装并启用 Dataview 插件。未设置 `OBSIDIAN_VAULT_PATH` 时，程序默认使用用户主目录下的 `Obsidian Vault`。
- 抖音发现功能需要你自行安装、登录并配置 DouYin_Spider。它不包含在本仓库，也不会绕过平台登录、权限或风控。没有 Spider 时仍可使用 CSV/JSONL 导入。

## 3. 克隆项目

```powershell
git clone --recurse-submodules https://github.com/wurannnnn666/Finer-Astock-KOL-Radar.git
cd Finer-Astock-KOL-Radar
git submodule status
```

若漏了子模块：

```powershell
git submodule update --init --recursive
```

子模块是独立开源项目，各自保留上游许可证和版权信息。根项目为 Apache-2.0；China Finance RSS Bridge 为 MIT。发布再分发时请一并保留相应许可证。

## 4. 财经快讯与 Horizon 日报

### 4.1 配置 Horizon

Windows PowerShell：

```powershell
cd modules\Horizon
Copy-Item data\config.example.json data\config.json
```

编辑 `data/config.json`：

1. 设置 `ai.provider`、`ai.model` 和 `ai.api_key_env`。
2. 为对应供应商设置环境变量，例如：

```powershell
$env:OPENAI_API_KEY = "你的 API Key"
```

也可在 `modules/Horizon/.env` 中设置；不要提交 `.env` 或真实密钥。
3. 如果只跑财经 RSS，可在 `sources` 中关闭暂时不用的 GitHub、Reddit 等源。五个本机财经 RSS feed 已在 `sources.rss` 中启用。

安装 Horizon：

```powershell
uv sync
```

若未安装 `uv`，按官方安装方法安装。也可在该目录创建 Python 3.11+ venv 后运行 `pip install -e .`。

### 4.2 启动财经 RSS Bridge

在项目根目录另开一个 PowerShell 窗口：

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\start-finance-rss.ps1
```

检查服务与上游源：

```powershell
Invoke-RestMethod http://127.0.0.1:8053/healthz
Invoke-RestMethod 'http://127.0.0.1:8053/healthz?check=1'
```

用浏览器打开 `http://127.0.0.1:8053/` 查看 feed。Bridge 默认缓存 300 秒；上游站点故障、限流或接口调整时，单个 feed 可能暂时不可用。该服务按上游默认绑定网络接口，建议仅在本机/可信网络运行，不要把 8053 暴露到公网。

macOS/Linux 可直接运行（需 Python 3）：

```bash
cd modules/china-finance-rss
python server.py
```

### 4.3 生成日报并查看结果

在 `modules/Horizon` 目录运行：

```powershell
uv run horizon
```

回看 48 小时：

```powershell
uv run horizon --hours 48
```

日报位于 `modules/Horizon/data/summaries/`，Markdown 文件可直接在 Obsidian 打开。Horizon 默认不会把财经日报自动复制到 Vault。GitHub Actions 云端运行无法访问你电脑的 `127.0.0.1:8053`，这组本机 feed 只适用于本地运行；不要将 Bridge 端口直接公开来绕过这一限制。

停止 Bridge：

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\stop-finance-rss.ps1
```

## 5. KOL 观点雷达

### 5.1 安装 TradingAgents

KOL CLI 和 TradingAgents 使用独立依赖环境，避免与 Horizon 的依赖版本互相影响：

```powershell
cd ..\TradingAgents-astock
py -3.11 -m venv .venv
.venv\Scripts\Activate.ps1
python -m pip install --upgrade pip
pip install -e .
```

配置 LLM 密钥和供应商时，参考 [TradingAgents-Astock README](../modules/TradingAgents-astock/README.md)。若只做 CSV 导入和 SQLite 处理，仍需按 CLI 命令配置数据层；运行多 Agent 分析则必须设置对应 LLM API Key。

### 5.2 配置 Obsidian

```powershell
$env:OBSIDIAN_VAULT_PATH = "D:\你的路径\Obsidian Vault"
```

此变量只需在当前终端设置；要长期生效，可在 Windows 用户环境变量中设置。Obsidian 插件建议启用 Dataview。笔记会投影到 Vault 下的 `KOL-Radar/`，SQLite 才是真相源；删除笔记后可从数据库重新生成。

### 5.3 导入已有观点

CSV/JSONL 是无需抖音爬虫的入门方式。CSV 至少包含 `author_id,published_at,source_url,content`；也可拆分 `title,desc,transcript,comments`。发布时间和来源链接必须来自原始记录，不要用采集时间伪造发布时间。

```powershell
tradingagents kol ingest --jsonl .\examples\kol\local_smoke_posts.jsonl
tradingagents kol sync-obsidian --full
```

`--jsonl` 参数实际也接受 CSV。仓库样例是模拟数据，默认不请求行情；添加 `--bind-market` 会调用配置的行情源。自己的 CSV/JSONL 必须含作者、原始发布时间、来源链接和正文，不能用采集时间冒充发布时间。重复的来源链接不会重复导入。

### 5.4 接入 DouYin_Spider

1. 在自己的机器安装并登录 DouYin_Spider，遵守平台条款和当地法律。
2. 在当前终端设置 Spider 路径：

```powershell
$env:DOUYIN_SPIDER_ROOT = "D:\你的路径\DouYin_Spider"
```

3. 关键词发现使用 `discovery.queries`，无需先配置作者白名单；按作者主页采集则需填写 `authors` 中的 `sec_uid`、主页链接并设 `enabled: true`。示例作者默认禁用。
4. 进入 `modules/TradingAgents-astock` 并激活虚拟环境后运行关键词发现：

```powershell
tradingagents kol discover --lookback-days 7
```

按作者采集可用 `tradingagents kol collect --authors config/kol_authors.yaml`。本地 ASR 需安装 `pip install faster-whisper`，并启用媒体下载；参数见 `tradingagents kol collect --help`。不要把 Spider 登录态、Cookie 或 `.env` 复制到仓库。无人值守关键词采集可用 `scripts/install-kol-discovery-task.ps1`；Windows 计划任务依赖当前用户登录态，默认每 15 分钟运行。

### 5.5 日常复盘

进入 `modules/TradingAgents-astock` 后：

```powershell
tradingagents kol daily-run --phase premarket
tradingagents kol daily-run --phase intraday
tradingagents kol daily-run --phase postmarket
tradingagents kol sync-obsidian --full
```

`premarket` / `postmarket` 更新已有信号表现与评分；`intraday` 从 YAML 启用作者采集，不等于关键词发现。关键词发现需另跑 `tradingagents kol discover`。具体选项以 `tradingagents kol --help` 为准。行情缺失会保留标记；作者样本不足只显示观察状态。

## 6. 常见问题

**Horizon 提示没有配置文件**：在 Horizon 目录复制 `data/config.example.json` 为 `data/config.json`，再设置 LLM API Key。

**RSS Bridge 无法启动或端口占用**：查看 `%LOCALAPPDATA%\Finer-Astock-KOL-Radar\finance-rss.stderr.log`。可用 `-Port 8054` 启动 Bridge；同时把 Horizon 配置中五个 feed URL 的端口改成 `8054`。

**`healthz` 正常但某来源报错**：`/healthz` 只检查服务；`/healthz?check=1` 会逐个检查上游。上游可能临时限流或变更，稍后重试并检查 Bridge 上游仓库更新。

**Obsidian 看不到 Dataview 表格**：确认 Dataview 插件已安装启用，且 KOL 笔记已同步到配置的 Vault。

**抖音采集不可用**：先确认 DouYin_Spider 能单独工作、登录仍有效、`DOUYIN_SPIDER_ROOT` 指向正确目录。项目不会绕过登录/风控。Spider 不可用时改用 CSV/JSONL 导入。

**日报没有条目**：检查 Horizon 的时间窗口、`ai_score_threshold`、来源 `enabled` 状态及 API Key。降低阈值会增加输出量，也可能带来更多低相关内容。

## 7. 运行边界与免责声明

- 财经 RSS 是分钟级准实时信息，不是交易所行情，也不保证完整、无延迟或持续可用。
- 不同财经网站对内容再利用有各自规则。请合理控制频率，不绕过登录、访问控制、验证码或风控。
- 不要公开 API Key、Cookie、Spider 登录态、个人 Vault 路径、私有数据或本地数据库。
- 项目只整理和复盘公开信息，不自动荐股、不自动下单。所有输出仅供研究辅助，不构成投资建议。
