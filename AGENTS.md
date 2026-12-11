# AGENTS.md — Operational Rulebook & Architectural Memory Anchor
## Project: Da Vinci Sense — Hybrid Casual Mystery Puzzle

| Project Parameter | Formal Specification |
| :--- | :--- |
| **Project Name** | Da Vinci Sense (*Hybrid Casual Mystery Puzzle* — Published by **Versa Morph**) |
| **Support Contact** | `support@versamorph.id` |
| **Brand Tagline** | *Observe. Think. Discover.* / *Finite Story. Infinite Knowledge. Equal Minds.* |
| **Document ID** | `DVS-AGENT-RULEBOOK` |
| **Document Version** | `1.3.0` |
| **Effective Date** | December 2026 |
| **Authoritative Baseline** | `DVS-001`–`DVS-006` (Synchronized `v1.3.0` via `docs/versions/v1.3.0.md`) |
| **Access Classification** | Autonomous Agent & Engineering Operational Guidelines |

---

## 1. Product Identity, Business Philosophy, & System Scope

**Da Vinci Sense** is an offline-first, singleplayer *Hybrid Casual Puzzle* mobile application centered on intellectual mystery, deductive reasoning, and visual perception, targeting Android first. Players engage with visual experiments constructed from nine foundational *visual primitives* (**geometry, letters, numbers, color, typography, symbols, graphs, scales, rhythm**) using accessible `1–2 tap` controls without mandatory timers or life penalties in primary modes.

Full commercial release scope (**Gate G4 · First Public Store Launch**):
- **Story Campaign (Chronicle & Quick Play):** `3 Acts` (*The Awakening*, *The Enlightenment*, *The Transcendence*) × `7 Codices` × `50 Story Experiments` = `1,050 Story Experiments`, governed by sequential milestone progression (**Codex 1** unlocked initially, `+1` sequential Codex per `25` unique valid solves across `1 -> 21`).
- **Collection & Finale:** `25 Collectible Seals` (`21 Knowledge + 3 Act + 1 Enigma`), `49 Unique Symbols`, `21 fragments` of *The Lost Manuscript*, culminating in `1 Final Enigma` (3 stages).
- **Identity (*Geometria Mentis*):** `24` equal *Mind Personalities* (`8 dimensions × 3 orientations`), maintaining one active qualitative identity free of public numerical scores or rankings.
- **Replayability & Expansion:** Combinatorial procedural generator (`33` verified templates across all `9` primitives, including `3x3 Matrix`, `Sequential Pair`, and `Double-Tap` variants, expandable toward `240`), `4` *Infinitum* modes (`Zen`, `Endless`, `Brain Madness`, `9` Primitive Mastery Trials), **Solar Almanac** (28-day *Daily Sun* streak calendar, *Daily Curiosita*, 5-study *Weekly Grand Study* `+20 Insight`, 5 *Silent Milestones*), offline **Pass & Play 2-Player Duel**, deterministic offline **Challenge Codes**, **Mind Compendium** (`24` equal archetypes), **13-page Illustrated Grand Dossier PDF** (unlocked once *Geometria Mentis* reveals at `>= 40` studies), **The Apprentice's Satchel** Starter Offer (`+150 Insight`, *Cobalt*, `72h` interstitial-free), optional expansion *The Lost Experiments* (`625 puzzles`), and *The Atelier* (`24` paper-and-ink themes: `3` Free, `6` Apprentice `450 Insight`, `15` IAP-Exclusive).

### 1.1 System Topology (Offline-First 4-Layer Architecture & Four-Hub Experience)

All core gameplay executes 100% locally on-device with zero dedicated game servers. Network connectivity is utilized strictly on an optional basis for advertising (*AdMob / UMP*), in-app billing (*Google Play Billing*), and consent-aware telemetry (*Firebase*).

