# DVS-002 · GDD — Chronicle, Milestones & Quick Play

| Field | Specification |
| :--- | :--- |
| **Document ID** | `DVS-002 · GDD` |
| **Section** | `02 · Systems & Specifications — Chronicle, Milestones & Quick Play` |
| **Document Version** | `v1.3.0` |
| **References** | `DVS-001 · PRD` (`§04–08`, `§13`, `F-01–10`, `F-20–21`) · `FR-002`, `FR-003`, `FR-011`, `FR-031`, `FR-032`, `FR-036`, `FR-043`, `FR-044`, `FR-056`, `FR-057`, `FR-058`, `FR-059`, `FR-067`, `FR-068`, `FR-074` |

---

## 1. Chronicle Architecture (Chapter 13)

Chronicle is a finite narrative campaign featuring semi-linear exploration. Quick Play serves as an alternate entry point into the same underlying Chronicle state.

### 1.1 Story Campaign Structure

| Campaign Segment | Scope |
| :--- | :--- |
| **Act I** | `350` Story Experiments |
| **Act II** | `350` Story Experiments |
| **Act III** | `350` Story Experiments |
| **Final Enigma** | `3` Stages |

Each Act comprises `7` Codices of `50` Story Experiments each (`21` Codices = `1,050` Story Experiments total). As of **`v1.3.0`**, Chronicle uses **strict sequential milestone progression (`F-07`)**: only **Codex 1** is unlocked initially, and `+1` sequential Codex unlocks across `1 -> 21` for every `25` unique valid story solves (`eligibleTotalCodices = min(21, 1 + floor(totalValidSolves / 25))`). Completing `50` valid solves in a Codex grants its **Knowledge Seal**; completing `350` valid solves in an Act grants its **Act Seal** (`symbol_act_1..3`); and completing all 3 stages of **The Final Enigma** (`Gate I -> II -> III`, `0` Insight, `0` Ads) grants the **Enigma Seal**. Quick Play excludes both recent episodes and all previously solved Story IDs so completed studies never repeat.

### 1.2 Five Progression Layers

| System | Player-Facing Indicator |
| :--- | :--- |
| **Story** | Experiments solved / `1,050` |
| **Knowledge Collection** | `21` Knowledge + `3` Act + `1` Enigma Seals |
| **Identity** | Single active Mind Personality and qualitative Mind Journey only |
| **Mastery** | Completed / Mastered / Perfected (gameplay achievements) |
| **Depth** | Unlimited earned Knowledge XP / Depth |

The main story never requires Mastered or Perfected status, a specific active personality, in-app purchases, or paid clues. All mandatory manuscript fragments are granted strictly through Codex completion.

### 1.3 Acceptance Intent

Completing `350` valid solves and earning `7` Seals unlocks the subsequent Act if released, or displays an explicit *Coming Soon* state.

---

## 2. Act & Codex Mechanics (Chapter 14)

Each Codex represents a thematic domain of knowledge rather than a single puzzle category. Reference themes and philosophies are preserved from `DVS-001 · PRD`.

### 2.1 Act I · Codex I–VII: *The Awakening*

*Tagline:* Discover your senses. *Philosophy:* Cultivating the habit of disciplined observation.

| Codex | Title | Domain | Range | Motto & Focus |
| :--- | :--- | :--- | :--- | :--- |
| **Codex I** | **Curiositas** | Curiosity | `#0001–0050` | *Question everything.* Focus: observing differences. Symbol meaning: internal construction representing difference observation. |
| **Codex II** | **Observatio** | Observation | `#0051–0100` | *See what others overlook.* Focus: detecting fine details. Symbol meaning: internal construction representing detail detection. |
| **Codex III** | **Forma** | Geometry | `#0101–0150` | *Everything begins with form.* Focus: decomposing shape and space. Symbol meaning: internal construction representing spatial decomposition. |
| **Codex IV** | **Numerus** | Mathematics | `#0151–0200` | *Numbers reveal hidden order.* Focus: recognizing numerical patterns. Symbol meaning: internal construction representing numerical pattern recognition. |
| **Codex V** | **Littera** | Letters & Typography | `#0201–0250` | *Meaning exists beyond words.* Focus: interpreting letters and typography. Symbol meaning: internal construction representing typographic analysis. |
| **Codex VI** | **Chroma** | Colors | `#0251–0300` | *Color shapes perception.* Focus: distinguishing color from labels. Symbol meaning: internal construction representing color-label distinction. |
| **Codex VII** | **Memoria** | Memory | `#0301–0350` | *The past shapes understanding.* Focus: recalling sequences. Symbol meaning: internal construction representing sequence recall. |

