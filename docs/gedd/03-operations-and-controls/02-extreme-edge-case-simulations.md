# DVS-004 · GEDD — Extreme Economic Edge-Case Simulations

| Attribute | Formal Specification |
| :--- | :--- |
| **Section** | `02-simulation-and-ads` |
| **Document Version** | `v1.0.0` |
| **References** | `PRD §13–14`, `GDD Ch. 11, 34–35`, `AC-026`, `AC-031`, `AC-033` |

---

## 1. Case A: Persistent `0 Insight` Player (*Zero-Deadlock Verification*)
- **Condition:** Player depletes initial `+100` Insight and plays offline or declines all rewarded ads.
- **System Behavior:** Paid hints (`-20`) remain safely disabled (`AC-031`, zero negative balance). Unlimited free retries continue (`AC-008`); **Free Hint** unlocks on 3rd wrong attempt (`AC-009`); **Emergency Skip** + free **Guided Recovery** unlock on 5th wrong attempt (`AC-010`, `AC-012`). Progression never deadlocks.

## 2. Case B: Enthusiast Breaching `100/UTC Day` Procedural Cap (`AC-026`)
- **Condition:** Player solves `120` unique procedural puzzles in a single UTC day.
- **System Behavior:** Solves `1–100` grant Insight (`+5`, plus `+3` if first-attempt); solves `101–120` remain unrestricted, persist *first completion* (zero retroactive grants next day), and continue eligible *Knowledge XP*.

## 3. Case C: Transition from *Ads-Only (`G2`)* to *Remove Forced Ads (`G3/G4`)*
- Upon verified `dvs_remove_ads` entitlement, all automatic fullscreen and P2 rewarded interstitials cease permanently, while optional voluntary rewarded placements remain accessible.
