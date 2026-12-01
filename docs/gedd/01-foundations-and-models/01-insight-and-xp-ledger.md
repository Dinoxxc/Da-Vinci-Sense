# DVS-004 · GEDD — Insight Economy, XP Ledger, & Expansion Boundary

| Attribute | Formal Specification |
| :--- | :--- |
| **Section** | `01-economy-and-ledger` |
| **Document Version** | `v1.0.0` |
| **References** | `PRD §13, §16`, `GDD Ch. 11, 20, 34`, `F-23`–`F-25`, `INC-011` |

---

## 1. Wallet Conservation & Invariants (`F-23`–`F-25`)

- **Single Virtual Currency:** *Insight* is non-transferable, carries zero cash value, and persists strictly as a non-negative integer (`B >= 0`). *Knowledge XP* and *Seals* are non-monetary progression records.
- **Conservation Law (`F-25`):** `B_next = B_prev + E_actual - C_committed`, with strict enforcement that debits execute **only** when `B_prev >= cost` and the requested service commits atomically (`AC-031`). Silent clamping is prohibited.
- **Zero-Deadlock Guarantee:** At `0 Insight`, players retain uninterrupted progression via free retries, *free hint* after 3 wrong attempts, *emergency skip* after 5 wrong attempts, and free *guided recovery*.

## 2. Authoritative Sources & Sinks

| Category | Event / Action | Insight Delta | Idempotency & Governance Rule |
| :--- | :--- | :---: | :--- |
| **Onboarding** | Initial profile creation | `+100` | Once per local `profile_id` |
| **Core Solve** | First unique valid solve (Story / Eligible Procedural) | `+5` | Once per `stable_id` or `canonical_signature` |
| **Skill Bonus** | Independent first-attempt (no hint/skip/reveal) | `+3` | Granted atomically with first valid solve |
| **Periodic** | Daily Reward / Daily Mystery / Weekly Enigma | `+10` / `+20` / `+50` | Unique per UTC period (independent of `pack_version`) |
| **Milestones** | Codex Complete (`50/50`) / Act Complete (`350`) | `+100` / `+300` | Once per `codex_id` / `act_id` |
| **Mastery** | First Mastered / First Perfected Codex | `+50` / `+100` | Once per Codex (*Standard Run* only) |
| **Rewarded Ad** | Rewarded Earn Ad / Double Insight | `+30` / `+base` | Max `5 earn grants/UTC day` within `12` global rewarded cap |
| **Assistance** | Reveal Hint / Advanced Hint | `-20` / `-30` | Atomic debit prior to hint display |
| **Assistance** | Skip Puzzle / Reveal Answer | `-50` / `-75` | Explicit confirmation; *reveal* grants zero solve credit |
| **Atelier** | Trial / Frame / Card Style / Theme / Seal Anim | `-50` / `-250` / `-300..750` / `-400..1000` / `-500..1000` | Permanent ownership (except active-ms Trial) |

## 3. Daily Procedural Cap & Expansion Policy (`INC-011`)

- **Procedural Insight Cap:** Maximum **100 first eligible unique solves per UTC day** globally across all procedural modes (`canonical_signature` deduplicated). Solves beyond 100 remain playable and record *first completion* without retroactive Insight grants (`AC-026`); *Knowledge XP* continues when eligible.
- **Premium Expansion Resolution (`INC-011`):** *The Lost Experiments* (`625` puzzles) maintains isolated progression and **grants `0` regular Insight and `0` core Knowledge XP per puzzle**, preventing any *pay-to-progress* distortion.
