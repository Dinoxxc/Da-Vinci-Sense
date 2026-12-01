# DVS-004 · GEDD — IAP Portfolio, Provisional Pricing (USD/IDR), & Entitlements

| Attribute | Formal Specification |
| :--- | :--- |
| **Section** | `03-iap-and-entitlements` |
| **Document Version** | `v1.0.0` |
| **Status** | `Provisional / Hypothesis` *(Pending Closed Beta II G3 Billing Verification & Regional Calibration)* |
| **References** | `PRD §15–17, §21` |

---

## 1. Commercial Positioning & Staged Activation

- **G0–G2 (Internal / Closed Beta I):** **Ads-only default**. Zero real-money transactions.
- **G3 (Closed Beta II):** Closed-testing validation of non-consumable Google Play Billing flows (`Remove Forced Ads`, `Atelier Themes`).
- **G4 (First Public Store Launch):** Full release under **Option A (100% Zero-Backend)**: non-consumable SKUs only, verified via Play Billing client + `restorePurchases`. *Insight Packs (consumable)* are deferred post-G4.

## 2. IAP SKU Portfolio & Provisional Price Bands

| SKU ID | Product Type | Release Gate | Provisional USD | Provisional IDR | Entitlement Scope |
| :--- | :--- | :---: | :---: | :---: | :--- |
| `dvs_remove_ads` | Non-consumable | `G3 Beta / G4` | `$2.99 – $3.99` | `Rp 45,000 – Rp 59,000` | Removes all automatic/forced interstitials; voluntary rewarded ads remain optional |
| `dvs_atelier_theme_*` | Non-consumable | `G3 Beta / G4` | `$0.99 – $1.99` | `Rp 15,000 – Rp 29,000` | Premium *Atelier* themes (3 base themes remain free) |
| `dvs_mind_report` | Non-consumable | `G4 Public` | `$1.99 – $2.99` | `Rp 29,000 – Rp 45,000` | Extended qualitative PDF *Portrait of Your Mind* (**0% raw scores**) |
| `dvs_lost_exp_pack_1` | Non-consumable | `G4 Public` | `$2.99 – $4.99` | `Rp 45,000 – Rp 75,000` | Curated expansion pack (*isolated progress, 0 core Insight/XP*) |
| `dvs_collectors_edition` | Bundle | `G4 Public` | `$6.99 – $9.99` | `Rp 109,000 – Rp 149,000` | *Remove Forced Ads* + base *Atelier* + Pack #1 + *Premium Mind Report* |
| `dvs_insight_pack_*` | Consumable | `Deferred (Post-G4)` | — | — | **Excluded from G4** to preserve 100% Zero-Backend architecture |