```
                           [FOUR PLAYER-FACING HUBS (PORTRAIT 360x800 dp)]
        ┌───────────────────┬────────────────────┬────────────────────┬───────────────────┐
        ▼                   ▼                    ▼                    ▼                   │
  [Quick Play /]       [Chronicle]          [Infinitum &]        [My Mind, Archive,]      │
  [Mixed Discovery]    [3 Acts / 21 Codex]  [Trials / Daily]     [Compendium & Atelier]  │
        └───────────────────┴────────────────────┴────────────────────┴───────────────────┘
                                                 │
                                                 ▼
┌─────────────────────────────────────────────────────────────────────────────────────────┐
│ PRESENTATION LAYER (Flutter Widgets · CustomPainter / Canvas · TextPainter · gen_l10n)  │
│ • 1-2 Tap Controls (Tap, Double Tap, Sequential Pair) · Zero 3D / Zero Character Sprite │
│ • Renaissance Minimalism Themes (Renaissance Default, Nocturne, Monochrome, Atelier)    │
└─────────────────────────────────────────────────────────────────────────────────────────┘
                                                 │
                                                 ▼
┌─────────────────────────────────────────────────────────────────────────────────────────┐
│ APPLICATION LAYER (Riverpod · GoRouter · Game State / Use Cases)                        │
│ • Session Lifecycle, Recovery Flow, Ad/Reward Gatekeepers, Share Card Boundary          │
└─────────────────────────────────────────────────────────────────────────────────────────┘
                                                 │
                                                 ▼
┌─────────────────────────────────────────────────────────────────────────────────────────┐
│ DOMAIN LAYER — SENSE ENGINE (Pure Dart · Zero Flutter UI Dependency)                    │
│ • Puzzle Renderer Contracts & Validation       • Versioned Deterministic PRNG           │
│ • Dynamic Selector (F-01–F-06) & Anti-Repeat   • Milestone & Frontier Progression (F-07)│
│ • Geometria Mentis Classifier (F-11–F-18)      • Insight & XP Ledger Rules (F-23–F-25)  │
└─────────────────────────────────────────────────────────────────────────────────────────┘
                                                 │
                                                 ▼
┌─────────────────────────────────────┐          ┌────────────────────────────────────────┐
│ LOCAL PERSISTENCE (Offline-First)   │          │ OPTIONAL ONLINE INTEGRATIONS           │
│ • Drift + SQLite (Transactional)    │          │ • google_mobile_ads + UMP Consent      │
│ • Bundled Versioned JSON Packs      │          │ • in_app_purchase (Non-Consumable G3+) │
│ • SharedPreferences (Light Settings)│          │ • Firebase Analytics & Crashlytics     │
└─────────────────────────────────────┘          └────────────────────────────────────────┘
```

---

## 2. Core Tech Stack & Target Infrastructure

| System Layer | Technology / Framework | Standard / Target | Configuration, Optimization, & Constraints |
| :--- | :--- | :--- | :--- |
| **Language & Framework** | Dart / Flutter | Stable Channel | *Android-first*, portrait orientation (`360 × 800 dp` reference frame) |
| **State & Navigation** | Riverpod + GoRouter | Decoupled from Domain | Application state shall not embed *Sense Engine* business rules |
| **Domain Core** | *Sense Engine* (Pure Dart) | Zero Flutter Dependency | Must execute deterministically via `dart test` / `flutter test` without UI |
| **Local Persistence** | Drift + SQLite | Atomic Transactional | Stores progression, Insight/XP ledgers, seals, recovery, and private snapshots |
| **Light Preferences** | SharedPreferences | Local Settings | Audio, haptic, contrast, and locale preferences; never an economic source of truth |
| **Puzzle Repository** | Bundled JSON + Schema Version | Data-Driven Local Pack | Validated by unique-solution solver and CLI validator |
| **Puzzle Rendering** | `CustomPainter`, `Path`, `TextPainter` | Explicit Hit-Testing | Minimal binary footprint; zero character sprites and zero 3D models |
| **Audio & Haptics** | `audioplayers` + `HapticFeedback` | Lightweight Feedback | Separate BGM and SFX toggles mandatory in Settings |
| **Localization** | `flutter_gen_l10n` / ARB | `EN` (Default) & `ID` | Concise prompts; semantic and answer equivalence enforced (`AC-039`) |
| **Ads & Privacy** | `google_mobile_ads` + UMP | Opt-in & Capped | Compliant with `F-26` guardrails and regional consent |
| **Billing (Conditional)** | `in_app_purchase` | Gated (Opsi A G4) | Non-consumable verification, acknowledgement, and restore; zero backend at G4 |
| **Telemetry (Optional)** | Firebase Analytics & Crashlytics | Consent-Aware | Strictly prohibits PII, purchase tokens, or raw identity scores |
| **Sharing** | `share_plus` + `RenderRepaintBoundary` | Offline Card Export | Spoiler-free and free of numerical identity metrics |
| **Authoring Tool (P1)** | React + TypeScript + Vite + SVG + Zod | Internal *Puzzle Studio* | P0 relies on CLI validator + curated JSON; visual Studio deferred to P1 |
| **CI/CD & QA** | GitHub Actions + `flutter test` | Signed AAB | Reproducible builds; generator stress tests `>=10,000 seeds/template` & `1,000/tier` |

