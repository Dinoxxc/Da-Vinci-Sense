# DVS-005 · TDD — Billing Strategy, Privacy, Auto Backup, & CI/CD

| Attribute | Formal Specification |
| :--- | :--- |
| **Section** | `03-billing-privacy-and-cicd` |
| **Document Version** | `v1.3.0` |
| **References** | `PRD §15, §19–22`, `GDD Ch. 35–36` |

---

## 1. Staged Billing Strategy (**Option A: 100% Zero-Backend at G4**)

| Gate | Commercial Scope | Verification & Restore Architecture |
| :--- | :--- | :--- |
| **G0–G2 (Internal / Closed Beta I)** | **Ads-only default** | Zero active IAP. 100% offline gameplay and economy. |
| **G3 (Closed Beta II)** | Non-consumable test (*Remove Forced Ads*, *Atelier*) | Client-side `in_app_purchase` (Google Play Billing): handles `pending`, `purchased`, `completePurchase` (acknowledgement), and `restorePurchases`. |
| **G4 (First Public Launch)** | Full Story + Expansion & Bundle (*Non-consumable only*) | Launches **100% Zero-Backend** (Option A: *Insight Packs* consumables deferred post-G4); verified via Play Billing client + `restorePurchases`. |

## 2. Privacy, UMP Consent, & Android Auto Backup

- **AdMob + UMP:** Initialize `ConsentInformation` prior to personalized ad requests. Offline/no-consent states continue immediately (`AC-033`). Settings exposes an explicit *Ad & Privacy Consent* slot.
- **Publisher & Hosted Store Compliance (`v1.3.0`):** Published by **Versa Morph** (`support@versamorph.id`). Public bilingual compliance pages reside at `docs/web/privacy-policy.html` and `docs/web/support.html`, mirrored in-app via `LegalDocumentScreen` (including *Open-Source Licenses*).
- **Global Store Pricing (`StoreCatalog`):** `lib/core/monetization/store_catalog.dart` centralizes all `9` SKUs with `liveStorePrices` overrides ready for Google Play Billing / App Store `ProductDetails.price` and automatic `EN` (global default) / `ID` locale detection.
- **Release Packaging (`v1.3.0`):** `android/app/build.gradle.kts` reads `android/key.properties` when present (fallback debug signing for internal QA APK), enables R8 minification & resource shrinking with `android/app/proguard-rules.pro` (including `-dontwarn com.google.android.play.core.**`), and ships full Android Adaptive Icon resources (`mipmap-anydpi-v26/ic_launcher.xml`).
- **Zero PII Telemetry:** Prohibit `advertising_id`, `purchase_token`, PII, and raw *Geometria Mentis* scores from logs and Firebase Analytics/Crashlytics.
- **Automatic & Local Save Backup:** Enable **Android Auto Backup** (`android:allowBackup="true"`, backing up `< 25 MB` SQLite DB to the player's Google Drive without our own server), supplemented by manual local save export/import and transparent Settings disclosure.

## 3. CI/CD Pipeline (GitHub Actions)
1. `dart format --output=none --set-exit-if-changed .`
2. `flutter analyze` (0 errors, 0 warnings)
3. `flutter test` (*Sense Engine* unit tests, idempotency ledger tests, `AC-001`–`AC-040`, and `G-06` generator stress tests `>= 10,000 seeds/template` & `>= 1,000/tier`)
4. Reproducible signed Android AAB build.
