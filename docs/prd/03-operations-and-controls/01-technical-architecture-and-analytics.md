# DVS-001 · PRD — Technical Architecture & Analytics

| Field | Specification |
| :--- | :--- |
| **Document ID** | `DVS-001 · PRD` |
| **Section** | `03 · Operations & Controls — Technical Architecture & Analytics` |
| **Document Version** | `v1.0.0` |
| **Status** | `[Locked]` Design Locked · Aligned |
| **References** | `02-qa-acceptance-and-release-roadmap.md`, `DVS-002 · GDD`, `DVS-003 · PDD`, `DVS-004 · GEDD`, `DVS-005 · TDD` |

---

## 1. Layered System Architecture

**Da Vinci Sense** is built on Flutter + Dart with **Sense Engine** serving as a pure Dart, reusable domain layer with zero Flutter UI dependencies.

```text
Presentation Layer       -> Flutter widgets · CustomPainter / Canvas · TextPainter · Animations
       ↓
Application Layer        -> Riverpod · GoRouter · Game State / Use Cases
       ↓
Domain / Sense Engine    -> Puzzle renderer contracts · Generation · Validation · Economy · Progression · Mind scoring
       ↓
Local Data Layer         -> Bundled JSON · SQLite / Drift · SharedPreferences · Migrations
       ↓
Optional Online Services -> AdMob / UMP · Google Play Billing · Firebase Analytics / Crashlytics
```

| Layer | Technology | Rationale |
| :--- | :--- | :--- |
| **Framework** | Flutter / Dart | Cross-platform mobile UI, typography, and `Canvas` rendering |
| **State / Router** | Riverpod / GoRouter | Decoupled from domain layer; deterministically testable |
| **Persistence** | Drift + SQLite; SharedPreferences for light settings | Atomic transactional ledgers and local progression |
| **Puzzle Config** | JSON + schema version | Data-driven, bundled local content packs |
| **Geometry** | `CustomPainter`, `Path`, `TextPainter` | Minimal binary footprint; explicit hit-testing |
| **Audio** | `audioplayers` + `HapticFeedback` | Lightweight tactile/audio feedback with independent toggles |
| **Ads** | `google_mobile_ads` + UMP | Rewarded and interstitial formats with regional consent |
| **Billing** | `in_app_purchase` | Optional gated IAP; pending/acknowledge/restore lifecycle |
| **Telemetry** | Firebase Analytics, Crashlytics | Consent- and config-aware; online upload only |
| **Sharing** | `share_plus` + `RenderRepaintBoundary` | Serverless offline share card generation |
| **Localization** | Flutter `gen_l10n` / ARB | `EN` / `ID`; locale-specific clue support |
| **CI/CD** | GitHub Actions; `flutter test`; signed AAB | Reproducible builds; signing secrets managed in CI |
| **Optional** | Flame; Remote Config | Used only if required; local defaults always available |

---

## 2. Core & Extended Local Data Model

| Entity | Minimal Fields / Keys |
| :--- | :--- |
| `player_profile` | `local_id`, `created_at`, `locale`, `content_version`, `scoring_version` |
| `level_progress` | Stable story `puzzle_id` (primary key); `content_version`, `status`, `exposure_state`, `first_attempt`, hints/reveal history, `solved_at` (`content_version` is metadata, never a second completion key) |
| `puzzle_attempts` | `attempt_id`, stable `puzzle_id`, `entry_path` (`manual`/`quick` where applicable), `mode`, `result`, `active_duration_ms`, `assessment_eligibility`, `scoring_version`, `timestamp` |
| `insight_wallet` | `balance`, `updated_at` |
| `insight_transactions` | `transaction_id`, unique `idempotency_key`, `delta`, `source`, `reference` |
| `daily_challenges` | `date_utc` + pinned `pack_version` for deterministic content/run; `reward_claim` ledger `unique(profile_id, claim_type, UTC period)` independent of pack version |
| `achievements / fragments` | `item_id`, `unlocked_at`, `claimed_at` |
| `purchase_entitlements` | `product_id`, `cached_state`, `last_verified_at` |
| `mind_identity_history` | `snapshot_id`, `type_id`, private tendency `T` and performance `Q`, behavioral evidence counts, `orientation`, `scoring_version`, `checkpoint`, `created_at` (never exported) |
| `knowledge_seals` | `codex_id` (unique), `seal_id`, `granted_at`, `content_version` |
| `clue_journal` | `clue_id` (unique), `codex_id`, `discovered_at` |
| `settings` | `locale`, `audio`, `haptic`, `contrast`, privacy state references |
| `act_seals / enigma_seal` | Unique seal ID, `acquired_at`; computed prerequisite IDs; committed atomically with reward |
| `infinite_runs` | `run_id`, `mode`, `seed`, `pack_version`, `generator_version`, `index`, `tier`, `active_ms`, `status` |
| `procedural_outcomes` | `signature`, `quality`, `assisted`, `template`, `tier`, `date_utc`; unique grant key |
| `mastery_runs` | `codex_id`, `run_id`, `50` puzzle IDs/seeds, `outcome`, `best_status` |
| `knowledge_xp_ledger` | Unique `event_id`, `delta`, `signature`, `origin`, `scoring_version` |
| `cosmetic_inventory` | `item_id`, `owned`, `source`, `equipped`, `trial_expires_active_ms` |
| `report_snapshots` | `snapshot_id`, qualitative identity traits and gameplay record, internal version/coverage only; zero scores in PDF or share outputs |