---

## 3. Twelve Hard Constraints & Architectural Rules

Every AI Agent or engineering contributor operating within this repository is **STRICTLY PROHIBITED** from violating the following twelve mandatory constraints:

### 3.1 Zero Unicode Emoji Constraint
- **0% Unicode Emoji:** The use of Unicode emoji characters is strictly prohibited across all Dart/Flutter/TypeScript source code, Markdown documentation (`docs/`, `AGENTS.md`, `README.md`), system logs, code comments, notifications, commit messages, and player-facing UI.
- **Iconography & Status Standards:** Utilize official vector SVG / `CustomPainter` assets for user interfaces, and formal plain-text badges for documentation/testing status (e.g., `[Passed]`, `[Pending]`, `[Locked]`, `[Provisional]`, `[Blocked]`).

### 3.2 Visual Design & Interaction Standards: Renaissance Minimalism
- **Casual `1–2 Tap` Controls:** Puzzle interactions shall rely exclusively on *single tap*, *double tap* on the same target, or *sequential pair* selection. Mandatory drag, swipe, or undocumented hidden gestures are prohibited on puzzles. Optional tactile UI controls (such as rotating the *Infinitum* Astrolabe Dial clockwise/counter-clockwise) must always provide a `1-tap` accessible equivalent.
- **Vitruvian Aesthetic & Zero Occult/Eye Motifs:** 3D models and animated character avatars are prohibited; subtle Renaissance pen-and-ink Vitruvian anatomical/architectural watermarks and translucent Florentine woodcut engravings on aged rag paper (`#EFE4CA`–`#C6AD7E`, iron-gall sepia ink `#382615`) are permitted as atmospheric manuscript backgrounds. All branding, UI icons, and `49` symbols shall strictly avoid eye (*all-seeing eye*) or occult/Illuminati motifs.
- **Hub-and-Spoke Navigation:** The `4` player-facing hubs (*Atelier / Quick Play*, *Chronicle*, *Infinitum*, *My Mind*) connect via an asymmetric Hub-and-Spoke flow without a persistent bottom navigation bar, preserving full-bleed manuscript atmosphere.
- **Accessibility & Semantic Invariants:** Color shall never serve as the sole semantic differentiator on accessible puzzles; maintain contrast and `>= 48 × 48 dp` tap targets within the `360 × 800 dp` frame across *Renaissance* (default aged-vellum), *Nocturne* (dark), and *Monochrome* (free accessibility) themes.

### 3.3 Personality without Hierarchy (Zero Raw Score & Zero IQ Claim)
- **Prohibition of Public Scores:** Internal *Mind Assessment* metrics (`q_p`, `Q_d`, `V_d`, `X_d`, `T_d`, `O_g`), match percentages, personality rarity/rankings, and psychometric/IQ claims are strictly prohibited from player UI, accessibility semantics, PDF *Mind Portrait* exports, share cards, and telemetry.
- **Equality of All 24 Identities:** All `24` *Mind Personalities* are strictly equal. Identity evolution triggers solely via *coverage gate* (`>= 40` qualified unique outcomes, `5/dimension`, `3 valid opportunities`) and *hysteresis* (`>= 3` point margin across `2` consecutive eligible checkpoints).
- **Signal Separation:** Puzzles auto-selected by *Quick Play* shall never increment behavioral preference signals (`V_d` or `X_d`).

