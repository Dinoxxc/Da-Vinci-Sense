# DVS-001 · PRD — Knowledge, Codices & Enigma

| Field | Specification |
| :--- | :--- |
| **Document ID** | `DVS-001 · PRD` |
| **Section** | `02 · Systems & Specifications — Knowledge, Codices & Enigma` |
| **Document Version** | `v1.0.0` |
| **Status** | `[Locked]` Design Locked · Aligned |
| **References** | `../01-foundations-and-models/02-core-gameplay-and-puzzle-system.md`, `02-identity-infinitum-and-retention.md`, `DVS-002 · GDD` |

---

## 1. Story Campaign Architecture

*The Art of Knowing* · `3` Acts, `21` Codices, one unified journey of knowledge.

The agreed baseline comprises `21 Codices × 50 Experiments = 1,050 story puzzles`, divided across three Acts (`350 puzzles / Act`). The **Semi-linear Exploration** model grants `3` initial Codices per Act; additional Codices unlock based on the count of unique puzzles genuinely solved. Players are never forced to finish Codex I before exploring others. All names and lore are fictional. No paywalls or mandatory advertisements exist.

---

## 2. The 21 Codices · Catalogue & Philosophy

Each card opens to reveal its philosophy, focus, and symbol meaning. All names and symbol meanings represent fictional lore. Hexagonal frames distinguish Knowledge Seals from circular Identity Seals.

### 2.1 Act I · Codex I–VII — The Awakening

*Tagline:* Discover your senses.  
*Philosophy:* Building the habit of observation.

| Codex | Title | Theme | Range | Motto | Focus & Internal Symbol Meaning |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **Codex I** | **Curiositas** | Curiosity | `#0001–0050` | *Question everything.* | Observing differences; internal construct representing the observation of differences. |
| **Codex II** | **Observatio** | Observation | `#0051–0100` | *See what others overlook.* | Detecting details; internal construct representing detail detection. |
| **Codex III** | **Forma** | Geometry | `#0101–0150` | *Everything begins with form.* | Deconstructing shape and space; internal construct representing shape and spatial analysis. |
| **Codex IV** | **Numerus** | Mathematics | `#0151–0200` | *Numbers reveal hidden order.* | Recognizing numerical patterns; internal construct representing numerical pattern recognition. |
| **Codex V** | **Littera** | Letters & Typography | `#0201–0250` | *Meaning exists beyond words.* | Reading letters and typography; internal construct representing typographic perception. |
| **Codex VI** | **Chroma** | Colors | `#0251–0300` | *Color shapes perception.* | Distinguishing color and labels; internal construct representing color-label discrimination. |
| **Codex VII** | **Memoria** | Memory | `#0301–0350` | *The past shapes understanding.* | Recalling sequences; internal construct representing sequence recall. |

### 2.2 Act II · Codex VIII–XIV — The Enlightenment

*Tagline:* Explore the unknown.  
*Philosophy:* Testing assumptions and relationships.

| Codex | Title | Theme | Range | Motto | Focus & Internal Symbol Meaning |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **Codex VIII** | **Logica** | Logical Reasoning | `#0351–0400` | *Reason brings order to chaos.* | Drawing conclusions; internal construct representing deductive reasoning. |
| **Codex IX** | **Symmetria** | Symmetry | `#0401–0450` | *Balance reveals harmony.* | Finding symmetry; internal construct representing symmetry detection. |
| **Codex X** | **Perspectiva** | Perspective | `#0451–0500` | *Truth depends on perspective.* | Shifting perspective; internal construct representing perspective shifting. |
| **Codex XI** | **Proportio** | Proportion | `#0501–0550` | *Everything exists in relation.* | Comparing proportions; internal construct representing proportional comparison. |
| **Codex XII** | **Occultatio** | Hidden Patterns | `#0551–0600` | *What is hidden can be discovered.* | Finding hidden clues; internal construct representing hidden-clue discovery. |
| **Codex XIII** | **Illusio** | Visual Illusion | `#0601–0650` | *Appearance is not reality.* | Testing visual illusions; internal construct representing illusion testing. |
| **Codex XIV** | **Aenigma** | Cryptography | `#0651–0700` | *Every mystery holds a clue.* | Decoding ciphers; internal construct representing cipher decoding. |

### 2.3 Act III · Codex XV–XXI — The Transcendence

*Tagline:* Beyond the boundaries of thought.  
*Philosophy:* Unifying capabilities and confronting paradox.

