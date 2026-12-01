# DVS-002 · GDD — Global Rules & Edge Cases

| Field | Specification |
| :--- | :--- |
| **Document ID** | `DVS-002 · GDD` |
| **Section** | `03 · Operations & Controls — Global Rules & Edge Cases` |
| **Document Version** | `v1.0.0` |
| **References** | `DVS-001 · PRD` (`§13–15`, `§18`, `§20`, `F-23–26`) · `FR-002`, `FR-003`, `FR-012`, `FR-019`–`FR-024`, `FR-030`, `FR-044`, `FR-046`, `FR-047`, `FR-050`, `FR-059`, `FR-064`–`FR-066`, `FR-070`, `FR-072`, `FR-075` |

---

## 1. Global Game Rules & Restrictions (Chapter 34)

Global rules apply across the entire application and cannot be overridden by convenience mechanics. Commercial configurations shall never alter free access to mandatory progression.

### 1.1 Non-Negotiable Global Rules (`GR-001`–`GR-016`)

| ID | Non-Negotiable Rule |
| :--- | :--- |
| `GR-001` | Main story is free |
| `GR-002` | Core gameplay operates offline |
| `GR-003` | Unlimited puzzle activity |
| `GR-004` | Exactly one logically valid solution per puzzle |
| `GR-005` | Zero wrong-answer penalty in story |
| `GR-006` | Zero permanent progression loss from failure |
| `GR-007` | Valid outcome committed before reward grant |
| `GR-008` | Active puzzle state restoration |
| `GR-009` | Zero duplicate completion rewards |
| `GR-010` | Purchases do not increase ability or alter identity |
| `GR-011` | All `24` Mind Personalities are strictly equal |
| `GR-012` | Zero public intelligence rankings |
| `GR-013` | Ads never block mandatory progression |
| `GR-014` | Mastery and premium content are not required for the ending |
| `GR-015` | Unreleased content cannot masquerade as playable |
| `GR-016` | Zero mandatory daily logins or sharing |

### 1.2 Mode Eligibility Matrix

| Mode | Story | Insight | XP | Identity |
| :--- | :--- | :--- | :--- | :--- |
| Chronicle / Quick Play | Yes | Eligible | Eligible | Qualified |
| Infinite Mixed / dimension presets | No | Eligible | Eligible | Qualified |
| Zen | No | Eligible | Eligible | Conditional comparable |
| Madness / Hardcore | No | Eligible | Eligible | No |
| Daily / Weekly | No | Eligible | Eligible | No |
| Mastery | No | Milestones only | No | No |
| Memory Chamber / Impossible / Mind Training | No | Eligible | Eligible | No |
| Challenge Code / archived practice | No | No | No | No |
| Premium | No | `GEDD` pending | `GEDD` pending | No |
| Final Enigma | Final gate | Applicable achievement only | No | No |

Per-puzzle grants apply strictly to the first eligible valid completion; paid/rewarded retries and replays are excluded. The procedural Insight cap of `100` eligible solves per UTC day applies across procedural modes, never to story puzzles. Solves exceeding the daily cap are recorded permanently without retroactive claims. Eligible XP continues to accrue after reaching the Insight cap. Debits execute only when the wallet balance is sufficient and the service is delivered. Period keys and achievement keys remain separate. *Insight* is not real-world currency.

### 1.3 Economy & Ad Eligibility Formulas (`F-23`–`F-26`)

#### `F-23` · Daily Insight Sources

`E = 5*N_s + 3*N_f + 30*N_r + 10*D + 20*M + 50*W + G`

`N_s` = reward-eligible unique solves (story + capped procedural); `N_f` = independent first-attempt subset; `N_r <= 5` rewarded earn grants; `D`, `M`, `W` = eligible one-time daily/weekly claim flags; `G` = other unique milestones, eligible double rewards, or verified cosmetic purchase currency grants.

#### `F-24` · Planned Sinks

`C = 20*H + 30*A + 50*S + 75*R + X`

`H` = paid basic hint, `A` = paid advanced hint, `S` = paid skip, `R` = paid reveal, `X` = other actual debits. Free guidance is excluded.

