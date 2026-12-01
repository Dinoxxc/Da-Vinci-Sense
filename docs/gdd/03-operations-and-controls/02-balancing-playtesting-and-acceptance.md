# DVS-002 · GDD — Balancing, Playtesting & Acceptance

| Field | Specification |
| :--- | :--- |
| **Document ID** | `DVS-002 · GDD` |
| **Section** | `03 · Operations & Controls — Balancing, Playtesting & Acceptance` |
| **Document Version** | `v1.0.0` |
| **References** | `DVS-001 · PRD` (`§19–22`, `G-06`) · `FR-022`, `FR-025`, `FR-050`, `FR-051`, `FR-067`, `FR-070` |

---

## 1. Overview (Chapter 36)

Balancing parameters remain hypotheses until empirically tested. Release gates are governed by content quality and verification evidence rather than historical calendar estimates.

---

## 2. Content Quality Pipeline

1. **Concept**
2. **Template design**
3. **Author / generate**
4. **Solver validation**
5. **Human playtest**
6. **Localize & accessibility**
7. **Approve pack**

The five mandatory quality gates are **logical validity**, **generation validity**, **explanation validity**, **experience validity**, and **presentation validity**. Test at least `10,000` seeds per template AND `1,000` per supported tier, covering extreme parameters, determinism, solution uniqueness, fallbacks, localization, and layout rendering. These counts represent minimum testing thresholds rather than exhaustive proof of all possible outputs. Runtime solver validation remains mandatory. Difficulty bands and content mix must be reviewed with comparable playtesters.

### 2.1 `G-06` · Minimum Test Count

`N >= max(10000, 1000 * L)`

Where `L` denotes supported tiers. Ensure each tier meets the minimum threshold individually as well as in aggregate; increase coverage for edge cases.

---

## 3. Economy Balancing Planning

| Profile | Solves / Day | First-Attempt | Paid Hints / Day | Earn Ads / Day | Active Days / Month |
| :--- | :--- | :--- | :--- | :--- | :--- |
| Casual | `10` | `60%` | `2` | `0` | `12` |
| Regular | `30` | `75%` | `3` | `2` | `22` |
| Enthusiast | `80` | `90%` | `2` | `3` | `30` |

The profiles above are synthetic. `DVS-004 · GEDD` conducts chronological transaction simulations, affordable debits, actual grants, procedural Insight caps, milestones, ad budgets, and cosmetic sinks. A `0 Insight` wallet balance shall never cause a gameplay deadlock. `DVS-003 · PDD` calibrates difficulty, recovery, and template variety. Analytics evaluate first-attempt rate, completion, abandonment, hint usage, active time, coverage, and ad impact without transmitting raw identity scores.

---

## 4. Release Gates

| Gate | Story Scope | Condition |
| :--- | :--- | :--- |
| `G0` Concept | `30` partial across `3` Codices | Proof of concept; `8–12` templates target |
| `G1` Alpha | `150` / `3` Codices | `>= 30` templates; validate first three Codices |
| `G2` Soft Launch | `250` minimum / `350` ideal | `5–7` Codices; *Infinite Mixed* `P0`, critical gates passed |
| `G3` Public | `500–700` / `10–14` Codices | Staged content and `P1` features per readiness |
| `G4` Full Story | `1,050` / `21` | *Final Enigma* and full narrative validated |

Zero known critical or high-impact defects may remain open. All released `P0` features must pass, including offline FTUE, retry/recovery, progression, economy ledger, save migration, privacy, and store compliance review. Conditional IAP requires additional verification, acknowledgement/consumption, restore, refund, and entitlement testing. Historical `8`-week schedule estimates are non-binding; schedules are recalculated once template production capacity and staffing are confirmed.

---

## 5. Initial Acceptance Catalog (`AC-001`–`AC-040` · Pending Verification)