### 3.4 Offline-First & Zero Dedicated Game Servers
- **100% Offline Core:** *FTUE*, *Chronicle*, *Quick Play*, *Infinitum*, *Archive*, *Compendium*, *Discovery Journal*, *My Mind*, and *Final Enigma* shall execute completely offline without accounts, logins, or dedicated game servers.
- **Graceful Degradation:** If advertisements fail to load (*no-fill*), the device is offline, or consent is absent, player progression shall continue immediately without blocking.

### 3.5 Fair Continuity, 3-Track Economy, & Eligibility vs. Availability Separation
- **Fair Continuity & Anti-Brute-Force Economy (`v1.3.0`):** Players retain 100% offline playability via free retries, `1x Free Hint` per UTC day, and up to `30 Insight/UTC day` from procedural modes (`+5 / +3 / +1 / 0` diminishing solve rewards by attempt; `-2 Insight` wrong-attempt penalty starting at the 2nd wrong attempt except in *Zen Mode*, floored at `0`). Additional Hints (`25 Insight`), Skips (`60 Insight`), and *Brain Madness* Continues (`30 Insight`) consume Insight; `15` Premium/Masterwork Atelier palettes and Patronage bundles remain IAP-exclusive.
- **Eligibility vs. Availability:** *Milestone unlocks* (`F-07`: **Codex 1** initial + `1` sequential Codex per `25` unique valid solves across `1 -> 21`) are permanent and decoupled from released content pack availability. Unreleased content shall display an explicit *Coming Soon* state—never an empty puzzle or progression deadlock.
- **Single Unified Story Record:** Each *stable story puzzle ID* played via either *Chronicle* or *Quick Play* records only one unique solve and one completion reward.

### 3.6 Formula Governance, Determinism, & Precision (`F-01`–`F-32`, `G-01`–`G-06`)
- **Pure Dart Deterministic PRNG:** Platform-dependent unseeded random generators are prohibited; all procedural generation shall use a versioned deterministic PRNG (*SplitMix64*).
- **Precision & Rounding:** Retain full `double` precision for selection (`F-01`) and identity classification (`F-11`–`F-18`); apply rounding strictly for display. *Insight* and *XP* grants shall be non-negative integers (`B >= 0`), with zero floating-point balances or silent debit clamping.
- **Zero-Denominator Rule:** A zero denominator in assessment signals indicates unavailable evidence, never a zero score.

### 3.7 Atomic Transactional Persistence & Ledger Idempotency
- **Single Atomic Commit:** Puzzle resolution (*solved/skip*), first-attempt recording, *Insight* wallet mutation (`F-25`), *XP ledger*, *seal/fragment* grants, and unlock evaluation shall commit within a single atomic SQLite transaction.
- **Idempotency & Anti-Duplication:** Enforce distinct keys for *episode*, *first completion* (*canonical signature* for procedural), *identity assessment*, and reward transaction *idempotency keys* so force-close, replay, archived practice, or clock rollback never duplicate rewards.

### 3.8 Advertising & Monetization Guardrails (`F-26`)
- **Automatic Interstitials:** Permitted strictly when **all** conditions hold: FTUE completed (FTUE is 100% ad-free), positioned at a *natural break* post-explanation, `>= 5` valid solves and `>= 120 seconds` active time since last fullscreen ad, and below caps (`3/session`, `6/UTC day`).
- **Protected Moments:** Automatic ads are strictly prohibited at app launch, during active puzzles, on wrong answers, before/during solution explanations, during celebrations/revelations, and across *Zen*, *Brain Madness/Hardcore* (active), *Archive*, *My Mind*, and *Final Enigma*.
- **Rewarded Ads Cap:** Maximum `12` successful rewarded grants per UTC day (including max `5` earn ads at `+25 Insight`), minimum `30s` active spacing, and per-action deduplication.

### 3.9 Documentation, Code, & UI Language Standards
- **Documentation Language (`docs/` & `AGENTS.md`):** All project documentation (`docs/prd/`, `docs/gdd/`, `docs/pdd/`, `docs/gedd/`, `docs/tdd/`, `docs/gds/`, `docs/versions/`, and `AGENTS.md`) shall be authored in **Formal Business & Enterprise Engineering English** using one unified structural style.
- **Code & Schema Language:** All Dart/Flutter/TypeScript code, identifiers, JSON schemas, SQLite tables/columns, internal error messages, and code comments shall use **English**.
- **Product UI Localization:** All player-facing UI copy and puzzle content shall use **English (`EN`) as the default language** in a *modern–poetic Renaissance* tone, with full **Indonesian (`ID`)** localization via ARB (`flutter_gen_l10n`) preserving equivalent meaning and solutions (`AC-039`). The default visual theme is locked to **Renaissance (*Warm Parchment* `#F7F4EC`)**.

