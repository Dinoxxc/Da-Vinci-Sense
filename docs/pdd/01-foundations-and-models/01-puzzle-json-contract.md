# DVS-003 · PDD — Canonical Puzzle JSON Contract

| Attribute | Formal Specification |
| :--- | :--- |
| **Section** | `01-schema-and-primitives` |
| **Document Version** | `v1.0.0` |
| **References** | `PRD §04`, `GDD Ch. 08, 14, 17`, `FR-005`, `AC-039` |

---

## 1. Purpose & Authority

This specification defines the mandatory JSON contract for all curated *Story Experiments* and *Procedural Infinitum* outputs. Every puzzle ingested by the *Sense Engine* shall pass schema validation prior to packaging.

## 2. Canonical JSON Structure

```json
{
  "schema_version": "1.0.0",
  "id": "DVS-000137",
  "pack_version": "1.0.0",
  "source": "story",
  "act": 1,
  "codex": 3,
  "index": 37,
  "template_id": "TPL-GEO-001",
  "category": "visual_anomaly",
  "mechanic": "single_tap",
  "tier": 3,
  "role": "related",
  "primary_dimension": "perception",
  "dimension_weights": {
    "perception": 0.60,
    "logic": 0.40
  },
  "t_ref_ms": 18000,
  "prompt_key": "puzzle.dvs_000137.prompt",
  "hint_keys": [
    "puzzle.dvs_000137.hint_1",
    "puzzle.dvs_000137.hint_2"
  ],
  "explanation_key": "puzzle.dvs_000137.explanation",
  "payload": {
    "layout": "grid_2x2",
    "items": [
      { "id": "opt_1", "shape": "triangle", "sides": 3, "rotation_deg": 0, "fill": "primary" },
      { "id": "opt_2", "shape": "triangle", "sides": 3, "rotation_deg": 90, "fill": "primary" },
      { "id": "opt_3", "shape": "square", "sides": 4, "rotation_deg": 0, "fill": "primary" },
      { "id": "opt_4", "shape": "triangle", "sides": 3, "rotation_deg": 180, "fill": "primary" }
    ]
  },
  "solution": {
    "type": "single_tap",
    "target_ids": ["opt_3"],
    "canonical_signature": "TPL-GEO-001|T3|grid2x2|anomaly:sides=4"
  }
}
```

## 3. Mandatory Field Validation Rules

| Field | Validation Contract |
| :--- | :--- |
| `id` | Permanent identifier (`DVS-XXXXXX` for story; `INF-SEED-...` for procedural). Never mutates across `pack_version`. |
| `mechanic` | Strictly restricted to `single_tap`, `double_tap`, or `sequential_pair`. |
| `tier` | Integer clamped `1..10` (`T1`–`T10`). |
| `role` | `primary`, `related`, or `unexpected` (enforcing `25:15:10` per Codex). |
| `primary_dimension` | One of: `logic`, `numerical`, `spatial`, `intuition`, `creativity`, `perception`, `memory`, `precision`. |
| `dimension_weights` | Sum of all weights shall equal `1.0` (`± 1e-6`). |
| `t_ref_ms` | Positive integer (*provisional* until G1/G2 playtest calibration). |
| `canonical_signature` | Deterministic signature governing procedural reward deduplication (`100/UTC day`) and anti-repetition. |
| `*_key` | Mandatory localization keys present in both `EN` (default) and `ID` ARB files (`AC-039`). |