| ID | Scenario | Expected Outcome | Release |
| :--- | :--- | :--- | :--- |
| `AC-001` | First launch offline | Complete FTUE offline | `P0` |
| `AC-002` | Tutorial credit | Only `3` valid solves; no automatic credit | `P0` |
| `AC-003` | Initial progression | `3` Codices eligible | `P0` |
| `AC-004` | Milestone unlock | `25`/`50`/`75`/`100` thresholds if released | `P0` |
| `AC-005` | Codex switching | Independent progress saved | `P0` |
| `AC-006` | Quick Play | Shared story record | `P0` |
| `AC-007` | Replay | No duplicate completion grant | `P0` |
| `AC-008` | Wrong answer | No asset loss | `P0` |
| `AC-009` | Free hint | Available after third wrong attempt | `P0` |
| `AC-010` | Emergency skip | No solve credit | `P0` |
| `AC-011` | Reveal | No automatic solution credit | `P0` |
| `AC-012` | Guided recovery | Free valid assisted solve | `P0` |
| `AC-013` | Codex completion | One seal + fragment | `P0` |
| `AC-014` | Act completion | `350` solves + `7` seals | `G2` ideal |
| `AC-015` | Unreleased boundary | *Coming Soon* state, not empty puzzle | `P0` |
| `AC-016` | Anti-repetition | Bounded fallback | `P0` |
| `AC-017` | Generator invalid | Reject / validated fallback | `P0` |
| `AC-018` | Adaptive | `10` eligible non-overlapping outcomes | `P0` |
| `AC-019` | Identity coverage | No forced reveal | `P0` |
| `AC-020` | Quick Play evidence | No synthetic preference | `P0` |
| `AC-021` | Mind evolution | `3`-point margin / `2` checkpoints | `P0` |
| `AC-022` | Identity export | Zero raw scores | `P0` |
| `AC-023` | Mastery trial | `50` finalized slots | `P1` |
| `AC-024` | Mastery replay | Highest status persists | `P1` |
| `AC-025` | XP farming | No duplicate XP | `P0` |
| `AC-026` | Insight cap | Unlimited play after cap | `P0` |
| `AC-027` | Period claim | No duplicate UTC claim | `P0` daily / `P1` weekly |
| `AC-028` | Clock rollback | No duplicate on intact ledger | `P0` |
| `AC-029` | Brain Madness | Pause hides puzzle | `P1` |
| `AC-030` | Hardcore | Run ends; zero asset loss | `P2` |
| `AC-031` | Insufficient wallet | No negative debit | `P0` |
| `AC-032` | Ad callback | Exactly once | `P0` |
| `AC-033` | Ad no-fill | Continue gameplay | `P0` |
| `AC-034` | Ad frequency | All caps and spacing enforced | `P0` |
| `AC-035` | Force close | Restore committed state | `P0` |
| `AC-036` | Migration | Stable progress on update | `P0` |
| `AC-037` | Final Enigma | Free offline full finale | `G4` |
| `AC-038` | Enigma replay | No duplicate seal | `G4` |
| `AC-039` | Localization | Same answer and meaning | `P0` |
| `AC-040` | Accessibility | Readable controls and equivalent input | `P0` |

---

## 6. Risks & Unresolved Owners

| Risk / Open Work | Owner / Mitigation |
| :--- | :--- |
| Content quality and `1,050`-puzzle workload | `DVS-003 · PDD`; staged production and structural novelty |
| Identity insufficient coverage | `PDD`/`GDD` review; balanced `P0` offers, defer when insufficient |
| Economy inflation / premium rewards | `DVS-004 · GEDD`; chronological simulation and post-launch calibration |
| Billing security / save loss | `DVS-005 · TDD`; atomic persistence and gated IAP |
| Ads harming retention | `DVS-004 · GEDD`; protected moments and controlled experiments |
| Artwork, localization, and assets | `DVS-006 · GDS`; official production review |
| Budget / schedule | Product planning; re-estimate after `DVS-003 · PDD` |

---

## 7. Acceptance Intent

Only acceptance scenarios applicable to the released phase are release-blocking; all listed tests remain `[Pending]` until implementation.
