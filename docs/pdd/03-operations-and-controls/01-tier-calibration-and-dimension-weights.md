# DVS-003 · PDD — Tier Calibration (`T1`–`T10`) & Dimension Weights

| Attribute | Formal Specification |
| :--- | :--- |
| **Section** | `02-templates-and-calibration` |
| **Document Version** | `v1.0.0` |
| **References** | `PRD §04, §06`, `GDD Ch. 12, 14, 23`, `INC-004`, `F-11`–`F-15` |

---

## 1. Codex Content Composition (`50:30:20`)

Every Codex comprises exactly **50 Story Experiments** partitioned strictly as integers:
- **25 Puzzles (`50%`) — `primary`:** Anchored to the Codex's core dimension/theme.
- **15 Puzzles (`30%`) — `related`:** Blends the Codex theme with an adjacent cognitive dimension.
- **10 Puzzles (`20%`) — `unexpected`:** Introduces perspective shifts or twists (Experiment 50 serves as the Codex thematic capstone).

## 2. Ten-Tier Difficulty Calibration (Neutral Official Labels)

Aligned with `GDD Ch. 12` and `PRD §04` (`INC-004` resolved):

| Tier | Official Label | Rule Complexity | Target Active Duration *(Provisional)* | Target First-Attempt *(Provisional)* |
| :--- | :--- | :--- | :---: | :---: |
| `T1` | Introductory | Single direct attribute | 5–10s | 85–95% |
| `T2` | Very Easy | Single straightforward rule | 8–15s | 75–90% |
| `T3` | Easy | Single pattern with distractors | 10–25s | 65–80% |
| `T4` | Moderate | Dual relations | 15–35s | 55–75% |
| `T5` | Challenging | Dual inferences | 20–45s | 45–65% |
| `T6` | Complex | Three coupled rules | 25–60s | 35–55% |
| `T7` | Advanced | Fair hidden clue | 35–90s | 25–45% |
| `T8` | Very Advanced | Cross-domain synthesis | 45–120s | 20–35% |
| `T9` | Extreme | Multi-rule with distractors | 60–180s | 10–25% |
| `T10` | Maximum Challenge | Verified composite enigma | 90–300s+ | 5–20% |

## 3. *Geometria Mentis* Weighting Contract

- Each puzzle declares exactly **one `primary_dimension`** for coverage gating (`>= 5` outcomes/dimension, `>= 40` total).
- The sum of `dimension_weights` shall equal `1.0`.
- Reference time `t_ref_ms` (`F-11`) is calibrated per `(tier, mechanic)` stratum; when fairness comparability is absent, term `E` is omitted and active weights are renormalized.
