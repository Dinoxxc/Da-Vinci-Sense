# DVS-001 · PRD — Core Gameplay & Puzzle System

| Field | Specification |
| :--- | :--- |
| **Document ID** | `DVS-001 · PRD` |
| **Section** | `01 · Foundations & Models — Core Gameplay & Puzzle System` |
| **Document Version** | `v1.0.0` |
| **Status** | `[Locked]` Design Locked · Aligned |
| **References** | `../02-systems-and-specifications/01-knowledge-codices-and-enigma.md`, `../02-systems-and-specifications/02-identity-infinitum-and-retention.md`, `DVS-002 · GDD Ch. 05–12`, `DVS-003 · PDD` |

---

## 1. Core Loop & State Transitions

Players solve visual experiments using one or two simple gesture types:

**Observe** *(Read instruction)* -> **Think** *(Identify rule)* -> **Answer** *(Tap / double tap)* -> **Reveal** *(Feedback & solution)* -> **Progress** *(Insight + unlock)*

| State | Trigger | Behavior / Outcome |
| :--- | :--- | :--- |
| **Ready** | Level loaded | Render puzzle locally, controls active; timer active only in modes that require it. |
| **Playing** | Tap object | Validate target; double tap permitted only if the template allows it. |
| **Wrong** | Incorrect answer | Light neutral feedback; attempt counter increments; puzzle remains active. |
| **Hint** | Select assistance | Display Insight cost or rewarded ad option transparently. |
| **Solved** | Valid answer | Commit local transaction once; display explanation, next, and share actions. |
| **Skipped** | Confirm skip | Chronicle: advance local frontier. Quick Play: close episode and reselect eligible candidate. No credit; unresolved puzzle remains reviewable. |
| **Paused** | Back / background | Save state and pause active timer; resuming does not duplicate rewards. |
| **Exit** | Confirm exit | Save progress and return to the originating screen. |

---

## 2. Core Rules & Five Connected Gameplay Loops

Primary story modes operate without mandatory timers or life penalties. Incorrect answers never deduct *Insight*. Every puzzle has an explainable solution; if two objects are required, sequential selection across two taps with a visual selection indicator is used. Double tap targets the same object within a configurable timing window. Hidden gestures without fair in-puzzle clues are prohibited.

| Loop | Flow | Purpose |
| :--- | :--- | :--- |
| **Experiment** | Observe -> Think -> Answer -> Explain -> Next | *Aha* moment |
| **Knowledge** | Solve -> Complete -> Collect -> Unlock | Story & seals |
| **Identity** | Play -> Evaluate privately -> Discover -> Explore | Self-expression, not grading |
| **Mystery** | Discover -> Save clue -> Connect -> Reveal | Enigma |
| **Infinite** | Challenge -> Adapt -> Master -> Repeat | Long-term replay |

---

## 3. Interaction & Lifecycle Requirements

- **Permitted Controls:** Single tap, double tap on the same target, or two sequential selections (pair/order). Hidden objects, text, negative space, or puzzle-owned UI may serve as targets only when fair clues and accessible hit areas exist.
- **Prohibited Controls:** No mandatory swipe, drag, pinch, or device sensors. Standard navigation and ad controls are never disguised as puzzle clues.
- **Wrong Answers & Reveal:** Wrong answers allow free retry without life loss or *Insight* penalty in Chronicle. *Reveal Answer* marks the puzzle as `revealed`, not `solved`; a subsequent valid solve counts as `assisted`, never as an independent assessment.
- **Shared Campaign State:** Chronicle and Quick Play share a single campaign state. Hint and skip flows fall back gracefully offline; explanation is mandatory after a solve and optional for review after a skip.
- **Persistence & Ad Safety:** Active state is saved before backgrounding or exit. Rewards commit atomically once; no advertisement is shown while the player is actively thinking.

---

## 4. Two Campaign Entry Paths

| Entry Path | Role | Behavior |
| :--- | :--- | :--- |
| **Chronicle** | Manual selection | Select an available Codex, continue the active Experiment, or revisit an earlier unresolved puzzle. Exiting or switching never erases progress. |
| **Quick Play · Mixed Discovery** | Primary Home CTA | Immediately launch the next story puzzle from available Codices. Shares one unified progress pool—not a separate content mode or an extra set of 1,050 puzzles. |

