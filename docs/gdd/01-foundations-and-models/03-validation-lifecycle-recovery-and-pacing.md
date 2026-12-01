# DVS-002 · GDD — Validation, Lifecycle, Recovery & Pacing

| Field | Specification |
| :--- | :--- |
| **Document ID** | `DVS-002 · GDD` |
| **Section** | `01 · Foundations & Models — Validation, Lifecycle, Recovery & Pacing` |
| **Document Version** | `v1.0.0` |
| **References** | `DVS-001 · PRD` (`§03–05`, `§08`, `§13`, `§20`) · `FR-002`, `FR-005`–`FR-010`, `FR-053`, `FR-059`, `FR-062`, `FR-075` |

---

## 1. Answer Validation & Feedback (Chapter 09)

Wrong answers serve as instructional feedback rather than punishment. The "aha" moment must occur before any advertisement or next-puzzle transition.

### 1.1 Validation Events & State Transitions

| Event | System Response | Resulting State |
| :--- | :--- | :--- |
| **Valid correct, first attempt unassisted** | Correct feedback + explanation + unique grant | Solved independent; first-attempt bonus eligible |
| **Valid correct after wrong attempt** | Explanation + base grant | Solved independent |
| **Valid correct after hint / guide / reveal** | Explanation + base grant | Solved assisted |
| **Wrong submitted answer** | Neutral retry feedback | Pending; wrong counter `+1` |
| **Invalid / incomplete selection** | Explain input requirement | Pending; no wrong count increment |
| **Double submit** | Ignore already committed event | No duplicate reward |
| **Exit before submit** | Persist exact state | Pending |

### 1.2 Unique Logical Solution Formula (`G-01`)

`G-01 · Unique logical solution`:

$$\sum_{x \in X} V(x) = 1$$

Where $X$ denotes the set of logical answer classes. For unordered selections, identical permutations are canonicalized. The validator accepts only valid equivalent solutions.

Explanations must always align with the validator and must never rely solely on color cues. Wrong-answer feedback must never belittle the player. During replay, feedback remains accessible but never alters the initial completion record.

### 1.3 Acceptance Intent

Ambiguous puzzles, puzzles without a valid solution, or puzzles with explanations inconsistent with the validator must be rejected.

---

## 2. Experiment Lifecycle & Game States (Chapter 10)

Completion history and attempt state are two distinct logical stores. The progression frontier is not identical to the solved count.

### 2.1 Experiment Lifecycle Stages

| Stage | Definition |
| :--- | :--- |
| **Locked** | Prerequisite milestone or Act not yet satisfied |
| **Available** | Eligible and released in the local content pack |
| **In Progress** | Pinned active attempt state |
| **Outcome** | Solve, skip, or reveal resolution |
| **Commit** | Atomic state persistence |
| **Continue** | Advance to next experiment or enter recovery |

### 2.2 Event State Transitions

| Event | Attempt State | Persistent Effect |
| :--- | :--- | :--- |
| **New puzzle** | Pending | No solve recorded until valid answer submitted |
| **Wrong answer** | Pending | Wrong counter increments; zero penalty |
| **Solve independent** | Finalized | First unique solve + applicable grant |
| **Solve assisted** | Finalized | First unique solve + assisted grant |
| **Skip / reveal exit** | Unresolved | Frontier advances; no completion credit |
| **Reveal then valid submit** | Finalized assisted | Completion recorded once |
| **Pause / background** | Pending | Persists selection, attempt count, and assistance history |
| **Replay solved** | Practice | Never revokes or alters original completion |

An episode record for novelty tracking is logged upon closure with an outcome. The first qualified assessment is recorded once and is never overwritten during replay or recovery. Following an unassisted skip, an independent solve remains possible, though the first-attempt bonus is forfeited. Using a hint or reveal removes independent solve credit for that puzzle.

### 2.3 Three Distinct Persistent Records

| Record | Identity Key | Behavior |
| :--- | :--- | :--- |
| **Episode** | Attempt / episode ID | Logged for every closed episode; drives selection history |
| **Completion** | Story ID or canonical puzzle identity | First valid eligible solve; grants are never duplicated |
| **Assessment** | First qualified unique outcome key | Never overwrites prior evidence during recovery or replay |

Skipping without a hint, guide, or reveal does not revoke independent completion eligibility, though it cancels first-attempt credit. `FR-062` in `DVS-001 · PRD` supports this rule; legacy definitions in `§06` require a corresponding PRD patch. If a skip already satisfies assessment qualification, subsequent recovery does not create a second evidence record.

