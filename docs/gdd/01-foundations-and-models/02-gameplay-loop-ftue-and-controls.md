# DVS-002 · GDD — Gameplay Loop, FTUE & Controls

| Field | Specification |
| :--- | :--- |
| **Document ID** | `DVS-002 · GDD` |
| **Section** | `01 · Foundations & Models — Gameplay Loop, FTUE & Controls` |
| **Document Version** | `v1.0.0` |
| **References** | `DVS-001 · PRD` (`§03–04`, `§09–10`) · `FR-001`, `FR-004`, `FR-005`, `FR-006`, `FR-023`, `FR-054`, `FR-061`, `FR-073` |

---

## 1. Gameplay Loop Architecture (Chapter 05)

The micro-loop takes top priority. All engagement features depend on puzzle quality and solution explanations.

### 1.1 Core Micro-Loop Stages

| Stage | Player Action / System Behavior |
| :--- | :--- |
| **1. Observe** | Read context and visual elements |
| **2. Think** | Identify patterns and logical relationships |
| **3. Answer** | Tap / submit selection |
| **4. Understand** | Review solution rationale |
| **5. Reward** | Commit transaction once (idempotent) |
| **6. Continue** | Advance to next puzzle or exit |

### 1.2 Loop Hierarchy

| Loop | Trigger | Exit Condition |
| :--- | :--- | :--- |
| **Micro** | Single puzzle | Solve, skip, reveal, or pause |
| **Session** | Multiple episodes | Natural break or exit |
| **Return** | Player returns to application | Resume state, daily challenge, or next milestone |
| **Lifetime** | Long-term progression | Mastery, Depth of Knowledge, Identity, and novel discoveries |

Upon receiving a valid answer, the system must commit the state first and present correctness feedback alongside the explanation prior to continuation. Manual Next is the default behavior. Auto Next is optional and applies solely to regular puzzles after the explanation has been viewed; it must cancel automatically if expandable details are opened, or if a pause, modal, reveal, or major discovery occurs. Timed Brain Madness utilizes automatic progression in accordance with its mode rules.

### 1.3 Acceptance Intent

Disabling Auto Next must not affect progression. Major celebrations must never be skipped automatically.

---

## 2. First-Time User Experience (Chapter 06)

The First-Time User Experience (FTUE) prioritizes delivering the first "aha" moment within `90` seconds. Three introductory experiments utilize fixed story IDs and distinct mechanics.

### 2.1 Onboarding Timeline & Milestones

| Indicative Time | Moment | Design Rule |
| :--- | :--- | :--- |
| `0–15s` | The Invitation | Brief welcome screen; no mandatory login |
| `15–60s` | First Puzzle | `DVS-000001` (*Curiositas*); single-tap logic (proposed content mapping) |
| `1–3m` | Three Perspectives | `DVS-000051` (*Observatio*) + `DVS-000101` (*Forma*); mechanic variety |
| `3–5m` | Three Paths | Chronicle, Codex I–III are eligible |
| `5–10m` | Quick Play / Insight / Infinite Mixed | Post-FTUE; gradual feature introduction |
| `10–15m` | Next Mystery | Milestone progress and Daily Mystery if available |

### 2.2 FTUE Resolution & Feature Introduction Policy

FTUE completion represents the completion status of the onboarding flow, not the automatic granting of three solves. Optional tips may be skipped. If the player encounters difficulty, free guided assistance is provided while preserving the exact pending state. The three story solves are recorded strictly when valid answers are submitted. No forced advertisements are permitted during the FTUE.

At most one feature introduction may occur per natural break. All feature availability follows unlock conditions and release gates rather than popup sequences. Dismissing a tip does not remove access to a feature. The `90`-second target is a design hypothesis, not an enforced timeout.

### 2.3 FTUE Completion Contract

Tips are strictly optional; skipping tips does not grant solve credits. The three story IDs remain available for valid completion. FTUE concludes when the onboarding flow finishes; any pending or unresolved puzzles remain recorded as such. Automatic fullscreen advertisements are prohibited during FTUE. Review proposal: disable voluntary rewarded advertisements during FTUE as well; this proposal is not yet a PRD modification, and free guidance remains universally available.

### 2.4 Acceptance Intent