Unlock, storage, and completion rules are defined in `01-knowledge-codices-and-enigma.md`. Candidate selection and variation rules are defined in Sections 8–12 below.

---

## 5. Recovery Assistance System

| Trigger | Free Assistance / Outcome |
| :--- | :--- |
| **1 wrong answer** | Neutral feedback; free retry. |
| **3 wrong answers** | One free basic hint per puzzle if not already delivered. No *Insight* deduction. |
| **5 wrong answers + basic hint delivered** | Free emergency skip; remains unresolved with no completion credit. |
| **Revisit unresolved / repeated difficulty** | Offer free guided approach, one step at a time; no ad or *Insight* requirement. |
| **Guided solve / previously revealed answer** | Player must submit a valid answer; classified as `assisted`; `+1` first unique completion only. |
| **Exit / resume** | Persist attempts, hints delivered, revealed/assisted history, and guide step. No reset of first-attempt eligibility. |

Guided mode may expose intermediate reasoning and the full explanation; if the answer is shown, status remains `revealed` until a valid submission is entered. No tap-to-claim or automatic solve is permitted. Recovery is available offline for every story puzzle, including the final Codex trial and Enigma stages; fresh Mastery Trials remain separate. Paid or assisted records cannot qualify as independent mastery. Engine state and recovery content are specified in `DVS-002 · GDD` and `DVS-003 · PDD`.

---

## 6. Gameplay Contract · GDD Alignment

- **Continuation:** Default continuation is manual *Next*; *Auto Next* is opt-in on natural transitions and never skips past a Knowledge Seal, First Revelation, Act completion, or Enigma.
- **Feedback:** Correct feedback provides a concise explanation plus optional details; no advertisement is shown between a correct answer and its explanation.
- **Story Rules:** Story puzzles are unlimited-attempt and untimed. Persistent completion records are never overwritten by subsequent attempts.
- **Independence & Eligibility:** Skipping without prior assistance allows an independent solve upon revisit, though it does not earn the first-attempt bonus; using a hint, reveal, or guide removes independent eligibility for that specific puzzle.
- **Milestones:** Recovery milestoning is evaluated immediately after every valid solve. See `DVS-002 · GDD Ch. 05–12`.

---

## 7. Rule-Based Templates & 15 Puzzle Categories

Puzzles are built on rule-based templates with controlled variation and editorial content across `15` categories:

| Category | Mechanics | Input |
| :--- | :--- | :--- |
| **Geometry** | Count shapes, identify transformations | Tap object / option |
| **Numerica** | Sequences, operations, numerical relationships | Tap number |
| **Alphabet** | Alphabetical patterns, missing letters | Tap letter |
| **Chromatica** | Actual color vs. text label | Tap color / label |
| **Typography** | Size, weight, alignment | Tap text |
| **Logic** | Deduction and logical relationships | Tap option |
| **Pattern** | Symbol and number sequences | Tap option |
| **Illusion** | Size and visual perception | Tap object |
| **Symmetry** | Reflection, axes, rotation | Tap shape |
| **Observation** | Spotting subtle differences | Tap object |
| **Memory** | Recall short sequences | Tap up to two choices |
| **Paradox** | Instructions that challenge assumptions | Tap answer |
| **Perspective** | Shape relationships from another angle | Tap option |
| **Cryptography** | Simple substitution ciphers | Tap choice |
| **Abstract** | Cross-element associations and clues | Tap / double tap |

### 7.1 Interactive Puzzle Reference Note

An interactive HTML prototype may illustrate rules and feedback using CSS, SVG, and text; it is not a Flutter production build. Example HUD reference: `DA VINCI SENSE 01 / 07 · Insight: 100 · local simulation`.

---

## 8. Content Model, Difficulty Tiers, & Puzzle Contract