### 3.10 Deviation Confirmation, Documentation-First, & Test Co-Evolution
- **Mandatory Deviation Confirmation:** If a new instruction contradicts or alters specifications in `docs/`, the AI Agent **SHALL** pause execution, present the existing baseline, proposed change, and architectural/economic/gate impact, and obtain explicit user confirmation.
- **Documentation-First:** Approved changes to rules, formulas, or scope shall be updated in the authoritative `docs/` files (and revision logs) prior to code modification. Silent divergence is prohibited.
- **Mandatory Test & Acceptance Co-Evolution:** Every `docs/` update shall verify and align corresponding *Acceptance Criteria* (`AC-001`–`AC-040`) and automated test suites.
- **Provisional Labeling:** Unvalidated calibration targets, pricing bands, and synthetic projections shall remain explicitly labeled `provisional / hypothesis`.

### 3.11 Push, Merge, & Clean Branch Lifecycle Protocol
- **No Unconfirmed Push/Merge:** AI Agents are prohibited from executing `git push` or `git merge` into `staging` or `main` without explicit user approval.
- **Structured Pre-Push Report:** Prior to requesting approval, present: (1) Added files/functions, (2) Fixed defects, (3) Modified code/config/docs, and (4) Verification output (`dart format`, `flutter analyze`, `flutter test`, or CLI validator).
- **Working Branch Cleanup:** Upon user-confirmed merge into `staging`, delete the local working branch (`git branch -d <branch>`) and remote branch if applicable (`git push origin --delete <branch>`).

### 3.12 Document Versioning Governance (Living SSOT + Versioned Delta)
- **Unified Baseline (`v1.0.0`):** All six synchronized master documents (`PRD`, `GDD`, `PDD`, `GEDD`, `TDD`, `GDS`) form the official **`v1.0.0`** baseline.
- **Single Living Source of Truth (SSOT):** Files inside `docs/prd/`, `docs/gdd/`, `docs/pdd/`, `docs/gedd/`, `docs/tdd/`, and `docs/gds/` always represent the **latest active specification**, without duplicating versioned folder trees.
- **Versioned Delta (`docs/versions/`):** Every version increment shall record **only deltas** from the prior version in `docs/versions/vX.Y.Z.md` using the 5-block standard: (1) Version Metadata, (2) Delta Summary, (3) Detailed Changes & Rationale (*Before -> After*), (4) Impacted Files, and (5) Implementation & Acceptance (`AC` / `test/`) Impact.
- **Atomic Doc Update:** Updating `docs/` without updating `docs/versions/`—or vice versa—is prohibited.
- **Semantic Versioning (`MAJOR.MINOR.PATCH`):** `PATCH` (`v1.0.x`) for editorial/consistency fixes; `MINOR` (`v1.x.0`) for compatible feature/document additions; `MAJOR` (`v2.0.0`) for fundamental changes to core loop, economy, or release scope.

---

## 4. Document Ownership & Mode Eligibility Matrices

### 4.1 Master Document Ownership (Single Source of Truth)

