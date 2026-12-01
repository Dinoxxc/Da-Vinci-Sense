# DVS-005 · TDD — Scope, Authority, & Technical Glossary

| Attribute | Formal Specification |
| :--- | :--- |
| **Section** | `00-governance` |
| **Document Version** | `v1.0.0` |
| **References** | `DVS-001 · PRD §18–21`, `DVS-002 · GDD Ch. 35–36` |

---

## 1. Domain Authority
- **Owned by TDD:** Pure-Dart *Sense Engine* architecture, SplitMix64 PRNG, Drift/SQLite schemas & migrations, atomic transaction runners, Option A billing adapters, Auto Backup, and CI/CD pipelines.
- **Delegated:** Visual tokens (`GDS`), economic parameters (`GEDD`), and puzzle content schemas (`PDD`).

## 2. Technical Glossary
- **Idempotency Key:** Unique ledger key ensuring force-close, replay, or clock rollback never duplicates rewards.
- **Identity UI DTO:** Strict projection (`MindIdentityViewDto`) stripping all internal numeric metrics before reaching the Presentation Layer.
