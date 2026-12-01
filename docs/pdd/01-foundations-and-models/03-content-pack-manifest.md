# DVS-003 · PDD — Content Pack Manifest Specification

| Attribute | Formal Specification |
| :--- | :--- |
| **Section** | `01-schema-and-primitives` |
| **Document Version** | `v1.0.0` |
| **References** | `PRD §18`, `GDD Ch. 15`, `TDD §02`, `AC-015` |

---

## 1. Purpose

The `content_manifest.json` file serves as the authoritative index of all bundled story packs, enabling strict separation between **Milestone Eligibility (`F-07`)** and **Pack Availability** during internal/closed beta stages, and guaranteeing zero `Coming Soon` boundaries at **Gate G4 Public Launch**.

## 2. Manifest Schema

```json
{
  "manifest_version": "1.0.0",
  "pack_version": "1.0.0",
  "released_acts": [1, 2, 3],
  "released_codices": [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21],
  "enigma_released": true,
  "packs": [
    {
      "pack_id": "act1_codex01",
      "act": 1,
      "codex": 1,
      "file": "assets/puzzles/act1/codex_01.json",
      "puzzle_count": 50,
      "role_counts": { "primary": 25, "related": 15, "unexpected": 10 },
      "sha256": "..."
    }
  ]
}
```

## 3. Integrity Rules
- Every released Codex pack shall contain exactly `50` unique `DVS-XXXXXX` IDs with `25:15:10` role distribution.
- Unreleased Codices during internal `G0–G3` builds are omitted from `released_codices` and rendered as *Coming Soon* without blocking milestone unlock persistence (`AC-015`).
- At **Gate G4 (First Public Launch)**, `released_acts = [1, 2, 3]`, `released_codices = [1..21]`, and `enigma_released = true`.