| Document ID | Directory | Scope of Authority | Current Status |
| :--- | :--- | :--- | :--- |
| **`DVS-001 · PRD`** | `docs/prd/` | Product vision, staged scope, `76` Functional Requirements, release gates, commercial policy | `[Locked v1.3.0]` |
| **`DVS-002 · GDD`** | `docs/gdd/` | Gameplay rules, FTUE, state machine, progression, *Geometria Mentis*, lore, edge cases, `AC-001`–`AC-040` | `[Locked v1.3.0]` |
| **`DVS-003 · PDD`** | `docs/pdd/` | Puzzle JSON schema, `9` primitives, `33` live templates (roadmap `240`), unique-solution solver, `T1`–`T10` calibration | `[Locked v1.3.0]` |
| **`DVS-004 · GEDD`** | `docs/gedd/` | *Insight* & *XP* economy (Combo A+B), 3-Track Atelier, Starter Offer, 9 global SKUs, `F-26` ad caps | `[Locked v1.3.0]` |
| **`DVS-005 · TDD`** | `docs/tdd/` | 4-layer architecture, *Sense Engine*, Drift/SQLite schemas, PRNG, Android native Keepsake/PDF, R8, QA & CI/CD | `[Locked v1.3.0]` |
| **`DVS-006 · GDS`** | `docs/gds/` | Design tokens, `CormorantGaramond` typography, `24` themes, Hub-and-Spoke wireframes, motion, accessibility | `[Locked v1.3.0]` |

### 4.2 Mode Eligibility & Operational Rules

| Game Mode | Story Credit | Insight Grant | XP Grant | Identity Evidence | Forced Interstitial |
| :--- | :---: | :---: | :---: | :---: | :---: |
| **Chronicle / Quick Play** | Yes (1x per ID) | Eligible | Eligible | Qualified *(Auto: non-V/X)* | Permitted *(Per `F-26`)* |
| **Infinite Mixed / Presets** | No | Eligible *(Cap 30/UTC day)* | Eligible | Qualified *(Untimed)* | Permitted *(Per `F-26`)* |
| **Zen Mode** | No | Eligible *(Cap 30/UTC day)* | Eligible | Conditional Comparable | **Prohibited** |
| **Brain Madness / Hardcore** | No | Eligible *(Cap 30/UTC day)* | Eligible | No | **Prohibited while active** |
| **Daily Mystery / Weekly** | No | Eligible *(1x/UTC period)* | Eligible | No | Permitted on results *(Per `F-26`)* |
| **Mastery Trial** | No | Milestones Only | No | No | Permitted at end *(Per `F-26`)* |
| **Challenge Code / Archived** | No | No | No | No | No |
| **Premium Expansion** | No | Disabled *(0 core grant)* | Disabled | No | Per ad-free entitlement |
| **Final Enigma (`G4`)** | Final Gate | Achievement Only | No | No | **Prohibited** |

---

## 5. Repository Architecture & File Map

```
e:\Project\Da Vinci Sense\
├── AGENTS.md                                          # [This Document] Operational Rulebook & Memory Anchor
├── docs/                                              # Master Project Documentation (Formal Business English)
│   ├── README.md                                      # Master Documentation Index
│   ├── versions/                                      # Versioned Delta Records (v1.0.0, ...) + TEMPLATE.md
│   ├── prd/                                           # DVS-001 · PRD (12 Files, 5 Subfolders)
│   ├── gdd/                                           # DVS-002 · GDD (12 Files, 5 Subfolders)
│   ├── pdd/                                           # DVS-003 · PDD (12 Files, 5 Subfolders)
│   ├── gedd/                                          # DVS-004 · GEDD (12 Files, 5 Subfolders)
│   ├── tdd/                                           # DVS-005 · TDD (12 Files, 5 Subfolders)
│   └── gds/                                           # DVS-006 · GDS (12 Files, 5 Subfolders)
├── assets/                                            # Production Visual & Audio Assets (Zero Eye/Occult)
│   ├── branding/                                      # App Icon, Adaptive FG, Logo Sigil, Hero, Feature Graphic (5 SVG)
│   ├── ui/                                            # 12 Florentine UI Icons + 2 Manuscript Ornaments (14 SVG)
│   ├── covers/                                        # 6 Collector's Folio Expansion Covers (6 SVG)
│   ├── themes/                                        # 9 Atelier Mini-UI Theme Previews (9 SVG)
│   ├── cards/                                         # Share Card 4:5 & Lost Manuscript Scroll Templates (2 SVG)
│   ├── symbols/                                       # 49 Unique Symbols (21 Knowledge + 4 Act/Enigma + 24 Mind Seals)
│   ├── audio/                                         # 14 Acoustic SFX WAVs + bgm/ (8 Modular Chamber & Lute Phrases)
│   └── puzzles/                                       # [Phase 3+] Bundled JSON Puzzle Packs & SIL OFL Fonts
├── .agents/                                           # [Optional] Domain-Specific Agent Rules
├── lib/                                               # [Phase 1+] Flutter & Sense Engine Source Code
├── test/                                              # [Phase 1+] Unit, Engine, AC-001–040, & G-06 Seed Stress Tests
└── tools/                                             # [P0/P1] CLI Puzzle Validator & Internal Puzzle Studio
```