### 2.2 Act II · Codex VIII–XIV: *The Enlightenment*

*Tagline:* Explore the unknown. *Philosophy:* Testing assumptions and relational structures.

| Codex | Title | Domain | Range | Motto & Focus |
| :--- | :--- | :--- | :--- | :--- |
| **Codex VIII** | **Logica** | Logical Reasoning | `#0351–0400` | *Reason brings order to chaos.* Focus: drawing valid conclusions. Symbol meaning: internal construction representing deductive inference. |
| **Codex IX** | **Symmetria** | Symmetry | `#0401–0450` | *Balance reveals harmony.* Focus: identifying symmetry. Symbol meaning: internal construction representing symmetry detection. |
| **Codex X** | **Perspectiva** | Perspective | `#0451–0500` | *Truth depends on perspective.* Focus: shifting viewpoints. Symbol meaning: internal construction representing perspective shift. |
| **Codex XI** | **Proportio** | Proportion | `#0501–0550` | *Everything exists in relation.* Focus: comparing proportions. Symbol meaning: internal construction representing proportional comparison. |
| **Codex XII** | **Occultatio** | Hidden Patterns | `#0551–0600` | *What is hidden can be discovered.* Focus: uncovering hidden clues. Symbol meaning: internal construction representing hidden-clue discovery. |
| **Codex XIII** | **Illusio** | Visual Illusion | `#0601–0650` | *Appearance is not reality.* Focus: testing visual perception. Symbol meaning: internal construction representing perceptual verification. |
| **Codex XIV** | **Aenigma** | Cryptography | `#0651–0700` | *Every mystery holds a clue.* Focus: decoding ciphers. Symbol meaning: internal construction representing cipher decryption. |

### 2.3 Act III · Codex XV–XXI: *The Transcendence*

*Tagline:* Beyond the boundaries of thought. *Philosophy:* Synthesizing capabilities and confronting paradoxes.

| Codex | Title | Domain | Range | Motto & Focus |
| :--- | :--- | :--- | :--- | :--- |
| **Codex XV** | **Paradoxum** | Paradox | `#0701–0750` | *Contradiction challenges understanding.* Focus: examining conflicting assumptions. Symbol meaning: internal construction representing paradox resolution. |
| **Codex XVI** | **Intuitio** | Intuition | `#0751–0800` | *Not every answer begins with reason.* Focus: recognizing implicit order. Symbol meaning: internal construction representing implicit pattern recognition. |
| **Codex XVII** | **Abstractio** | Abstract Thinking | `#0801–0850` | *Think beyond what exists.* Focus: linking abstract concepts. Symbol meaning: internal construction representing abstract synthesis. |
| **Codex XVIII** | **Ingenium** | Creativity | `#0851–0900` | *Imagination creates possibilities.* Focus: combining novel rules. Symbol meaning: internal construction representing creative rule synthesis. |
| **Codex XIX** | **Chaos** | Complex Patterns | `#0901–0950` | *Even disorder contains patterns.* Focus: finding order within complexity. Symbol meaning: internal construction representing complex pattern extraction. |
| **Codex XX** | **Mysterium** | Hidden Truth | `#0951–1000` | *Understanding begins with uncertainty.* Focus: uniting cross-Codex clues. Symbol meaning: internal construction representing cross-Codex synthesis. |
| **Codex XXI** | **Infinitum** | Ultimate Mystery | `#1001–1050` | *Knowledge has no final boundary.* Focus: integrating all mechanics. Symbol meaning: internal construction representing holistic mastery. |

