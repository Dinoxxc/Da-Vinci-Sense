# DVS-003 · PDD — Document Control

| Document Parameter | Formal Specification |
| :--- | :--- |
| **Document ID** | `DVS-003 · PDD` |
| **Document Title** | Puzzle Design Document (Puzzle Bank, Templates, Solver, & Calibration) |
| **Active Version** | `v1.3.0` |
| **Status** | `[Locked v1.3.0]` *(33 live verified templates; duration calibration targets remain `provisional` pending G1/G2 playtesting)* |
| **Parent Authority** | `DVS-001 · PRD` (`§04, §20–21`), `DVS-002 · GDD` (`Ch. 07–09, 12, 14, 17, 23, 29, 36`) |
| **Language** | Formal Business & Enterprise Engineering English |

---

## 1. Governance & Scope of Authority

`DVS-003 · PDD` serves as the Single Source of Truth for:
1. Canonical JSON puzzle schema (*Story* and *Procedural*) and *Content Pack Manifest* contract.
2. Technical specifications for the nine *visual primitives* and `1–2 tap` interaction contracts.
3. Staged template portfolio (`G0: 12` → `G1/G2: >=30` → `G4: 240` across `15` categories).
4. Ten-tier difficulty calibration (`T1`–`T10`), reference times `t_ref`, and *Geometria Mentis* dimension weights.
5. *Unique-solution solver* contract and `G-06` stress-test validation (`>= 10,000 seeds/template` & `1,000/tier`).

## 2. Revision History

| Version | Date | Status | Summary |
| :--- | :--- | :--- | :--- |
| `v1.0.0` | `2026-12-01` | `[Locked]` | Established formal PDD baseline: JSON & manifest contracts, 5 primitives, 12 Gate G0 templates, 30 G0 puzzle blueprints, 15-category G4 roadmap, `T1`–`T10` calibration, and `G-06` solver QA. |
| `v1.1.0` | `2026-12-02` | `[Locked]` | Expanded foundational visual primitives from `5` to `9` (`+ symbols, graphs, scales, rhythm`). |
| `v1.3.0` | `2026-12-11` | `[Locked]` | Expanded live procedural generator to `33` unique-solution-verified templates across all `9` primitives (including `3x3 Matrix`, `Sequential Pair`, and `Double-Tap` variants), unified canonical glyph/tile sizing, and mapped all `9` Mastery Trials to their exact primitive pools (`docs/versions/v1.3.0.md`). |
