# DVS-003 · PDD — Gate G0 Twelve-Template Catalog

| Attribute | Formal Specification |
| :--- | :--- |
| **Section** | `02-templates-and-calibration` |
| **Document Version** | `v1.3.0` |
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

---

## 3. Live Production `v1.3.0` Thirty-Three-Template Portfolio (`lib/engine/puzzle/procedural_generator.dart`)

As of `v1.3.0`, the Pure Dart `ProceduralPuzzleGenerator` ships **`33` unique-solution-verified templates** spanning all `9` visual primitives, mapped cleanly to the `9` *Mastery Trials* in `SessionPuzzleLoader`:

| Visual Primitive | Live Template IDs (`33` Total) | Mechanics Covered |
| :--- | :--- | :--- |
| **Numbers (`5`)** | `tpl_num_poly_seq`, `tpl_num_alt_interleave`, `tpl_num_fib_shift`, `tpl_num_matrix_3x3`, `tpl_num_pair_sum` | `single_tap`, `sequential_pair` |
| **Geometry (`4`)** | `tpl_geo_multi_attr`, `tpl_geo_side_prog`, `tpl_geo_dual_step`, `tpl_geo_pair_mirror` | `single_tap`, `sequential_pair` |
| **Letters (`3`)** | `tpl_let_poly_cipher`, `tpl_let_mirror_pair`, `tpl_let_skip_grow` | `single_tap` |
| **Color & Pattern (`4`)** | `tpl_col_pattern_rule`, `tpl_col_matrix_mirror`, `tpl_col_matrix_diag`, `tpl_col_pair_match` | `single_tap`, `sequential_pair` |
| **Typography (`4`)** | `tpl_typ_glyph_law`, `tpl_typ_mirror_y_odd`, `tpl_typ_baseline_odd`, `tpl_typ_double_tap_odd` | `single_tap`, `double_tap` |
| **Symbols (`4`)** | `tpl_sym_astro_cycle`, `tpl_sym_alt_rays`, `tpl_sym_desc_rays`, `tpl_sym_pair_twin` | `single_tap`, `sequential_pair` |
| **Graphs / Gears (`3`)** | `tpl_grp_gear_chain`, `tpl_grp_reverse_chain`, `tpl_grp_mid_target` | `single_tap` |
| **Scales (`3`)** | `tpl_scl_balance_ratio`, `tpl_scl_double_pan`, `tpl_scl_pair_sum` | `single_tap` |
| **Rhythm (`3`)** | `tpl_rhy_cadence_pair`, `tpl_rhy_mirror_beat`, `tpl_rhy_double_accent` | `single_tap` |
