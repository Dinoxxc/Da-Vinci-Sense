# DVS-002 · GDD — Narrative, Lore, Enigma & Modes

| Field | Specification |
| :--- | :--- |
| **Document ID** | `DVS-002 · GDD` |
| **Section** | `02 · Systems & Specifications — Narrative, Lore, Enigma & Modes` |
| **Document Version** | `v1.0.0` |
| **References** | `DVS-001 · PRD` (`§07–09`, `§15–16`, `§19`, `§21`, `F-19`, `F-22`, `F-31`) · `FR-014`–`FR-018`, `FR-025`–`FR-029`, `FR-034`, `FR-035`, `FR-037`, `FR-038`, `FR-040`–`FR-043`, `FR-045`, `FR-048`, `FR-049`, `FR-051`, `FR-055`, `FR-060`, `FR-062`, `FR-064`, `FR-069`, `FR-073`, `FR-074`, `FR-076` |

---

## 1. Narrative & Lore Bible (Chapter 25)

*The Lost Manuscript* is an original fictional work set in a Renaissance-inspired world. All inscriptions documented herein are original game content and do not represent historical quotations by Leonardo da Vinci.

An anonymous scholar divided the manuscript into `21` Codices. *The Seeker* reunites the lost knowledge in pursuit of hidden truth, ultimately discovering at the journey's end that no single mode of thought explains everything. *The Seeker* functions as a universal narrative role, distinct from the `D09` Mind Personality.

### 1.1 Three-Act Narrative Structure

| Act | Theme | Narrative Question |
| :--- | :--- | :--- |
| `I` · The Awakening | The Art of Seeing | What can we discover? |
| `II` · The Enlightenment | The Art of Understanding | How is everything connected? |
| `III` · The Transcendence | The Art of Being | What does it mean to understand? |

### 1.2 Manuscript Inscriptions — `EN` & `ID` Localization (Modern–Poetic Renaissance)

| Fragment | Codex | Title | Inscription (EN) | Inscription (ID) |
| :--- | :--- | :--- | :--- | :--- |
| `M01` | Curiositas | The Question | Every discovery begins with a question. | Setiap penemuan lahir dari satu pertanyaan sunyi. |
| `M02` | Observatio | The Unseen Detail | What is hidden is not always invisible. | Yang tersembunyi tak selalu tak terlihat—ia hanya menunggu diperhatikan. |
| `M03` | Forma | The Shape | Everything begins with form. | Segala sesuatu bermula dari garis dan bentuk yang diam. |
| `M04` | Numerus | The Number | Numbers reveal the order beneath uncertainty. | Angka menyingkap keteraturan di balik kabut keraguan. |
| `M05` | Littera | The Language | A symbol holds more than its appearance. | Satu simbol menyimpan makna lebih luas dari wujud luarnya. |
| `M06` | Chroma | The Spectrum | The same light may reveal different truths. | Cahaya yang sama dapat memantulkan kebenaran yang berbeda. |
| `M07` | Memoria | The Memory | What remains becomes part of what we know. | Apa yang bertahan dalam ingatan menjadi bagian dari diri kita. |
| `M08` | Logica | The Reason | Every conclusion begins with a connection. | Setiap kesimpulan bermula dari benang merah yang terhubung. |
| `M09` | Symmetria | The Balance | Harmony exists between differences. | Harmoni berdiri di antara dua hal yang tampak berseberangan. |
| `M10` | Perspectiva | The Viewpoint | Change your position, and the world changes. | Geser sudut pandangmu, maka seluruh ruang ikut berubah. |
| `M11` | Proportio | The Measure | The whole is understood through its parts. | Keseluruhan hanya dapat dipahami melalui ukuran bagiannya. |
| `M12` | Occultatio | The Hidden Order | Order may exist where none appears. | Keteraturan sering berdiam di tempat yang tampak acak. |
| `M13` | Illusio | The Illusion | Not everything perceived is understood. | Tidak semua yang tertangkap mata sungguh-sungguh dipahami. |
| `M14` | Aenigma | The Cipher | Meaning waits beyond the surface. | Makna sejati menanti di balik lapisan permukaan. |
| `M15` | Paradoxum | The Contradiction | Opposing ideas may reveal a greater truth. | Dua gagasan yang bertentangan kadang membuka kebenaran lebih tinggi. |
| `M16` | Intuitio | The Instinct | Some connections emerge before explanation. | Beberapa hubungan terasa benar bahkan sebelum sempat dijelaskan. |
| `M17` | Abstractio | The Essence | Remove the unnecessary to reveal what matters. | Tanggalkan yang berlebih agar inti maknanya tampak terang. |
| `M18` | Ingenium | The Creation | Discovery begins again when imagination enters. | Penemuan dimulai kembali saat imajinasi ikut melangkah. |
| `M19` | Chaos | The Uncertainty | Within disorder, possibilities emerge. | Di tengah ketidakteraturan, benih kemungkinan mulai tumbuh. |
| `M20` | Mysterium | The Unknown | Not knowing is an invitation to explore. | Ketidaktahuan bukanlah batas, melainkan undangan untuk menelusuri. |
| `M21` | Infinitum | The Eternal | Knowledge has no final boundary. | Pengetahuan tidak pernah mengenal garis akhir. |