### 2.4 Content Composition & Global Story ID (`F-08`)

| Composition Role | Count per Codex | Share | Purpose |
| :--- | :--- | :--- | :--- |
| **Primary** | `25` | `50%` | Core Codex theme |
| **Related** | `15` | `30%` | Related analytical perspective |
| **Unexpected** | `10` | `20%` | Surprising cross-domain variation |

Experiments `01–49` are structured as alternating waves of confidence, challenge, and recovery. Experiment `50` serves as the themed Final Codex Trial, counts toward the `50`-puzzle quota, and follows standard story rules. Upon `50` valid solves, the player receives the Knowledge Seal and mandatory manuscript fragment; optional Mastery Trials remain separate.

`F-08 · Global story ID`:

$$\text{ID} = 50(c - 1) + l$$

Where $c$ is the global Codex number (`1–21`) and $l$ is the local Experiment index (`1–50`); for example, Codex III, Experiment `18` resolves to `ID 118`.

### 2.5 Difficulty Distribution (Illustrative Targets)

| Tier | Act I (%) | Act II (%) | Act III (%) |
| :--- | :--- | :--- | :--- |
| **T1** | `25` | `0` | `0` |
| **T2** | `30` | `5` | `0` |
| **T3** | `25` | `10` | `0` |
| **T4** | `15` | `20` | `5` |
| **T5** | `5` | `25` | `10` |
| **T6** | `0` | `20` | `15` |
| **T7** | `0` | `15` | `20` |
| **T8** | `0` | `5` | `25` |
| **T9** | `0` | `0` | `15` |
| **T10** | `0` | `0` | `10` |

`DVS-003 · PDD` must convert these percentages into exact integer counts per Codex/Act, totaling exactly `350` per Act. Final puzzle bank assignments are not locked in this document.

### 2.6 Acceptance Intent

Every Codex must contain `50` unique IDs, follow the `25/15/10` thematic composition, and designate Experiment `50` as a themed challenge.

---

## 3. Milestone Unlock System (Chapter 15)

Unlocks are calculated strictly from unique valid solves within the corresponding Act, never from the number of visited puzzles or economic transactions.

### 3.1 Milestone & Completion Formulas (`F-07`, `F-09`, `F-10`)

`F-07 · Codex unlock`:

$$U = \min\left(7, 3 + \left\lfloor \frac{S_a}{25} \right\rfloor\right)$$

Where $S_a$ is the count of distinct solved story IDs within Act $a$, and $U$ is the number of eligible Codices (not necessarily released in the current content pack). Example: $S_a = 75 \rightarrow U = 6$. Eligible unlocks remain permanent; playable availability additionally requires a released content pack and Act eligibility.

`F-09 · Completion progress`:

$$S_a = \sum_{c=1}^{7} s_c ; \quad K_a = \sum_{c=1}^{7} \mathbf{1}(s_c = 50)$$

Where $s_c$ counts unique assisted or independent solves, and $\mathbf{1}(\text{condition}) = 1$ if true, else $0$. Act completion occurs if and only if $S_a = 350$ and $K_a = 7$ valid seals. Final Enigma requires all `21` Knowledge Seals and `3` Act Seals, with zero mastery prerequisite.

`F-10 · Completion percentage`:

$$\text{Progress} = 100 \times \left(\frac{s_c}{50}\right)\%$$

Example: `25` unique solves $\rightarrow 50\%$, including assisted solves. Skips and reveals never count toward solves. These metrics govern gameplay progression only, never personality identity.

### 3.2 Unlock Threshold Schedule

| Solved in Act | New Eligible Position | Total Eligible |
| :--- | :--- | :--- |
| `0` | `1–3` | `3` |
| `25` | `4` | `4` |
| `50` | `5` | `5` |
| `75` | `6` | `6` |
| `100` | `7` | `7` |
| `350 + 7 seals` | Next Act | `3` initial positions of next Act |

