# DVS-001 · PRD — Requirements & Acceptance Traceability

| Field | Specification |
| :--- | :--- |
| **Document ID** | `DVS-001 · PRD` |
| **Section** | `04 · Appendices & Traceability — Requirements & Acceptance Traceability` |
| **Document Version** | `v1.0.0` |
| **Status** | `[Locked]` Design Locked · Aligned |
| **References** | `../01-foundations-and-models/03-ux-direction-and-screen-inventory.md`, `../03-operations-and-controls/02-qa-acceptance-and-release-roadmap.md`, `DVS-002 · GDD`, `DVS-005 · TDD` |

---

## 1. Functional Requirements Matrix (`FR-001`–`FR-076`)

Measurable requirements for implementation and QA verification:

| ID | Priority | Feature | Requirement | Acceptance Criteria |
| :--- | :---: | :--- | :--- | :--- |
| `FR-001` | `P0` | Onboarding | Optional intro/tips skippable; locale and flow saved; three story IDs | Offline resume; no automatic solve grant; no mandatory account, payment, or ad. |
| `FR-002` | `P0` | Session resume | Persist frontier, exploration, completion, pending attempt separately; shared campaign | Exact active puzzle and attempts restored; no reroll or duplicate grant. |
| `FR-003` | `P0` | Content load | Read bundled versioned pack | Invalid pack produces safe error without crash or data loss. |
| `FR-004` | `P0` | Puzzle render | Render `9` primitives and adaptive layout | Zero clipping across device matrix. |
| `FR-005` | `P0` | Input | Single tap / double tap / two sequential selections | Valid gesture is never double-processed. |
| `FR-006` | `P0` | Answer validator | Validate by rule/ID | Correct solution -> solved; otherwise -> retry. |
| `FR-007` | `P0` | Feedback | Correct/wrong accompanied by visual and text | Never relies on color alone; wrong answer never deducts balance. |
| `FR-008` | `P0` | Solution reveal | Short explanation + optional details; hybrid continuation manual default | Explanation visible before next/ads; major discoveries not auto-skipped. |
| `FR-009` | `P0` | Hint | Tiered hints, transparent cost/opt-in | Cancel never deducts balance; zero double debits. |
| `FR-010` | `P0` | Skip / reveal | Skip with Insight/ad/free fallback; reveal answer marks unresolved | Chronicle advances local frontier; Quick Play reselects. No milestone, solve, or seal credit before valid solution. |
| `FR-011` | `P0` | Progression | Milestone Unlock, local frontier, replay; `../02-systems-and-specifications/01-knowledge-codices-and-enigma.md` | `3` initial; next at `25/50/75/100` unique solves; replay grants no duplicate first-completion reward. |
| `FR-012` | `P0` | Insight ledger | Atomic earn/spend, balance `>= 0` | Crash mid-commit never duplicates rewards. |
| `FR-013` | `P0` | Mind profile | Opportunity-normalized comparable behavioral evidence and performance; first qualified unique outcome | Defer if missing/comparability insufficient; zero score leaks; no retrospective farming. |
| `FR-014` | `P0` | Mind Identity & achievements | `24` equal types; evolution and gameplay-only achievement catalog | Single active type; identity changes grant nothing; achievements granted exactly once with no overlap reward. |
| `FR-015` | `P0` | Manuscript | Unlock one seal + fragment per `50/50` solved | Skip grants no seal; final solve grants once; progress matches pack. |
| `FR-016` | `P0` | Daily set | `7` fixed-seed daily puzzles; pinned pack/generator version; period key excludes version | Compatible seed reproducible; expired practice grants no rewards; updates cannot duplicate. |
| `FR-017` | `P0` | Streak | One streak increment per UTC date; separate period claim keys | Replay, update, or clock rollback does not duplicate grants. |
| `FR-018` | `P0` | Share | Generate spoiler-free puzzle/result card | Share sheet opens; cancel is not counted as conversion. |
| `FR-019` | `P0` | Rewarded Ads | Opt-in, grant on earn callback | No fill or close without callback: zero fake rewards. |
| `FR-020` | `P0` | Interstitial | Global cap + natural break only; protected moments include explanation, revelation, active timed/Hardcore, Zen session, and Enigma | `5` solved, `120` active seconds since any fullscreen ad, `3`/session, `6`/UTC day; if not ready -> continue; counters persist. |
| `FR-021` | `P1` | Remove Forced Ads | Non-consumable; activated after purchase verification gate | Pending grants no access; restore/revoke online; cached offline. |
| `FR-022` | `P0` | Privacy | Consent + privacy choices | Ads requested only when permitted; offline gameplay continues unaffected. |
| `FR-023` | `P0` | Settings | Audio, haptic, locale, accessibility | Settings persist across relaunch. |
| `FR-024` | `P0` | Reset | Confirm destructive reset | Local progress deleted; paid entitlements retained/restorable. |
| `FR-025` | `P0` | Analytics | Permitted events with minimal data | Offline non-blocking; zero PII in custom payloads. |
| `FR-026` | `P1` | Challenge code | Versioned seed and checksum | Invalid/incompatible code rejected without crash. |
| `FR-027` | `P1 / P2` | Extra modes | *Brain Madness* `P1`, *Zen* `P1`; *Hardcore* and advanced trials `P2`; fixed rules | Pause hides timed puzzle; no paid revive; comparable local records; availability separates unlock. |
| `FR-028` | `P1` (Secrets) / `P2` (Final Enigma `G4`) | Secrets & Final Enigma | Hidden discoveries and final mystery | Unlocks only on valid conditions; never paywalled; Final Enigma active at Gate `G4`. |
| `FR-029` | `P2` | Premium packs | Optional expansion packs | Free core remains intact; billing risk review completed. |
| `FR-030` | `P2` | Cloud save | Evaluate opt-in cross-device backup | Not yet selected; not required for `P0`. |
| `FR-031` | `P0` | `21` Codices | `3` Acts × `7` Codices × `50`; staged content pack | Stable IDs; *Coming Soon* distinct from lock; `350` solved + `7` seals for next Act. |
| `FR-032` | `P0` | Geometric Mind Seals | `24` unique double-ring vector paths and `24` palette IDs | Zero duplicate paths; grayscale distinguishability and `48dp` manually tested pre-release. |
| `FR-033` | `P0` | Mind Evolution | Separate performance and behavior identity; eligible checkpoint, coverage, versioning, hysteresis | Automatic selections are not preference; deduplicated; `>= 40/5` and behavioral coverage; stable across `2` checkpoints; qualified *Infinitum*. |
| `FR-034` | `P0` | Single identity / share | One active identity; `24` equal read-only types; score-free share | Zero collection/lock/rank/rarity or numeric assessment in any player output. |
| `FR-035` | `G4 / P2` | Final Enigma | `1,050` solves + `21` Knowledge Seals + `3` Act Seals + `21` fragments; released finale; `3` sequential stages | All stages valid; no stage skip, ads, identity requirement, IAP, or network; final grant once. |
| `FR-036` | `P0` | Codex Archive | Collect `21` Knowledge + `3` Act + `1` Enigma seals | Each granted once; skip is not solved; `7` valid seals grant the correct Act Seal. |
| `FR-037` | `P0` | Compendium | All `21` Codex and `24` identity details readable | No personality locks/counters; Enigma spoilers gated. |
| `FR-038` | `P0` | Discovery Journal | Mandatory clue per seal, optional secrets separate | `21` mandatory clues available at finale; replay free. |
| `FR-039` | `P1` | Mind Journey | Qualitative Mind Journey plus separate gameplay statistics | Zero assessment charts/scores/rewards for changes; local history persists. |
| `FR-040` | `P0` | Infinitum generator | *Infinite Mixed* generator in soft launch; stable seed; validated template; bounded retry | Available after FTUE; same version/seed yields same puzzle; safe offline fallback. |
| `FR-041` | `P0` | Adaptive difficulty | Eligible untimed presets; independent saved tier; non-overlapping `10` comparable outcomes | `>= 8` first-attempt independent `+1`; `< 5` independent `−1`; clamped; changes next puzzle only; fixed-seed/Zen excluded. |
| `FR-042` | `P1 / P2` | Infinite modes | *Zen* after FTUE `P1`; *Madness* and `8` dimension presets after `25` solves `P1`; *Hardcore* after `100` `P2` | Full access to released presets after Enigma; no paid record advantage; `12` presets total. |
| `FR-043` | `P1` | Mastery | Free fresh Standard Run `50` equivalent variants; Assisted Practice separate | All `50` slots finalized, no rewriting; `>= 45` independent / `50` first try; highest persists; paid retry ineligible. |
| `FR-044` | `P0` | Depth XP | Unique eligible `+10` independent / `+5` assisted; canonical dedup; after Insight cap, XP remains eligible | Zero XP for replay, paid retry, purchase/ad multiplier, or archived practice; Depth `F-21`. |
| `FR-045` | `P1` | Atelier | Unlock/equip cosmetics without modifying clues | Contrast and semantic colors preserved; owned state persists. |
| `FR-046` | `P1` | Extended ad placements | Voluntary rewards under shared caps; Endless Continue deferred | No-fill fallback; idempotent grants; no ad for standard qualification. |
| `FR-047` | `P2` | Native/rewarded interstitial | Gated experiments only | Native labeled; opt-out for automatic reward; shared fullscreen cap. |
| `FR-048` | `P2` | Premium report | Qualitative Portrait/PDF from local data; in-game disclaimer | Free identity intact; zero scores, confidence, radar, or rank even in premium/export. |
| `FR-049` | `P2` | Expansion & bundle | Optional pack, bundle ownership, and consumables | Core intact; verified grants once; online restore / refund handling. |
| `FR-050` | `P0` | Billing release gate | Ads-only default until security approved | Unapproved purchase UI hidden; game playable offline. |
| `FR-051` | `P0` | Infinite content QA | Runtime solver and bounded fallback; `>= 10k` seeds/template AND `>= 1k` cases/supported tier | Unique valid solution, locale/layout valid, deterministic, safe fallback; every tier minimum verified. |
| `FR-052` | `P0` | Identity output privacy | Zero numerical assessment in all player UI, exports, accessibility labels, notifications, or purchase copy | Scan free/premium/all locales and share/PDF; zero visible raw or derived assessment metrics. |
| `FR-053` | `P0` | Positive language | Qualitative identity; equal treatment; neutral unknown/evolution wording | No low/high intelligence, weakness ranking, rarity, or upgrade/downgrade labels. |
| `FR-054` | `P0` | Hybrid casual gameplay | Untimed life-free Chronicle / Quick Play; clear explanation; optional advanced modes | Wrong answer triggers no forced ad or life/Insight loss; unlock and retry work offline. |
| `FR-055` | `P0 / P1` | Mode architecture & achievements | Four hubs, single engine; gameplay-only achievement milestones; advanced routes staged | No duplicate mode engines; no personality rank/reward or overlapping economic grants. |
| `FR-056` | `P0` | Quick Play · Mixed Discovery | Shared campaign selector; primary Home CTA; per-Codex available candidate and unresolved review | Selects only eligible released story IDs; stable tie-break, resumes active puzzle, zero duplicate progress. |
| `FR-057` | `P0` | Anti-repetition | Category/mechanic streak, template cooldown, diversity, and recovery; bounded fallback | Zero deadlocks if valid candidate exists; hard access/validation and unique completion rules never relaxed. |
| `FR-058` | `P0` | Codex content variety | `50:30:20` primary/related/unexpected curated target; `50` stable IDs per full Codex | PDD validates distribution, mechanic mix, difficulty, and unique solvability; no cloned first-time puzzles. |
| `FR-059` | `P0` | Independent Codex save & content availability | Persist frontier, attempts/outcomes, unresolved, and eligible unlock; reconcile staged pack | Switch/restart preserves progress; Alpha `150` / min launch `250` never grants Act completion; `350 + 7` seals required. |
| `FR-060` | `P0` | Narrative independence & campaign handoff | Codex fragments order-independent; Act story bridge at `7` seals; unresolved and exhausted states | Any solve order yields identical single seal/clue grants; campaign complete -> Enigma/Infinitum, never a fake next level. |
| `FR-061` | `P0` | FTUE | `3` stable story experiments; optional tips; first aha `<= 90s` target; zero forced ads | Only valid answers grant story credit; offline, exact resume, and zero blockers. |
| `FR-062` | `P0` | Recovery assistance | Free hint at `3` wrong if not delivered; emergency skip at `5` wrong + basic hint; guided revisit | Skip/reveal is not solved; valid guided solve is assisted; skip alone can later solve independent without first-attempt bonus; re-evaluate milestones. |
| `FR-063` | `P0` | Identity evidence | Qualified untimed unique pool, primary coverage dimension, comparable `V/X/Q`; rolling `50` per dimension/signal | `40` minimum, `5`/dimension, `3` valid opportunities; auto selection is not preference; defer if incomparable; zero raw metrics. |
| `FR-064` | `P0 / P1` | Period reward ledger | Separate daily reward/Mystery/weekly claim types, period independent of pack; archived practice | No duplicate on update/rollback; expired practice grants zero XP/Insight or period grant. |
| `FR-065` | `P0` | Ad budgets | Automatic `3`/session and `6`/day; rewarded `12`/day incl. `5` earn; `>= 30s` opt-in spacing; common fullscreen cooldown | No stacking; global persistent counters; no-fill/decline continues; protected moments enforced. |
| `FR-066` | `P0` | Save disclosure | Explain local-only risks; restore non-consumables online where verified | Confirm deletion; zero promise of cloud, consumable, or history restore. |
| `FR-067` | `P0` | Release gates | Alpha `150`; soft launch `250` minimum / `350` ideal + *Infinite Mixed*; public `500–700`; full `1,050` | *Coming Soon* vs. eligible; `350 + 7` seals for Act; only released acceptance gates block. |
| `FR-068` | `P1` | Quick Play preferences | Optional ease/challenge/resume with shared selector | Default one-tap; never alters puzzle or bypasses frontier. |
| `FR-069` | `P1` | Eternal Manuscript | Group post-game features without a separate engine | Opens after Enigma; no paywall, new personality collection, or additional seals. |
| `FR-070` | `P0` | Audience release gate | Approve target age, consent, ads, and store policy before publishing | Zero ad requests before consent/config eligibility; core offline unaffected. |
| `FR-071` | `P0` | Mind Discovery | Optional `3`-choice offer after FTUE and every `10` new solves at natural breaks via Chronicle / Infinite Mixed | Balanced distinct meaningful opportunities; skip/opt-out carries no penalty; auto choices excluded. |
| `FR-072` | `P0` | Procedural reward cap | `100` eligible procedural Insight solves / UTC day, shared canonical signatures; first solve over cap consumed | XP remains eligible; zero retroactive reward after UTC rollover; replay grants nothing. |
| `FR-073` | `P0 / P1` | Contextual journey | Local progression-aware Home; `<= 1` feature intro per break; welcome-back `7/30` days `P1` | Non-blocking; post-campaign Play Infinitum with unresolved Enigma highlight; no inactivity bonus. |
| `FR-074` | `P0 / P1 / P2` | Special trial rules | `7` trial types per GDD; daily/weekly fixed seed, Mastery `50` equivalents; advanced trials staged | Compatible seed, period expiry, tier-specific local records; no compulsory payment. |
| `FR-075` | `P0` | Completion integrity | Separate episode, first completion, first qualified evidence, and grant records; atomic exactly-once keys | Cross-mode duplicate cannot earn a second reward/evidence; crash restores committed state. |
| `FR-076` | `P0 / P1` | Organic retention & share | Daily reward/streak optional, zero asset loss; opt-in local share; achievement cards `P1`; no `P0` reminders | Share cancel grants nothing; zero raw scores; no energy, battle pass, or paid streak restore. |