#### `F-25` · Wallet Conservation

`B_next = B_prev + E_actual - C_committed`

Commit only affordable debits (`B >= 0`). Silent clamping that grants unaffordable services is prohibited. Planned net `E - C` may be negative; unmet spending must be modeled separately. Example: `30` solves, `24` first-attempt, `2` earn ads, daily + Mystery = `312`; `2` hints = `40`; net `272`/day before other expenses.

#### `F-26` · Automatic Fullscreen Eligibility

`Eligible = F AND N >= 5 AND A >= 120 AND I_s < 3 AND I_d < 6 AND G`

`F` = FTUE complete; `N` = solves since last fullscreen ad; `A` = active seconds since last fullscreen ad or initial session start; `I_s` / `I_d` = automatic impressions in current session / UTC day; `G` = consent, readiness, permitted transition, no ad-free entitlement, and no stacking. Check and reserve atomically prior to display; count actual impressions. Caps remain proposed pending `DVS-004 · GEDD` and playtesting.

### 1.4 Advertising Contract — Retention-First

Automatic fullscreen ads require completed FTUE, `>= 5` valid solves, and `>= 120` active seconds since the last fullscreen ad, capped at `3`/session and `6`/UTC day. The session boundary is `30` minutes of inactivity; counters persist across hub switches and force-closes. Voluntary rewarded ads are capped at `12` successful grants/day (including max `5` earn grants), with `>= 30` active seconds between offers, explicit consent, and verified reward callbacks. Every fullscreen ad resets the automatic cooldown; ad stacking is prohibited.

Automatic fullscreen ads never appear at launch, during FTUE, during active puzzles, on wrong answers, during explanations, during revelations/celebrations, during active timed or Hardcore runs, during *Zen* sessions, or in *Final Enigma*. Voluntary rewarded ads appear only on explicit help actions in regular puzzles or permitted natural breaks—never during explanations, revelations, active restricted runs, *My Mind* / *Archive*, or *Enigma*. No-fill, decline, or offline states return immediately to gameplay. *Remove Forced Ads* disables automatic fullscreen ads, not voluntary rewarded ads. *Endless Continue* is deferred. IAP requires a verification gate; default launch is ads-only. Actual compliance must be reviewed prior to release.

#### Mode Flags and Source Classification

| Mode / Source | Procedural Cap | Record / Period Rule |
| :--- | :--- | :--- |
| Chronicle / Quick Play · curated story | No | Shared story ID; first completion |
| Infinitum (all presets) · procedural | Yes | Standard local records, tier and mode specific |
| Daily / Weekly · seeded | Yes for procedural puzzles; curated source excluded | One period grant; archive none |
| Memory Chamber / Impossible / Mind Training · curated or seeded | Only procedural source | Comparable standard attempts; replay grants none |
| Mastery · equivalent variants | No per-puzzle grants | Standard Run milestone; Assisted Practice none |
| Challenge Code / archived practice | No grants | No standard reward or identity |
| Premium · curated | `GEDD` pending | Independent progress; no story/assessment advantage |
| Final Enigma · curated | No per-puzzle grants | Enigma Seal and applicable achievement once |

Logical contract fields (`content_source`, `completion_eligible`, `insight_eligible`, `xp_eligible`, `assessment_eligible`, `record_eligible`, `procedural_cap_applies`, `period_reward_eligible`, `canonical_signature`) govern eligibility; `DVS-005 · TDD` defines the physical schema. For seeded Trials, the seed alone does not determine source or reward; the source manifest governs applicability. `F-23` requires clarification in `DVS-004 · GEDD` and `DVS-001 · PRD` for non-story curated eligibility; no grants are permitted beyond explicitly eligible classes.

#### Ad Placement Contract

| State | Automatic Fullscreen | Opt-In Rewarded |
| :--- | :--- | :--- |
| App launch | No | No |
| FTUE | No | Ad-free proposed; free help always |
| Ordinary active puzzle | No | Explicit hint/skip/reveal where configured |
| Wrong feedback / explanation / celebration / revelation | No | No interruption |
| Permitted post-result continuation | Conditional | Optional eligible action |
| Brain Madness / Hardcore active run | No | No |
| Zen session | No | Only permitted break |
| Archive / My Mind / Enigma | No | No |
| Home / Store | No | Optional earn |

