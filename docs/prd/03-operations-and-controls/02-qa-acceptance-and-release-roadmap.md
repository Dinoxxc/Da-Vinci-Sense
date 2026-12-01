# DVS-001 · PRD — QA, Acceptance & Release Roadmap

| Field | Specification |
| :--- | :--- |
| **Document ID** | `DVS-001 · PRD` |
| **Section** | `03 · Operations & Controls — QA, Acceptance & Release Roadmap` |
| **Document Version** | `v1.0.0` |
| **Status** | `[Locked]` Design Locked · Aligned |
| **References** | `01-technical-architecture-and-analytics.md`, `../04-appendices-and-traceability/01-requirements-and-acceptance-traceability.md`, `DVS-002 · GDD Ch. 36`, `DVS-003 · PDD`, `DVS-005 · TDD` |

---

## 1. Core Quality Gates

Quality gates prioritize deterministic puzzle correctness, uninterrupted offline accessibility, and idempotent transactional persistence.

| Area | Scenario | Expected Behavior |
| :--- | :--- | :--- |
| **Offline** | Airplane mode from first launch | Onboarding and all bundled gameplay execute completely offline |
| **Offline** | Network drop during ad request | Zero blocking or waiting; graceful fallback immediately available |
| **Puzzle** | Multi-seed generator stress test | Unique intended solution; every output within valid range and renderable |
| **UX** | Double tap / rapid repeat input | Single valid action processed; zero duplicate rewards |
| **Localization** | `EN` / `ID` text wrapping | Never alters intended answer; layout remains readable and usable |
| **Accessibility** | Contrast, font scale, reduced motion | Standard controls readable; non-color semantic alternatives available |
| **Persistence** | Force close during solved/skip commit | Atomic transaction; consistent state on resume |
| **Calendar** | UTC midnight / device clock rollback | Date-keyed rewards granted once; clock changes never crash |
| **Billing** | Pending, cancel, restore, refund | Entitlement matches known state; cached offline |
| **Ad** | No-fill, missing callback, repeated callback | Zero false rewards; grant idempotency enforced |
| **Navigation** | Android back, background, rotate | Proper pause/resume; portrait orientation enforced; zero unintended reset |
| **Update** | Database / content pack migration | Player progress and entitlements preserved |
| **Performance** | Low-end Android; `30`-minute session | Zero freezes; operational frame/memory targets verified |
| **Content** | Ambiguous clue / inconsistent hints | Rejected prior to publish; content packs strictly versioned |

### 1.1 Additional Progression QA

| Area | Expected Behavior |
| :--- | :--- |
| **Codex Boundary** | Skipping Level 50 opens no cross-Codex milestone; revisiting unresolved puzzles solves once. Act boundary requires all `350` solved and `7` seals |
| **Story & Final Gate Prerequisites** | Final Enigma playable only with `1,050` story solves, `21` distinct Knowledge Seals, `3` Act Seals, `21` fragments, and released finale pack |
| **Mind Scoring** | Insufficient sample displays *Unknown*; equal values resolve deterministically; skips, hints, and replays handled per rules |
| **Mind Evolution** | Checkpoint + margin threshold prevents identity flicker; history persists across restarts |
| **Symbol Catalog** | `24` unique vector path definitions; `21` distinct Codex emblems; `48 dp` grayscale and dark-theme contrast verified |
| **Identity Sharing** | Zero IQ claims, rankings, or paid advantages; share card generates offline; OS share optional |

---

## 2. Feature-Specific Regression Scenarios

| Area | Expected Behavior |
| :--- | :--- |
| **Archive 7th Seal** | Grants exactly one correct Act Seal and `+300` Insight; app restart causes zero duplication |
| **Identity Catalog** | All `24` personalities readable regardless of active type; zero locks or `4/24` collection framing |
| **Compendium Spoiler** | Displays public lore only pre-unlock; final solutions remain hidden |
| **Generator Stress Test** | `>= 10,000` seeds/template AND `>= 1,000` cases for EACH supported tier; deterministic/unique, extreme parameters, bounded fallback, locale/layout, and runtime validation. Sampling is not proof of all outputs |
| **Infinitum Crash** | Run index, seed, and XP/Insight remain atomic |
| **Adaptive Thresholds** | Tier clamps `1`–`10`; Daily Challenge fixed; zero mid-puzzle tier changes |
| **Mastery Trial** | Fresh equivalent puzzles; `45/50` and `50/50` criteria; replays cause zero seal duplication |
| **Offline Economy** | Reaching ad/procedural caps or having no ads never blocks challenges or core progression |
| **Cosmetics** | Themes cannot alter clue color semantics; accessibility themes remain free |
| **IAP Disabled** | Zero functional buy CTAs before billing gate; restore active only when enabled |
| **Rewarded Interstitial** | Explicit opt-out intro; capped; *Remove Forced Ads* excludes automatic formats |

