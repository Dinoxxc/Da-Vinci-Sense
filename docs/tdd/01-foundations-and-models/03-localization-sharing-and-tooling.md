# DVS-005 · TDD — Localization, Share Card, & Puzzle Studio Tooling

| Attribute | Formal Specification |
| :--- | :--- |
| **Section** | `01-foundations-and-models` |
| **Document Version** | `v1.0.0` |
| **References** | `PRD §18`, `GDD Ch. 32`, `AC-022`, `AC-039` |

---

## 1. Localization Infrastructure (`flutter_gen_l10n` / ARB)
- Default product locale is **`en`** (`app_en.arb`), paired with **`id`** (`app_id.arb`).
- All puzzle prompts, hints, and explanations resolve via ARB keys (`prompt_key`, `hint_keys`, `explanation_key`) with automated CI checks verifying zero missing keys (`AC-039`).

## 2. Offline Share Card Export (`RenderRepaintBoundary`)
- Exports 4:5 PNG cards via `share_plus` completely offline.
- Renders strictly from `MindIdentityViewDto` or `SealViewDto`—guaranteeing zero spoilers and zero raw scores (`AC-022`).

## 3. Internal Authoring Tooling (`tools/`)
- **P0 (`G0–G2`):** Dart CLI validator (`dart run tools/validate_packs.dart`) enforcing JSON schema, unique `DVS-XXXXXX` IDs, `50:30:20` ratios, and `G-06` (`>=10,000 seeds/template`).
- **P1 (`G3+`):** React + TypeScript + Vite + SVG + Zod *Puzzle Studio* with IndexedDB local drafts.
