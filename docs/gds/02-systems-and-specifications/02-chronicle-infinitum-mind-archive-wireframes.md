# DVS-006 · GDS — Chronicle, Infinitum, My Mind, & Overlay Wireframes

| Attribute | Formal Specification |
| :--- | :--- |
| **Section** | `02-wireframes-and-navigation` |
| **Document Version** | `v1.0.0` |
| **References** | `PRD §10–11`, `GDD Ch. 11, 14–16, 19, 24, 26–29` |

---

## 1. Hub 2 — Chronicle (3 Acts & 7 Codices per Act)

```
┌────────────────────────────────────────┐
│ [Back]      CHRONICLE         [+125]   │
├────────────────────────────────────────┤
│ [Act I: Active] [Act II: Lock] [III]   │
├────────────────────────────────────────┤
│  Act Progress: 32 / 350 solved         │
│  ┌──────────────────────────────────┐  │
│  │ I · Curiositas        [In Prog]  │  │  <- 27/50 · [Resume #28]
│  ├──────────────────────────────────┤  │
│  │ II · Observatio       [Eligible] │  │  <- 0/50  · [Enter Codex]
│  ├──────────────────────────────────┤  │
│  │ III · Forma           [Eligible] │  │  <- 5/50  · [Resume #6]
│  ├──────────────────────────────────┤  │
│  │ IV · Numerus          [Locked]   │  │  <- Unlocks at 25 solves
│  └──────────────────────────────────┘  │
├────────────────────────────────────────┤
│ [Home]  [Chronicle]  [Infinitum] [Mind]│
└────────────────────────────────────────┘
```

## 2. Hub 3 — Infinitum & Trials & Hub 4 — My Mind / Archive / Compendium / Atelier
- **Hub 3 (*Infinitum*):** Displays *Infinite Mixed* (P0), *Daily Mystery* (P0), *Weekly Enigma* (P1), *Zen / Brain Madness / 8 Dimension Presets* (P1), *Mastery Trial* (P1), and *Challenge Code* (P1).
- **Hub 4 (*My Mind*):** Displays active qualitative seal (`D01`–`D24`), title, orientation, philosophy quote, `[Share Mind Card]` (`RenderRepaintBoundary`), and `[Mind Journey]` (P1)—with **zero raw scores**.

## 3. Recovery Bottom Sheet & Settings Overlay
- **Recovery Sheet (`AC-008`–`AC-012`):** Surfaces *Free Hint* (after 3 wrong), *Basic/Advanced Hint* (`-20`/`-30` Insight or Ad), *Emergency Skip* (free after 5 wrong, 0 credit), *Guided Recovery* (free assisted solve), and *Reveal Answer* (`-75`, 0 credit).
- **Settings:** *Language* (`English` default / `Bahasa Indonesia`), *Theme* (`Renaissance` / `Nocturne` / `Monochrome` + owned *Atelier*), separate *Music (BGM)* and *Sound Effects (SFX)* toggles, *Haptic* toggle, *Double-Tap Window*, *Auto Backup / Export Save*, *Restore Purchases*, and *UMP Privacy Consent*.