Before enabling paid monetization, execute the full acceptance suite covering IAP, expansions, and cosmetics/reports.

---

## 3. Regression Gates (`v1.4` – `v1.6`)

### 3.1 `v1.4` Regression Gate — Identity & Hybrid Gameplay

| Scenario | Expected Behavior |
| :--- | :--- |
| **All 24 Types, Unknown, Evolution (`EN`/`ID`; Share/PDF/Free/Premium)** | Zero visible/raw assessment values, ranks, rarity, percentages, radar charts, or confidence; equality and neutral language; accessibility labels clean |
| **Tier 10 / Zero Active Time / Missing Benchmark** | Finite bounded `q` and `S`; zero division by zero; normalized active weights |
| **Post-1,050 Story; Qualified Infinitum** | New eligible evidence updates private pool; unqualified/replay/paid/repeated does not; identity remains stable until valid checkpoint |
| **Final Prerequisites & Any Active Type / Unknown** | All players access the three-stage finale; zero assessment cutoff; one Enigma Seal grant |
| **Wrong Answer in Chronicle; Skip-then-Replay; Offline Hubs** | Zero loss of life or Insight on wrong answer; skip opens only next local Experiment, never milestone or seal; replay solve grants eligible completion once; offline fallback works |
| **Achievements, Statistics, Purchased Cosmetics** | Gameplay counts persist; never treated as personal assessment score; zero identity advantage or change rewards |

### 3.2 `v1.5` Regression Gate — Semi-Linear Exploration

| Scenario | Expected Behavior |
| :--- | :--- |
| **Fresh Act / Thresholds (`24->25`, `49->50`, `74->75`, `99->100`)** | `3` initial Codices; `+1` precisely at each threshold, maximum `7`; counter independent per Act |
| **25 Solved in Single Codex vs. Split Across 3** | Identical eligibility; zero required prior Codex completion |
| **25 Skips/Reveals; Duplicate Solve; Infinitum/Premium/Daily** | Zero milestone increments; unique valid assisted solve counts once |
| **Switch Manual <-> Quick Play; Force Close Mid-Puzzle/Commit** | Resumes exact pending puzzle; zero reroll, double solve, debit, reward, seal, or assessment |
| **All Candidates Fail Variety Preferences** | Deterministic bounded fallback returns eligible candidate; verify category/mechanic streak and cooldown when alternatives exist |
| **Only Unresolved Candidates / Repeatedly Skip** | Offers review and exit; zero infinite selection loops; zero fake completion |
| **Alpha 150 & Subsequent Content Install** | Eligibility retained; unavailable Codices show *Coming Soon*; zero Act Seal or next Act until all `350` + `7` seals |
| **50 Solved Incl. Hints; Level 50 Skipped** | Only the former grants Knowledge Seal and mandatory clue; post-reveal solve is assisted, not independent |
| **7 Seals Any Order; Act I / II / III Boundaries** | Single Act Seal, narrative bridge; `3` initial in next released Act; finale requires full campaign, all seals/fragments, and release availability |
| **Identity / Commerce Regressions** | Zero visible identity scores; zero expansion/paid retry unlocks; zero new forced ads from shortcuts/switches |

*Note:* QA must verify actual UI and persistent state in Flutter independently; HTML simulators demonstrate logic only.

### 3.3 `v1.6` Regression Gate — Retained Baseline Refinements

| Scenario | Expected Behavior |
| :--- | :--- |
| **FTUE Resume / Skip / Finish** | Story IDs count once; zero forced ads; optional tips remain non-mandatory |
| **Recovery at `3` / `5` Wrong** | Free hint and emergency skip; guided valid solve marked assisted; zero duplicate progress |
| **Insufficient Insight** | Paid action rejected without debit; eligible free fallback works |
| **Identity Choice vs. Automatic** | Automatic Quick Play not treated as preference; insufficient behavior stays neutral; comparable performance separate; zero score leakage |
| **Identity Evolution** | Two consecutive qualifying checkpoints with same candidate and margin met; retain incumbent otherwise |
| **Content Packs (`150/250/350/500/700/1050` Boundaries)** | Eligible vs. playable separated; `350` solves and `7` seals required to grant Act completion |
| **Daily / Weekly Pack Upgrade** | Same claim type/period cannot duplicate; streak increments once; clock rollback prevents repeat |
| **Ad Caps** | FTUE forced block, `3/session`, `6/day`; `12` rewarded / `5` earn; cooldown, no-fill, and callback idempotency |
| **Offline Save / Reset** | Warnings before destructive actions; zero false promises of recovery or core locks |
| **P1 Preferences / Post-Game** | Zero gate bypass, zero new engine, zero duplicate rewards |
| **Formula Consistency** | Arithmetic, edge inputs, missing denominators, and displayed formulas verified against simulator; zero identity scores in preview |