### 2.1 Transactional Integrity, Determinism, & Privacy

- **Atomic Commits:** Solved/skip outcomes, scoring outcomes, reward ledgers, and unlock evaluations must commit within a single atomic SQLite transaction.
- **Deterministic PRNG:** All procedural generation must use a pure Dart deterministic PRNG (*SplitMix64*) with an explicit algorithm and version—never platform-dependent unseeded random generators.
- **Migrations & Backups:** Database migrations must preserve player data. Local persistence and Android Auto Backup do not guarantee cross-device sync (Option A: 100% Zero-Backend at `G4`).
- **Telemetry Privacy:** Ad identifiers, purchase tokens, and PII are prohibited in custom analytics events; billing tokens are handled strictly for purchase verification and protected accordingly. Local ledgers and purchase verification adapters must remain decoupled.

---

## 3. Puzzle Studio (`P1`), Identity Boundary, & Campaign Persistence

- **Puzzle Studio (`P1`):** Internal authoring tool built on React + TypeScript + Vite + SVG, Zod for schema validation, and IndexedDB for local drafts. Capabilities include template authoring, visual preview, hint/solution authoring, seed testing, JSON import/export, and locale review without a backend. `P0` authoring relies on the CLI validator and curated JSON packs.
- **Identity Boundary & Offline Assessment:** Persist eligible assessment outcomes, canonical signatures, eligibility reasons, `ruleVersion`/`packVersion`/`scoringVersion`, and private snapshots locally. UI DTOs expose only identity ID, qualitative traits, philosophy, orientation, recommendation IDs, and a neutral readiness state. Gameplay statistics DTOs remain separate. Legacy assessment snapshots require versioned recalculation or a neutral provisional state—never fabricated values.

### 3.1 Campaign Selector & Refinement Persistence Invariants

| Entity / Service | Minimal Invariant |
| :--- | :--- |
| `codex_progress` | `codex_id`; local frontier, `pending_attempt_id`, `unlock_eligible`, highest mastery; solved/unresolved derived from stable IDs |
| `campaign_unlock` | `act_id`, eligible `codex_id`s, granted Act/Knowledge seals; pack availability reconciled separately |
| `active_campaign_session` | Entry path, current `puzzle_id`, `attempt_id`, current Act, last selection; restores without reroll |
| `selection_history` | Unique `episode_id`, stable `puzzle_id`, `codex_id`, `category`, `mechanic`, `template`, `tier`, `outcome`; retains last `>= 15` closed episodes; shared across entry paths |
| `content_manifest` | Pack version, stable global ID and local index, category, mechanic/template metadata, tier, primary/related/unexpected role, required clues; future IDs absent != available |
| `selector_config` | `initial=3`, `interval=25`, `max=7`, `composition=50:30:20`, `weights=30/25/20/15/10`, `streak=2`, `cooldown=15`, `window=10`, `distinct=4`; versioned bundled local config |
| **FTUE State** | Current step, completed/skipped flags; stable tutorial story IDs; zero duplicate grants on resume |
| **Identity Evidence** | Outcome and choice opportunity ID, eligible alternatives, chosen dimension, voluntary/automatic origin, comparable tier, local version; deduplicated within a bounded window |
| **Recovery State** | Attempt count, delivered hints, guide step, revealed/assisted history, pending attempt; atomic; zero unassisted credit after exposure |
| **Ad Ledger** | Placement/action ID, impression/grant idempotency, UTC period, session counters, active elapsed time using local monotonic active clock with conservative restart handling |
| **Offline Save Risk** | Clearing app data, uninstalling, or device loss can erase local progress, Insight, and identity; no automatic cross-device save in `P0`. Disclose before destructive resets and in Settings. Verified permanent purchases restore online only; consumables/history are not promised. Optional export/cloud backup is `P2`. |

