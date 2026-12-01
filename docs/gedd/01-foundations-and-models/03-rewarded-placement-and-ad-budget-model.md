# DVS-004 · GEDD — Rewarded Placement Catalogue & Ad Budget Model

| Attribute | Formal Specification |
| :--- | :--- |
| **Section** | `01-foundations-and-models` |
| **Document Version** | `v1.0.0` |
| **References** | `PRD §14`, `GDD Ch. 34`, `F-26`, `AC-032`–`AC-034` |

---

## 1. Voluntary Rewarded Ad Placements (Max `12` Grants / UTC Day)

| Placement | Reward | Cap / Spacing Rule | Decline / No-Fill Fallback |
| :--- | :--- | :--- | :--- |
| **Earn Insight (Home/Store)** | `+30 Insight` | Max `5/UTC day` within `12` global cap; `30s` spacing | Free progression intact |
| **Reveal Basic Hint** | Basic Hint | 1 per puzzle hint index | Free retry / `20 Insight` / Free hint at 3 wrong |
| **Advanced Hint** | Advanced Hint | 1 per puzzle hint index | Free retry / `30 Insight` |
| **Skip Experiment** | Skip | 1 per puzzle | Emergency skip free at 5 wrong |
| **Double Insight** | `+ actual base reward` | Once per eligible result; excludes XP/Seals | Base reward already committed |
| **Theme Trial** | Timed *Atelier* Trial | Equivalent to `50 Insight` trial | Continue with free themes |

## 2. Budget Atomicity
- Each rewarded offer reserves an `action_id` atomically upon callback verification, ensuring `exactly-once` grants (`AC-032`).
