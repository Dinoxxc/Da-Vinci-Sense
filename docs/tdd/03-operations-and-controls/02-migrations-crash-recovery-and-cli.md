# DVS-005 · TDD — Database Migrations, Crash Recovery, & CLI Validator

| Attribute | Formal Specification |
| :--- | :--- |
| **Section** | `03-operations-and-controls` |
| **Document Version** | `v1.0.0` |
| **References** | `PRD §18, §20`, `GDD Ch. 35–36`, `AC-035`, `AC-036` |

---

## 1. Schema Migration & Integrity Protocol (`AC-036`)
- Drift `MigrationStrategy` shall execute non-destructive additive migrations (`addColumn`, `createTable`, `createIndex`) preserving all solved story IDs, seals, and wallet balances across app updates.
- Legacy assessment snapshots lacking compatible `scoring_version` trigger versioned recalculation or neutral provisional readiness—never fabricated scores.

## 2. Crash Recovery & Clock-Rollback Protection (`AC-028`, `AC-035`)
- Uncommitted active attempts recover cleanly via `active_campaign_session` without rerolling the active puzzle.
- Daily/Weekly UTC period claims key strictly on `(profile_id, claim_type, utc_period)` plus monotonic local active-time tracking for `ad_ledger`, preventing clock-rollback reward duplication.