### 1.3 Narrative Content Scope & Independence

Every fragment must remain comprehensible independently of Codex completion order. Act introductions and conclusions provide overarching structure without mandatory cinematics. The `EN` narrative text above serves as the content draft, subject to `ID` localization and consistency review against `DVS-003 · PDD` and `DVS-006 · GDS`.

Target narrative unit inventory (`78` units, excluding hints and optional secrets):
- Opening: `1`
- Act introductions: `3`
- Codex introductions: `21`
- Manuscript fragments: `21`
- Act conclusions: `3`
- Final trial introductions: `3`
- Main ending: `1`
- Personal epilogues: `24`
- Neutral epilogue: `1`

### 1.4 Acceptance Intent

All Act fragments remain narratively coherent under any eligible solve order.

---

## 2. Discovery Journal & Secrets (Chapter 26)

The **Discovery Journal** stores the `21` mandatory manuscript fragments alongside optional hidden secrets. Fragments do not constitute a new collectible seal category.

### 2.1 Journal Element Specifications

| Element | Rule |
| :--- | :--- |
| `M01`–`M21` | Stable ID, origin Codex, title, philosophy, glyph, connector/clue, and discovery timestamp |
| Grant | Automatically granted upon valid Codex completion with its seal; animation is skippable |
| Order | Canonical Codex order, independent of discovery chronology |
| Revisit | Free and offline, with zero duplicate grants |
| Missing fragment | Repaired from the valid committed Codex record without duplicate rewards |
| Hidden inscription | Optional extra lore |
| Geometric secret / annotation | Optional insight or relationship; never gates the ending |
| Spoiler guard | Undiscovered clues remain concealed; the final stage can access all earned mandatory clues |

### 2.2 Player Memory & Narrative Integrity

Players are not required to memorize `1,050` solutions. The *Final Enigma* provides direct reference access to all earned mandatory clues. Optional secrets enrich the archive but never become a mandatory `22`nd fragment. Connector and glyph asset production is governed by `DVS-003 · PDD` and `DVS-006 · GDS`.

### 2.3 Acceptance Intent

Skipping the discovery animation never forfeits a clue; optional secrets cannot block access to the ending.

---

## 3. The Compendium (Chapter 27)

**The Compendium** is a read-only encyclopedia serving strictly as a reference catalog rather than an additional gameplay mode.

### 3.1 Compendium Tabs & Spoiler Guards

| Tab | Available Information | Spoiler Guard |
| :--- | :--- | :--- |
| Knowledge | Three Acts, `21` Codices, philosophies, and public themes | Unreleased story details and clues remain hidden |
| Identity | Eight dimensions, three orientations, and all `24` profiles | All profiles are equal and readable; zero numerical scores |
| Enigma | Symbolic story information and earned fragments | Final answer and revelation remain locked until discovery |

