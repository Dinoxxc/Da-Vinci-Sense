# DVS-005 · TDD — Document Control

| Document Parameter | Formal Specification |
| :--- | :--- |
| **Document ID** | `DVS-005 · TDD` |
| **Document Title** | Technical Design Document (Sense Engine, Drift/SQLite, Billing, & QA/CI-CD) |
| **Active Version** | `v1.3.0` |
| **Status** | `[Locked v1.3.0]` |
| **Parent Authority** | `DVS-001 · PRD` (`§15, §18–22`), `DVS-002 · GDD` (`Ch. 10, 17, 23, 35–36`) |
| **Language** | Formal Business & Enterprise Engineering English |

---

## 1. Governance & Scope of Authority

`DVS-005 · TDD` serves as the authoritative engineering blueprint for:
1. Four-layer Flutter/Dart offline-first architecture and pure-Dart *Sense Engine* isolation.
2. Versioned deterministic PRNG (*SplitMix64*) and *Identity UI DTO* boundary enforcement.
3. Complete Drift/SQLite table schemas, column types, indices, and atomic single-commit transactions.
4. Staged billing verification (**Option A 100% Zero-Backend at G4**), privacy/UMP consent, Android Auto Backup, and CI/CD gates (`AC-001`–`AC-040`, `G-06`).

## 2. Revision History

| Version | Date | Status | Summary |
| :--- | :--- | :--- | :--- |
| `v1.0.0` | `2026-12-01` | `[Locked]` | Established formal TDD baseline: 4-layer architecture, PRNG & DTO contracts, full Drift column-level schema, critical sequence flows, Opsi A billing & Auto Backup, and CI/CD pipeline. |
| `v1.3.0` | `2026-12-11` | `[Locked]` | Added native Android `com.davincisense/keepsake` channel (PNG Gallery Save, Share Sheet, 13-page A4 Grand Dossier PDF), `Isolate.run` story pack parsing, `StoreCatalog` global SKU layer, Adaptive Icon, R8 ProGuard (`proguard-rules.pro`), `key.properties` release signing hook, and 5-pass QA hardening (`docs/versions/v1.3.0.md`). |
