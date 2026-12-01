# DVS-006 · GDS — Hub 1 (Home) & Experiment Player Wireframes

| Attribute | Formal Specification |
| :--- | :--- |
| **Section** | `02-wireframes-and-navigation` |
| **Document Version** | `v1.0.0` |
| **References** | `PRD §10–11`, `GDD Ch. 06–11, 16` |

---

## 1. Hub 1 — Home / Quick Play (`360 × 800 dp`)

```
┌────────────────────────────────────────┐
│ [Settings]   DA VINCI SENSE   [+125]   │  <- Top Bar (Insight Balance -> Store/Earn)
├────────────────────────────────────────┤
│                                        │
│   "Observe. Think. Discover."          │
│                                        │
│  ┌──────────────────────────────────┐  │
│  │  QUICK PLAY · MIXED DISCOVERY    │  │  <- Primary CTA (Auto-select F-01)
│  │  Continue Act I · Codex Frontier │  │
│  │         [ Start Experiment ]     │  │
│  └──────────────────────────────────┘  │
│                                        │
│  ┌────────────────┐ ┌───────────────┐  │
│  │ Daily Mystery  │ │ Mind Status   │  │  <- Contextual Cards
│  │ [Play Today]   │ │ Awakening...  │  │
│  └────────────────┘ └───────────────┘  │
│                                        │
├────────────────────────────────────────┤
│ [Home]  [Chronicle]  [Infinitum] [Mind]│  <- Bottom Nav (4 Hubs)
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