### 3.3 Interactive Design Lab (Content Eligibility & Codex Frontier)

This synthetic model is for rule review only; it does not execute the production engine or persist live gameplay.

Act eligibility is strictly decoupled from content pack availability. Values in the simulator assume the prior Act is completed and bound solves to feasible released content. The statuses *locked*, *unreleased*, *in progress*, *completed*, *mastered*, and *perfected* must never overlap semantically. Frontier equals consecutive closed episodes plus one; pending attempts do not advance the explored frontier, and recovery never regresses the frontier.

### 3.4 Acceptance Intent

Verify transitions `24 -> 25` and `49 -> 50`; with a `5`-Codex pack, positions `6–7` must display *Coming Soon* even when milestone thresholds have been met.

---

## 4. Quick Play & Mixed Discovery (Chapter 16)

Quick Play selects story puzzles automatically; it neither creates a separate puzzle bank nor maintains separate campaign progression.

### 4.1 Selection Priority Queue

| Priority | Rule |
| :--- | :--- |
| `1` | Resume active Quick Play puzzle if still pending |
| `2` | Enumerate one frontier candidate per eligible and released Codex in the current Act |
| `3` | Filter by novelty and recovery feasibility constraints |
| `4` | Rank candidates using `F-01`, breaking ties stably by lowest Global Experiment ID |
| `5` | If no fresh candidate exists, pull from the unresolved recovery queue |
| `6` | If all released story content is completed, recommend Infinitum and highlight unfinished Final Enigma |

### 4.2 P1 Selection Preferences

| Preference | Behavior |
| :--- | :--- |
| **Surprise Me** | Default one-tap entry with no menu prerequisite |
| **Take It Easy** | Base target tier minus one, clamped to `1–10` |
| **Challenge Me** | Base target tier plus one, clamped to `1–10` |
| **Continue My Journey** | Resume the most recently played eligible Codex; otherwise fall back to default |

Preferences never reroll an active pending puzzle. Manual Chronicle selection is never blocked by the automatic selector. If an active Quick Play puzzle is solved via Chronicle, the next Quick Play launch selects a new legitimate candidate. Once recovery unlocks a new Codex, priority returns immediately to fresh candidates. After the entire unresolved queue has been skipped again, the recovery session concludes and offers alternate modes.

### 4.3 Acceptance Intent

A single stable ID played through either entry point must grant at most one unique solve and one completion reward.

---

## 5. Dynamic Puzzle Selection (Chapter 17)

Candidate ranking utilizes the canonical PRD formulas. Selection priority is strictly an internal content-pacing metric, never a skill or personality score.

### 5.1 Selection Priority Formulas (`F-01`–`F-06`)

`F-01 · Selection priority`:

$$P = 0.30C + 0.25M + 0.20R + 0.15D + 0.10B$$

Where $C$ = category novelty, $M$ = mechanics/templates, $R$ = Codex rotation, $D$ = tier fit, and $B$ = progress balance. All components range from `0–100` and represent internal content priority only.

`F-02 · Category novelty`:

$$C = 100\left(1 - \frac{n_c}{N}\right)$$

Where $N$ is the episode history length ($\le 10$) and $n_c$ is the count of matching categories; when $N = 0$, $C = 100$.

`F-03 · Mechanic & template`:

$$M = 50\left(1 - \frac{n_m}{N}\right) + 50\min\left(1, \frac{g_t}{15}\right)$$

Where $n_m$ is the matching mechanic count and $g_t$ is the number of intervening episodes since the template appeared. When history is empty, $M = 100$; an unseen template contributes full novelty.

`F-04 · Codex rotation`:

$$R = 100\min\left(1, \frac{g_c}{7}\right)$$

Where $g_c$ is the number of episodes since the candidate Codex appeared; unseen Codices score `100`.

`F-05 · Difficulty fit`:

$$D = \max(0, 100 - 20|t - t_{\text{target}}|)$$

