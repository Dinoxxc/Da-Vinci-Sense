# DVS-004 · GEDD — IAP Portfolio, Provisional Pricing (USD/IDR), & Entitlements

| Attribute | Formal Specification |
| :--- | :--- |
| **Section** | `03-iap-and-entitlements` |
| **Document Version** | `v1.3.0` |
| **Status** | `Provisional / Hypothesis` *(Pending Closed Beta II G3 Billing Verification & Regional Calibration)* |
| **References** | `PRD §15–17, §21` |

---

## 1. Commercial Positioning & Staged Activation

- **G0–G2 (Internal / Closed Beta I):** **Ads-only default**. Zero real-money transactions.
- **G3 (Closed Beta II):** Closed-testing validation of non-consumable Google Play Billing flows (`Remove Forced Ads`, `Atelier Themes`).
- **G4 (First Public Store Launch):** Full release under **Option A (100% Zero-Backend)**: non-consumable SKUs only, verified via Play Billing client + `restorePurchases`. *Insight Packs (consumable)* are deferred post-G4.

## 2. Live `v1.3.0` Nine-SKU Global Portfolio (`lib/core/monetization/store_catalog.dart`)

| SKU ID | Product Type | Release Gate | Provisional USD | Provisional IDR | Entitlement Scope |
| :--- | :--- | :---: | :---: | :---: | :--- |
| `dvs_starter_satchel` | One-Time Starter Offer | `G4 Public` | `\$1.49` | `IDR 19.000` | *The Apprentice's Satchel*: `+150 Insight`, exclusive *Cobalt* palette, `72h` interstitial-free |
| `dvs_collector_edition` | Bundle (Non-consumable) | `G4 Public` | `\$7.99` | `IDR 119.000` | *Uninterrupted Silence* + Atelier palettes + *Lost Experiments* Pack I + *Grand Dossier PDF* (free unlimited Re-Issues) |
| `dvs_silence_atelier` | Non-consumable | `G3 Beta / G4` | `\$3.49` | `IDR 49.000` | Removes all automatic/forced interstitials permanently; voluntary rewarded ads remain optional |
| `dvs_mind_portrait` | Non-consumable | `G4 Public` | `\$2.49` | `IDR 35.000` | 13-page Illustrated *Grand Dossier PDF* (Edition I; unlocked once *Geometria Mentis* reveals at `>= 40` studies; **0% raw scores**) |
| `dvs_mind_portrait_reissue` | Re-Issue | `G4 Public` | `\$0.99` | `IDR 15.000` | Updated 13-page *Grand Dossier PDF* edition after significant progression (free for *Collector's Edition* owners) |
| `dvs_atelier_tier2` | Non-consumable | `G3 Beta / G4` | `\$1.49` | `IDR 19.000` | Premium *Atelier* Paper & Ink palette (Track 2 IAP-Exclusive) |
| `dvs_atelier_masterwork` | Non-consumable | `G3 Beta / G4` | `\$2.49` | `IDR 35.000` | Masterwork *Atelier* Paper & Ink palette (Track 2 IAP-Exclusive) |
| `dvs_folio_standard` | Non-consumable | `G4 Public` | `\$2.49` | `IDR 35.000` | *The Lost Experiments* standard Collector's Folio (`100` studies; isolated progress, `0` core Insight/XP) |
| `dvs_folio_master` | Non-consumable | `G4 Public` | `\$3.49` | `IDR 49.000` | *The Lost Experiments* master Collector's Folio (`125` studies; isolated progress, `0` core Insight/XP) |
