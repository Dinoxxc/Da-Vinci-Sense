# DVS-006 · GDS — Component States & Motion Timing Tokens

| Attribute | Formal Specification |
| :--- | :--- |
| **Section** | `01-tokens-and-themes` |
| **Document Version** | `v1.0.0` |
| **References** | `PRD §10`, `GDD Ch. 02, 09`, `AC-008`, `AC-040` |

---

## 1. Interactive Component State Matrix

| Component | Default | Pressed / Active | Selected (`Pair` / `Double`) | Error / Wrong | Disabled |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **Puzzle Tile** | `bg.surface` + `border.hairline` (`1 dp`) | Scale `0.97` + subtle elevation | `accent.primary` border (`2 dp`) + badge `1` | `state.wrong` border (`2 dp`) + `120 ms` micro-shake | `40%` opacity |
| **Primary CTA** | Solid `accent.primary`, `ink` inverse | Darken `10%` | — | — | `bg.surface` + `ink.secondary` (`40%`) |
| **Codex Row** | `bg.surface` + status badge | Subtle tint | — | — | Lock icon (`ui_lock.svg`), non-interactive |

## 2. Restrained Motion Tokens

Motion strictly reinforces clarity without delaying gameplay (`GDD Ch. 02`):

| Motion Token | Duration | Easing Curve | Trigger |
| :--- | :---: | :--- | :--- |
| `motion.tap` | `90 ms` | `Curves.easeOut` | Tile press & selection feedback |
| `motion.wrong_shake` | `180 ms` | `Curves.easeInOut` | Invalid answer micro-oscillation (`±4 dp`) |
| `motion.reveal_card` | `260 ms` | `Curves.easeOutCubic` | Solution explanation & recovery sheet |
| `motion.seal_ceremony` | `650 ms` | `Curves.easeInOutCubic` | Codex Seal / Act Seal / Mind Revelation |