---

## 4. GDD Acceptance Catalogue — Mapped Release Gates (`AC-001` – `AC-040`)

`40` initial gameplay acceptance scenarios sourced from `DVS-002` Ch. 36. All applicable `P0` released features must pass; `G2` ideal Act completion applies only with full Act I; Final Enigma gates at `G4`. Minimum generator stress tests per template: `N >= max(10,000, 1,000 × supported tiers)`, ensuring each supported tier individually reaches `1,000` cases. Zero critical or high-impact unresolved defects are permitted at release; conditional billing requires separate QA sign-off.

| ID | Scenario | Expected Behavior | Release |
| :--- | :--- | :--- | :--- |
| `AC-001` | First launch offline | Complete FTUE offline | `P0` |
| `AC-002` | Tutorial credit | Only `3` valid solves; zero auto-credit | `P0` |
| `AC-003` | Initial progression | `3` Codices eligible | `P0` |
| `AC-004` | Milestone unlock | `25/50/75/100` thresholds if released | `P0` |
| `AC-005` | Codex switching | Independent progress saved | `P0` |
| `AC-006` | Quick Play | Shared story record | `P0` |
| `AC-007` | Replay | Zero duplicate completion grant | `P0` |
| `AC-008` | Wrong answer | Zero asset loss | `P0` |
| `AC-009` | Free hint | Available after third wrong attempt | `P0` |
| `AC-010` | Emergency skip | Zero solve credit | `P0` |
| `AC-011` | Reveal | Zero automatic solution credit | `P0` |
| `AC-012` | Guided recovery | Free valid assisted solve | `P0` |
| `AC-013` | Codex completion | One seal + fragment | `P0` |
| `AC-014` | Act completion | `350` solves + `7` seals | `G2` ideal |
| `AC-015` | Unreleased boundary | *Coming Soon* state, not empty puzzle | `P0` |
| `AC-016` | Anti-repetition | Bounded fallback | `P0` |
| `AC-017` | Generator invalid | Reject / validated fallback | `P0` |
| `AC-018` | Adaptive | `10` eligible non-overlapping tiers | `P0` |
| `AC-019` | Identity coverage | Zero forced reveal | `P0` |
| `AC-020` | Quick Play evidence | Zero fake preference | `P0` |
| `AC-021` | Mind evolution | `3`-point margin / `2` checkpoints | `P0` |
| `AC-022` | Identity export | Zero raw scores | `P0` |
| `AC-023` | Mastery trial | `50` finalized slots | `P1` |
| `AC-024` | Mastery replay | Highest state persists | `P1` |
| `AC-025` | XP farming | Zero duplicate XP | `P0` |
| `AC-026` | Insight cap | Unlimited play after cap | `P0` |
| `AC-027` | Period claim | Zero duplicate UTC claim | `P0` daily / `P1` weekly |
| `AC-028` | Clock rollback | Zero duplicate; intact ledger | `P0` |
| `AC-029` | Brain Madness | Pause hides puzzle | `P1` |
| `AC-030` | Hardcore | Run ends; zero asset loss | `P2` |
| `AC-031` | Insufficient wallet | Zero negative debit | `P0` |
| `AC-032` | Ad callback | Granted exactly once | `P0` |
| `AC-033` | Ad no-fill | Immediate continuation | `P0` |
| `AC-034` | Ad frequency | All caps and spacing enforced | `P0` |
| `AC-035` | Force close | Restores committed state | `P0` |
| `AC-036` | Migration | Stable progress on update | `P0` |
| `AC-037` | Final Enigma | Free offline full finale | `G4` |
| `AC-038` | Enigma replay | Zero duplicate seal | `G4` |
| `AC-039` | Localization | Equivalent answer and meaning (`EN`/`ID`) | `P0` |
| `AC-040` | Accessibility | Readable controls and equivalent input | `P0` |

---

## 5. Indicative Soft-Launch Timeline & Integrated Release Gates (`G0` – `G5`)

The original `8`-week estimate from `v1.5` was an initial hypothesis; given the revised soft-launch scope (`250`–`350` puzzles) and additional `P0` requirements, formal re-estimation is mandatory and this sketch must not be treated as a delivery commitment.

