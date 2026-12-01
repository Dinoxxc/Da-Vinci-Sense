# DVS-005 · TDD — Deterministic PRNG & *Identity UI DTO* Boundary

| Attribute | Formal Specification |
| :--- | :--- |
| **Section** | `01-architecture-and-engine` |
| **Document Version** | `v1.0.0` |
| **References** | `PRD §06, §18`, `GDD Ch. 23–24, 29`, `AC-022` |

---

## 1. Versioned Deterministic PRNG Contract (*SplitMix64*)

- Platform-dependent `dart:math` `Random()` without explicit seeds is prohibited.
- Procedural generation uses a pure-Dart **SplitMix64** state machine parameterized by `(int seed, String generatorVersion)`.
- *Daily Mystery* and *Weekly Enigma* derive deterministic seeds from the first 64 bits of `sha256("${utcPeriod}|${packVersion}|${mode}")`, guaranteeing identical offline challenges globally per UTC period.

## 2. Strict *Identity UI DTO* Boundary (*Zero Raw Score*)

```dart
/// Exposed to Presentation Layer, Share Card, PDF Export, & Accessibility Semantics.
class MindIdentityViewDto {
  final String personalityId;       // e.g. "D22"
  final String titleKey;            // e.g. "identity.d22.title"
  final String philosophyKey;       // Qualitative narrative only
  final String orientationKey;      // "analytical" | "exploratory" | "methodical"
  final ReadinessState readiness;   // unknown | awakening | revealed
  final List<String> recommendationIds;
  // STRICTLY PROHIBITED: q_p, Q_d, V_d, X_d, T_d, O_g, percentages, rank, rarity
}
```

- Internal `double` precision is retained for `F-01` and `F-11`–`F-18` computations inside `lib/engine/identity/` and `mind_identity_history` only.