### 3.2 Access & Data Architecture

The Compendium is accessible via *More*, *Explore*, *My Mind*, or Codex detail views. It shares the same catalog source as *Archive* to prevent duplicated definitions. Navigation operates fully offline and returns the player to their exact prior gameplay state. Reading catalog entries grants no rewards.

### 3.3 Acceptance Intent

Opening a catalog profile never alters the active identity or unlocks gameplay progression.

---

## 4. The Da Vinci Enigma & Ending (Chapter 28)

**The Da Vinci Enigma** is a three-stage finale outside the `1,050` Story Experiments. Unlocking this challenge requires campaign completion, `21` Knowledge Seals, `3` Act Seals, and all `21` mandatory fragments, provided the Enigma content pack is released.

| Stage Sequence | Outcome |
| :--- | :--- |
| **Trial of Knowledge** | `3 x 7` fragments -> `3` keys |
| **Trial of Identity** | `8` dimension puzzles -> `8` inscriptions |
| **The Revelation** | `1` unique answer |
| **Ending** | Grants the Enigma Seal once |

### 4.1 Stage Specifications

| Stage | Interaction | Validation / Recovery |
| :--- | :--- | :--- |
| `I` · Knowledge | Tap to select a fragment, then place it into slots for each Act | Unique connector chain with fixed start and end; extracts one key per Act; free guidance |
| `II` · Identity | `8` mini-puzzles in free order covering Logic, Memory, Intuition, Precision, Creativity, Perception, Numerical, and Spatial | All eight valid; identical challenge for every personality; zero score assessment |
| `III` · Revelation | Choose the inscription satisfying all three extracted keys | Exactly one logical solution; no stage skip; free retry and guidance |

#### `G-03` · Final Candidate Validity

`V(x) = prod_{j=1}^{3} 1(f_j(x) = k_j)`

All three predicates must match; the content solver must prove exactly one valid candidate.

### 4.2 Internal Design Lab Reference — Stage `III` Illustrative Final Puzzle

Find the inscription matching **circle + vertical axis + three dots** by selecting one inscription. This synthetic model is used strictly for rule review and does not execute the production engine or persist live gameplay state.

### 4.3 Ending — *The Art of Truth*

> You sought the final answer. Instead, you discovered that every answer leads to another question. No single mind holds every truth. No single perspective sees the whole. Knowledge is not a destination. It is an endless journey.

The finale concludes with one open-ended ending accompanied by a qualitative epilogue tailored to the player's active personality (or the neutral *The Seeker* fallback). There are zero ad interruptions, payments, timers, life penalties, assessments, or mastery gates. Exact state resumption is preserved. The Enigma Seal is granted once; replays produce no duplicate rewards. Specification of the `21` connectors, `8` mini-puzzles, and the final solution resides in `DVS-003 · PDD`.

Final Enigma is scoped to `G4 / P2` (`FR-035`). `FR-028` (`P1`) applies to optional hidden discoveries released incrementally, not early finale access. The wording of `FR-028` in `DVS-001 · PRD` requires clarification in a subsequent PRD patch.

### 4.4 Acceptance Intent

All stages are playable offline without paid assistance; only valid sequential stage completion grants the final seal.

---

## 5. Infinitum & Adaptive Difficulty (Chapter 29)

**Infinitum** is an unbounded procedural gameplay suite rather than a `Codex XXI`. *Endless Mind* is an alias for *Infinite Mixed*, *Infinite Madness* is an alias for *Brain Madness*, and *Infinite Zen* is an alias for *Zen Mind*.

### 5.1 Preset Catalog

