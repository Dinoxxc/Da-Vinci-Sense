# DVS-006 · GDS — Hub 1 (Home) & Experiment Player Wireframes

| Attribute | Formal Specification |
| :--- | :--- |
| **Section** | `02-wireframes-and-navigation` |
| **Document Version** | `v1.2.0` |
| **References** | `PRD §10–11`, `GDD Ch. 06–11, 16`, `docs/wireframes/lofi_ui_wireframe.html` |

---

## 1. Hub 1 — Atelier / Quick Play (`360 × 800 dp`, Zero Bottom Navbar)

The primary landing hub adopts an **asymmetric Vitruvian Atelier** composition on aged rag paper (`#EFE4CA` to `#C6AD7E`) with iron-gall sepia ink (`#382615`), faint mirror-script marginalia, floating warm dust motes, and a translucent Florentine Renaissance city woodcut engraving (`opacity ~0.085`).

```
┌────────────────────────────────────────┐
│ Atelier · f. 120          120 Insight  │  <- Quiet ink marginalia header
│                                 ╭────╮ │
│   [Mirror-script whisper]      │Astro│ │  <- Monumental Astrolabe bleeding
│                                 │labe │ │     from upper-right
│   Today's Study                 ╰────╯ │
│   Mixed Discovery                      │
│   Nine visual laws, untimed.           │
│                                        │
│   ( Begin )   Tap to enter the study   │  <- Circular ink seal CTA
│                                        │
│                                        │
│  I. Chronicle (Act I·II)  Daily Sun -> │  <- Hub-and-Spoke doors
│  ──────────────────────────            │     (Zero bottom navbar)
│  II. Infinitum (Zen/Trials)  III. Mind │
└────────────────────────────────────────┘
```

## 2. Shared Experiment Player

```
┌────────────────────────────────────────┐
│ [Back]    Act I · Codex III (#37) [+?] │  <- Top Bar (Recovery / Hint Trigger)
├────────────────────────────────────────┤
│                                        │
│   "Find the figure that breaks         │  <- Prompt (1-2 lines, EN Default)
│    the rotation rule."                 │
│                                        │
│  ┌──────────────────────────────────┐  │
│  │                                  │  │
│  │      [Opt 1]        [Opt 2]      │  │  <- CustomPainter Interactive Canvas
│  │                                  │  │     (Hit-test >= 48x48 dp)
│  │      [Opt 3]        [Opt 4]      │  │
│  │                                  │  │
│  └──────────────────────────────────┘  │
│                                        │
│  [Hint (-20)]   [Free Retry / Skip]    │  <- Non-blocking Recovery Bar
└────────────────────────────────────────┘
```
