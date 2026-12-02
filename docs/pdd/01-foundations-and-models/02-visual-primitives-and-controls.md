# DVS-003 · PDD — Nine Visual Primitives & Interaction Contracts

| Attribute | Formal Specification |
| :--- | :--- |
| **Section** | `01-schema-and-primitives` |
| **Document Version** | `v1.1.0` |
| **References** | `PRD §01, §03`, `GDD Ch. 07–08`, `AC-040` |

---

## 1. Nine Visual Primitives (Zero 3D / Zero Sprites)

All puzzle canvases render deterministically via Flutter `CustomPainter`, `Path`, and `TextPainter` using nine primitives:

1. **Geometry (`geometry`):** Points, lines, angles, regular/irregular polygons (`sides: 3..8`), circles, arcs, rotations (`deg`), scaling, and reflections. Interactive bounding boxes shall enforce a minimum `48 × 48 dp` hit-test target within the `360 × 800 dp` frame.
2. **Letters (`letters`):** Latin characters `A–Z`, alphabetical shifts, orientation/symmetry, and short locale-equivalent letter patterns.
3. **Numbers (`numbers`):** Integers, arithmetic/geometric progressions, second-order differences, positional values, and basic operators (`+`, `-`, `×`, `÷`).
4. **Color (`color`):** Semantic theme tokens (`primary`, `accent`, `muted`, `highlight`), never raw hex values inside puzzle JSON. **Accessibility Invariant:** Color shall never be the sole differentiator of a valid answer; it must pair with shape, hatching, or label differentiators for *Monochrome* playability.
5. **Typography (`typography`):** Relative scale, weight, alignment, and explicit *UI-aware clues* without hidden undocumented gestures.
6. **Symbols (`symbols`):** Non-occult Renaissance emblems, directional arrows, and astronomical/botanical glyphs rendered as pure vector paths (`0%` eye/occult motifs).
7. **Graphs (`graphs`):** Nodes, connecting edges, mechanical gear ratios, and state networks with explicit `>= 48 × 48 dp` interactive hit targets.
8. **Scales (`scales`):** Balance beams, proportional bars, and visual fraction gauges representing mathematical equivalence.
9. **Rhythm (`rhythm`):** Positional or beat-order memory sequences resolved strictly via `1–2 tap` controls without mandatory reflex timers.

## 2. Casual `1–2 Tap` Interaction Contract

| Mechanic Type | Input Behavior | Resolution Trigger |
| :--- | :--- | :--- |
| `single_tap` | One tap on a single target object | Evaluated immediately on tap release |
| `double_tap` | Two taps on the **same target** within the configurable window (`Settings`) | First tap applies subtle highlight; second tap on same target triggers validation |
| `sequential_pair` | Two sequential taps across two objects (`A` then `B`, ordered or unordered per `ordered: bool`) | Tap 1 marks selection `#1`; re-tapping same object deselects; tapping object `#2` triggers validation |

## 3. Copywriting Tone & Localization Standard

- **Voice:** **Modern, poetic, mysterious, and Renaissance-inspired**, while remaining immediately clear.
- **Clarity Over Ornament:** Puzzle prompts shall not exceed **two lines** on `360 × 800 dp` and shall never obscure the logical rule or tap target.
- **Default Language & Parity (`AC-039`):** **English (`EN`)** is the default product language; **Indonesian (`ID`)** localization shall preserve identical logical meaning and solution validity.
