# DVS-004 · GEDD — Itemized Atelier Pricing & AdMob eCPM Sensitivity

| Attribute | Formal Specification |
| :--- | :--- |
| **Section** | `03-iap-and-entitlements` |
| **Document Version** | `v1.0.0` |
| **Status** | `Provisional / Hypothesis` |
| **References** | `PRD §13–14, §17`, `GDS §01` |

---

## 1. Itemized *Atelier* Cosmetic Pricing (`Insight` Sinks)

| Item Category | Item Name | Insight Price | Acquisition Path |
| :--- | :--- | :---: | :--- |
| **Base Themes (Free)** | `Renaissance`, `Nocturne`, `Monochrome` | `0` | Free default / accessibility |
| **Standard Atelier** | `Blueprint`, `Imperium`, `Jade` | `400 – 600` | Earned *Insight* or IAP |
| **Premium Atelier** | `Amethyst`, `Obsidian`, `Aureum` | `800 – 1,000` | Earned *Insight* or IAP |
| **Theme Trial** | Any locked *Atelier* theme (`active_ms` window) | `50` | *Insight* or 1x Rewarded Ad |
| **Card Frames** | Standard / Engraved Gold Frame | `250 – 450` | Earned *Insight* |
| **Share Card Styles** | Editorial / Parchment / Nocturne Crest | `300 – 750` | Earned *Insight* |
| **Seal Animations** | Ceremonial Glow / Resonance | `500 – 1,000` | Earned *Insight* |

## 2. AdMob eCPM Sensitivity Model (Monthly ARPU per 1,000 DAU — Synthetic)

Assuming `F-26` retention-first caps (max `3` automatic/session, `6/day`; average Regular user `~1.5` interstitials + `2.0` rewarded/day):

| Blended eCPM Tier | Est. Daily Impressions / DAU (3.5) | Est. Daily Revenue / 1k DAU | Est. Monthly Revenue / 1k DAU |
| :--- | :---: | :---: | :---: |
| **Low (`$2.00` Tier-3)** | `3,500` | `$7.00` | `~$210` |
| **Mid (`$5.00` Mixed)** | `3,500` | `$17.50` | `~$525` |
| **High (`$10.00` Tier-1)** | `3,500` | `$35.00` | `~$1,050` |

*Governance Note:* Above figures are strictly synthetic modeling for break-even planning; actual AdMob fill rates and UMP opt-in rates shall be measured during *Closed Beta I/II (G2/G3)*.