| Preset | Rules | Story Access | Target Phase |
| :--- | :--- | :--- | :--- |
| Infinite Mixed | Adaptive / no timer | After FTUE | `P0` |
| Brain Madness | `60` active seconds; fixed tier | `25` story solves | `P1` |
| Zen Mind | Manual; no timer or failure | After FTUE | `P1` |
| Infinite Hardcore | Fixed tier; one mistake or skip ends run | `100` story solves | `P2` |
| Infinite Logic | Adaptive independently; primary-dimension filter | `25` story solves | `P1` |
| Infinite Memory | Adaptive independently; primary-dimension filter | `25` story solves | `P1` |
| Infinite Intuition | Adaptive independently; primary-dimension filter | `25` story solves | `P1` |
| Infinite Precision | Adaptive independently; primary-dimension filter | `25` story solves | `P1` |
| Infinite Creativity | Adaptive independently; primary-dimension filter | `25` story solves | `P1` |
| Infinite Perception | Adaptive independently; primary-dimension filter | `25` story solves | `P1` |
| Infinite Numerical | Adaptive independently; primary-dimension filter | `25` story solves | `P1` |
| Infinite Spatial | Adaptive independently; primary-dimension filter | `25` story solves | `P1` |

Preset availability remains governed by released content packs. Completing the *Final Enigma* removes progression prerequisites for all released presets. Each preset maintains its own state and history; adaptive presets store their tier and batch state independently. There are no personality gates. New players start at `Tier 1`; historical data may initialize from the latest independent story tier, capped at a maximum of `3` (provisional configuration).

### 5.2 Procedural Generator Lifecycle

1. **Select template**
2. **Stable seed**
3. **Generate parameters**
4. **Solver + layout validation**
5. **Novelty check**
6. **Persist / present**

Lock the pack version, generator version, seed, and payload prior to presenting the puzzle. Validate the unique solution, instructions, explanation, and layout rendering. Allow a maximum of `20` generation attempts before falling back to a pre-validated puzzle. Novelty history retains the last `100` signatures and last `5` templates, while reward deduplication remains global and persistent rather than bounded by novelty history. Unlimited play does not guarantee unique signatures indefinitely.

### 5.3 Adaptive & Capacity Formulas (`F-19`, `F-22`)

#### `F-19` · Adaptive Tiers

`t_next = clamp(t + Delta, 1, 10); Delta in {-1, 0, +1}`

Evaluated after `10` unique comparable outcomes: `Delta = +1` if first-attempt independent solves `>= 8/10`; else `Delta = -1` if independent solves `< 5/10`; otherwise `0`. Does not alter the active puzzle; fixed-seed challenges and manual *Zen Mind* are excluded.

#### `F-22` · Theoretical Configurations

`N = T * V * L`

Calculated as template count `T` multiplied by configurations per template/tier `V` multiplied by tier count `L`; represents an upper estimate prior to constraint filtering, duplicate rule/signature removal, and invalid candidate rejection.

### 5.4 Internal Design Lab Reference — Adaptive Difficulty (`10`-Outcome Batch)

This synthetic model is used strictly for rule review and does not execute the production engine or persist live gameplay state. It evaluates non-overlapping batches of `10` unique comparable outcomes: step up one tier if `>= 8` are first-attempt independent solves, step down one tier if independent solves are `< 5`, and remain unchanged otherwise. Assisted or unsolved outcomes may enter the denominator if comparable; duplicates, replays, paid retries, and non-comparable evidence are excluded. The new tier applies only after the active puzzle closes and is strictly clamped to `T1`–`T10`.

### 5.5 Infinitum Dial Modes (`Zen`, `Endless`, `Madness`, `Trials`)