---

## 6. Engineering & Execution Guidelines

1. **Pure Dart Isolation (`lib/engine/`):** Importing `package:flutter/...` inside `lib/engine/` is prohibited. All *Sense Engine* logic shall remain pure Dart for rapid unit testing and CLI validation.
2. **Schema & Solver Verification:** Every procedural template shall implement a deterministic generator and *unique-solution solver*. Prior to any phase release, execute `G-06` (`N >= max(10000, 1000 * L)`, where `L` is supported tier count).
3. **Code Quality Gates:** Prior to completing coding tasks or requesting commit/merge, run:
   - `dart format --output=none --set-exit-if-changed .`
   - `flutter analyze` (0 errors, 0 new warnings)
   - `flutter test` (100% pass rate on applicable suites)
4. **Clean Shell Execution:** Avoid chained `cd` commands; execute commands from workspace root `e:\Project\Da Vinci Sense` or pass explicit directory flags.
5. **Data Privacy & Billing Integrity:** Never log PII, purchase tokens, or advertising IDs. Route all economic mutations through the atomic ledger service using unique idempotency keys.

---

## 7. Git Branching & Conventional Taxonomy

### 7.1 Branching Rules
1. **`main` (Production):** Locked; accepts merges strictly from `release/*` or `hotfix/*`. Direct commits prohibited.
2. **`staging` (Integration & Pre-Release):** Integration branch for verified documentation and features.
3. **Working Branches:** Branched from `staging` (except `hotfix/*` from `main`) using standard prefixes: `docs/*`, `chore/*`, `feature/engine-*`, `feature/data-*`, `feature/ui-*`, `feature/content-*`, `test/*`, `bugfix/*`, `hotfix/*`, `release/*`.

### 7.2 Push, Merge, & Branch Cleanup Protocol
1. Complete implementation on the working branch with 100% passing local verification.
2. Present a structured report (added, fixed, modified, verification evidence) to the user and request explicit approval.
3. Upon approval: `git checkout staging` -> `git merge <branch>` -> `git push origin staging` -> `git branch -d <branch>` (and delete remote branch if pushed), then update Section 8 checklist items to `[x]`.

---

## 8. Master Development Checklist & Traceability Matrix

Checklist legend: `[ ]` pending, `[/]` in progress, `[x]` completed and verified.

### Phase 0: Documentation Foundation, Alignment, & Repository Setup
- [x] `docs/00-convert-prd-gdd` : Converted `PRD v1.7` (25 files) and `GDD v1.1` (41 files) into modular `docs/prd/` and `docs/gdd/`.
- [x] `docs/01-agent-rulebook` : Authored `AGENTS.md` as Operational Rulebook & Architectural Memory Anchor (including Living SSOT + Versioned Delta).
- [x] `docs/02-prd-alignment-patch` : Closed all PRD-GDD consistency findings (`INC-004`, `INC-005`, `INC-008`, `INC-009`, `INC-011`, `INC-012`, `INC-013`).
- [x] `docs/03-master-docs-suite` : Authored and deepened `DVS-003 PDD`, `DVS-004 GEDD`, `DVS-005 TDD`, and `DVS-006 GDS` in unified Formal Business English (`v1.0.0`).
- [x] `docs/04-visual-and-audio-assets` : Produced `85` Renaissance SVG assets (`branding`, `ui`, `covers`, `themes`, `cards`, `49 symbols`) and `22` acoustic WAV files (`14` SFX + `8` BGM phrases).
- [ ] `chore/00-git-and-flutter-init` : Initialize Git (`main` + `staging`), scaffold Flutter project, `flutter_gen_l10n` (EN/ID), and strict `analysis_options.yaml`.

