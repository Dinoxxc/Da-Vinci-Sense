# DVS-003 · PDD — 27-Category Portfolio (`432` Templates) & 12 Infinitum Presets

| Attribute | Formal Specification |
| :--- | :--- |
| **Section** | `02-templates-and-calibration` |
| **Document Version** | `v1.1.0` |
| **References** | `PRD §04, §08`, `GDD Ch. 14, 29`, `Gate G4 Target` |

---

## 1. Full 27-Category Template Portfolio (`432` Templates at G4)

At **Gate G4 (First Public Launch)**, the portfolio scales symmetrically across the `9` visual primitives (`9 × 3 = 27` categories, `27 × 16 = 432` templates, while preserving the `1,050` Story Experiments scope):

| # | Category | Primary Primitives | Dominant Dimension | Initial Gate | Core Mechanism |
| :-: | :--- | :--- | :--- | :---: | :--- |
| 1 | `visual_anomaly` | `geometry` | `perception` | `G0` | Identify the lone structural outlier in a symmetric grid |
| 2 | `spatial_rotation` | `geometry` | `spatial` | `G0` | Distinguish true rotation from reflection |
| 3 | `sequence_logic` | `number` | `numerical` | `G0` | Complete or correct multi-order numeric sequences |
| 4 | `proportional_pair` | `number`, `geometry` | `numerical` | `G0` | Select two nodes satisfying a fixed sum or ratio |
| 5 | `alphabet_shift` | `letter` | `logic` | `G0` | Fixed/alternating alphabetical index shifts |
| 6 | `mirror_orientation` | `letter`, `typography` | `perception` | `G0` | Axial letter symmetry and typographic orientation |
| 7 | `color_pattern_invariant` | `color`, `geometry` | `precision` | `G0` | Color-shape/hatch pairing (*Monochrome*-safe) |
| 8 | `ui_aware_instruction` | `typography`, `letter` | `creativity` | `G0` | Clues referencing wording, position, or tap rhythm |
| 9 | `ordered_recall` | `geometry`, `number` | `memory` | `G0` | Short-term positional/symbol recall |
| 10 | `deduction_grid` | `geometry`, `letter` | `logic` | `G0` | 2–3 premise logical elimination |
| 11 | `hidden_rule_matrix` | `geometry`, `number` | `intuition` | `G0` | `3×3` row/column transformation matrix |
| 12 | `micro_detail_count` | `geometry`, `typography` | `precision` | `G0` | Exact vertex, intersection, or layer counting |
| 13 | `paradox_and_inversion` | `typography`, `logic` | `creativity` | `G1/G2` | Controlled self-reference or rule negation |
| 14 | `cipher_and_symbol` | `letter`, `number` | `logic` | `G1/G2` | Geometric symbol-to-value substitution |
| 15 | `composite_enigma` | All `9` primitives | Multi-dimension | `G3/G4` | Cross-category multi-rule synthesis (`T8–T10`, Final Enigma) |
| 16 | `celestial_symbol_cycle` | `symbols` | `intuition` | `G0` | Non-occult astronomical/botanical emblem progressions |
| 17 | `emblem_substitution` | `symbols`, `numbers` | `logic` | `G1/G2` | Multi-emblem algebraic and positional decoding |
| 18 | `gear_train_kinematics` | `graphs` | `logic` | `G0` | Meshed gear rotation directions and tooth-ratio propagation |
| 19 | `network_node_deduction` | `graphs`, `letters` | `spatial` | `G1/G2` | Directed node-edge traversal and constraint satisfaction |
| 20 | `equilibrium_scale` | `scales`, `numbers` | `numerical` | `G0` | Two-pan balance equations and proportional counterweights |
| 21 | `ratio_gauge_partition` | `scales`, `geometry` | `precision` | `G1/G2` | Visual fraction bars, golden-ratio segments, and torque balance |
| 22 | `cadence_order_recall` | `rhythm` | `memory` | `G0` | Positional chime/beat order recall via `sequential_pair` |
| 23 | `poly_rhythm_interval` | `rhythm`, `numbers` | `intuition` | `G1/G2` | Alternating beat-interval patterns resolved in `1–2 tap` |
| 24 | `mechanical_symphony` | `graphs`, `scales`, `rhythm` | Multi-dimension | `G3/G4` | Coupled mechanical-balance-cadence synthesis |
| 25 | `harmonic_ratio_chord` | `scales`, `rhythm` | `numerical` | `G1/G2` | Golden-ratio interval proportions and rhythmic subdivisions |
| 26 | `chromatic_symbol_map` | `symbols`, `color` | `perception` | `G1/G2` | Multi-emblem pigment-and-hatch invariant matching |
| 27 | `kinetic_labyrinth` | `graphs`, `geometry` | `spatial` | `G3/G4` | Directed gear-node pathfinding with rotational constraints |

## 2. Mapping of 12 *Infinitum* Presets

| Group | Preset Name | Availability | Selection & Rule Contract |
| :--- | :--- | :---: | :--- |
| **Core Endless** | `Infinite Mixed` | `G0/G2 (P0)` | All released categories; adaptive tier per 10-outcome batch |
| **Atmosphere** | `Zen Mode` | `G3 (P1)` | `T1–T6` untimed, zero pressure; forced ads prohibited |
| **Challenge** | `Brain Madness` | `G3 (P1)` | Active timer; pause conceals canvas (`AC-029`); fixed tier per run |
| **Challenge** | `Hardcore` | `G4 (P2)` | Single error terminates run without permanent asset loss (`AC-030`) |
| **8 Dimension Presets** | `Logic`, `Numerical`, `Spatial`, `Intuition`, `Creativity`, `Perception`, `Memory`, `Precision` | `G3 (P1)` | Filters templates with `primary_dimension` or weight `>= 0.50` on target dimension |
