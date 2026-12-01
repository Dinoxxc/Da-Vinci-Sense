# DVS-002 · GDD — Risk, Decision Register & References

| Field | Specification |
| :--- | :--- |
| **Document ID** | `DVS-002 · GDD` |
| **Section** | `04 · Appendices & Traceability — Risk, Decision Register & References` |
| **Document Version** | `v1.0.0` |
| **References** | `DVS-001 · PRD`, `DVS-002 · GDD` (`221` Approved Entries, `INC-001`–`INC-015`), `DVS-003 · PDD`, `DVS-004 · GEDD`, `DVS-005 · TDD` |

---

## 1. Decision Register (`DD-001`–`DD-221`)

This register documents `221` approved design decisions (`221 / 221` entries). Final alignment entries (`DD-207`–`DD-221`) refine earlier entries where they overlap. Proposed balancing values remain provisional until empirically validated.

| ID | Discussion | Decision | Approved Value | Status |
| :--- | :--- | :--- | :--- | :--- |
| `DD-001` | Core Gameplay & Interaction | Puzzle session | Unlimited | Approved decision |
| `DD-002` | Core Gameplay & Interaction | Main story timer | No timer | Approved decision |
| `DD-003` | Core Gameplay & Interaction | Onboarding | `3` varied story puzzles | Approved decision |
| `DD-004` | Core Gameplay & Interaction | Homepage primary action | Quick Play | Approved decision |
| `DD-005` | Core Gameplay & Interaction | Correct answer feedback | Short explanation + optional details | Approved decision |
| `DD-006` | Core Gameplay & Interaction | Continuation | Hybrid · manual default | Approved decision |
| `DD-007` | Core Gameplay & Interaction | Wrong answer penalty (story) | No penalty | Approved decision |
| `DD-008` | Core Gameplay & Interaction | Recovery assistance | Free guided solution | Approved decision |
| `DD-009` | Core Gameplay & Interaction | Performance comparison | Personal gameplay records only | Approved decision |
| `DD-010` | Campaign & Codex Progression | Internal Codex Progression | Sequential with free revisit | Approved decision |
| `DD-011` | Campaign & Codex Progression | Experiment Selection | Manual Codex + Quick Play | Approved decision |
| `DD-012` | Campaign & Codex Progression | Resume Behaviour | Restore exact active puzzle | Approved decision |
| `DD-013` | Campaign & Codex Progression | Experiment Replay | Unlimited, no duplicate completion rewards | Approved decision |
| `DD-014` | Campaign & Codex Progression | Final Codex Trial | Experiment `50` · themed challenge | Approved decision |
| `DD-015` | Campaign & Codex Progression | Codex Completion | `50` unique valid solves | Approved decision |
| `DD-016` | Campaign & Codex Progression | Mastery Requirement | Optional, not required for story | Approved decision |
| `DD-017` | Campaign & Codex Progression | Act Completion | `350` solves + `7` Knowledge Seals | Approved decision |
| `DD-018` | Campaign & Codex Progression | Act Transition | Narrative bridge, no additional puzzle | Approved decision |
| `DD-019` | Campaign & Codex Progression | Narrative Order | Order-independent fragments | Approved decision |
| `DD-020` | Campaign & Codex Progression | Unresolved Puzzle Queue | New puzzles first, then recovery queue | Approved decision |
| `DD-021` | Campaign & Codex Progression | Recovery Sessions | Free guided assistance | Approved decision |
| `DD-022` | Campaign & Codex Progression | Collection Rewards | One-time grant per milestone | Approved decision |
| `DD-023` | Campaign & Codex Progression | Released Content Boundary | Coming Soon + redirect to available modes | Approved decision |
| `DD-024` | Campaign & Codex Progression | Final Enigma | Three-stage challenge | Approved decision |
| `DD-025` | Dynamic Puzzle Selection & Difficulty | Difficulty System | `10` difficulty tiers | Approved decision |
| `DD-026` | Dynamic Puzzle Selection & Difficulty | Campaign Difficulty | Curated wave progression | Approved decision |
| `DD-027` | Dynamic Puzzle Selection & Difficulty | Difficulty Distribution | Act-based distribution with recovery puzzles | Approved decision |
| `DD-028` | Dynamic Puzzle Selection & Difficulty | Quick Play Selection | Dynamic weighted selection — PRD `F-01` to `F-06` | Approved decision |
| `DD-029` | Dynamic Puzzle Selection & Difficulty | Selection Weights | `30:25:20:15:10` | Approved decision |
| `DD-030` | Dynamic Puzzle Selection & Difficulty | Selection Tie-break | Lowest Global Experiment ID | Approved decision |
| `DD-031` | Dynamic Puzzle Selection & Difficulty | Puzzle Content Composition | `50:30:20` | Approved decision |
| `DD-032` | Dynamic Puzzle Selection & Difficulty | Anti-Repetition | Enabled with bounded fallback | Approved decision |
| `DD-033` | Dynamic Puzzle Selection & Difficulty | Category & Mechanic Streak | Maximum `2` when feasible | Approved decision |
| `DD-034` | Dynamic Puzzle Selection & Difficulty | Template Cooldown | `15` campaign episodes | Approved decision |
| `DD-035` | Dynamic Puzzle Selection & Difficulty | Category Diversity | Minimum `4` per `10` episodes when feasible | Approved decision |
| `DD-036` | Dynamic Puzzle Selection & Difficulty | Hard Difficulty Threshold | Act `I >= 4`, Act `II >= 6`, Act `III >= 8` | Approved decision |
| `DD-037` | Dynamic Puzzle Selection & Difficulty | Recovery Difficulty | Enabled after hard streak or non-solve streak | Approved decision |
| `DD-038` | Dynamic Puzzle Selection & Difficulty | Quick Play Preferences | Optional · `P1` | Approved decision |
| `DD-039` | Dynamic Puzzle Selection & Difficulty | Adaptive Difficulty | Eligible Infinitum presets only | Approved decision |
| `DD-040` | Dynamic Puzzle Selection & Difficulty | Adaptive Evaluation | Every `10` unique comparable outcomes, non-overlapping | Approved decision |
| `DD-041` | Dynamic Puzzle Selection & Difficulty | Adaptive Threshold | Increase `>= 80%` first-attempt independent; decrease `< 50%` independent | Approved decision |
| `DD-042` | Dynamic Puzzle Selection & Difficulty | Adaptive Difficulty Persistence | Independent per preset | Approved decision |
| `DD-043` | Dynamic Puzzle Selection & Difficulty | Procedural Novelty | Structural and mechanic variation prioritized | Approved decision |
| `DD-044` | Dynamic Puzzle Selection & Difficulty | Generator Validation | Solver validation · maximum `20` attempts · validated fallback | Approved decision |
| `DD-045` | Dynamic Puzzle Selection & Difficulty | Fixed Seed Difficulty | Non-adaptive | Approved decision |
| `DD-046` | Dynamic Puzzle Selection & Difficulty | Player-facing Difficulty | Neutral labels, no intelligence ranking | Approved decision |
| `DD-047` | Mind Identity & Personality Mechanics | Identity Architecture | `8` dimensions x `3` orientations | Approved decision |
| `DD-048` | Mind Identity & Personality Mechanics | Mind Personalities | `24` equally valid identities | Approved decision |
| `DD-049` | Mind Identity & Personality Mechanics | Active Identity | Single active personality | Approved decision |
| `DD-050` | Mind Identity & Personality Mechanics | Personality Philosophy | Personality without Hierarchy | Approved decision |
| `DD-051` | Mind Identity & Personality Mechanics | Assessment Architecture | Separate Performance & Identity Engines | Approved decision |
| `DD-052` | Mind Identity & Personality Mechanics | Identity Weights | `50%` preference · `30%` exploration · `20%` performance | Approved decision |
| `DD-053` | Mind Identity & Personality Mechanics | Performance Weights | `40:30:15:15` with missing-factor normalization | Approved decision |
| `DD-054` | Mind Identity & Personality Mechanics | Behavioral Evidence | Opportunity-normalized voluntary choices | Approved decision |
| `DD-055` | Mind Identity & Personality Mechanics | Assessment Pool | Qualified unique campaign & Infinitum outcomes | Approved decision |
| `DD-056` | Mind Identity & Personality Mechanics | Puzzle Dimension Mapping | Weighted dimensions + one primary coverage dimension | Approved decision |
| `DD-057` | Mind Identity & Personality Mechanics | First Revelation | `40` unique outcomes · `5` per dimension · `3` valid behavioral opportunities per dimension | Approved decision |
| `DD-058` | Mind Identity & Personality Mechanics | Pre-revelation States | The Unknown & The Awakening Mind | Approved decision |
| `DD-059` | Mind Identity & Personality Mechanics | Mind Discovery | Optional, `3` choices, every `10` new solves at natural breaks | Approved decision |
| `DD-060` | Mind Identity & Personality Mechanics | Evaluation Checkpoint | Every `25` eligible outcomes or Codex completion with new evidence | Approved decision |
| `DD-061` | Mind Identity & Personality Mechanics | Assessment Window | Latest `50` outcomes / opportunities per dimension per signal | Approved decision |
| `DD-062` | Mind Identity & Personality Mechanics | Orientation Classification | Exclude primary dimension from orientation mean | Approved decision |
| `DD-063` | Mind Identity & Personality Mechanics | Evolution Hysteresis | `3`-point margin · same candidate in `2` consecutive eligible checkpoints | Approved decision |
| `DD-064` | Mind Identity & Personality Mechanics | Tie-breaking | Retain incumbent, otherwise catalogue order | Approved decision |
| `DD-065` | Mind Identity & Personality Mechanics | Score Visibility | Internal only · no UI, export or player telemetry scores | Approved decision |
| `DD-066` | Mind Identity & Personality Mechanics | Personality Collection | Disabled | Approved decision |
| `DD-067` | Mind Identity & Personality Mechanics | Evolution Rewards | Disabled | Approved decision |
| `DD-068` | Mind Identity & Personality Mechanics | Mind Journey | Qualitative, private local history | Approved decision |
| `DD-069` | Mind Identity & Personality Mechanics | Premium Mind Portrait | Qualitative interpretation & personalization | Approved decision |
| `DD-070` | Mind Identity & Personality Mechanics | Gameplay Advantage | None | Approved decision |
| `DD-071` | Mind Identity & Personality Mechanics | Post-game Identity Assessment | Continuous through qualified Infinitum | Approved decision |
| `DD-072` | Narrative, Lore & Final Enigma | Narrative Genre | Philosophical Mystery | Approved decision |
| `DD-073` | Narrative, Lore & Final Enigma | Narrative World | Fictional Renaissance-inspired universe | Approved decision |
| `DD-074` | Narrative, Lore & Final Enigma | Main Story | The Lost Manuscript | Approved decision |
| `DD-075` | Narrative, Lore & Final Enigma | Player Role | The Seeker | Approved decision |
| `DD-076` | Narrative, Lore & Final Enigma | Storytelling | Fragmented, order-independent | Approved decision |
| `DD-077` | Narrative, Lore & Final Enigma | Narrative Presentation | Minimal text, geometric illustrations, skippable transitions | Approved decision |
| `DD-078` | Narrative, Lore & Final Enigma | Mandatory Fragments | `21` · one per completed Codex | Approved decision |
| `DD-079` | Narrative, Lore & Final Enigma | Fragment Structure | Philosophy + geometric clue | Approved decision |
| `DD-080` | Narrative, Lore & Final Enigma | Discovery Journal | Automatic, permanent, offline access | Approved decision |
| `DD-081` | Narrative, Lore & Final Enigma | Optional Hidden Discoveries | Enabled, never required for ending | Approved decision |
| `DD-082` | Narrative, Lore & Final Enigma | Final Enigma Structure | Three sequential stages | Approved decision |
| `DD-083` | Narrative, Lore & Final Enigma | Trial of Knowledge | Three manuscript reconstructions | Approved decision |
| `DD-084` | Narrative, Lore & Final Enigma | Trial of Identity | Eight dimension-based mini-puzzles · free order | Approved decision |
| `DD-085` | Narrative, Lore & Final Enigma | The Revelation | Combined clue-based unique solution | Approved decision |
| `DD-086` | Narrative, Lore & Final Enigma | Final Enigma Assistance | Free guidance · unlimited retry · no stage skip | Approved decision |
| `DD-087` | Narrative, Lore & Final Enigma | Final Enigma Monetization | Free · no advertising interruptions | Approved decision |
| `DD-088` | Narrative, Lore & Final Enigma | Final Enigma Assessment | Excluded from personality scoring | Approved decision |
| `DD-089` | Narrative, Lore & Final Enigma | Ending Structure | Single open-ended ending | Approved decision |
| `DD-090` | Narrative, Lore & Final Enigma | Personalized Epilogue | Qualitative variation · neutral fallback | Approved decision |
| `DD-091` | Narrative, Lore & Final Enigma | Enigma Seal | One-time completion grant | Approved decision |
| `DD-092` | Narrative, Lore & Final Enigma | Post-game Narrative | The Eternal Manuscript | Approved decision |
| `DD-093` | Narrative, Lore & Final Enigma | Narrative Production | Asset-light · reusable geometric illustrations | Approved decision |
| `DD-094` | Infinitum & Special Game Modes | Gameplay Architecture | `4` hubs · single puzzle engine | Approved decision |
| `DD-095` | Infinitum & Special Game Modes | Infinitum Architecture | `12` presets · unlimited gameplay | Approved decision |
| `DD-096` | Infinitum & Special Game Modes | Infinite Mixed Access | After FTUE · `P0` | Approved decision |
| `DD-097` | Infinitum & Special Game Modes | Preset Unlock | Progressive · `25`/`100` story solves · full access after Enigma | Approved decision |
| `DD-098` | Infinitum & Special Game Modes | Dimension Presets | `8` primary-dimension filters | Approved decision |
| `DD-099` | Infinitum & Special Game Modes | Infinite Mixed Difficulty | Adaptive | Approved decision |
| `DD-100` | Infinitum & Special Game Modes | Dimension Difficulty | Adaptive independently per preset | Approved decision |
| `DD-101` | Infinitum & Special Game Modes | Brain Madness | `60` active seconds · fixed tier · `+1` per solve | Approved decision |
| `DD-102` | Infinitum & Special Game Modes | Brain Madness Continuation | Automatic · explanation in post-run review | Approved decision |
| `DD-103` | Infinitum & Special Game Modes | Brain Madness Retry | Free fresh run · optional assisted practice | Approved decision |
| `DD-104` | Infinitum & Special Game Modes | Zen Mind | Manual difficulty · no timer or failure | Approved decision |
| `DD-105` | Infinitum & Special Game Modes | Zen Advertising | No forced interstitial during session | Approved decision |
| `DD-106` | Infinitum & Special Game Modes | Infinite Hardcore | One mistake or skip ends run · no paid revive | Approved decision |
| `DD-107` | Infinitum & Special Game Modes | Hardcore Difficulty | Fixed tier per run | Approved decision |
| `DD-108` | Infinitum & Special Game Modes | Personal Records | Local · mode and difficulty specific | Approved decision |
| `DD-109` | Infinitum & Special Game Modes | Daily Mystery | `7` deterministic puzzles per UTC day | Approved decision |
| `DD-110` | Infinitum & Special Game Modes | Weekly Enigma | `14` deterministic puzzles per ISO UTC week | Approved decision |
| `DD-111` | Infinitum & Special Game Modes | Periodic Rewards | One-time period claim · independent of content version | Approved decision |
| `DD-112` | Infinitum & Special Game Modes | Expired Period | Archived practice · no retroactive period reward | Approved decision |
| `DD-113` | Infinitum & Special Game Modes | Daily Streak | Daily completion · no missed-day asset penalty | Approved decision |
| `DD-114` | Infinitum & Special Game Modes | Memory Chamber | `10` puzzles · observe, remember, recall | Approved decision |
| `DD-115` | Infinitum & Special Game Modes | The Impossible | `10` puzzles · Tier `8–10` · after Act `II` | Approved decision |
| `DD-116` | Infinitum & Special Game Modes | Mind Training | `10`-puzzle practice sets across `8` dimensions | Approved decision |
| `DD-117` | Infinitum & Special Game Modes | Challenge Code | Versioned deterministic payload · checksum · offline | Approved decision |
| `DD-118` | Infinitum & Special Game Modes | Premium Expansions | Independent progress · no core story advantage | Approved decision |
| `DD-119` | Infinitum & Special Game Modes | Reward Eligibility | Unique eligible completions only | Approved decision |
| `DD-120` | Infinitum & Special Game Modes | Mind Assessment Eligibility | Qualified Chronicle & eligible untimed Infinitum | Approved decision |
| `DD-121` | Infinitum & Special Game Modes | Procedural Insight Cap | `100` eligible solves per UTC day · unlimited play | Approved decision |
| `DD-122` | Infinitum & Special Game Modes | Endless Continue Placement | Deferred until valid use case | Approved decision |
| `DD-123` | Infinitum & Special Game Modes | Release Strategy | Staged `P0`–`P2` · Zen target `P1` | Approved decision |
| `DD-124` | Mastery, Achievements & Post-game | Progression Architecture | Five independent progression pillars | Approved decision |
| `DD-125` | Mastery, Achievements & Post-game | Codex Mastery | Completed · Mastered · Perfected | Approved decision |
| `DD-126` | Mastery, Achievements & Post-game | Mastery Trial | `50` equivalent Experiments in one fresh run | Approved decision |
| `DD-127` | Mastery, Achievements & Post-game | Equivalent Variants | Same mechanic and tier · different parameters and signatures | Approved decision |
| `DD-128` | Mastery, Achievements & Post-game | Mastered Requirement | At least `45/50` independent solves | Approved decision |
| `DD-129` | Mastery, Achievements & Post-game | Perfected Requirement | `50/50` first-attempt independent solves | Approved decision |
| `DD-130` | Mastery, Achievements & Post-game | Mastery Evaluation | All `50` slots finalized · no outcome rewriting | Approved decision |
| `DD-131` | Mastery, Achievements & Post-game | Mastery Access | Optional · free fresh runs | Approved decision |
| `DD-132` | Mastery, Achievements & Post-game | Mastery Persistence | Highest earned status permanent | Approved decision |
| `DD-133` | Mastery, Achievements & Post-game | Mastery Assistance | Allowed · assisted slots not independent | Approved decision |
| `DD-134` | Mastery, Achievements & Post-game | Mastery Paid Retry | Practice only · no standard mastery credit | Approved decision |
| `DD-135` | Mastery, Achievements & Post-game | Mastery Rewards | Proposed `+50` Mastered · `+100` Perfected · one-time cumulative | Approved decision |
| `DD-136` | Mastery, Achievements & Post-game | Knowledge XP | Independent `+10` · assisted `+5` | Approved decision |
| `DD-137` | Mastery, Achievements & Post-game | XP Eligibility | Unique eligible solves · no paid retry or replay | Approved decision |
| `DD-138` | Mastery, Achievements & Post-game | XP Monetization | No purchase or ad multiplier | Approved decision |
| `DD-139` | Mastery, Achievements & Post-game | Depth Formula | `1 + floor(XP / 1000)` | Approved decision |
| `DD-140` | Mastery, Achievements & Post-game | Maximum Depth | Unlimited · linear progression | Approved decision |
| `DD-141` | Mastery, Achievements & Post-game | Achievement Architecture | `6` categories · `24` proposed initial achievements | Approved decision |
| `DD-142` | Mastery, Achievements & Post-game | Achievement Rewards | `+25` standard · automatic · no overlapping milestone grant | Approved decision |
| `DD-143` | Mastery, Achievements & Post-game | Achievement Restrictions | No paid or personality evolution achievements | Approved decision |
| `DD-144` | Mastery, Achievements & Post-game | Knowledge Collection | `25` collectible seals · `49` core symbols | Approved decision |
| `DD-145` | Mastery, Achievements & Post-game | Earned Cosmetics | Milestone-based · visual only | Approved decision |
| `DD-146` | Mastery, Achievements & Post-game | Personal Records | Local · comparable mode and difficulty records | Approved decision |
| `DD-147` | Mastery, Achievements & Post-game | Post-game Structure | The Eternal Manuscript · reuse existing systems | Approved decision |
| `DD-148` | Mastery, Achievements & Post-game | Post-game Access | After Final Enigma · no payment or mastery requirement | Approved decision |
| `DD-149` | Mastery, Achievements & Post-game | Progression Advantages | No gameplay power or intelligence ranking | Approved decision |
| `DD-150` | Player Journey & Retention | Retention Philosophy | Organic retention · curiosity-driven | Approved decision |
| `DD-151` | Player Journey & Retention | Retention Architecture | Micro · session · return · lifetime loops | Approved decision |
| `DD-152` | Player Journey & Retention | Player Lifecycle | Non-linear, multiple player motivations | Approved decision |
| `DD-153` | Player Journey & Retention | FTUE Target | First aha moment within `90` seconds | Approved decision |
| `DD-154` | Player Journey & Retention | FTUE Content | `3` varied story experiments from initial Codices | Approved decision |
| `DD-155` | Player Journey & Retention | Feature Introduction | Progressive · maximum one introduction per natural break | Approved decision |
| `DD-156` | Player Journey & Retention | Homepage Architecture | Quick Play primary · contextual recommendations | Approved decision |
| `DD-157` | Player Journey & Retention | Post-campaign Primary Action | Play Infinitum · highlight unfinished Enigma | Approved decision |
| `DD-158` | Player Journey & Retention | Recommendation Engine | Local, progression-aware, non-blocking | Approved decision |
| `DD-159` | Player Journey & Retention | Goal Architecture | Short, medium, long-term and unlimited goals | Approved decision |
| `DD-160` | Player Journey & Retention | Daily Retention | Daily Mystery, daily reward and optional streak | Approved decision |
| `DD-161` | Player Journey & Retention | Weekly Retention | Weekly Enigma · no mandatory participation | Approved decision |
| `DD-162` | Player Journey & Retention | Missed-day Policy | No loss of permanent assets or achievements | Approved decision |
| `DD-163` | Player Journey & Retention | Reactivation | Welcome-back experience after `7`/`30` days | Approved decision |
| `DD-164` | Player Journey & Retention | Returning Player Rewards | No special inactivity bonus | Approved decision |
| `DD-165` | Player Journey & Retention | Organic Virality | Puzzle, identity, result and achievement cards | Approved decision |
| `DD-166` | Player Journey & Retention | Sharing Architecture | Opt-in, local generation, no share rewards | Approved decision |
| `DD-167` | Player Journey & Retention | Challenge Code | `P1` · deterministic offline challenges | Approved decision |
| `DD-168` | Player Journey & Retention | Advertising Philosophy | Retention-first · natural breaks only | Approved decision |
| `DD-169` | Player Journey & Retention | Forced Ads Guardrails | PRD `F-26` · `5` solves · `120s` · `3`/session · `6`/day | Approved decision |
| `DD-170` | Player Journey & Retention | Protected Discovery Moments | No forced ads during revelations or solution explanations | Approved decision |
| `DD-171` | Player Journey & Retention | Daily Energy & Battle Pass | Not included | Approved decision |
| `DD-172` | Player Journey & Retention | Reminder Strategy | No `P0` reminders · optional `P1` candidate | Approved decision |
| `DD-173` | Player Journey & Retention | Retention Measurement | `D1`, `D7`, `D30` observable cohorts | Approved decision |
| `DD-174` | Player Journey & Retention | Retention Targets | Proposed baseline `30%` / `12%` / `5%` | Approved decision |
| `DD-175` | Player Journey & Retention | Experiment Strategy | Controlled soft-launch experiments with retention guardrails | Approved decision |
| `DD-176` | Player Journey & Retention | Analytics Privacy | Consent-aware · no raw identity scores | Approved decision |
| `DD-177` | Game Rules, Edge Cases & Balancing | Global Game Architecture | Unified puzzle engine · independent mode rules | Approved decision |
| `DD-178` | Game Rules, Edge Cases & Balancing | Global Game Rules | `16` non-negotiable gameplay principles | Approved decision |
| `DD-179` | Game Rules, Edge Cases & Balancing | Experiment Lifecycle | Persistent completion and separate attempt state | Approved decision |
| `DD-180` | Game Rules, Edge Cases & Balancing | Answer Validation | One logically valid solution | Approved decision |
| `DD-181` | Game Rules, Edge Cases & Balancing | Progression Eligibility | Valid unique independent or assisted solve | Approved decision |
| `DD-182` | Game Rules, Edge Cases & Balancing | Assistance Eligibility | Hint and reveal remove independent credit for that puzzle | Approved decision |
| `DD-183` | Game Rules, Edge Cases & Balancing | Skip Recovery Eligibility | Independent solve possible without prior assistance · no first-attempt bonus after skip | Approved decision |
| `DD-184` | Game Rules, Edge Cases & Balancing | Replay Policy | Practice only · no duplicate completion reward | Approved decision |
| `DD-185` | Game Rules, Edge Cases & Balancing | Reward Ledger | Exactly-once grant · stable keys | Approved decision |
| `DD-186` | Game Rules, Edge Cases & Balancing | Procedural Deduplication | Canonical signature across eligible presets | Approved decision |
| `DD-187` | Game Rules, Edge Cases & Balancing | Wallet Integrity | Affordable atomic debits · no negative balance | Approved decision |
| `DD-188` | Game Rules, Edge Cases & Balancing | Progression Invariants | Strict bounds and consistent seal counts | Approved decision |
| `DD-189` | Game Rules, Edge Cases & Balancing | Campaign Deadlock Prevention | Free retry, hint, skip and guided recovery | Approved decision |
| `DD-190` | Game Rules, Edge Cases & Balancing | Recovery Milestones | Re-evaluate unlock after every valid recovery solve | Approved decision |
| `DD-191` | Game Rules, Edge Cases & Balancing | Identity Fairness | Comparable evidence · no forced revelation | Approved decision |
| `DD-192` | Game Rules, Edge Cases & Balancing | Identity Coverage | `40` outcomes is a minimum, not guaranteed revelation timing | Approved decision |
| `DD-193` | Game Rules, Edge Cases & Balancing | Local Persistence | Atomic saved outcomes · recover committed state | Approved decision |
| `DD-194` | Game Rules, Edge Cases & Balancing | Local Recovery | Best-effort checkpoint · no cloud restoration promise | Approved decision |
| `DD-195` | Game Rules, Edge Cases & Balancing | Difficulty Calibration | `10` tiers · proposed target solve-rate bands | Approved decision |
| `DD-196` | Game Rules, Edge Cases & Balancing | Economy Balancing | Casual, regular and enthusiast profiles | Approved decision |
| `DD-197` | Game Rules, Edge Cases & Balancing | Puzzle Quality Gates | Logical, generation, explanation, experience and presentation validity | Approved decision |
| `DD-198` | Game Rules, Edge Cases & Balancing | Procedural QA | Seed-based automated testing and runtime validation | Approved decision |
| `DD-199` | Game Rules, Edge Cases & Balancing | Gameplay Acceptance | `40` initial acceptance scenarios | Approved decision |
| `DD-200` | Game Rules, Edge Cases & Balancing | Soft Launch Gate | `250` minimum · `350` ideal · Infinite Mixed required | Approved decision |
| `DD-201` | Game Rules, Edge Cases & Balancing | Release Quality | No known critical/high-impact unresolved defects | Approved decision |
| `DD-202` | Game Rules, Edge Cases & Balancing | IAP Readiness | Conditional billing gate · ads-only default | Approved decision |
| `DD-203` | Game Rules, Edge Cases & Balancing | Documentation Ownership | Six master documents · no conflicting specifications | Approved decision |
| `DD-204` | Game Rules, Edge Cases & Balancing | GDD Structure | `6` parts · `36` chapters | Approved decision |
| `DD-205` | Game Rules, Edge Cases & Balancing | GDD Presentation | Interactive HTML · light mode · mathematical formulas | Approved decision |
| `DD-206` | Game Rules, Edge Cases & Balancing | Scope Governance | PRD `v1.6` baseline · changes through explicit review | Approved decision |
| `DD-207` | Final Alignment | FTUE Resolution | No automatic solve credit · optional tips skippable | Alignment locked |
| `DD-208` | Final Alignment | Progression State | Separate frontier, pending attempt, exploration and completion | Alignment locked |
| `DD-209` | Final Alignment | Mind Discovery Availability | `P0` · available through free campaign and Infinite Mixed | Alignment locked |
| `DD-210` | Final Alignment | Identity Comparability | Comparable behavioral signals · defer if insufficient | Alignment locked |
| `DD-211` | Final Alignment | Assessment Deduplication | First qualified unique outcome · no retrospective farming | Alignment locked |
| `DD-212` | Final Alignment | Procedural Reward Cap | No retroactive reward for first solves beyond daily cap | Alignment locked |
| `DD-213` | Final Alignment | Archived Practice | No additional period, XP or Insight rewards | Alignment locked |
| `DD-214` | Final Alignment | Advertising Budget | Global automatic cap `3`/session and `6`/day · rewarded `12`/day including `5` earn | Alignment locked |
| `DD-215` | Final Alignment | Mastery Run Integrity | Standard Run and Assisted Practice separated | Alignment locked |
| `DD-216` | Final Alignment | Premium Reward Eligibility | Finalize Insight and XP eligibility in GEDD | Alignment locked |
| `DD-217` | Final Alignment | Generator QA | At least `10,000` seeds/template and `1,000` cases per supported tier | Alignment locked |
| `DD-218` | Final Alignment | Acceptance Scope | Acceptance scenarios mapped to release priority | Alignment locked |
| `DD-219` | Final Alignment | Release Baseline | Alpha `150` · Soft Launch `250–350` · Public `500–700` · Full `1,050` | Alignment locked |
| `DD-220` | Final Alignment | Formula Governance | Single source of truth with versioned configurations | Alignment locked |
| `DD-221` | Final Alignment | GDD Language | Bahasa Indonesia · standardized English terminology *(historical baseline prior to `v1.0.0` English standardization)* | Alignment locked |