FTUE must operate in airplane mode, resume cleanly after a force-close, and never grant solve credits when tips are skipped.

---

## 3. Player Controls & Interactions (Chapter 07)

Tap-first controls constitute the foundational engine contract; complex gestures are never mandatory.

### 3.1 Input Contract & Accessibility

| Interaction | Input Contract | Feedback & Accessibility |
| :--- | :--- | :--- |
| **Single selection** | Tap one option | Highlight + submit or auto-validate per puzzle specification |
| **Pair selection** | Select two targets without order | Display first and second selections; allow undo prior to submit |
| **Ordered selection** | Tap targets in sequence | Display visible sequence numbers; allow undo |
| **Double tap** | Two taps on the same target when explicitly instructed | Provide an equivalent accessible button alternative |
| **Hidden target** | Tap a defined region | Sufficiently large target hitbox; independent of pixel precision |
| **Text interaction** | Select letters or words | Generous hit area and localized instruction; typing is not mandatory |

Input debouncing is mandatory so that a single player action cannot produce two outcomes. Validation executes strictly upon a valid submit; partial selections are never penalized as wrong attempts. Accessibility features must never downgrade independent eligibility unless the feature explicitly reveals the solution. Contrast ratios, reduced motion, non-color semantic cues, and screen-reader support are finalized in coordination with `DVS-006 · GDS`.

### 3.2 Acceptance Intent

Single, ordered, and unordered inputs must resolve to a single logical solution; rapid double taps must never trigger accidental duplicate grants.

---

## 4. Experiment Anatomy (Chapter 08)

Every Experiment comprises an instruction, visual payload, interaction contract, feedback, explanation, and outcome. Each puzzle features exactly one primary mechanic.

### 4.1 Structural Elements of an Experiment

| Element | Design Contract |
| :--- | :--- |
| **Header** | Hub / Codex / index indicator; back and pause controls |
| **Instruction** | Clear objective without leaking the answer |
| **Puzzle Area** | Local visual payload; readable responsive layout |
| **Interaction** | Valid tap targets; explicit submit button for multi-select puzzles |
| **Assistance** | Basic/advanced hint, skip, or reveal according to active mode rules |
| **Feedback** | Neutral response on wrong attempt; celebratory discovery on correct solve |
| **Explanation** | Concise solution rationale; expandable detail view |
| **Continuation** | Manual Next by default; mode-specific exceptions permitted |

### 4.2 Interactive Design Lab (Internal Reference Model)

**Playable Experiment · Find the Anomaly (`CODEX III · FORMA / DEMO`)**: *Find the different shape. Tap the single shape that differs.* This synthetic reference model illustrates rule validation only; it does not execute the production engine or persist live gameplay state.

### 4.3 Puzzle Category Metadata

| Category | Core Mechanic | Primary Input |
| :--- | :--- | :--- |
| **Geometry** | Count shapes, identify spatial transformations | Tap object / option |
| **Numerica** | Number sequences, operations, numerical relationships | Tap number |
| **Alphabet** | Alphabetical patterns, missing letters | Tap letter |
| **Chromatica** | Actual color versus text label | Tap color / label |
| **Typography** | Font size, weight, alignment | Tap text |
| **Logic** | Deductive reasoning and relational rules | Tap option |
| **Pattern** | Symbol and numerical sequences | Tap option |
| **Illusion** | Scale and visual perception | Tap object |
| **Symmetry** | Reflection, axes, rotation | Tap shape |
| **Observation** | Spot differing visual details | Tap object |
| **Memory** | Recall brief sequences | Tap up to two options |
| **Paradox** | Instructions that challenge assumptions | Tap answer |
| **Perspective** | Shape relationships from alternate viewpoints | Tap option |
| **Cryptography** | Simple substitution ciphers | Tap option |
| **Abstract** | Cross-element associations and clues | Tap / double tap |

`DVS-003 · PDD` stores the stable ID, mechanic, template/version, category, primary assessment dimension and weights, difficulty tier, content role, locale, visual family, canonical signature, solution, and explanation. `DVS-005 · TDD` defines the physical schema.

### 4.4 Acceptance Intent

Demonstration models are strictly illustrative; production builds must enforce automated validators, accessible tap targets, and fully validated locales.
