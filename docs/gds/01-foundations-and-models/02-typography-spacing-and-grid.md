# DVS-006 · GDS — Typography, Spacing, & `360 × 800 dp` Layout Grid

| Attribute | Formal Specification |
| :--- | :--- |
| **Section** | `01-tokens-and-themes` |
| **Document Version** | `v1.0.0` |
| **References** | `PRD §01, §10`, `GDD Ch. 07–08`, `AC-040` |

---

## 1. Typography Scale (Editorial Pairing)

Combines **Editorial Serif** (Act/Codex titles, *The Lost Manuscript*, *Mind Identity*) with **Geometric Sans-Serif** featuring tabular figures (`tnum`) for puzzle prompts, controls, and counters. Open-source font licenses (SIL OFL) shall be verified prior to release.

| Token | Style & Size | Usage |
| :--- | :--- | :--- |
| `type.display` | Serif, `28 sp`, `line-height 1.2` | Act titles, *First Revelation*, *Final Enigma* |
| `type.headline` | Serif, `20 sp`, `line-height 1.25` | Codex names, Personality titles (*e.g. The Architect*) |
| `type.prompt` | Sans-Serif Medium, `18 sp`, `line-height 1.35` | Concise puzzle prompt (max 2 lines) |
| `type.body` | Sans-Serif Regular, `14 sp`, `line-height 1.45` | Solution explanations, *Discovery Journal* |
| `type.label` | Sans-Serif SemiBold, `12 sp`, `tnum` | Codex status badges, *Insight* balances, CTAs |
| `type.caption` | Sans-Serif Regular, `11 sp`, `tnum` | Experiment metadata (`#037`), footnotes |

## 2. Layout Grid & Touch Targets

- **Reference Frame:** `360 × 800 dp` portrait; outer horizontal margin `20 dp`; gutter `12 dp`.
- **Spacing Scale:** `4 / 8 / 12 / 16 / 24 / 32 dp`.
- **Corner Radius:** Editorial `4 dp` for cards/buttons; `8 dp` for sheets/dialogs.
- **Minimum Touch Target:** **`48 × 48 dp`** across all interactive puzzle objects and navigation controls.
