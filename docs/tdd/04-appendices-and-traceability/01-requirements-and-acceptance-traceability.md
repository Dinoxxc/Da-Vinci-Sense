# DVS-005 · TDD — Requirements & Acceptance Traceability Matrix

| Attribute | Formal Specification |
| :--- | :--- |
| **Section** | `04-appendices-and-traceability` |
| **Document Version** | `v1.0.0` |
| **References** | `PRD §12`, `GDD Ch. 36 & Appendix C` |

---

## 1. Engineering & QA Traceability

| Requirement ID | Technical Specification | Target File | Related Acceptance Criteria |
| :--- | :--- | :--- | :--- |
| `FR-001`, `FR-061` | Offline-first pure-Dart *Sense Engine*, FTUE persistence | `01-foundations-and-models/01–02` | `AC-001`, `AC-002` |
| `FR-025`, `FR-067` | Drift atomic transactions, idempotency keys, migrations | `02-systems-and-specifications/01–03` | `AC-007`, `AC-028`, `AC-035`, `AC-036` |
| `FR-050`, `FR-051` | Option A zero-backend billing, UMP, Auto Backup, CI/CD (`G-06`) | `03-operations-and-controls/01–02` | `AC-017`, `AC-032`–`AC-034`, `AC-039` |
