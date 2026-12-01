# DVS-006 · GDS — Responsive Scaling & Localization Layout Rules

| Attribute | Formal Specification |
| :--- | :--- |
| **Section** | `03-operations-and-controls` |
| **Document Version** | `v1.0.0` |
| **References** | `PRD §10`, `GDD Ch. 07–08`, `AC-039`, `AC-040` |

---

## 1. Portrait Scaling & Safe Area Rules
- Base reference frame: `360 × 800 dp` portrait; scales cleanly across compact (`320 dp`) and tall/tablet (`>= 411 dp`) viewports while centering the puzzle canvas within safe-area insets.
- All interactive puzzle hit-boxes maintain `>= 48 × 48 dp` regardless of screen density.

## 2. Bilingual Layout Parity (`EN` Default / `ID`)
- Prompts allow up to 2 lines (`type.prompt`, `18 sp`) with dynamic vertical breathing room so Indonesian translations (`~10–15%` longer than English) never clip or overlap the canvas (`AC-039`).
- Font scaling up to `1.3x` system accessibility scale is supported across all navigation and explanation cards (`AC-040`).