| Tier | Characteristics | Example |
| :--- | :--- | :--- |
| **T1 · Introductory** | One direct trait | Find the different letter |
| **T2 · Very Easy** | One simple rule | Sequence `+2` |
| **T3 · Easy** | One pattern with a distractor | Select value, not visual size |
| **T4 · Moderate** | Two relationships | Rotation + symmetry |
| **T5 · Challenging** | Two inferences | Cipher + shape |
| **T6 · Complex** | Three related rules | Layered pattern |
| **T7 · Advanced** | Fair hidden clue | Shape and letter relationship |
| **T8 · Very Advanced** | Cross-domain combination | Numerical code + perspective |
| **T9 · Extreme** | Distractors and multi-rule | Compositional logic |
| **T10 · Maximum Challenge** | Verified complex combination | Enigma-style; never random guessing |

### 8.1 Puzzle JSON Contract

```json
{
  "id": "DVS-000137",
  "schemaVersion": 1,
  "contentVersion": "1.0",
  "category": "typography",
  "template": "numeric_value_selection",
  "difficulty": 3,
  "interaction": "single_tap",
  "instructionKey": "puzzle.137.prompt",
  "objects": [
    {
      "id": "A",
      "text": "24",
      "fontSize": 72
    },
    {
      "id": "B",
      "text": "99",
      "fontSize": 18
    },
    {
      "id": "C",
      "text": "65",
      "fontSize": 42
    },
    {
      "id": "D",
      "text": "12",
      "fontSize": 96
    }
  ],
  "validation": {
    "type": "objectSelection",
    "correctIds": [
      "B"
    ]
  },
  "hintKey": "puzzle.137.hint",
  "explanationKey": "puzzle.137.solution",
  "mindWeights": {
    "Numerical": 0.5,
    "Precision": 0.2,
    "Perception": 0.2,
    "Logic": 0.1
  },
  "targetActiveMs": 15000,
  "reward": {
    "insight": 5
  }
}
```

Pre-release validation requirements: unique ID, registered template, touchable targets, zero ambiguous multiple answers, localized instructions and solutions in every supported language, cross-device seed stability, and layouts that never clip clues. Answers are stored locally; no strong anti-cheat is claimed.

---

## 9. Template Portfolio · Target 240

| Category | Target |
| :--- | :---: |
| **Geometry** | `20` |
| **Numerical** | `20` |
| **Alphabet** | `15` |
| **Color** | `15` |
| **Typography** | `15` |
| **Logic** | `20` |
| **Pattern** | `20` |
| **Illusion** | `15` |
| **Symmetry** | `15` |
| **Observation** | `20` |
| **Memory** | `15` |
| **Paradox** | `15` |
| **Perspective** | `10` |
| **Cryptography** | `15` |
| **Abstract** | `10` |

`240` is a long-term portfolio target. Every template requires a unique-solution solver, generator, parameter bounds, localized instruction, hint, explanation, and test vectors.

Per-phase content targets are defined in Release Gates. Procedural generator and adaptation rules are defined in `../02-systems-and-specifications/02-identity-infinitum-and-retention.md`.

---

## 10. Codex Content Composition · 50:30:20

A Codex represents a knowledge theme rather than a single puzzle type. `DVS-003 · PDD` allocates `25` primary (`50%` core identity), `15` related (`30%` related perspective), and `10` unexpected (`20%` variety and surprise) puzzles from the existing `15` categories. Groups are mutually exclusive content roles; each Experiment is counted once. Illustrative distribution patterns avoid long runs of identical mechanics.

### 10.1 Illustrative Act I Mapping

*(Bronze = primary; olive = related; violet = unexpected; exact `25 / 15 / 10` split. Actual sequences are curated and validated by PDD.)*

| Act I Codex | Primary · `25` | Related · `15` | Unexpected · `10` |
| :--- | :--- | :--- | :--- |
| **Curiositas** | Logic | Observation, Pattern | Geometry, Memory |
| **Observatio** | Observation | Illusion, Typography | Numerica, Logic |
| **Forma** | Geometry | Symmetry, Perspective | Logic, Observation |
| **Numerus** | Numerica | Logic, Pattern | Geometry, Memory |
| **Littera** | Alphabet | Typography, Cryptography | Paradox, Logic |
| **Chroma** | Chromatica | Illusion, Pattern | Memory, Symmetry |
| **Memoria** | Memory | Observation, Pattern | Numerica, Abstract |