---

## 2. Consistency Findings Log (`INC-001`–`INC-015`)

`DVS-001 · PRD` remains authoritative for product scope. This edition resolves GDD-side findings and clarifies approved decisions without expanding product scope or introducing new locked design decisions. Pending items require explicit review.

| ID | Finding | GDD Disposition / Residual Status |
| :--- | :--- | :--- |
| `INC-001` | Active reference | Updated GDD `v1.1` -> PRD `v1.7`; historical decision register retained. |
| `INC-002` | FR references | Corrected chapter sources and links to the Requirement Traceability Matrix (RTM). |
| `INC-003` | `FR-071`–`FR-076` | Explicit mapping added. |
| `INC-004` | Difficulty labels | `[Resolved v1.0.0]` PRD `§04` and PDD aligned to use neutral GDD labels (*Introductory* through *Maximum Challenge*). |
| `INC-005` | Independent after skip | `[Resolved v1.0.0]` PRD `§06` aligned with `FR-062` and GDD Ch. `10` (revisit after *skip-only* qualifies for `I = 1`, with `A = 0`). |
| `INC-006` | Recovery lab | Independent revisit added; assistance history retained. |
| `INC-007` | Automatic vs. voluntary | GDD distinguishes permissions; preserves all PRD ad guardrails. |
| `INC-008` | Placement rules | `[Resolved v1.0.0]` Ratified in PRD `§14` and GEDD `§02`: FTUE is `100%` free of automatic ads. |
| `INC-009` | Finale priority | `[Resolved v1.0.0]` PRD `FR-028` aligned to `P1` (Secrets) / `P2` (Final Enigma `G4`). |
| `INC-010` | Mind Journey | Explicit `P1` history UI, `P0` assessment. |
| `INC-011` | Reward classification | `[Resolved v1.0.0]` Ratified in GEDD `§01`: *The Lost Experiments* grants zero core Insight or XP. |
| `INC-012` | Completion / assessment | `[Resolved v1.0.0]` Separation of `3` records (*Completion*, *Mastery*, *Assessment*) aligned in PRD `§06` and TDD. |
| `INC-013` | Formula governance | `[Resolved v1.0.0]` Ownership of `F-01`–`F-32` and `G-01`–`G-06` locked across PDD, GEDD, and TDD. |
| `INC-014` | Simulator coverage | Independent recovery, rewarded cap, and hysteresis labs added; still not production engine or full QA. |
| `INC-015` | RTM | `76` FRs mapped to chapters, related AC, and owners; specialist acceptance gaps identified. |

---

## 3. Formula Governance

- **F-Series:** Preserve canonical IDs and reference mathematics; **G-Series:** Gameplay elaborations.
- Record formula/configuration owner, version, units, valid input domain, boundary behavior, rounding, and calibration status in the owning document.
- Integer counts are non-negative; zero denominators indicate unavailable evidence (never zero evidence); missing signals are normalized only when comparable; tiers clamp to `1–10`.
- Retain full precision for selection and identity decisions; round strictly for display.
- Actual XP and Insight grants are integers; floating-point balances or silently clamped debits are prohibited.
- Formula or configuration changes require explicit review and regression checks.
- `F-23` curated eligibility and `F-26` placements are finalized by `DVS-004 · GEDD` without silent reinterpretation.
