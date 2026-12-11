# DVS-006 · GDS — Color Palettes & Visual Themes

| Attribute | Formal Specification |
| :--- | :--- |
| **Section** | `01-tokens-and-themes` |
| **Document Version** | `v1.3.0` |
| **References** | `PRD §10, §17`, `GDD Ch. 02, 07`, `AC-040` |

---

## 1. Three Free Base Themes (Available from P0/G1)

All semantic pairings enforce WCAG contrast compliance (`>= 4.5:1` normal text, `>= 3:1` large graphics):

| Semantic Token | `Renaissance` *(Light Default)* | `Nocturne` *(Dark Mode)* | `Monochrome` *(Accessibility)* |
| :--- | :---: | :---: | :---: |
| `bg.canvas` | `#F7F4EC` *(Warm Parchment)* | `#12151C` *(Midnight Slate)* | `#FFFFFF` *(Pure White)* |
| `bg.surface` | `#EFE9DA` *(Vellum Card)* | `#1C212C` *(Elevated Slate)* | `#F2F2F2` *(Light Gray)* |
| `ink.primary` | `#1F242D` *(Deep Charcoal)* | `#EDE8DC` *(Warm Ivory)* | `#000000` *(Pure Black)* |
| `ink.secondary` | `#5A564C` *(Muted Sepia)* | `#9BA3B4` *(Cool Ash)* | `#404040` *(Dark Gray)* |
| `accent.primary` | `#244C7A` *(Lapis Cobalt)* | `#D4A853` *(Warm Gold)* | `#000000` *(Solid Black)* |
| `accent.secondary` | `#9E7B3B` *(Antique Brass)* | `#5B8FB9` *(Nocturne Blue)* | `#666666` *(Mid Gray)* |
| `border.hairline` | `#D8D0BE` | `#2E3545` | `#000000` |
| `state.correct` | `#2D6A4F` *(Emerald Ink)* | `#52B788` *(Soft Mint)* | `#000000` *(+ Check SVG)* |
| `state.wrong` | `#9B2C2C` *(Crimson Ink)* | `#E06C75` *(Soft Coral)* | `#000000` *(+ Cross SVG)* |

## 2. Twenty-One Expansion Themes (`v1.3.0` · 3-Track *The Atelier*, `24` Total Palettes)

All `24` palettes in `lib/core/theme/app_theme.dart` follow the 3-Track ownership model:
- **Track 0 — Free Base (`3`):** *Renaissance* (default warm parchment), *Nocturne* (dark), *Monochrome* (accessibility).
- **Track 1 — Apprentice (`6`, `450 Insight` or IAP):** *Blueprint*, *Imperium*, *Jade*, *Amethyst*, *Obsidian*, *Aureum*.
- **Track 2 — Premium & Masterwork (`15`, IAP-Exclusive):** Including *Cobalt* (bundled in *The Apprentice's Satchel* Starter Offer) plus `14` curated Renaissance pigment and vellum palettes (`dvs_atelier_tier2` & `dvs_atelier_masterwork`).

| Apprentice Theme | Primary Palette (`bg.canvas` / `accent.primary`) |
| :--- | :--- |
| **Blueprint** | `#0F2744` *(Technical Navy)* / `#E6F1FF` *(Drafting White)* |
| **Imperium** | `#FAF5EB` *(Marble Ivory)* / `#7A1C24` *(Roman Crimson)* |
| **Jade** | `#F2F7F4` *(Celadon Mist)* / `#1E5641` *(Imperial Jade)* |
| **Amethyst** | `#1B1626` *(Deep Plum)* / `#B892FF` *(Royal Violet)* |
| **Obsidian** | `#0B0B0D` *(Volcanic Black)* / `#E5E5E5` *(Silver Edge)* |
| **Aureum** | `#18140E` *(Dark Bronze)* / `#E6B84D` *(Burnished Gold)* |
