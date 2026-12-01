# DVS-006 · GDS — Accessibility Invariants & Audio Architecture

| Attribute | Formal Specification |
| :--- | :--- |
| **Section** | `03-assets-and-accessibility` |
| **Document Version** | `v1.0.0` |
| **References** | `PRD §01, §10`, `GDD Ch. 19, 22, 28`, `AC-022`, `AC-040` |

---

## 1. Accessibility Invariants (`AC-040`)

1. **Color-Independent Meaning:** All color-based puzzles shall pair hue with shape, hatching, or label differentiators for 100% *Monochrome* playability.
2. **Semantics & Screen Readers (`AC-022`):** Canvas items expose descriptive `Semantics` labels while strictly excluding internal *Mind Assessment* numbers (`T_d`, `Q_d`, `V_d`, `X_d`).
3. **Comfort Controls (*Settings*):** Separate toggles for **Music (BGM)**, **Sound Effects (SFX)**, **Haptic Feedback**, **High-Contrast Monochrome**, and **Double-Tap Window** (`Normal` / `Relaxed`).

## 2. Modular Renaissance & Chamber Audio Architecture

- **SFX (`assets/audio/`, 14 WAVs):** Acoustic parchment/wood taps, harpsichord selection, lute chimes, muted string errors, page turns, and Dorian seal-unlock arpeggios.
- **BGM (`assets/audio/bgm/`, 8 Modular Phrases):** Harmonically compatible *D-Dorian* phrases blending *Renaissance Lute, Harp, Harpsichord* and *Steady Soft Chamber Strings* (zero tremolo beating waves), sequenced in non-repeating shuffle with natural breathing pauses for `15–30+` minute sessions at minimal APK footprint.
