# DVS-002 · GDD — Game Overview, Philosophy & Pillars

| Field | Specification |
| :--- | :--- |
| **Document ID** | `DVS-002 · GDD` |
| **Section** | `01 · Foundations & Models — Game Overview, Philosophy & Pillars` |
| **Document Version** | `v1.0.0` |
| **References** | `DVS-001 · PRD` (`§01–09`, `§14–18`, `§21`) · `FR-053`, `FR-054`, `FR-055` |

---

## 1. Core Identity & Scope Summary (Chapter 01)

*Finite Story. Infinite Knowledge. Equal Minds.* **Da Vinci Sense** is a hybrid-casual puzzle application centered on philosophical mystery and deductive reasoning, engineered for both brief sessions and sustained exploration.

| Metric | Target Value | Scope Notes |
| :--- | :--- | :--- |
| **Story Experiments** | `1,050` | `21` Codices × `50` experiments |
| **Template Target** | `240` | Across `15` puzzle categories |
| **Mind Personalities** | `24` | Strictly equal qualitative identities, not rankings |
| **Infinitum Presets** | `12` | Procedural, unlimited replayability |
| **Collectible Seals** | `25` | `21` Knowledge + `3` Act + `1` Enigma |
| **Premium Puzzles** | `625` | Optional content, conditional IAP |

### 1.1 Product Contract

| Attribute | Design Baseline |
| :--- | :--- |
| **Platform** | Android-first; portrait orientation; `EN` / `ID` localization |
| **Audience** | General audience `13+` proposed; store rating/age declaration pending final determination |
| **Connectivity** | Offline-first gameplay; network connectivity required solely for optional services |
| **Business Model** | Free main story; ads-first; conditional IAP following verification gate |
| **Interaction** | Single tap, double tap, pair / sequential selection |
| **Art Direction** | Renaissance Minimalism; geometric illustration, typography, and restrained motion |
| **Exclusions** | Multiplayer, global leaderboards, mandatory login, energy systems, battle passes, and power advantages |
| **Release Strategy** | Staged content; `P0` targets `250–350` story puzzles plus Infinite Mixed |

The GDD establishes the player experience contract and gameplay rules. The PDD governs puzzle production, the GEDD defines economic parameters, the TDD specifies technical implementation, and the GDS defines visual assets and UI specifications. Any material scope change must undergo formal PRD review. The absence of a dedicated gameplay server does not imply that advertisement delivery or purchase verification can execute offline.

### 1.2 Acceptance Intent

New players must be able to understand and play the core gameplay loop without an account, advertisements, or in-app purchases.

---

## 2. Game Design Philosophy (Chapter 02)

The application must never feel like an IQ test or an academic examination. Every puzzle is designed as a compact intellectual discovery.

| Promise | Design Rule | Anti-Pattern |
| :--- | :--- | :--- |
| **Curiosity** | Concise instructions, varied mechanics, and optional hidden discoveries | Arbitrary answers or ambiguous instructions |
| **Satisfaction** | Immediate correctness feedback followed by a concise explanation | Interstitial advertisements placed between answer submission and explanation |
| **Anticipation** | Mixed Discovery sequencing and guided recovery puzzles | Dozens of identical puzzles presented consecutively |
| **Attachment** | Qualitative Mind Identity and a structured knowledge archive | Personality rarity tiers or comparative rankings |
| **Accomplishment** | Meaningful milestones with optional mastery | Paywalls, forced daily streaks, or loss of permanent progress |

### 2.1 Product Design Priorities

Fairness and clarity take precedence over artificial difficulty. Progression remains accessible without payment; intentional resets are strictly distinct from losing progress due to failure. The product makes zero clinical claims and provides no intelligence scoring. Player retention is earned through intellectual curiosity rather than mandatory daily obligations.

### 2.2 Acceptance Intent

Every puzzle must possess an explainable solution rationale, and players must always be able to continue playing free of charge.

---

## 3. Player Archetypes & Motivation (Chapter 03)

The player lifecycle is non-linear. Distinct motivations naturally guide players toward different hubs without segregating users into rigid player classes.

| Archetype | Core Need | Entry / Long-Term Goal |
| :--- | :--- | :--- |
| **Casual** | Passing time | Quick Play -> Infinite Mixed |
| **Relaxed** | Calm, unhurried pace | Zen Mind |
| **Explorer** | Novelty and hidden secrets | Discovery Journal |
| **Story** | Uncovering the manuscript mystery | Chronicle -> Enigma |
| **Collector** | Completing the knowledge collection | `25` Seals |
| **Completionist** | High completion standards | Mastery / Perfected |
| **Competitive** | Personal best records | Brain Madness / Hardcore |
| **Identity Explorer** | Self-expression and reflection | My Mind / Mind Journey |
| **Creative** | Visual personalization | Atelier |
| **Long-Term** | Uncapped progression | Depth of Knowledge |

### 3.1 Session Design Targets

| Session Type | Target Duration | Expected Scope |
| :--- | :--- | :--- |
| **Micro** | `30–60s` | `1–2` puzzles; player may exit at any time |
| **Casual** | `5–10m` | `5–15` puzzles, depending on difficulty tier |
| **Deep** | `15–30m+` | Extended exploration, trials, and mastery pursuit |

These durations represent experiential targets rather than enforced session limits. Feature prompts and transitions must respect natural breaks; the system must never force players to switch hubs.

### 3.2 Acceptance Intent

Players must be able to access and enjoy Infinite Mixed without completing the Story Campaign or pursuing a Mind Identity.

---

## 4. Game Design Pillars (Chapter 04)

Eight cohesive pillars unify the player experience without requiring eight separate game engines.

| Pillar | Core Mechanic | Player-Facing Outcome |
| :--- | :--- | :--- |
| **Experiment** | Observe, think, tap, and read explanation | Intellectual "aha" moment |
| **Knowledge** | `21` Codices across `3` Acts | Collectible Seals and manuscript fragments |
| **Identity** | Behavioral evidence paired with performance support | Single active qualitative identity |
| **Enigma** | Three-stage campaign finale | Narrative revelation and Enigma Seal |
| **Discovery** | Mixed selection and hidden secrets | Non-linear exploration paths |
| **Mastery** | Equivalent mastery trials | Highest earned mastery status |
| **Challenge** | Time, streak, and seeded challenge sets | Personal best records |
| **Expression** | Visual cosmetics and opt-in sharing | Personalization without gameplay power |

### 4.1 Five Progression Axes

| Axis | Finite? | Persistence Rule |
| :--- | :--- | :--- |
| **Story** | Yes | Valid unique solves only |
| **Collection** | Yes | `25` seals, granted once |
| **Identity** | Dynamic, unranked | Qualitative evolution |
| **Mastery** | Yes | Highest earned status retained |
| **Depth** | Unlimited | Earned XP; linear progression |

All four primary hubs (Chronicle, Infinitum, Trials, and The Lost Experiments) operate on the unified *Sense Engine*. Only rule configurations, content sources, eligible outcomes, and progression objectives differ across hubs.

### 4.2 Acceptance Intent

No gameplay power advantage shall ever be granted by Mind Personality, visual cosmetics, or Depth of Knowledge.