### 2.4 Acceptance Intent

A crash prior to commit restores the last committed state; a crash after commit never duplicates grants.

---

## 3. Hint, Skip, Reveal & Recovery (Chapter 11)

Free recovery serves as a safety net to prevent campaign deadlocks. Paid assistance is strictly a convenience option.

### 3.1 Recovery & Paid Assistance Matrix

| Trigger | Free Recovery | Paid Option (PRD Reference) |
| :--- | :--- | :--- |
| **Wrong 1–2** | Unlimited retries | Basic hint (`20` Insight) |
| **Wrong 3** | Free basic hint if not yet granted | Advanced hint (`30` Insight) |
| **Wrong 5 + basic hint delivered** | Free emergency skip | Skip (`50` Insight) prior to threshold |
| **Unresolved revisit** | Free guided reasoning, including full explanation | Reveal (`75` Insight) convenience |
| **After reveal** | Submit valid answer manually | No automatic solve |
| **Final Enigma** | Free guide and retry | No paid gate; no stage skip |

A basic hint already obtained—whether free or paid—is never charged again. Paid debits execute solely when the service is delivered and the wallet balance is sufficient. If an advertisement results in no-fill, is declined, or the device is offline, free recovery remains fully available. For multi-step Final Enigma stages, players must use guided reasoning until a valid submission is made; stage skipping is prohibited.

### 3.2 Interactive Design Lab (Recovery & Milestone Simulator)

The Recovery & Milestone Simulator is a synthetic internal model for rule verification only; it does not execute the production engine or persist live gameplay.

**Assumptions:** The simulator initializes at `24` solved puzzles in a single Codex, with a wallet balance of `100` Insight and `240` XP; it excludes Act transitions, achievements, and advertisement callbacks. The valid-answer trigger represents the validator contract rather than live puzzle validation.

### 3.3 Acceptance Intent

With zero Insight and no internet connectivity, players must still be able to achieve a valid assisted completion via free recovery.

---

## 4. Session Flow & Difficulty (Chapter 12)

Difficulty must stem from reasoning complexity rather than obscure or ambiguous instructions. Regular sessions are unlimited and untimed.

### 4.1 Difficulty Tier Taxonomy (`T1–T10`)

| Tier | Characteristics | Representative Example |
| :--- | :--- | :--- |
| **T1 · Introductory** | Single direct visual cue | Find the differing letter |
| **T2 · Very Easy** | Single simple rule | Number sequence (`+2`) |
| **T3 · Easy** | Single pattern with a distractor | Select value rather than visual size |
| **T4 · Moderate** | Two interacting relations | Rotation + symmetry |
| **T5 · Challenging** | Two-step inference | Cipher + geometric shape |
| **T6 · Complex** | Three interrelated rules | Multi-layered pattern |
| **T7 · Advanced** | Fair hidden clue | Shape-to-letter relationship |
| **T8 · Very Advanced** | Cross-domain synthesis | Numerical cipher + perspective |
| **T9 · Extreme** | Distractors and multi-rule logic | Compositional logic |
| **T10 · Maximum Challenge** | Verified complex combination | Enigma-style; never random guessing |

### 4.2 Calibration & Pacing Targets (Proposed)

| Tier | Active Target Duration | First-Attempt Target |
| :--- | :--- | :--- |
| **T1** | `5–10s` | `85–95%` |
| **T2** | `8–15s` | `75–90%` |
| **T3** | `10–25s` | `65–80%` |
| **T4** | `15–35s` | `55–75%` |
| **T5** | `20–45s` | `45–65%` |
| **T6** | `25–60s` | `35–55%` |
| **T7** | `35–90s` | `25–45%` |
| **T8** | `45–120s` | `20–35%` |
| **T9** | `60–180s` | `10–25%` |
| **T10** | `90–300s+` | `5–20%` |

These bands serve as playtest calibration targets rather than hard performance benchmarks. Neutral difficulty labels are mandatory. Chronicle employs a curated difficulty wave; Infinite Mixed and eligible dimension presets adapt dynamically. Fixed challenges are non-adaptive. Zen Mode uses manual tier selection, while Brain Madness and Hardcore lock fixed tiers per run.

`T1–T10` are the canonical identifiers. The neutral labels above represent editorial proposals for UI display; legacy PRD labels (*Master/Genius/Transcendent*) require alignment in a subsequent PRD patch without altering tiers, distributions, or formulas.

### 4.3 Acceptance Intent

High difficulty must never rely on undersized hitboxes, ambiguous color cues, or ungrounded guessing.