Where $t$ is the candidate tier and $t_{\text{target}}$ is the last successful tier (or `1`/`4`/`6` on a new Act). Lower the target by `1` after two hard or non-solve episodes; clamp to `1–10`.

`F-06 · Progress balance`:

$$B = 100\left(1 - \frac{s_c}{50}\right)$$

Where $s_c$ is the number of unique solves in the candidate Codex.

### 5.2 Operational Constraints & History Rules

$N$ is capped at `10` episodes. Empty history yields maximum novelty; unseen mechanics, templates, and Codices receive maximum novelty per the formulas. Initial base tiers for Act I / II / III are `1` / `4` / `6`, transitioning thereafter to the last solved tier. After two hard or two non-solve episodes, decrement the effective target by one tier (never decrement repeatedly without an intervening outcome). User preferences apply $\pm 1$, clamped to `1–10`.

### 5.3 Interactive Design Lab (Quick Play Priority Model)

This synthetic model is for rule review only; it does not execute the production engine or persist live gameplay.

The simulator uses synthetic candidates and history to demonstrate weighting and template cooldowns only. The full production selector additionally enforces category/mechanic streaks, diversity thresholds, difficulty bounds, frontier rules, and content validity.

### 5.4 Acceptance Intent

Equal scores must break ties by selecting the lowest stable ID; no invalid, locked, or unreleased candidate may ever be selected.

---

## 6. Anti-Repetition & Variety (Chapter 18)

Anti-repetition acts as a soft selection guardrail; content availability, sequence order, uniqueness, answer validity, and ledger integrity remain hard constraints.

### 6.1 Guardrail Rules & Configuration

| Rule | Configuration | Scope |
| :--- | :--- | :--- |
| **Category streak** | Maximum `2` when feasible | Campaign automatic selection |
| **Mechanic streak** | Maximum `2` when feasible | Campaign automatic selection |
| **Template distance** | `15` campaign episodes | Campaign selector |
| **Category diversity** | `>= 4` in last `10` when feasible | Mixed Discovery |
| **Hard streak** | `<= 2` when feasible; Act I `T4+`, II `T6+`, III `T8+` | Recovery preference |
| **Procedural novelty** | Last `100` signatures, last `5` templates | Infinitum generator |
| **Manual play** | Never blocked by soft variety preferences | Chronicle |

### 6.2 Progressive Relaxation Pipeline

1. **All filters**
2. **Relax rotation**
3. **Relax diversity**
4. **Relax cooldown**
5. **Relax streak / difficulty**
6. **Rank valid candidates**

Halt relaxation immediately once at least one candidate satisfies the active filter set. Never relax release gates, frontier boundaries, or answer validity. History logs closed episodes only, never pause/resume events. Story history is shared across Quick Play and Chronicle; procedural history is stored per preset alongside a global reward signature index. Structural and mechanical variety must take precedence over superficial numerical or color variations.

### 6.3 Generator Fallback Policy

Execute a maximum of `20` generation attempts before selecting a prevalidated fallback. Never display an invalid puzzle. If fallback content is exhausted or invalid for the active mode, present a recoverable unavailable/retry state—never a fabricated solution or reward.

### 6.4 Acceptance Intent

If only a single eligible Codex exists, the engine must sustain valid gameplay without deadlocking.

---

## 7. Knowledge Seals & Codex Archive (Chapter 19)

The Knowledge Archive comprises `21` Knowledge Seals, `3` Act Seals, and `1` Enigma Seal. Mind Identity symbols and mastery decorations do not constitute additional collectibles.

### 7.1 Collectible Seals & Symbol Taxonomy

| Type | Count | Grant Rule |
| :--- | :--- | :--- |
| **Knowledge** | `21` | `50/50` solved per Codex |
| **Act** | `3` | `7/7` Knowledge Seals in Act |
| **Enigma** | `1` | Final Enigma solved |
| **Personality** | `24` | Reference marks only; one active |