| Mode | Rule |
| :--- | :--- |
| Zen Contemplation | Manual depth selection (`Novice T1–T3`, `Scholar T4–T6`, `Master T7–T10`), untimed, no game over, zero forced interstitials, contributes to *Geometria Mentis* |
| Endless Ascent | Starts at `T1–T2` and adapts upward automatically per `F-19` across all `9` visual primitives with `15`-episode anti-repeat; `100` Insight/UTC day cap |
| Brain Madness | High-focus `T7+` streak challenge with `3` mistakes maximum (or optional `60s` timed variant), zero free skip, tracks personal *Best Streak*; excluded from *Geometria Mentis*; zero ads during active runs |
| Mastery Trials | `9` primitive discipline gauntlets (`50` sequential puzzles per Trial from `1,000+` procedural variants, auto-saved frontier; *Geometry, Letters, Numbers, Color, Typography, Symbols, Graphs, Scales, Rhythm*); milestone-only Insight & `Laurel` rewards upon full completion |
| All | Zero ads during active madness/hardcore runs; unique eligible reward events only; separate comparable personal records |

### 5.6 Acceptance Intent

Adaptive boundaries clamp strictly to `1–10`; the generator rejects invalid output; zero forced ads occur during protected runs.

---

## 6. Trials & Special Challenges (Chapter 30)

**Trials** comprise seven distinct challenge formats governed by rules separate from endless modes and mastery status.

### 6.1 Trial Specifications

| Trial | Content | Rules / Target |
| :--- | :--- | :--- |
| Daily Mystery | `7` deterministic puzzles per UTC day | `P0`; `7` valid solves; unlimited retry; `+20` period reward; optional streak |
| Weekly Enigma | `14` deterministic puzzles per ISO UTC week | `P1`; all `14` valid solves; `+50` period reward; no mandatory participation |
| Mastery Trial | `50` equivalent variants | `P1`; free fresh Standard Run; governed by Chapter `20` rules |
| Memory Chamber | `10` puzzles | `P2`; observe, remember, recall; explicit exposure variant; no default answer timer; first-attempt record |
| The Impossible | `10` puzzles (`T8`–`T10`) | `P2`; unlocked after Act `II`; fixed seed; all valid solves; guidance allowed |
| Mind Training | `10` per chosen dimension | `P2`; player chooses tier, practice review; zero clinical claims |
| Challenge Code | Versioned deterministic challenge | `P1`; fixed config, checksum, offline, no global record or reward |

### 6.2 Period & Sharing Contract

#### `G-04` · Deterministic Content Seed

`Seed = H(mode, UTC period, pack version, generator version)`

An opened run is pinned to its starting configuration. Daily reset occurs at `UTC 00:00` (`07:00 WIB`); ISO weekly reset occurs on Monday at `UTC 00:00` (`07:00 WIB`).

#### `G-05` · Reward Claim Key

`Key = (profile, mode, period, reward type)`

Exclude `pack version` from the grant key. Daily login (`+10`) is separate from *Daily Mystery* (`+20`) and *Weekly Enigma* (`+50`). Archived practice grants zero period rewards, XP, or Insight.

Sets opened before period expiration may be continued as archived practice without retroactive period rewards, XP, or Insight. A local maximum UTC period watermark prevents duplicate claims on clock rollback while the ledger remains intact (this is a local integrity guard, not trusted server time). Streaks increment for each completed *Daily Mystery* date; missed days reset the current streak without affecting the longest streak, earned assets, or achievements.

### 6.3 Challenge Code Payload

The payload contains `schema version`, `generator version`, `content pack version`, `mode ID`, `seed`, `tier`, `puzzle count`, `locale scope`, and `checksum`. Compatible versions and configurations produce identical challenges. Invalid or incompatible codes must be rejected with a clear message. The checksum detects data corruption rather than proving a trusted origin. Payloads shall never include solutions, private identity evidence, or restricted premium content clues.

### 6.4 Acceptance Intent

Changing the pack version within the same UTC period never grants the same period reward twice.

---

## 7. The Lost Experiments (Chapter 31)

**The Lost Experiments** provides optional curated paid expansion content. Every expansion maintains independent progression and is never a prerequisite for the *Final Enigma* or Mind Personality classification.

### 7.1 Expansion Catalog