This mapping is illustrative rather than the final level bank. Exact category, mechanic, and tier distribution across all `21` Codices is owned by `DVS-003 · PDD`.

### 10.2 Experiment Progression Curve per Codex

| Experiment | Phase | Intent |
| :--- | :--- | :--- |
| `01–10` | Familiarization | Introduce core mechanics |
| `11–20` | Exploration | Rule variations |
| `21–30` | Combination | Combined mechanics |
| `31–40` | Advanced | More complex inference |
| `41–49` | Deep thinking | Challenge and recovery |
| `50` | Final Codex Trial | Theme finale; remains one of the 50 story puzzles |

The campaign uses curated tiers and sequences punctuated by recovery puzzles; Quick Play never alters puzzle rules, seeds, or answers. Dynamic tier adaptation that generates new puzzles belongs strictly to *Infinitum*.

---

## 11. Mixed Discovery · Selection Contract

Quick Play is an entry point into Chronicle powered by an automated selector. It resumes an active Quick Play puzzle if one exists; otherwise, it builds a candidate pool from the newest unlocked and incomplete Act. Completed prior Acts remain manually playable; replaying them does not increment campaign counters. When the campaign is complete, present a prompt for *Enigma* or *Infinitum* rather than fabricating new story levels.

| Stage | Rule |
| :--- | :--- |
| **1 · Eligibility** | Act unlocked; pack available; stable ID; puzzle not yet solved. Per Codex, take the pending incomplete attempt (if any) or the next unplayed Experiment. Skip `skipped`/`revealed` puzzles while fresh puzzles remain in the Act. |
| **2 · Revisit** | If no fresh candidates remain, select unresolved `skipped`/`revealed` puzzles from unlocked Codices. Offer *Review unresolved* + exit; avoid auto-loops if all are skipped again. |
| **3 · Filters** | Apply anti-repetition rules to candidates; if all fail, apply sequential bounded fallback. Eligibility rules must never be relaxed. |
| **4 · Rank** | Compute internal priority; select the highest value; tie-break deterministically by lowest global puzzle ID. History spans Chronicle and Quick Play and persists across restarts. |
| **5 · Present** | Load puzzle, originating Codex label, local position, and assistance state. Never reroll an active puzzle when returning to Home. |
| **6 · Commit** | Valid solve/skip/reveal -> atomic commit; evaluate eligible milestones, seals, and rewards; record history once per closed displayed episode, then repeat selection. |
| **7 · End / Release Boundary** | Show Act transition after `7` seals; if the next pack is unavailable, show *Coming Soon* alongside revisit/available mode options. Never unlock an Act via skip or fabricate content. |

### 11.1 Selection Priority Formulas · Internal Only (`F-01` – `F-06`)

**`F-01` · Selection Priority**

`P = 0.30C + 0.25M + 0.20R + 0.15D + 0.10B`

`C` = category novelty, `M` = mechanics/templates, `R` = Codex rotation, `D` = tier fit, `B` = progress balance. All factors range `0–100`; used strictly for internal content priority.

| Factor | Weight | Definition / Formula Reference |
| :--- | :---: | :--- |
| **C · Category variety** | `30%` | Category frequency in recent episode history (`F-02`). |
| **M · Mechanic/template** | `25%` | Mechanic frequency and template recency (`F-03`). |
| **R · Codex rotation** | `20%` | Recency of candidate Codex (`F-04`). |
| **D · Difficulty balance** | `15%` | Distance from target tier (`F-05`). |
| **B · Progress balance** | `10%` | Unique solves in candidate Codex (`F-06`). |

**`F-02` · Category Novelty**

`C = 100(1 − (n_c / N))`

`N` = episode history length (`<= 10`); `n_c` = count of matching category; when `N = 0`, `C = 100`.

**`F-03` · Mechanic & Template**

`M = 50(1 − (n_m / N)) + 50min(1, (g_t / 15))`

`n_m` = matching mechanic count; `g_t` = number of intervening episodes since template. When no history exists, `M = 100`; an unseen template contributes full novelty.

**`F-04` · Codex Rotation**

`R = 100min(1, (g_c / 7))`

