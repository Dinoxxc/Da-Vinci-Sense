# Da Vinci Sense — End-to-End Engineering & Deployment Checklist

| Document Parameter | Specification |
| :--- | :--- |
| **Document ID** | `DVS-DELIVERY-CHECKLIST` |
| **Target Release** | `Gate G4 · Google Play Store Launch (v1.0.0)` |
| **Baseline Reference** | `AGENTS.md` (`v1.0.0`), `DVS-001`–`DVS-006` |
| **Branch Policy** | `feat/*` -> `staging` -> PR to `main` |

---

## Phase 0: Pre-Development Foundation & Governance `[Completed]`

- [x] Authoritarian rulebook locked in `AGENTS.md` (`12` Hard Constraints, `0%` Unicode emoji, Formal Business English).
- [x] Master documentation (`75` files) standardized into symmetric `5 x 12` structure across `prd/`, `gdd/`, `pdd/`, `gedd/`, `tdd/`, `gds/`, plus `README.md` and `versions/v1.0.0.md`.
- [x] Production vector assets created and verified (`89` SVGs, `0` XML errors, `0` eye/occult motifs): `branding/`, `ui/` (`18`), `covers/` (`6`), `themes/` (`9`), `cards/` (`2`), `symbols/` (`49`).
- [x] Production audio mastered (`22` files, `0` decode errors): `14` low-latency `.wav` SFX + `8` three-minute *Renaissance Curious* `.ogg` (Vorbis) BGM tracks.
- [x] SIL OFL typography bundled in `assets/fonts/` (`Cormorant Garamond`, `Inter`, `JetBrains Mono`) with license files.
- [x] Seamless parchment texture tile created at `assets/textures/parchment_grain_256.png` for Flutter rendering.
- [x] Data contracts and seed fixtures created in `assets/puzzles/`: `puzzle_schema.json`, `sample_pack_01.json` (`5` visual primitives), `codex_registry.json` (`21` Codices), `mind_personalities.json` (`D01`–`D24`), `glossary_en_id.json`.
- [x] Repository hygiene configured (`.gitignore`), Git initialized (`main`, `staging`), pushed to GitHub (`Dinoxxc/Da-Vinci-Sense`), and branch rulesets activated.
- [x] Flutter SDK upgraded to `3.50.1` (`Dart 3.14.0`) with Android SDK `36.0.0` detected.

---

## Phase 1: Project Bootstrap & *Sense Engine* (Pure Dart) `[Completed]`

- [x] Create working branch `feat/phase1-sense-engine` from `staging`.
- [x] Scaffold Android-first Flutter project (`pubspec.yaml`, `l10n.yaml`, `lib/l10n/app_en.arb`, `lib/l10n/app_id.arb`, `android/`).
- [x] Implement `lib/engine/prng/split_mix_64.dart` (`SplitMix64` via `BigInt` 64-bit unsigned arithmetic + `sha256` UTC period seed derivation).
- [x] Implement `lib/engine/puzzle/puzzle_models.dart` (`PuzzlePack`, `PuzzleItem`, `PuzzleValidator` for `singleTap`, `doubleTap`, `sequentialPair`, structural & `>= 48 dp` accessibility checks).
- [x] Implement `lib/engine/progression/progression_rules.dart` (`3`-wrong free hint, `5`-wrong emergency skip, `F-07` Codex progression, `Coming Soon` availability separation).
- [x] Implement `lib/engine/identity/geometria_mentis.dart` (`8` dimensions, `3` orientations excluding primary dimension, `D01`–`D24`, Quick Play isolation, Zero-Denominator rule, coverage gate `>= 40`, hysteresis `>= 3.0 x 2`, strict `MindIdentityViewDto`).
- [x] Implement `lib/engine/economy/economy_rules.dart` (`InsightLedger` `F-25` non-negative integer & idempotency, `AdGatekeeper` `F-26` protected modes/moments/caps).
- [x] Implement `test/engine/` (`import_guard_test.dart` + `5` engine test suites + `widget_test.dart`): `15/15` passing, `0` analyze errors/warnings.
- [x] Merge `feat/phase1-sense-engine` -> `staging`, push `origin/staging`, and delete `feat/phase1-sense-engine`.

---

## Phase 2: Offline-First Data Layer (Drift + SQLite) `[In Review]`

- [x] Create working branch `feat/phase2-drift-data` from `staging`.
- [x] Add `drift`, `drift_flutter`, `sqlite3_flutter_libs`, `build_runner`, and `drift_dev` to `pubspec.yaml`.
- [x] Define Drift tables and indices per `DVS-005 · TDD` (`episodes`, `story_progress`, `insight_ledger`, `xp_ledger`, `seals_fragments`, `mind_identity_history`, `ad_telemetry_counters`, `idempotency_keys`).
- [x] Implement single atomic SQLite transaction runner for puzzle resolution (attempt + completion + Insight/XP + seal/fragment + unlock evaluation + idempotency key).
- [x] Implement `BundledPackRepository` to load and validate `assets/puzzles/` JSON packs and registries.
- [x] Write automated in-memory SQLite tests verifying transaction atomicity, force-close/replay idempotency, WAL mode, `100/UTC day` procedural cap, seals, identity snapshots, and selection history.
- [x] Expand *Sense Engine* (`v1.1.0`) with `9` Visual Primitives, `DynamicSelector` (`F-01`–`F-06`), dynamic Codex recommendations, `ProceduralPuzzleGenerator` (`9/9` primitives) + `UniqueSolutionSolver`, and `27`-category (`432` template) roadmap (`25/25` tests passing).
- [x] Merge `feat/phase2-drift-data` -> `staging`, push `origin/staging`, and delete `feat/phase2-drift-data`.