| Expansion | Count | Theme | Proposed IDR |
| :--- | :--- | :--- | :--- |
| The Mirror Manuscript | `75` | Reflection and illusion | `29.000` |
| The Forbidden Numbers | `100` | Numbers and logic | `29.000` |
| The Chamber of Paradox | `100` | Mystery and paradox | `29.000` |
| The Geometry of Chaos | `125` | Spatial geometry | `39.000` |
| The Silent Alphabet | `75` | Alphabet and cryptography | `29.000` |
| The Infinite Mind | `150` | Advanced mixed | `39.000` |

### 7.2 Entitlement & Commercial Rules

The suite totals `625` additional puzzles with isolated progression and voluntary previews (proposed `5` preview puzzles per pack). Premium content requires a valid entitlement and may only be sold once IAP readiness gates are satisfied.

- **Identity Isolation:** Premium packs generate zero personality assessment evidence.
- **Economy Boundary:** Insight and XP eligibility is deferred to `DVS-004 · GEDD`; do not activate such grants prior to explicit specification.
- **Core Free Guarantee:** Core gameplay remains 100% free if IAP is disabled.
- **Restore & Refund:** Content access, restoration, and refunds rely on verified entitlements, with no guarantee of progress or consumable restoration.

### 7.3 Acceptance Intent

Without any purchases, all mandatory story content and the *Final Enigma* remain fully playable.

---

## 8. Achievements, Retention & Sharing (Chapter 32)

Retention is strictly organic, driven by curiosity, achievement, identity, mastery, and expression. Pressure loops that threaten permanent player assets are prohibited.

### 8.1 Achievements — Six Categories (`24` Proposed Initial)

| ID | Achievement | Criteria |
| :--- | :--- | :--- |
| `ACH-001` | The First Discovery | First Experiment solved |
| `ACH-002` | Curious Mind | `25` story solves |
| `ACH-003` | The Explorer | `100` story solves |
| `ACH-004` | Beyond the Obvious | `500` story solves |
| `ACH-005` | The First Seal | First completed Codex |
| `ACH-006` | The Awakening | Act `I` |
| `ACH-007` | The Enlightenment | Act `II` |
| `ACH-008` | The Transcendence | Act `III` |
| `ACH-009` | The First Master | First Mastered |
| `ACH-010` | The Perfect Form | First Perfected |
| `ACH-011` | Master of Knowledge | All `21` Mastered+ |
| `ACH-012` | The Art of Mastery | All `21` Perfected |
| `ACH-013` | A Daily Discovery | First Daily Mystery |
| `ACH-014` | The Consistent Seeker | `7`-day streak |
| `ACH-015` | The Dedicated Mind | `30`-day streak |
| `ACH-016` | Never Give Up | Recover `25` unique unresolved puzzles |
| `ACH-017` | The Hidden Truth | First optional secret |
| `ACH-018` | A Different Perspective | `15` categories solved |
| `ACH-019` | Eight Perspectives | `8` dimension presets solved |
| `ACH-020` | The Revelation | Final Enigma |
| `ACH-021` | Beyond the Story | `100` unique Infinitum solves |
| `ACH-022` | Infinite Discovery | `1,000` unique Infinitum solves |
| `ACH-023` | The Eternal Seeker | `10,000` unique Infinitum solves |
| `ACH-024` | Depth of Discovery | Depth `100` |

Standard reward is `+25 Insight` granted automatically once, unless the achievement duplicates a milestone that already provides a reward. The six categories are: **Discovery**, **Knowledge**, **Mastery**, **Persistence**, **Exploration**, and **Infinite**. Paid achievements, sharing achievements, and identity evolution achievements are prohibited.

Proposed earned cosmetics: *Obsidian* for first Perfected; *Archivist frame* for all Codices completed; *Master frame* for all `21` Mastered+; *Eternal Discovery card* for completing the Enigma. `DVS-004 · GEDD` and `DVS-006 · GDS` determine final eligibility and assets.

### 8.2 Journey & Return Lifecycle

