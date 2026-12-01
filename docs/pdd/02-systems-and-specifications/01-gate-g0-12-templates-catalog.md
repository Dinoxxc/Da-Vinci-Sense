# DVS-003 · PDD — Gate G0 Twelve-Template Catalog

| Attribute | Formal Specification |
| :--- | :--- |
| **Section** | `02-templates-and-calibration` |
| **Document Version** | `v1.0.0` |
| **References** | `PRD §04, §21`, `GDD Ch. 08, 36`, `Gate G0` |

---

## 1. Staged Template Expansion

While **Gate G4** targets `240` templates across `15` categories, **Gate G0 (Internal Concept Prototype)** establishes `12` foundational templates covering all five *visual primitives*, all three `1–2 tap` mechanics, and all eight *Geometria Mentis* dimensions.

## 2. Gate G0 Template Specification

| Template ID | Category | Primitives | Mechanic | Tier Band | Primary Dimension | Rule & Unique-Solution Constraint |
| :--- | :--- | :--- | :--- | :---: | :--- | :--- |
| `TPL-GEO-001` | Visual Anomaly | `geometry` | `single_tap` | `T1–T4` | `perception` | Identify one polygon with differing side count, rotation, or symmetry in a `2×2`–`3×3` grid. Solver enforces exactly 1 outlier. |
| `TPL-GEO-002` | Spatial Rotation | `geometry` | `single_tap` | `T2–T6` | `spatial` | Select the true `90°/180°/270°` rotation (not mirrored). Solver guarantees only 1 non-reflected congruent candidate. |
| `TPL-NUM-001` | Sequence Logic | `number` | `single_tap` | `T1–T5` | `numerical` | Complete an arithmetic/step-difference sequence from 4 options. Solver ensures no distractor satisfies the minimal-degree rule. |
| `TPL-NUM-002` | Proportional Pair | `number`, `geometry` | `sequential_pair` | `T3–T7` | `numerical` | Select 2 numeric nodes whose sum, difference, or ratio matches the target polygon attribute. Unique unordered pair verified. |
| `TPL-LET-001` | Alphabet Shift | `letter` | `single_tap` | `T2–T5` | `logic` | Identify the next letter or single outlier violating a fixed alphabetical step (`+k`). |
| `TPL-LET-002` | Mirror & Orientation | `letter`, `typography` | `single_tap` | `T2–T5` | `perception` | Identify the asymmetric letter or altered typographic weight/orientation among uniform peers. |
| `TPL-COL-001` | Pattern & Invariant | `color`, `geometry` | `single_tap` | `T1–T4` | `precision` | Each color pairs with a distinct line/shape pattern (color-blind safe). Select the cell violating the pairing invariant. |
| `TPL-TYP-001` | UI-Aware Instruction | `typography`, `letter` | `double_tap` | `T3–T6` | `creativity` | Prompt explicitly cues a double-tap or typographic contrast rule on a specific element. |
| `TPL-MEM-001` | Ordered Recall | `geometry`, `number` | `sequential_pair` | `T3–T6` | `memory` | Display 2–3 symbols briefly then conceal; select the requested pair in order. |
| `TPL-LOG-001` | Deduction Grid | `geometry`, `letter` | `single_tap` | `T4–T7` | `logic` | Three short elimination premises isolate exactly 1 of 4 symbols. Solver verifies unique truth-table row. |
| `TPL-INT-001` | Hidden Rule Matrix | `geometry`, `number` | `single_tap` | `T4–T8` | `intuition` | `3×3` matrix governed by row/column transformation; select the missing 9th cell. |
| `TPL-PRE-001` | Micro-Detail Count | `geometry`, `typography` | `double_tap` | `T3–T7` | `precision` | Count exact line intersections or vertices; select the matching numeric tablet and confirm via double-tap. |