| Codex | Title | Theme | Range | Motto | Focus & Internal Symbol Meaning |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **Codex XV** | **Paradoxum** | Paradox | `#0701–0750` | *Contradiction challenges understanding.* | Examining conflicting assumptions; internal construct representing paradox examination. |
| **Codex XVI** | **Intuitio** | Intuition | `#0751–0800` | *Not every answer begins with reason.* | Recognizing implicit order; internal construct representing implicit-order recognition. |
| **Codex XVII** | **Abstractio** | Abstract Thinking | `#0801–0850` | *Think beyond what exists.* | Connecting abstract concepts; internal construct representing abstract synthesis. |
| **Codex XVIII** | **Ingenium** | Creativity | `#0851–0900` | *Imagination creates possibilities.* | Combining novel rules; internal construct representing creative rule combination. |
| **Codex XIX** | **Chaos** | Complex Patterns | `#0901–0950` | *Even disorder contains patterns.* | Finding order within complexity; internal construct representing complex pattern recognition. |
| **Codex XX** | **Mysterium** | Hidden Truth | `#0951–1000` | *Understanding begins with uncertainty.* | Unifying cross-Codex clues; internal construct representing cross-Codex synthesis. |
| **Codex XXI** | **Infinitum** | Ultimate Mystery | `#1001–1050` | *Knowledge has no final boundary.* | Integrating all mechanics; internal construct representing full-mechanic integration. |

---

## 3. The Codex Archive & 25 Collectible Seals

The collection contains only **Knowledge Seals**, **Act Seals**, and the **Enigma Seal**. Each Codex requires `50/50` solved (not `skipped`/`revealed`) for a one-time atomic grant. An Act Seal is granted automatically upon earning all `7` valid Knowledge Seals in the corresponding Act. The Enigma Seal is granted once when the final puzzle is solved. There is no personality collection.

*Illustrative Example · Codex Archive:* `9 / 21 Codices collected` (`Act I: 7/7`, `Act II: 2/7`, `Act III: 0/7`). *Logica* and *Symmetria* collected; Codex `X–XXI` uncollected.

| Seal Type | Count | Unlock / Grant Rule |
| :--- | :---: | :--- |
| **Knowledge** | `21` | `50/50` valid solves per Codex |
| **Act** | `3` | `7/7` Knowledge Seals within the Act |
| **Enigma** | `1` | Final Enigma solved |
| **Personality** | `24` | Reference marks only; one active identity *(non-collectible)* |

UI details are specified in `../01-foundations-and-models/03-ux-direction-and-screen-inventory.md`; mastery is specified in `02-identity-infinitum-and-retention.md`.

---

## 4. Progression Architecture & Codex States

| System | Player-Facing Indicator |
| :--- | :--- |
| **Story** | Experiments solved / `1,050` |
| **Knowledge collection** | `21` Knowledge + `3` Act + `1` Enigma seals |
| **Identity** | One active personality and qualitative mind journey only |
| **Mastery** | Completed / Mastered / Perfected *(gameplay achievements)* |
| **Depth** | Unlimited earned Knowledge XP / Depth |

Codex states: `Unreleased` *(pack unavailable)*, `Locked` *(milestone or Act prerequisite unmet)*, `Unlocked` *(available, no attempt)*, `In Progress` *(attempted, including unresolved)*, `Completed` *(`50` solved)*, `Mastered`, and `Perfected` *(see trial criteria)*. Content availability, unlock eligibility, completion, and highest mastery are stored separately. Skipping or revealing only advances to the next Experiment within the same Codex—never a milestone or seal. Mastery is not an identity rank.

---

## 5. Milestone Unlock & Shared Progress

*The Freedom of Discovery:* Three initial Codices per Act, expanding choices via milestones, and one shared progress pool. Every available and unlocked Codex may be played at any time.

| Unique Solved in Current Act | Position Unlocked | Total Eligible Codices |
| :---: | :---: | :---: |
| `0` | `1–3` | `3` |
| `25` | `4` | `4` |
| `50` | `5` | `5` |
| `75` | `6` | `6` |
| `100` | `7` | `7` |
| `350` + `7` distinct Knowledge Seals | Next Act *(or Final Enigma after Act III)* | All `7` completed |

### 5.1 Milestone & Completion Formulas (`F-07` – `F-10`)

**`F-07` · Codex Unlock**

`U = min(7, 3 + floor(S_a / 25))`

