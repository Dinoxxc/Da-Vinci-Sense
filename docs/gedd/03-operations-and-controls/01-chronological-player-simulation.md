# DVS-004 · GEDD — Chronological Three-Profile Economic Simulation

| Attribute | Formal Specification |
| :--- | :--- |
| **Section** | `02-simulation-and-ads` |
| **Document Version** | `v1.0.0` |
| **Status** | `Provisional / Hypothesis` *(Subject to recalibration via Closed Beta I G2 telemetry)* |
| **References** | `PRD §13`, `GDD Ch. 36` |

---

## 1. Synthetic Player Cohort Assumptions

| Profile | Solves/Day | First-Attempt Rate | Paid Hints/Day | Earn Ads/Day | Daily Mystery | Active Days/Month |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: |
| **Casual** | 10 | 60% | 2 (`-40`) | 0 | 50% | 12 |
| **Regular** | 30 | 75% | 3 (`-60`) | 2 (`+60`) | 85% | 22 |
| **Enthusiast** | 80 | 90% | 2 (`-40`) | 3 (`+90`) | 100% | 30 |

## 2. Chronological Wallet Projection (Day 1, Day 7, & Day 30)

Baseline: `+100` starting balance; Codex completion bonuses (`+100` per 50 solves) accrued at milestone thresholds; pre-cosmetic gross accumulation:

| Profile | Avg. Net Daily Flow (`Earn - Spend`) | Day 1 Balance | Day 7 *(Active)* | Day 30 *(Active)* | *Atelier* Purchasing Power (Day 30) |
| :--- | :--- | :---: | :---: | :---: | :--- |
| **Casual** | `(50 + 18 + 10) - 40 = +38` *(+Daily Mystery `~10`)* | `~148` | `~440` | `~1,500` | Affords 1–2 standard themes (`400–1,000`) organically |
| **Regular** | `(150 + 67 + 60 + 27) - 60 = +244` | `~344` | `~2,100` | `~6,800` | Acquires majority of *Atelier* cosmetics + hint buffer |
| **Enthusiast** | `(400 + 216 + 90 + 30) - 40 = +696` | `~896` | `~5,800+` | `~22,000+` | High surplus; requires premium *Atelier* & seal sinks |

## 3. Balancing Levers

- **Early-Game Safety:** Casual players maintain positive daily net flow (`+38/day`) without forced ad friction.
- **Late-Game Sink Tuning:** If *Closed Beta I (G2)* indicates excessive *Insight* hoarding among Regular/Enthusiast cohorts, balancing adjustments shall expand *Atelier* cosmetic sinks (`frame`, `card style`, `seal animation`) rather than restricting free recovery or raising hint prices.