Solved counts must be derived from distinct solved story IDs; mutable counters must never be incremented twice. Legacy linear progress migrations preserve earned seals and solved IDs without relocking previously granted accessible content; Act completion remains `7` seals / `350` solved.

**Target Audience Proposal:** `13+` general audience, not specifically directed at children (not a final store rating or policy determination). Prior to ads or store release, confirm declared target age groups, regional consent handling, age-appropriate creatives, and policy compliance; prohibit behavioral targeting without permission; avoid age inference from identity.

**TDD Alignment Invariants:** Zero new servers or engines. Maintain versioned configurations for selector, difficulty, evidence, and economy. Enforce distinct keys for episode ID, completion key, assessment outcome key, and grant key. Persist over-cap first completions even without Insight grants. Store Mastery run class and irreversible slot outcomes, per-preset adaptive tier/batch, period archived state, and ad counter/active clock.

---

## 4. Analytics, KPIs, & Event Dictionary

### 4.1 Core Engagement & Monetization KPIs

| KPI | Definition | Initial Target* |
| :--- | :--- | :--- |
| **D1 Retention** | Install cohort returning active on UTC day `+1` | `30%` initial / `40%` stretch (proposed) |
| **D7 Retention** | Install cohort returning active on UTC day `+7` | `12%` initial / `20%` stretch (proposed) |
| **D30 Retention** | Install cohort returning active on UTC day `+30` | `5%` initial / `10%` stretch (proposed) |
| **Tutorial Completion** | Observable FTUE flow completed / started; separate valid story solves | `80%` initial / `90%` stretch |
| **Session Duration** | Median active minutes per session | `5`–`12` minutes |
| **Puzzle Completion** | Solved / started, excluding replays | `>= 65%` (monitored per tier) |
| **Daily Participation** | Unique eligible active users starting Daily Mystery in 7 days / eligible active users in same period | `20%` initial / `35%` stretch (proposed) |
| **Share Initiation** | Unique share initiators / DAU | `>= 5%` |
| **Rewarded Views** | Successful impressions / eligible online DAU | `1`–`3` |
| **Interstitial Views** | Successful impressions / eligible online DAU | `1`–`3` |
| **Crash-Free Users** | Users without observed crash / observed users | `>= 99.5%` |
| **Ad ARPDAU** | Ad revenue / observed DAU | Soft-launch baseline; track per format, online eligibility, and region; optimize post-data |

*\*Note:* Targets are internal hypotheses, not market benchmarks. Offline installations or usage that do not transmit telemetry create incomplete observable cohorts; data coverage must be reported alongside metrics. All day boundaries use UTC for consistency.

### 4.2 Event Dictionary

