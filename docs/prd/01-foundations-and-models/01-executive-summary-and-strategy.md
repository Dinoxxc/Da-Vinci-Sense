# DVS-001 · PRD — Executive Summary & Strategy

| Field | Specification |
| :--- | :--- |
| **Document ID** | `DVS-001 · PRD` |
| **Section** | `01 · Foundations & Models — Executive Summary & Strategy` |
| **Document Version** | `v1.0.0` |
| **Status** | `[Locked]` Design Locked · Aligned |
| **References** | `../00-governance/00-document-control.md`, `02-core-gameplay-and-puzzle-system.md`, `../02-systems-and-specifications/02-identity-infinitum-and-retention.md`, `DVS-002 · GDD` |

---

## 1. Product Overview

One product, one philosophy: *Observe. Think. Discover.*

**Da Vinci Sense** is a *Hybrid Casual Puzzle* built on mystery, logic, and visual perception: casual controls, deep progression, and optional challenges for advanced players. Players may select a Codex freely or jump directly into play via **Quick Play (Mixed Discovery)**; both paths share the same campaign. Milestones unlock new options before a single Codex is completed. Players collect *Insight*, discover one active *Mind Personality* free of public scores, and unlock fragments of *The Lost Manuscript*. Renaissance inspiration serves as the artistic identity rather than mandatory historical trivia.

---

## 2. Product at a Glance

| Metric | Value | Description |
| :--- | :--- | :--- |
| **Story Acts** | `3` | Seven Codices per Act. |
| **Codices** | `21` | `50` Story Experiments per Codex. |
| **Story Experiments** | `1,050` | Full story content target. |
| **Challenges** | Unlimited | *Infinitum* and procedural mastery without designed-level limits. |
| **Mind Personalities** | `24` | One active identity; `8` dimensions × `3` orientations. |
| **Collectible Seals** | `25` | `21` Knowledge Seals + `3` Act Seals + `1` Enigma Seal. |
| **Unique Symbols** | `49` | `25` Collectible Seals + `24` Personality Seals. |
| **Final Enigma** | `1` | Final G4 mystery unlocked after full campaign, `21` Knowledge Seals, `3` Act Seals, and `21` fragments. |
| **Puzzle Templates** | `240` | Long-term portfolio target, not the launch template count. |
| **Visual Primitives** | `9` | Geometry, letters, numbers, color, typography, symbols, graphs, scales, rhythm. |
| **Tap Controls** | `1–2` | Single tap or double tap; zero mandatory swipes. |
| **Dedicated Game Servers** | `0` | Core gameplay executes locally on-device. |

---

## 3. Product Specifications

| Attribute | Decision / Proposal |
| :--- | :--- |
| **Title** | Da Vinci Sense *(working title; requires trademark clearance)* |
| **Genre** | Hybrid Casual Puzzle · Mystery Brain Puzzle / Mind Tricks / Logic |
| **Tagline** | *Think Beyond the Obvious.* |
| **Platform** | Android / Google Play first; iOS following validation |
| **Business Model** | Free-to-play; Ads as primary revenue source; optional IAP following billing gate |
| **Mode** | Singleplayer, offline-first, accountless |
| **Languages** | `EN` and `ID` as initial targets; concise prompts |
| **Orientation** | Portrait; `360 × 800 dp` design reference frame |
| **Document Owner** | Product / Game Design; approver TBD |
| **Status** | `v1.0.0` *(Historic PRD `v1.7` GDD Alignment Edition)*; design baseline locked 18 November 2026; implementation, calibration, and commercial gates pending |
| **Campaign Progression** | Semi-linear exploration; `3` initial Codices per Act, `+1` per `25` unique solves (max `7`); Quick Play as primary Home CTA |

---

## 4. Product Constraints

### 4.1 Core Gameplay & Connectivity

Singleplayer and offline-first, with zero dedicated game servers and no network requirement to complete primary levels. Real-time multiplayer is not supported.

### 4.2 Interaction & Visual Assets

Mandatory drag/swipe controls, character sprites, and 3D models are strictly prohibited.

### 4.3 Online Services

Advertising and in-app purchases require online services. Core gameplay access remains fully available offline.

---

## 5. Strategic Positioning & Target Segments

The product strategy establishes curiosity as the primary reason to play, and challenge as the primary reason to share.

| Segment | Motivation | Experience |
| :--- | :--- | :--- |
| **Casual** | Passing time; short sessions | Chronicle, Daily Mystery, Infinite Zen; free of mandatory timers or lives |
| **Midcore** | Progression, collection, discovery | Archive, Compendium, Identity, Achievements |
| **Hardcore** | Mastery and personal records | Infinitum, Mastery Trial, The Impossible |
| **Social Challengers *(Cross-Segment)*** | Share discoveries and challenge friends | Spoiler-free cards and offline challenge codes; no multiplayer |

---

## 6. Design Principles

| Principle | Mandate |
| :--- | :--- |
| **Observe** | The screen is a clue, not mere decoration. |
| **Think** | Answers require deductive reasoning, not random guessing. |
| **Discover** | Every solution reveals an explanation or secret. |
| **Master** | Gameplay progression is visible; identity remains free of scores, ranks, and IQ claims. |
| **Share** | Puzzles are easily shareable without spoilers. |
| **Respect** | Advertisements never disrupt gameplay flow; offline mode remains fully intact. |

---

## 7. Differentiation & Non-Goals

Product differentiation rests on an editorial Renaissance aesthetic, UI-aware puzzles, mystery-driven progression, and an accountless sharing mechanism. While the *Hybrid Casual Puzzle* direction is locked, market audits, trademark clearance, and playtests have not yet validated uniqueness in-market. Non-goals include heavy graphics, lengthy dialogue-driven narratives, and numerical scores that could be construed as clinical intelligence assessments.

---

## 8. Eight Product Pillars

| Pillar | Core Mandate |
| :--- | :--- |
| **Experiment** | Solve the unknown. |
| **Knowledge** | Collect the Codices. |
| **Identity** | Discover one active mind. |
| **Enigma** | Reveal the final truth. |
| **Discovery** | Find hidden clues. |
| **Mastery** | Improve through practice. |
| **Challenge** | Personal and shareable seeded runs. |
| **Expression** | Customize the experience, not the identity. |

*Easy to play. Difficult to master. Infinite to explore.* Player segments represent need hypotheses rather than rigid player classes or tiers. Every player uses the exact same controls; depth emerges from puzzle rules rather than increasingly complex gestures. Identity has no rank.