---

## Phase 3: Core UI, Audio, & Playable Vertical Slice (`Gate G0`) `[In Review]`

- [x] Create working branch `feat/phase3-vertical-slice` from `staging`.
- [x] Add `flutter_riverpod`, `go_router`, `flutter_svg`, `audioplayers`, and `shared_preferences`.
- [ ] Accept Android SDK licenses (`flutter doctor --android-licenses`) and verify device deployment (`flutter run`).
- [x] Implement `lib/core/theme/` for *Renaissance* (`#F7F4EC` default), *Nocturne*, and *Monochrome*, with `parchment_grain_256.png` subtle texture and SIL OFL fonts (`1.3x` font-scale safe).
- [x] Implement `lib/core/audio/` controller for seamless `.ogg` BGM looping and `.wav` SFX playback with independent BGM/SFX toggles persisted in `SharedPreferences` and automatic BGM ducking.
- [x] Implement `GoRouter` navigation and **Four-Hub** shell (`Quick Play`, `Chronicle`, `Infinitum & Trials`, `My Mind & Archive`) within `360 x 800 dp` portrait reference frame.
- [x] Implement `experiment_player/` using `CustomPainter` + explicit hit-testing (`>= 48 x 48 dp`) supporting all `9` visual primitives and `1–2 tap` interactions (`singleTap`, `doubleTap`, `sequentialPair`), plus Free Hint, Emergency Skip, and post-solve Explanation sheet.
- [x] Implement `FTUE` onboarding flow (`100%` ad-free) and `My Mind` view consuming `MindIdentityViewDto` (zero raw scores, percentages, or IQ claims).
- [ ] Verify playable APK on Android emulator/device, run full test suite (`26/26` tests passing), merge to `staging`, push, and clean up working branch.

---

## Phase 4: Content Scale, Unique-Solution Solver, & Full Modes (`Gate G1–G2`) `[Pending]`

- [ ] Build Dart CLI Puzzle Validator + Unique-Solution Solver + `G-06` Seed Stress Test (`>= 10,000` seeds/template and `>= 1,000` seeds/tier).
- [ ] Author and validate `432` puzzle templates across `27` categories (`9` visual primitives) and `1,050` Story Experiments (`3` Acts x `7` Codices x `50`).
- [ ] Implement `25` Collectible Seals, `21` fragments of *The Lost Manuscript*, and `Final Enigma` (`3` stages, ad-free).
- [ ] Implement `Infinitum` (`12` presets), `Zen Mode`, `Brain Madness`, `Daily Mystery` & `Weekly Enigma` (deterministic UTC `sha256` seeds), `7` `Mastery Trials`, `Archive`, `Compendium`, and `Discovery Journal`.
- [ ] Implement `The Atelier` (`9` visual themes) and offline spoiler-free `Share Card` export (`RenderRepaintBoundary` + `share_plus`).
- [ ] Validate `EN` and `ID` semantic & answer equivalence across all content (`AC-039`).

---

## Phase 5: Optional Online Integrations, Privacy & Billing (`Gate G3`) `[Pending]`

- [ ] Integrate `google_mobile_ads` + UMP Consent SDK strictly gated by `AdGatekeeper` (`F-26`), ensuring instant non-blocking progression when offline or on *no-fill*.
- [ ] Integrate `in_app_purchase` for non-consumable SKUs (*Ad-Free*, *The Lost Experiments*, *The Atelier*) with verification, acknowledgement, and *Restore Purchases*.
- [ ] Integrate consent-aware Firebase Analytics & Crashlytics with strict filters prohibiting PII, purchase tokens, or internal `Geometria Mentis` numerical scores.
- [ ] Verify all offline fallback paths with airplane mode enabled.

---

## Phase 6: QA Hardening, Store Assets & Google Play Deployment (`Gate G4`) `[Pending]`

- [ ] Execute full `AC-001`–`AC-040` acceptance matrix and `60 fps` frame-timing audit on target Android devices.
- [ ] Verify accessibility invariants (`>= 48 x 48 dp` touch targets, `1.3x` system font scale, non-color differentiators, screen-reader `Semantics` excluding raw scores).
- [ ] Export Store PNG deliverables from verified SVGs (`app_icon_512.png`, `app_icon_adaptive_fg_432.png`, `feature_graphic_1024x500.png`) and capture localized store screenshots (`EN` & `ID`).
- [ ] Configure Android release signing (`upload-keystore.jks` and `key.properties` stored locally outside Git), R8/ProGuard shrinking, and version codes.
- [ ] Build and verify signed release bundle (`flutter build appbundle --release`).
- [ ] Merge `staging` -> `main` via GitHub Pull Request and tag release (`v1.0.0`).
- [ ] Upload `.aab` to Google Play Console (*Internal Testing -> Closed Testing -> Production Rollout*).
