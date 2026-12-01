# DVS-004 · GEDD — Advertising Guardrails & Placement Governance (`F-26`)

| Attribute | Formal Specification |
| :--- | :--- |
| **Section** | `02-simulation-and-ads` |
| **Document Version** | `v1.0.0` |
| **References** | `PRD §14`, `GDD Ch. 34`, `F-26`, `INC-008`, `AC-032`–`AC-034` |

---

## 1. FTUE & Automatic Interstitial Eligibility (`F-26`, `INC-008`)

1. **100% Ad-Free FTUE:** During the 3-experiment FTUE sequence, automatic interstitials and forced ad prompts are strictly prohibited.
2. **Mandatory `F-26` Gate Conditions:** Automatic fullscreen ads may trigger **only** at a natural post-explanation break when **all** conditions hold:
   - `FTUE == completed`
   - `valid_solves_since_last_fullscreen >= 5`
   - `active_seconds_since_last_fullscreen >= 120`
   - `session_impressions < 3` *(30-minute inactivity session reset)*
   - `utc_day_impressions < 6`
   - `remove_forced_ads_entitlement == false`

## 2. Protected Moments (Zero Automatic Ads)

Automatic ads are strictly prohibited at: app launch, active puzzle play, wrong answers, before/during solution explanations, *Mind Revelation/Evolution* or *Seal* ceremonies, *Zen Mode*, active *Brain Madness/Hardcore* runs, *Archive*, *My Mind*, and *Final Enigma (`G4`)*.

## 3. Rewarded Ads Governance & Offline Fallback

- **Daily Cap:** Maximum **12 successful rewarded grants per UTC day** globally (including max `5` earn ads at `+30 Insight`).
- **Spacing & Deduplication:** Minimum `30s` active elapsed time between fullscreen rewarded offers; strict per-action idempotency (`AC-032`).
- **No-Fill / Offline / No-Consent (`AC-033`):** Gameplay transitions immediately without blocking the player.