Rewarded no-fill or decline never blocks free progression. *Double Insight* duplicates only the actual eligible base solve reward, never XP or milestones. *Rewarded Mastery Retry* converts the run to *Assisted Practice*; *Endless Continue* remains deferred. Zero rewarded benefits apply during active timed or Hardcore standard runs. The global callback ledger counts successful grants rather than ad requests; session automatic counts track actual impressions.

### 1.5 Internal Design Lab Reference — Automatic Fullscreen & Rewarded Budget

Synthetic design lab models verify eligibility logic and voluntary rewarded budget limits; verified reward callbacks remain mandatory in production, with zero real ads shown or currency granted in simulation.

### 1.6 Acceptance Intent (Global Rules)

Global caps, free fallbacks, and non-negative wallet balances are strictly enforced. Eligible automatic ads remain optional, never mandatory.

---

## 2. Edge Cases & Recovery Scenarios (Chapter 35)

Local persistence operates on a best-effort basis; game state and reward grants must be committed atomically. No cloud restoration is guaranteed. Technical storage architecture is governed by `DVS-005 · TDD`.

### 2.1 Ledger Key Design

| Grant | Stable Semantic Key |
| :--- | :--- |
| Initial Insight | `Profile + initial grant` |
| Story completion | `Profile + global Experiment ID` |
| Procedural completion | `Profile + canonical signature` (cross-preset); cross-mode deduplication where content identity matches |
| Knowledge / Act / Enigma | `Profile + seal ID` |
| Mastery | `Profile + Codex + milestone` |
| Achievement | `Profile + achievement ID` |
| Daily / Weekly | `Profile + period + reward type`, independent of pack version |
| Rewarded ad | `Profile + verified reward event ID` |

### 2.2 System Invariants

| Data | Constraint |
| :--- | :--- |
| Story solves | `0–1,050`; sum across `21` Codices |
| Codex / Act solves | `0–50` / `0–350` |
| Seals | `21` Knowledge + `3` Act + `1` Enigma; max `25` |
| Active identity | `0` or `1`; zero public numerical scores |
| Tier | `1–10` |
| Insight / XP | `>= 0`; profile reset requires explicit confirmation |
| Depth | `>= 1`, no designed maximum |
| Assistance | Persistent per puzzle; never rewritten after completion |

### 2.3 Recovery & Boundary Conditions

| Case | Expected Behavior |
| :--- | :--- |
| Wrong / skip / reveal | Remains pending or unresolved; zero automatic completion |
| Recovery unlocks new Codex | Re-evaluate candidate selection immediately |
| Crash before commit | Recover previous valid state; zero phantom grants |
| Crash after commit | Restore completed result; zero duplicate grants |
| Double click / callback | Idempotent grant and debit execution |
| Clock rollback | Zero duplicate period claims on intact ledger; best-effort local time |
| Pack update | Stable IDs; pinned active payload and versions |
| App backgrounded in timed run | Timer paused and puzzle hidden; zero extra rewards |
| Language change | Identical logical solution and progression |
| Insufficient wallet | Reject service debit; provide free fallback |
| Local corruption | Best-effort checkpoint recovery; clear failure notice if unavailable |
| Uninstall / device change | Progress may be lost; no guaranteed restoration |
| Verified non-consumable | Eligible online purchase restored separately; game history not restored |
| Reset local profile | Explicit warning and confirmation; non-consumable entitlement remains separate |
| No eligible valid fallback | Recoverable unavailable state; return to available hub |

Commit puzzle outcomes, completions, reward ledgers, identity evidence, and milestone updates within a single logical transaction. `DVS-005 · TDD` specifies database migrations, canonical signature algorithms, checkpoint mechanisms, and security boundaries. Complete prevention of local data tampering is not guaranteed.

### 2.4 Acceptance Intent (Edge Cases)

Crash, repeated callback, and app migration tests preserve committed outcomes, ledgers, and valid progression.