`g_c` = episodes since candidate Codex; unseen = `100`.

**`F-05` · Difficulty Fit**

`D = max(0, 100 − 20|t − t_target|)`

`t` = candidate tier; `target` = last successful tier, or `1`/`4`/`6` on a new Act. Lower target by `1` after two hard/non-solve episodes; clamp to `1–10`.

**`F-06` · Progress Balance**

`B = 100(1 − (s_c / 50))`

`s_c` = unique solves in candidate Codex.

*Example internal selection:* `C = 100`, `M = 90`, `R = 70`, `D = 95`, `B = 65` -> `P = 87.25`. Highest eligible `P` wins; deterministic ID tie-break. Hard content and access gates cannot be relaxed.

Weights and normalization represent baseline playtest configurations; `DVS-002 · GDD` and `DVS-003 · PDD` specify hard tiers per Act (proposed `>= 4/6/8`), while `DVS-005 · TDD` specifies history persistence structures. Resuming does not create a new episode; manual replay is not a source of new completion or rewards.

---

## 12. Anti-Repetition, Fallback, & Quick Play Preferences

| Rule | Default / Interpretation |
| :--- | :--- |
| **`AR-001` Category streak** | Maximum `2` consecutive identical categories when other valid candidates exist. |
| **`AR-002` Mechanic streak** | Maximum `2` consecutive identical mechanics. |
| **`AR-003` Template cooldown** | `15` other puzzle episodes before repeating the same template. |
| **`AR-004` Diversity** | Target minimum `4` categories within a `10`-episode window when available. Uses window projection and coverage priority; not a hard blocking gate. |
| **`AR-005` Difficulty streak** | Maximum `2` consecutive hard puzzles when a recovery candidate is available. |
| **`AR-006` Recovery** | Prioritize a lighter candidate after a hard streak or two non-solve outcomes, without altering an already-displayed puzzle. |
| **`AR-007` Exact duplicate** | Zero identical puzzles in a first-time curated campaign; intentional replay remains available. |
| **`AR-008–010` Other variety** | Codex rotation, visual variety, and unexpected category inclusion. Manual Codex choice is respected; sequence rules are validated at authoring time. Specific *Infinitum* category filters are excluded from cross-category diversity targets. |

**Fallback Order:** Ignore rotation priority -> relax diversity window -> relax template cooldown -> relax category/mechanic and difficulty streak limits -> next eligible puzzle. If no fresh candidates exist, use unresolved review; if no eligible content exists, display end-of-content / *Coming Soon*. Never relax answer validation, pack access, unlock gates, stable IDs, or idempotency.

### 12.1 Quick Play Preferences (`P1`)

| Preference | Selector Behavior |
| :--- | :--- |
| **Surprise Me *(default)*** | Existing `F-01` weights; one-tap Home launch, no mandatory menu. |
| **Take It Easy** | Target tier `−1` (clamped); favor recovery candidates; identical campaign IDs. |
| **Challenge Me** | Target tier `+1` (clamped); preserve hard access and anti-repetition. |
| **Continue My Journey** | Convenience route to the most recent playable Codex, not a new engine; otherwise defaults to Quick Play. |

Preferences are optional, retained locally with a reset-to-default option. They never alter curated puzzle answers or bypass the frontier; pending puzzles resume before selecting a new one. If no suitable tier exists, normal bounded fallback applies. `P1` validation is governed by `DVS-002 · GDD` and `DVS-006 · GDS`.

### 12.2 Selection & Difficulty Contract · GDD Alignment

Curated wave difficulty is defined per Act, with hard thresholds at Act I `T4+`, Act II `T6+`, and Act III `T8+`. Recovery sets target `−1` after two hard or two non-solve outcomes, without repeated cumulative decrements. History tracks closed episodes; resuming does not create a new episode. `F-01`–`F-06` remain fixed, with deterministic tie-breaking by lowest global ID. Anti-repetition acts as a preference with bounded fallback; availability, sequence, validity, deduplication, and active resume must never be relaxed. `DVS-003 · PDD` sets integer tier allocations, target durations, and calibration bands. The generator prioritizes structural and mechanic novelty rather than purely visual changes.