| Trigger | Experience |
| :--- | :--- |
| Day `0` | FTUE / first "aha" moment / Quick Play |
| Day `1–3` | Resume, Daily Mystery, next milestone |
| Day `7` | Weekly challenge, Seal & Mastery when available |
| Day `30+` | Identity if evidence qualifies, Act progression, and records |
| Away `7–29` days | Optional welcome-back |
| Away `30+` days | Welcome-back and journey summary; no special reward |
| All | Zero permanent asset loss for missed days |

This timeline represents a motivational target rather than a time gate. Local recommendation priority order:
1. Incomplete FTUE
2. Eligible incomplete Enigma
3. Pending puzzle
4. Recovery
5. Infinitum (if released story content is exhausted)
6. Near milestone
7. Daily Mystery
8. Default

The primary CTA remains **Quick Play** while story content is available, transitioning to **Play Infinitum** once the campaign concludes; the Enigma is highlighted separately. Mandatory popups are prohibited. Reminders are excluded from `P0`; opt-in local notifications are a `P1` candidate only.

### 8.3 Sharing & Measurement

| Share Type | Scope |
| :--- | :--- |
| Puzzle card (`P0`) | Without answer or unreleased/premium clues |
| Identity card (`P0`) | Qualitative symbol and name only |
| Result card (`P0`) | Mode, comparable record type, and result |
| Achievement card (`P1`) | Earned milestone; zero internal scores |
| Challenge Code (`P1`) | Deterministic compatible challenge; zero referral rewards |

Share cards are generated locally and shared solely at the player's initiative; sharing grants zero Insight or XP rewards. Analytics respect user consent and never transmit raw identity scores. Cohort `R_n` represents installations observed within the same UTC cohort that return on UTC day `n`; unmeasured offline activity does not automatically constitute churn.

Proposed targets (`provisional`): `D1 30%`, `D7 12%`, `D30 5%`, first puzzle `90%`, FTUE `80%`. Controlled experiments cover novelty weight, onboarding, contextual recommendations, recovery, ad frequency at or below baseline, and share cards, evaluating engagement and revenue jointly.

#### `F-31` · Cohort Retention

`Retention_n = 100 * (U_n / U_0)%`

`U_0` denotes the observable install cohort; `U_n` denotes the cohort returning on UTC day `n`. A zero denominator resolves to `not available`, never `0%`.

### 8.4 Internal Design Lab Reference — Campaign Longevity Estimate

This synthetic model is used strictly for rule review and does not execute the production engine or persist live gameplay state.

### 8.5 Acceptance Intent

Zero mandatory login or sharing, zero score leaks in exported identity cards, and zero loss of permanent assets after absence.

---

## 9. The Eternal Manuscript (Chapter 33)

**The Eternal Manuscript** groups existing post-game experiences under a unified framing rather than introducing a new engine, rank system, or gameplay mode.

### 9.1 Post-Game Pillars

| Pillar | Icon / Tag | Scope |
| :--- | :--- | :--- |
| **Full Infinitum** | `infinity` | All released presets available |
| **Mastery** | `21` | Optional Codex trials |
| **Collection** | `25` | Complete knowledge seals |
| **Depth** | `XP` | Lifetime earned activity |
| **Evolution** | `My Mind` | Qualified untimed play |
| **Rotating Challenges** | `Trials` | Daily and weekly |

### 9.2 Access & Entitlement Rules

Unlocked upon completing the *Final Enigma*; post-game framing is scoped to `P1` with zero payment or mastery requirements. It encompasses optional secrets, personal records, cosmetics, and released expansions. *Infinitum* remains available prior to the ending. Story rewards are never duplicated when revisiting the ending. Progression continues indefinitely without artificial maximum level caps or entitlement promises for all future unreleased content.

`P1` denotes the development priority for the framing UI; activation requires the *Final Enigma* to be released and completed at `G4 / P2`. Early ending triggers or access to unreleased content are prohibited.

### 9.3 Acceptance Intent

Enigma completion is sufficient for post-game framing where released; *Perfected* status is not required.