| Workstream | Indicative Phase (`W1`–`W8` Historical Sketch) |
| :--- | :--- |
| **PRD & Wireframe** | Early foundation (`W1`–`W2`) |
| **Flutter Foundation** | Core shell & navigation (`W1`–`W3`) |
| **Sense Engine + Validation** | Domain logic & determinism (`W2`–`W4`) |
| **Authoring & Curation** | Content packs & solver QA (`W2`–`W6`) |
| **Progression / Economy** | Ledgers, milestones, & seals (`W3`–`W5`) |
| **Daily & Sharing** | Daily Mystery & offline share cards (`W5`–`W6`) |
| **Ads / Billing / Privacy** | AdMob, UMP consent, & billing gates (`W5`–`W7`) |
| **QA / Accessibility** | Regression, contrast, & stress tests (`W6`–`W8`) |
| **Soft-Launch Readiness** | Release candidate verification (`W8`) |

- **Proposed Team Composition:** `1` PM / Game Designer, `1` UI/UX Designer (may overlap), `1`–`2` Flutter Developers, `1` Content Designer, and `1` QA Engineer. Zero dedicated gameplay backend is required.
- **Schedule Caveat:** Schedules, budgets, and staffing are not locked. Google Play Store review cycles and developer account testing requirements sit outside build estimates and must be verified independently.

### 5.1 Integrated Release Gates (`G0` – `G5`)

| Gate | Product / Content Scope | Commercial Scope | Go / No-Go Criteria |
| :--- | :--- | :--- | :--- |
| **G0 · Concept / Internal** | `30` puzzles; `12` templates; `3` paths + milestone/Quick Play proof of concept | No paid products; test reward UX | Internal playtest: clear interface, understood variety and solutions; prototype thresholds, not production completion |
| **G1 · Alpha / Internal** | `150` curated (`I`–`III`), `>= 30` templates, FTUE, shared campaign, recovery, selector/fallback, ledger, Archive/Compendium/Journal; basic Infinitum prototype | Test ads; privacy and consent integration | Internal QA: zero blockers; generation QA, atomic save, identity coverage, FTUE, and *Coming Soon* boundary (internal only) |
| **G2 · Closed Beta I (`P0` Gate)** | Minimum `250` curated (`I`–`V`); ideal `350` (`I`–`VII`), `>= 30` templates subject to variety QA; Quick Play, FTUE, Daily Mystery, Infinite Mixed, share, recovery; Mind Discovery `P0`, optional daily reward/streak, contextual Home | Ads-only default (Closed Beta); zero automatic ads in FTUE; IAP disabled | Closed Beta gate: minimum two playable unlock milestones; ideal full Act gate; fatigue/retention, coverage, economy, crash, ad, and save guardrails; all applicable GDD `P0` acceptance scenarios |
| **G3 · Closed Beta II (`P1` Gate)** | `500`–`700` curated (`10`–`14` Codices) as ready; `50`–`100` templates; additional Infinitum modes, Mastery, Mind Journey, free/earned Atelier, challenge codes, optional Quick Play preferences; Zen, Brain Madness, dimension presets; Weekly Enigma | Test and verify ad removal and cosmetics billing flow | Closed Beta gate: retention, feedback, crash rate, content quality; verified Play Billing acknowledgement and restore |
| **G4 · First Public Launch (Full Story)** | **Full `21` Codices / `1,050` + Final Enigma (`0` Coming Soon in main story)**; full Infinitum & `12` presets; target `240` templates; secrets; Hardcore, Memory Chamber, Mind Training, The Impossible | Ads + verified IAP (Remove Ads, Atelier, Premium Report, Pack #1, Collector bundle, consumables if verified); mediation test | **Public Store Release Gate:** Full entitlement and pack QA, conversion, privacy, margin, retention, zero critical/high open defects; Option A `100%` Zero-Backend at `G4` |
| **G5 · Brand Growth (`P3`)** | Ongoing content and localization | Books, cards, merchandise, prints, sponsorship, licensing | Demand evidence, rights clearance, contribution margin, and operational capacity |

### 5.2 Priority Alignment — Availability vs. Eligibility

- `P0` *Mind Discovery* operates through the free campaign and *Infinite Mixed* with zero dependency on `P1` dimension presets.
- *Zen Mode* is `P1`; *Infinite Mixed* is `P0`; advanced modes are staged for `P2`.
- Achieving `1,050` story solves alone does not make an unreleased finale playable; Final Enigma and full post-game framing activate only when the corresponding content pack is released (`G4`).
- `DVS-002 (GDD)` describes the full target product, not the soft-launch commitment. No new schedule estimate shall be committed until staffing and content production throughput are confirmed.