### Phase 1: Sense Engine Core (Pure Dart Domain Layer)
- [ ] `feature/engine-01-prng-and-puzzle-contract` : Versioned deterministic PRNG (SplitMix64), puzzle contract models, and answer validation (`single_tap`, `double_tap`, `sequential_pair`).
- [ ] `feature/engine-02-progression-and-selector` : Experiment state machine, Codex frontier, Milestone Unlock (`F-07`–`F-10`), Quick Play Selector (`F-01`), and anti-repetition.
- [ ] `feature/engine-03-recovery-and-ftue` : FTUE rules (3 stable experiments), free hint (3 wrong), emergency skip (5 wrong), and guided recovery without auto-credit.
- [ ] `feature/engine-04-identity-classifier` : Separation of Performance (`Q`) and Behavioral (`V`, `X`), coverage gate (40/5/3), 24 Mind Personalities classifier (`F-11`–`F-18`), and evolution hysteresis.
- [ ] `feature/engine-05-economy-and-ad-guardrails` : Insight ledger rules (`F-23`–`F-25`), 100/UTC day procedural cap, XP ledger, and Ad Eligibility Gatekeeper (`F-26`).

### Phase 2: Data Layer & Local Persistence (Drift + SQLite)
- [ ] `feature/data-01-drift-schema-and-migrations` : Implement all local SQLite tables with atomic single-commit transactions and idempotency keys.
- [ ] `feature/data-02-pack-loader-and-cli-validator` : Versioned local JSON pack loader, content manifest parser, and CLI validator (ID uniqueness, solver, EN/ID parity).

### Phase 3: UI Foundation, Gate G0 (Internal Concept), & Gate G1 (Internal Alpha)
- [ ] `feature/ui-01-theme-and-canvas-primitives` : Implement *Renaissance* (default), *Nocturne*, *Monochrome* themes and `CustomPainter` for 5 visual primitives.
- [ ] `feature/ui-02-core-play-and-hubs` : Home (*Quick Play CTA*), Experiment Screen, Chronicle, Archive, Compendium, Discovery Journal, and My Mind.
- [ ] `release/g0-concept-prototype` : **Gate G0 (Internal)** — `30` puzzles, `12` templates, 3 paths + core loop validation.
- [ ] `release/g1-alpha-milestone` : **Gate G1 (Internal)** — `150` curated puzzles (Codex I–III), `>=30` templates, FTUE, recovery, Mind Discovery P0, Infinitum prototype, Test Ads + UMP.

### Phase 4: Closed Beta I (G2) & Closed Beta II (G3)
- [ ] `feature/content-01-closed-beta-packs` : Curate `250 (min) – 350 (ideal)` story puzzles (Codex I–V/VII) with `50:30:20` ratio, scaling to `500–700`.
- [ ] `feature/ui-03-daily-infinite-and-share` : Daily Mystery, Infinite Mixed P0, spoiler-free share card (`RenderRepaintBoundary`).
- [ ] `release/g2-closed-beta-1` : **Gate G2 (Closed Beta I)** — Pass P0 acceptance scenarios, Ads-only default (zero forced FTUE ads), retention & crash-free guardrails.
- [ ] `release/g3-closed-beta-2` : **Gate G3 (Closed Beta II)** — `500–700` curated puzzles, P1 modes (*Zen*, *Brain Madness*, *Mastery*, *Mind Journey*, *Challenge Codes*), and Play Billing non-consumable verification (*Remove Forced Ads* & *Atelier*).

### Phase 5: QA Verification, Generator Stress Test, & CI/CD
- [ ] `test/01-acceptance-and-generator-qa` : Automated tests for `AC-001`–`AC-040` and `G-06` generator stress tests (`>=10,000 seeds/template` & `1,000/tier`).
- [ ] `chore/01-cicd-github-actions` : GitHub Actions workflow (`dart format`, `flutter analyze`, `flutter test`, signed AAB build).

### Phase 6: First Public Store Launch (Gate G4 — Full Story & Expansion)
- [ ] `release/g4-public-launch` : **Gate G4 (First Public Launch)** — `1,050` Story Experiments (`21` Codices, `0` *Coming Soon* in main story), `240` templates, `12` Infinitum presets, *Final Enigma*, *The Lost Experiments*, and *Premium Mind Portrait* (100% Zero-Backend / Non-consumable verified).