`S_a` = distinct solved story IDs within Act `a`; `U` = eligible Codices *(not necessarily released)*. Example: `S_a = 75` -> `U = 6`. Eligible unlocks remain permanent; playable availability also requires a released pack and Act eligibility.

**`F-08` · Global Story ID**

`ID = 50(c − 1) + l`

`c` = global Codex number (`1–21`), `l` = local Experiment index (`1–50`). Example: Codex III, Experiment 18 -> `ID 118`.

**`F-09` · Completion Progress**

`S_a = sum_{c=1}^{7} s_c` ; `K_a = sum_{c=1}^{7} 1(s_c = 50)`

`s_c` counts unique assisted or independent solves; `1(condition) = 1` if true, else `0`. Act completion occurs if and only if `S_a = 350` and `K_a = 7` valid seals. Final Enigma requires all `21` Knowledge Seals and `3` Act Seals; no mastery prerequisite applies.

**`F-10` · Completion Percentage**

`Progress = 100 × (s_c / 50)%`

Example: `25` unique solves -> `50%`, including assisted solves. Skip/reveal never counts. Gameplay progress only, not personality.

### 5.2 Shared Puzzle State & Completion Rules

| Status / Event | Story Count | Behavior |
| :--- | :---: | :--- |
| **Locked / Available / In Progress** | `0` | Access state; active attempt can be resumed. |
| **Skipped** | `0` | Next local index available; revisitable. |
| **Revealed** | `0` | Answer shown; next local index available; later valid solve counts as `assisted`. |
| **Solved Assisted** | `+1` first unique solve | Hint used or previously revealed; remains eligible for seal and milestone. |
| **Solved Independent** | `+1` first unique solve | No hint/reveal on this puzzle; first-attempt assessment applies per eligibility. |
| **Replay Solved** | `0` additional | Does not increment milestones, seals, first-completion rewards, or assessment. |
| **Daily / Infinitum / Mastery / Premium** | `0` | Does not increment campaign counters. |

*Exploration progress* is the count of unique puzzles with any outcome (`solved`, `skipped`, `revealed`) out of `50`. *Completion progress* is the count of unique `solved` puzzles out of `50`. The UI displays completion as the primary indicator; unresolved puzzles are shown separately. Example: `20` independent + `5` assisted + `3` skipped + `2` revealed -> `30/50` explored, `25/50` solved; only `25` count toward milestones. Never use the solved count as the next puzzle index.

Each Codex maintains a local sequential frontier (`1–50`), a pending attempt, and unresolved IDs. Manual Codex selection follows: resume pending -> next unplayed on frontier -> review unresolved. `Global ID = (codex_index − 1) × 50 + local_index`; a single record serves both Chronicle and Quick Play. Players may switch modes without resetting an active puzzle; rewards, progression, and assessment commit in a single idempotent transaction. Skipping level `50` does not trigger automatic cross-Codex unlocks; revisiting remains unrestricted.

### 5.3 Staged Release Behavior

Alpha (`150` puzzles / Codex `I–III`): milestones for positions `4–7` may be met but display *Coming Soon* until packs are released. Soft launch requires a minimum of `250` puzzles (`I–V`), ideally `350` (`I–VII`); `250` tests two playable milestones, while `350` tests full Act I completion. At a content boundary, display the end-of-released-content state—never *Act Complete* unless `350` are solved. Pack updates preserve stable IDs, earned unlocks, and ledgers. A new Act opens only when `350` are solved and `7` valid seals are earned, followed by a content availability check. Basic *Infinitum* is available post-FTUE from soft launch onward; direct players there when story content is exhausted.

---

## 6. Progression Simulator & Post-Campaign Handoff

### 6.1 Progression & Quick Play Simulator *(Internal)*

Internal tooling validates unlocks, mode switching, skip/reveal, shared progress, rotation, and staged availability using synthetic puzzle metadata rather than `1,050` authored puzzles. Selector scores represent content priority, never personality scores.

### 6.2 Codex Completion & Post-Campaign Handoff

Experiment `50` is a themed *Final Codex Trial* (distinct from *Mastery Trial*), remaining one of the `50` story puzzles with free recovery and skip/revisit intact. Act transitions provide connecting lore without extra puzzles. Pending attempts resume before new selection; fresh candidates take priority over unresolved recovery. When no fresh released puzzles remain, guide players to unresolved recovery if available; if all released content is exhausted, recommend *Infinitum*. After `1,050` valid solves, the Home CTA becomes *Play Infinitum* while highlighting any unfinished *Enigma*. See `DVS-002 · GDD Ch. 10, 13–20, 28`.