`FR-021`, `FR-029`, and `FR-045–050` reference acceptance criteria in `../02-systems-and-specifications/03-economy-monetization-and-commercial.md`. All requirement IDs are preserved.

---

## 2. Traceability · `DVS-002 · GDD` & Formula Registry (`F-01` – `F-32`)

`FR-001–070` are retained; `FR-071–076` render approved requirements testable without expanding product scope. The `40` GDD Acceptance Criteria (`AC-001`–`AC-040`) are mapped by release gate in `../03-operations-and-controls/02-qa-acceptance-and-release-roadmap.md`. Existing route IDs are reused; priority variants must not ship prior to their applicable release gate.

| Formula Range | Domain | PRD Location |
| :--- | :--- | :--- |
| `F-01` – `F-06` | Mixed Discovery Selection Priority & Novelty | `../01-foundations-and-models/02-core-gameplay-and-puzzle-system.md` |
| `F-07` – `F-10` | Codex Milestone Unlock & Completion Progress | `../02-systems-and-specifications/01-knowledge-codices-and-enigma.md` |
| `F-11` – `F-18` | Performance Quality & *Geometria Mentis* Classification | `../02-systems-and-specifications/02-identity-infinitum-and-retention.md` |
| `F-19` – `F-22` | Adaptive Tiers, Knowledge XP, Depth, & Configurations | `../02-systems-and-specifications/02-identity-infinitum-and-retention.md` |
| `F-23` – `F-25` | *Insight* Sources, Sinks, & Wallet Conservation | `../02-systems-and-specifications/03-economy-monetization-and-commercial.md` |
| `F-26` | Automatic Fullscreen Ad Eligibility & Guardrails | `../02-systems-and-specifications/03-economy-monetization-and-commercial.md` |
| `F-27` – `F-30` | Revenue & SKU Margin Simulators | `../02-systems-and-specifications/03-economy-monetization-and-commercial.md` |
| `F-31` – `F-32` | Cohort Retention & Ad ARPDAU | `../03-operations-and-controls/01-technical-architecture-and-analytics.md` |
