# Development Summary

## Integrated Sources

- Finer submodule pinned at `a28dac7092e702e3c800bb634e010eeae6302d5e`.
- TradingAgents-Astock submodule pinned at the integrated KOL implementation revision.
- Horizon submodule pinned at the integrated KOL source revision.
- DouYin_Spider and Obsidian remain local configured dependencies and are not vendored.

## Implemented KOL Path

- CSV/JSONL normalization and DouYin_Spider recent-post adapter.
- Keyword-based DouYin_Spider discovery with cross-query and SQLite URL deduplication, Spider-owned `.env` loading, and a Windows scheduled-task runner (15-minute default).
- Optional media download and local faster-whisper ASR.
- A-share code/name mapping through the TradingAgents mootdx registry.
- Finer EvidenceSpan and deterministic F0–F5 canonical runner integration.
- SQLite migrations for trace, evidence, reviews, review queue, snapshots, and performance.
- A-share daily-close binding, forward returns, drawdown, transparent scoring, and review tools.
- Confirmed-signal Agent/Horizon output, Obsidian projections, Dataview views, Templater files, and Canvas.
- Independent `kol` Analyst in the graph, including report propagation to researchers, debate, trading, portfolio, CLI, Web, and PDF data paths.
- Obsidian Daily frontmatter includes structured hotspot records for Dataview ranking, buy/add concentration, and risk concentration panels.

## Verification

- TradingAgents KOL, graph, and Web suite: 28 tests passed.
- Horizon KOL source suite: 7 tests passed.
- Finer KOL scorer, registry, API, and profile suite: 73 tests passed.
- `compileall` passed for TradingAgents KOL modules, CLI, and Web.
- Actual Vault projection rebuilt at `C:\Users\35230\Documents\Obsidian Vault\KOL-Radar` from the canonical SQLite database.

Live DouYin_Spider search and market-provider access remain environment-dependent and were not exercised. The local author YAML contains only a disabled example without `sec_uid` / `profile_url`; keyword discovery does not require that author list. The current canonical DB contains two local smoke records without market snapshots; they are not live KOL observations.