---

## 7. The Lost Manuscript & The Da Vinci Enigma

*The Art of Truth* · Knowledge is collected. Identity is discovered. Truth is revealed.

*The Lost Manuscript* is a Renaissance-inspired fictional work in which the player acts as *The Seeker*. Each completed Codex grants one mandatory fragment (philosophy + geometric clue)—`21` in total, ordered by Codex in the journal, with optional secrets stored separately.

**Final Enigma Eligibility:** `1,050` valid story solves, `21` valid Knowledge Seals, `3` Act Seals, and `21` fragments; playable only when the finale is released (`G4`). The finale requires no identity state, mastery tier, advertisements, purchases, or network connectivity. The journal supplies all required clues without requiring memorization of `1,050` levels.

### 7.1 The Da Vinci Enigma & Secret Discoveries

*Twenty-one paths. Twenty-four minds. Eight dimensions. One truth.* *(Example progress indicator: `9 / 21 Knowledge Seals`.)*

**Optional Secret Discoveries:** *Silent Letter*, *Mirror Truth*, *Missing Page*, *Invisible Circle*.

The clue journal stores essential clues; bonus secrets never gate the main path. Mandatory seals and fragments are granted only once. `21 Codex + 3 Act + 24 Personality + 1 Enigma = 49` core symbolic identities (base motifs and logos excluded).

- `21` = paths of knowledge
- `24` = diversity of identity
- `8` = dimensions
- `1` = final fictional truth

The symbol ring represents relationships across product pillars. The final challenge uses the `21` mandatory clues stored in the journal rather than rote memorization; optional secrets do not determine completion. Draft ending thesis: knowledge is not a final boundary, but a means of discovering the next question. Final answer details remain to be authored.

---

## 8. The Compendium & Discovery Journal

### 8.1 The Compendium — Read-Only Reference

Accessible from *More*, *Explore*, *My Mind*, or Codex detail views. Knowledge and Identity entries are readable from the start; progress indicators originate solely from *Archive* and *My Mind*, not catalog discovery status. Enigma philosophy is available from the start; clues, final answers, and revelations appear only as unlocked. The entire menu is free.

| Section | Scope |
| :--- | :--- |
| **Knowledge** | `3` Acts · `21` Codices |
| **Identity** | `8` Dimensions · `3` Orientations · `24` Types |
| **Enigma** | `21` · `24` · `8` · `1` |

The Knowledge and Identity catalogs share the exact reference content as the Compendium and are not duplicated here.

### 8.2 Discovery Journal

`21` mandatory clue entries are acquired as seals are earned; optional secrets remain separate. Players can read and revisit clue sources for free: *Codex Archive* -> Codex philosophy; *My Mind* -> type details; *Enigma* -> clue journal; returning preserves position. All data is stored locally, with opt-in share/export.

---

## 9. Fragmented Storytelling & Final Challenge

| Act / Stage | Narrative Requirement |
| :--- | :--- |
| **Act I · The Awakening** | Find the lost manuscript; `7` mandatory clues. |
| **Act II · The Enlightenment** | Connect hidden relationships; `7` mandatory clues. |
| **Act III · The Transcendence** | Connect knowledge and identity; `7` mandatory clues. |
| **Final · Trial of Knowledge** | `3` reconstructions × `7` stored fragments; no memorization requirement. |
| **Final · Trial of Identity** | `8` dimension-based mini-puzzles in free order; all players equal, no assessment. |
| **Final · Revelation** | Combined clue-based unique solution; one Enigma Seal; full access to released *Infinitum* presets. |

The three-stage final structure is locked in `DVS-002 · GDD v1.0`:
1. **Trial of Knowledge:** `3` manuscript reconstructions of `7` fragments each.
2. **Trial of Identity:** `8` dimension mini-puzzles in free order.
3. **Revelation:** Combined clue-based unique solution.

Stages execute sequentially with unlimited free guidance and retry, no stage skipping, exact state persistence, and zero advertisements or identity evidence. A single open-ended ending provides a qualitative epilogue if an identity is revealed, or a neutral fallback otherwise. `DVS-003 · PDD` authors actual connectors/glyphs and validates unique solutions; no claim is made that final puzzles are already produced.

Fragmented narrative must remain order-independent within each Act. Fragments stay bound to their originating Codex/Knowledge Seal rather than chronological order. Once all seven seals in an Act are earned, display the connecting Act narrative; collect all `21` mandatory clues before the Final Enigma. Skipping or revealing never grants completion fragments.
