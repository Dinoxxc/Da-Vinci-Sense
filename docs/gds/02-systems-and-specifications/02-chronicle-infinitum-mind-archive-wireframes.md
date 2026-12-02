# DVS-006 · GDS — Chronicle, Infinitum, My Mind, & Overlay Wireframes

| Attribute | Formal Specification |
| :--- | :--- |
| **Section** | `02-wireframes-and-navigation` |
| **Document Version** | `v1.2.0` |
| **References** | `PRD §10–11`, `GDD Ch. 11, 14–16, 19, 24, 26–29`, `docs/wireframes/lofi_ui_wireframe.html` |

---

## 1. Hub 2 — Chronicle (Continuous Bottom-to-Top 21-Codex Path & Codex Folio)

- **Continuous Ascension Map (Zero Act Tabs):** All `21` Codices are arranged sequentially from bottom (`1. Curiositas`) to top (`21. Infinitum`) along an asymmetric winding cartographic Bezier path (`ShaderMask` top/bottom edge fade, zero visible scrollbar). Each node displays its bespoke Knowledge Seal SVG (`62 × 62 dp` medallion, `36 × 36 dp` seal) with a radial progress ring (`x / 50`), separated by *Act I–III* milestone dividers.
- **Codex Folio Detail (Tap Codex):** Displays the enlarged Codex Seal (`98 × 98 dp`) surrounded by **`50` Astrolabe degree ticks** (`208 × 208 dp` ring highlighting solved, current frontier, and remaining studies), poetic Codex lore, a circular `Observe` / `Begin` seal CTA (`Study XXVI of L`), and a `Revisit Archive` link opening a 16th-century **Table of Studies** grouped by decades (`Folio I · I–X`, etc., zero calendar grids).

## 2. Hub 3 — Infinitum (Rotatable Astrolabe Dial) & Hub 4 — My Mind (Portrait Sanctuary)
- **Hub 3 (*Infinitum*):** Features a tactile, rotatable **Astrolabe Mode Dial** (supports clockwise/counter-clockwise pointer rotation with magnetic `90°` snap detents plus `1-tap` mode labels) with `4` bespoke mode seals (`mode_zen.svg`, `mode_endless.svg`, `mode_madness.svg`, `mode_trials.svg`) switching between **`Zen`** (`Novice · Scholar · Master`), **`Endless`** (adaptive ascent), **`Madness`** (`3-Mistake / Best Streak`), and **`Trials`** (`9` Primitive Mastery Trials overlay), anchored above the `Final Enigma` (`Gate I–III`).
- **Hub 4 (*My Mind*):** Serene Portrait Sanctuary displaying the active qualitative seal (`D01`–`D24`, zero raw scores), with three marginalia doors opening edge-faded overlays for **Archive** (`21` Knowledge Seals, *Lost Manuscript*, `3x2` *Collector's Folio* covers), **Keepsake `4:5` Share Card**, and **The Atelier** (`9` paper & ink themes).

## 3. Recovery Bottom Sheet & Settings Overlay
- **Recovery Sheet (`AC-008`–`AC-012`):** Surfaces *Free Hint* (after 3 wrong), *Basic/Advanced Hint* (`-20`/`-30` Insight or Ad), *Emergency Skip* (free after 5 wrong, 0 credit), *Guided Recovery* (free assisted solve), and *Reveal Answer* (`-75`, 0 credit).
- **Settings:** *Language* (`English` default / `Bahasa Indonesia`), *Theme* (`Renaissance` / `Nocturne` / `Monochrome` + owned *Atelier*), separate *Music (BGM)* and *Sound Effects (SFX)* toggles, *Haptic* toggle, *Double-Tap Window*, *Auto Backup / Export Save*, *Restore Purchases*, and *UMP Privacy Consent*.
