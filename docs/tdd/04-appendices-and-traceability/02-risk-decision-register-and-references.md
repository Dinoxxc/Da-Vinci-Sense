# DVS-005 · TDD — Risk Register, Decisions, & References

| Attribute | Formal Specification |
| :--- | :--- |
| **Section** | `04-appendices-and-traceability` |
| **Document Version** | `v1.0.0` |
| **References** | `PRD §22`, `GDD Appendix A & D` |

---

## 1. Technical Risk Register

| Risk | Impact | Mitigation Protocol |
| :--- | :---: | :--- |
| Local SQLite tampering / clock rollback | Medium | Zero global leaderboards or cash value; idempotency keys + monotonic active timer (`AC-028`). |
| Device loss / uninstall erases local save | Medium | Enable **Android Auto Backup** (`< 25 MB` SQLite) + local export/import + Settings disclosure. |
| Billing entitlement mismatch | Medium | Strict Option A (non-consumables only at G4) with `completePurchase` & `restorePurchases`. |

## 2. Locked Decisions & Authoritative References
- Pure-Dart `lib/engine/` isolation enforced via CI tests.
- SplitMix64 deterministic PRNG + `Identity UI DTO` zero-score boundary locked.
