# DVS-005 · TDD — Four-Layer Architecture & *Sense Engine* Isolation

| Attribute | Formal Specification |
| :--- | :--- |
| **Section** | `01-architecture-and-engine` |
| **Document Version** | `v1.0.0` |
| **References** | `PRD §18`, `GDD Ch. 10, 17, 23` |

---

## 1. Module Topology (`lib/`)

```
lib/
├── engine/                 # [DOMAIN - PURE DART] Zero Flutter UI dependency
│   ├── prng/               # Versioned Deterministic PRNG (SplitMix64)
│   ├── puzzle/             # Puzzle models, answer validators, unique-solution solvers
│   ├── progression/        # Experiment state machine, Codex frontier, F-01 selector, F-07..10
│   ├── identity/           # Performance Q_d, Behavioral V_d/X_d, F-11..18 classifier, hysteresis
│   └── economy/            # Insight conservation F-25, procedural cap, Ad gatekeeper F-26
├── data/                   # [DATA - DRIFT/SQLITE]
│   ├── db/                 # Drift tables, DAOs, atomic transaction runners, migrations
│   ├── packs/              # Bundled JSON pack loader & content_manifest parser
│   └── repositories/       # Concrete repository implementations
├── features/               # [APPLICATION + PRESENTATION]
│   ├── home_quick_play/    # Hub 1: Home & Quick Play (Mixed Discovery)
│   ├── chronicle/          # Hub 2: 3 Acts & 21 Codices
│   ├── infinitum_trials/   # Hub 3: Infinite Mixed, Presets, Daily/Weekly, Mastery
│   ├── my_mind_archive/    # Hub 4: My Mind, Archive, Compendium, Discovery Journal, Atelier
│   └── experiment_player/  # Shared CustomPainter canvas & 1-2 tap interaction host
└── core/                   # Theme tokens, l10n (ARB EN/ID), Ads/Billing/Audio/Telemetry adapters
```

## 2. Isolation & Service Contracts

- **Pure Dart Domain (`lib/engine/`):** Importing `package:flutter/...`, `dart:ui`, `drift`, or platform plugins is strictly prohibited.
- **Service Interfaces:** `SenseEngine` exposes pure functions (`validateAnswer`, `selectNextQuickPlay`, `evaluateIdentityCheckpoint`, `evaluateAdEligibility`) returning immutable result objects consumed by Application-layer Riverpod notifiers inside atomic Drift transactions.
