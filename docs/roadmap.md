# Implementation Stages

## Stage 1: Source To SQLite

Implemented. Douyin, CSV, JSONL, and text inputs normalize to `RawKolPost`; source URL plus content hash provide idempotence. Posts without a validated symbol persist in the review queue. Finer F0–F5 output and evidence spans persist in SQLite.

Acceptance: tests cover normalized imports, schema persistence, and a real deterministic Finer canonical TradeAction.

## Stage 2: Market And Scoring

Implemented. Existing A-share name/code cache supports entity resolution. `get_stock_data` binds daily close, percent change, MA5/MA20 deviation, and explicit missing values. Scheduled pre/post-market CLI recalculates matured returns and sample-gated author scores.

Acceptance: tests cover provider CSV parsing, price snapshots, 1/3/5/20-day outcomes, drawdown, excess return inputs, and fewer-than-10 sample behavior.

## Stage 3: TradingAgents And Horizon

Implemented. `social` Agent calls existing KOL tools; the independent `kol` Analyst is available in `selected_analysts` and its report propagates through research, debate, trading, portfolio, CLI, Web, and PDF data paths. Horizon maps confirmed SQLite rows to its `ContentItem` schema and ignores unresolved/rejected records. Optional China Finance RSS Bridge feeds add CLS, Eastmoney, THS, Jin10, and Wallstreetcn through Horizon's existing RSS pipeline.

Acceptance: TradingAgents KOL and Horizon KOL source tests pass.

## Stage 4: Obsidian Projection

Implemented. Stable note paths generate author profiles, stock MOCs, signal notes, daily radar, review queue, settled reviews, Templater templates, and high-heat Canvas. Dataview panels cover today's heat-ranked hotspots, buy/add concentration, risk concentration, recent signals, stock timelines, author scores, and settled reviews.

Acceptance: sync idempotence, YAML data, relationship links, disclosures, and Canvas generation are tested.

## Stage 5: Horizon And Independent Analyst

Implemented for the integration scope: Horizon source adapter and independent KOL Analyst graph path. The integration uses Finer canonical F0–F5 and implements KOL-specific F6 reviews, F7 timelines, and F8 per-signal settlements. Remaining extensions include portfolio-level follow-trade backtesting, explicit exchange/industry benchmark providers, and review actions for resolving symbol-free source posts into new signals.
