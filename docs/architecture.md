# Architecture

## Data Flow

```mermaid
flowchart LR
    A[DouYin_Spider / CSV / JSONL] --> B[RawKolPost]
    B --> C[Finer F1 ContentEnvelope]
    C --> D[F2 EvidenceSpan + A-share anchors]
    D --> E[F3 Intent]
    E --> F[F4 Policy]
    F --> G[F5 canonical TradeAction]
    G --> H[(SQLite KOL truth source)]
    H --> I[F6 review + F7 timelines + F8 settlement]
    H --> J[TradingAgents social tools]
    H --> K[Horizon KOL ContentItem]
    H --> L[Obsidian projection]
    M[China Finance RSS Bridge] --> N[Horizon RSS scraper]
    N --> O[Horizon dedupe, score, digest]
    O --> L
```

## Ownership

- `modules/Finer` supplies the pinned Finer schemas and deterministic F0–F5 canonical runner. The adapter creates a Finer `ContentEnvelope`, links source-text character ranges to `EvidenceSpan`, and persists the returned intent, policy, action, and evidence sidecars with the KOL signal.
- `modules/TradingAgents-astock` owns A-share code/name resolution, importers, KOL SQLite storage, daily price binding, forward performance calculation, scoring, CLI, social tools, and Obsidian sync.
- `modules/Horizon` reads confirmed `kol_signals` from SQLite and maps them to Horizon `ContentItem`. Its existing de-duplication, ranking, and digest pipeline remains in control.
- `modules/china-finance-rss` is pinned to an upstream commit and exposes public finance news feeds as RSS. Horizon consumes the five local feeds through its built-in RSS scraper; the bridge does not duplicate Horizon's downstream pipeline.
- SQLite is canonical. `OBSIDIAN_VAULT_PATH` selects the projection target. Re-running sync overwrites stable note paths.

## Signal Lifecycle

1. F0 stores the raw post, publication time, collection time, URL, media path, content hash, author, and platform.
2. F1 normalizes the post into a Finer content envelope. F2 anchors the observed stock code/name and action text to exact character spans.
3. F3–F5 run with Finer's rule-based intent extractor and programmatic canonical runner. No model call is required for this path. If no canonical action is produced, trace IDs stay empty and the signal enters `pending_review`.
4. The market binder calls the existing A-share `get_stock_data`. It records a daily-close snapshot and marks missing data explicitly. Forward closes produce 1/3/5/20-day outcomes and five-day drawdown.
5. F6 review decisions append to `kol_signal_reviews`. F7 is presented as author and stock timelines through SQLite queries and Dataview. F8 stores settled per-signal returns and benchmark excess returns when benchmark inputs are available.
6. Horizon exports only confirmed signals. Obsidian includes confirmed and pending records with status visible.

## SQLite Tables

- `raw_kol_posts` stores immutable source evidence and de-duplication keys.
- `kol_signals` stores normalized signal fields, market snapshot, extractor version, and serialized Finer trace.
- `kol_evidence_spans` stores Finer-compatible span IDs and character offsets.
- `kol_signal_reviews` stores append-only reviewer decisions.
- `kol_post_review_queue` stores posts with no confirmed A-share entity.
- `kol_signal_performance` stores forward returns and drawdown metrics.
- `author_scores` stores sample-gated composite scores. Under 10 matured five-day samples remains “观察中”.

## Review And Risk

Actions use the eight KOL enums. Unresolved entities and non-canonical Finer results are not exported as confirmed Horizon items. Notes, Agent summaries, and UI retain the research-only disclosure. No execution or order API exists in this integration.