Grant the Knowledge Seal and manuscript fragment automatically once valid `50/50` completion is committed. Each Act Seal is granted once per Act; the Enigma Seal is granted once after all three stages are solved. The Archive remains accessible offline. Discovery animations may be skipped without forfeiting the grant. Undiscovered clue content remains hidden.

### 7.2 Symbol Inventory Summary

| Category | Count | Notes |
| :--- | :--- | :--- |
| **Knowledge Seals** | `21` | Hexagonal; one per Codex |
| **Act Seals** | `3` | Awarded upon Act completion |
| **Enigma Seal** | `1` | Awarded upon final revelation |
| **Mind Symbols** | `24` | Non-collectible qualitative marks |
| **Collectible Total** | `25` | `21 + 3 + 1` |
| **Core Symbols** | `49` | `25` collectibles + `24` identities |

Symbol definitions in `DVS-001 · PRD` serve as the authoritative reference; `DVS-006 · GDS` owns final artwork production. Highest earned mastery status may visually adorn an already-earned seal without increasing the collectible count.

### 7.3 Acceptance Intent

Exactly one Knowledge Seal is granted per completed Codex; `25` is the strict maximum collectible count.

---

## 8. Mastery & Depth of Knowledge (Chapter 20)

Mastery represents gameplay achievement, whereas Depth represents lifetime activity. Neither affects Mind Identity or grants gameplay power.

### 8.1 Mastery Statuses & Eligibility

| Status | Eligibility |
| :--- | :--- |
| **Completed** | `50` unique valid story solves; grants Knowledge Seal |
| **Mastered** | Fresh Standard Run, `>= 45` independent answers out of `50` finalized slots |
| **Perfected** | Fresh Standard Run, `50` first-attempt independent answers |
| **Assisted Practice** | Rewarded retry advantage; grants no mastery, standard record, or milestone |
| **Highest State** | Permanent within retained profile; cannot be downgraded by subsequent failure |

Equivalent variants must match in theme, category, mechanic, tier, interaction, and complexity while differing in parameters and canonical signature. Any slot closed with solve, skip, or reveal cannot be rewritten within the same run. Starting a new Standard Run is always free. Using an ordinary hint removes independent credit for that specific slot only, not for the entire Standard Run. No per-puzzle rewards are granted during a Mastery Trial.

### 8.2 Mastery & Depth Formulas (`G-02`, `F-20`, `F-21`)

`G-02 · Permanent mastery`:

$$M_{\text{saved}} = \max(M_{\text{prev}}, M_{\text{run}})$$

Where $M \in \{1\text{ (Completed)}, 2\text{ (Mastered)}, 3\text{ (Perfected)}\}$. Evaluate strictly after all `50` slots are finalized in an eligible Standard Run.

`F-20 · Earned XP`:

$$\text{XP} = 10N_i + 5N_a$$

Where $N_i$ and $N_a$ denote unique eligible independent and assisted solves respectively; no repeat grants are permitted. Tier bonuses are deferred.

`F-21 · Depth of Knowledge`:

$$\text{Depth} = 1 + \left\lfloor \frac{\text{XP}}{1000} \right\rfloor$$

Example: `186,500` XP $\rightarrow$ Depth `187`. There is no finite designed end, though infinite unique procedural signatures are not guaranteed.

### 8.3 Interactive Design Lab (Mastery & Lifetime XP)

This synthetic model is for rule review only; it does not execute the production engine or persist live gameplay.

Proposed milestone rewards: `+50` Insight for Mastered and `+100` Insight for Perfected cumulatively, each granted once. Achieving Perfected directly grants both milestone rewards if neither has been previously claimed. XP grants are `+10` for independent solves and `+5` for assisted solves; zero XP is granted from replays or paid retries. Purchases and advertisements never multiply XP. `DVS-004 · GEDD` holds final authority over economic values. Depth grants no gameplay power, discounts, or rankings.

### 8.4 Acceptance Intent

`45` independent answers qualify for Mastered; `49` first-attempt answers cannot qualify for Perfected; a subsequent failed run always retains the highest previously earned status.