| Event | Minimum Properties | Trigger |
| :--- | :--- | :--- |
| `tutorial_start / complete` | `locale`, `version` | Onboarding lifecycle |
| `puzzle_start` | `puzzle_id`, `template`, `tier`, `mode`, `pack_version` | First render |
| `puzzle_answer` | `puzzle_id`, `correct`, `attempt_no`, `active_ms` | Answer validation |
| `puzzle_complete / skip` | `puzzle_id`, `attempts`, `hints_used`, `active_ms` | Atomic state commit |
| `hint_used` | `puzzle_id`, `hint_index`, `source` | Hint delivered |
| `codex_complete / seal_granted` | `codex_id`, `pack_version` | `50/50` solved milestone commit |
| `mind_identity_revealed / evolved` | `type_id`, `scoring_version`, `coverage_bucket` | Identity checkpoint (consent-aware; zero raw score payload) |
| `enigma_unlock / complete` | `pack_version`, `solved` | Full campaign + valid seals/fragments + released finale / completion |
| `daily_start / complete` | `date_utc`, `pack_version` | Daily Mystery lifecycle |
| `share_initiated` | `type`, optional `puzzle_id` | OS share sheet opened |
| `ad_offer / impression / reward` | `format`, `placement`, `session_ordinal` | SDK callbacks |
| `purchase_result` | `product_id`, `result` | Billing status (zero purchase tokens) |
| `session_end` | `active_ms`, `solved_count` | Local lifecycle best effort |
| `quick_play_start / candidate_selected` | `entry_path`, `codex_id`, `puzzle_id`, `category`, `template`, `tier`, `fallback_stage` | Quick Play entry / selection (zero identity metrics) |
| `codex_unlock` | `act_id`, `codex_id`, `unique_solved`, `availability` | Milestone eligibility granted once; pack availability event separate |
| `codex_switch / unresolved_review` | `from_codex`, `to_codex`, `entry_path`, `unresolved_count` | Manual switch or unresolved review start |
| `content_boundary` | `act_id`, `released_codices`, `solved`, `reason` | Coming Soon / all released solved / campaign complete |

---

## 5. Expansion, Commercial Measurement, & Formulas (`F-31` – `F-32`)

| Metric | Definition / Use |
| :--- | :--- |
| **Infinitum Return** | Percentage of eligible players returning to endless mode within `7` days |
| **Generator Rejection Rate** | Rejected candidates / generated candidates, segmented by template and tier |
| **Mastery Adoption** | Percentage of completed Codices with at least one Mastery trial |
| **Identity Coverage** | Percentage of players with adequate sample per dimension; distribution and change stability |
| **Archive / Compendium** | Seal acquisition funnel and detail views (no personality collection metrics) |
| **Monetization Guardrail** | Ad impressions / eligible DAU, opt-in rate, no-fill rate, retention by cohort, refund rate, cosmetic attach rate |
| **Daily Reward Safety** | Duplicate claims and zero-balance blocked progressions (target: `0`) |
| **IAP Conversion** | Unique monthly paying users / MAU; track by SKU or cohort without double-counting repeat buyers |
| **Net IAP Proceeds** | Settled receipts less fees, refunds, and taxes as reported; compare against modeled assumptions |
| **Purchase Funnel** | Eligible view -> product detail -> verified purchase |
| **Pack Engagement** | Pack purchasers who start / complete; independent replay |
| **LTV : CAC** | Cohort realized/estimated net contribution vs. acquisition cost |
| **Physical Margin** | Net price − variable production, fulfillment, returns, fees |

**Progression, FTUE, & Economy Validation:** Track Quick Play adoption, switches per session, first-session distinct categories, fallback rate, milestone conversion (`25/50/75/100`), unresolved return and solve rate, session exits after repeated mechanics, and content exhaustion. Monitor FTUE funnel (`first render -> first valid solve -> exposure to 3 mechanics -> complete/skip -> main play -> return`) and validate source/sink balances prior to pricing adjustments.

**`F-31` · Cohort Retention:** `Retention_n = 100 × (U_n / U_0)%` (`U_0` = observable install cohort, `U_n` = subset returning on UTC day `n`; zero denominator evaluates to `N/A`, not `0%`).

**`F-32` · Ad ARPDAU:** `ARPDAU = R_ads / DAU` (`R_ads` = actual daily ad revenue, `DAU` = observed DAU on same UTC day; zero denominator evaluates to `N/A`).

### 5.1 Soft-Launch Measurement Refinements (`GDD` Alignment)

| KPI | Initial | Stretch | Cohort |
| :--- | :---: | :---: | :--- |
| **First Puzzle Completion** | `90%` | `95%` | Observable first puzzle starts |
| **Quick Play Adoption** | `50%` | `70%` | Eligible active players in 7 days |
| **First Codex Completion** | `25%` | `40%` | Observable cohort within 30 days (content available) |
| **First Mind Revelation** | `20%` | `35%` | Observable cohort within 30 days (evidence opportunities available) |

All targets remain internal hypotheses. Report data coverage, consent rates, and sync delays rather than misclassifying unobserved offline play as churn. Controlled variants must be compared using retention, no-fill, exit, and realized revenue guardrails, with zero raw or derived identity scores in telemetry.
