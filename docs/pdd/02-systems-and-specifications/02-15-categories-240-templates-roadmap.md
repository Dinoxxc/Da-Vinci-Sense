# DVS-003 · PDD — 15-Category Portfolio (`240` Templates) & 12 Infinitum Presets

| Attribute | Formal Specification |
| :--- | :--- |
| **Section** | `02-templates-and-calibration` |
| **Document Version** | `v1.0.0` |
| **References** | `PRD §04, §08`, `GDD Ch. 14, 29`, `Gate G4 Target` |

---

## 1. Full 15-Category Template Portfolio (`240` Templates at G4)

At **Gate G4 (First Public Launch)**, the portfolio scales to `240` templates (`15 categories × 16 templates`):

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
| 15 | `composite_enigma` | All `5` primitives | Multi-dimension | `G3/G4` | Cross-category multi-rule synthesis (`T8–T10`, Final Enigma) |

## 2. Mapping of 12 *Infinitum* Presets

| Group | Preset Name | Availability | Selection & Rule Contract |
| :--- | :--- | :---: | :--- |
| **Core Endless** | `Infinite Mixed` | `G0/G2 (P0)` | All released categories; adaptive tier per 10-outcome batch |
| **Atmosphere** | `Zen Mode` | `G3 (P1)` | `T1–T6` untimed, zero pressure; forced ads prohibited |
| **Challenge** | `Brain Madness` | `G3 (P1)` | Active timer; pause conceals canvas (`AC-029`); fixed tier per run |
| **Challenge** | `Hardcore` | `G4 (P2)` | Single error terminates run without permanent asset loss (`AC-030`) |
| **8 Dimension Presets** | `Logic`, `Numerical`, `Spatial`, `Intuition`, `Creativity`, `Perception`, `Memory`, `Precision` | `G3 (P1)` | Filters templates with `primary_dimension` or weight `>= 0.50` on target dimension |
