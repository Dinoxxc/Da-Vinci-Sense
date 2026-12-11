# DVS-001 · PRD — UX Direction & Screen Inventory

| Field | Specification |
| :--- | :--- |
| **Document ID** | `DVS-001 · PRD` |
| **Section** | `01 · Foundations & Models — UX Direction & Screen Inventory` |
| **Document Version** | `v1.3.0` |
| **Status** | `[Locked]` Design Locked · Aligned |
| **References** | `01-executive-summary-and-strategy.md`, `../04-appendices-and-traceability/01-requirements-and-acceptance-traceability.md`, `DVS-006 · GDS` |

---

## 1. Visual Identity & Core Palette

*Renaissance minimalism:* ancient manuscripts interpreted as a modern interface.

| Token | Hex | Role |
| :--- | :---: | :--- |
| **Parchment** | `#F2E8D5` | Primary warm manuscript canvas |
| **Sand** | `#D6C3A1` | Secondary surface and dividers |
| **Bronze** | `#92754E` | Primary accent and highlights |
| **Ink** | `#382B20` | Primary typography and line art |
| **Crimson** | `#9F4035` | Alert, error, and emphasis accent |
| **Olive** | `#657858` | Confirmation and subtle status accent |

Use editorial serif typography for headings and clean sans-serif for instructions and numbers requiring high legibility. Geometry is rendered via Canvas / SVG with zero character sprites. Correct/incorrect color cues must always include accompanying text labels or symbols. Color-based puzzle variations must be tested against color blindness; non-color alternatives may be provided as an accessibility mode, with internal assessment equivalence calibrated where mechanics differ.

---

## 2. First-Time User Experience (FTUE)

Target first *aha* moment `<= 90` seconds; `5–15` minutes target early session *(not a strict requirement)*. Three initial story IDs (`DVS-000001`, `DVS-000051`, `DVS-000101` per PDD puzzle mapping) introduce three distinct mechanics. Three Codices are eligible from the start. Maximum one feature introduction per natural break.

| Phase | Target Elapsed | Experience / Exit |
| :--- | :---: | :--- |
| **Invitation** | `0–15 s` | Brief brand intro; skippable animation; continues offline. |
| **First Discovery** | `15–60 s` | One low-friction puzzle, feedback, and explanation. |
| **Aha Moment** | `1–3 min` | Three distinct mechanics total across available Codices; first discoveries count normally. |
| **Three Paths** | `3–5 min` | Show eligible Codices; free choice; introduction to independent save. |
| **Freedom of Discovery** | `5–10 min` | One-tap Quick Play; explain *Insight* only when useful; offer *Infinite Mixed*. |
| **Next Mystery** | `10–15 min` | Milestone preview; Daily Mystery, neutral identity discovery, and progress. Zero forced ads. |

FTUE completion means the flow/guidance has finished (optional tips are skippable)—never automatic solve credit. Only valid submissions increment story solves. Exact state is saved; zero forced ads, accounts, payments, or network requirements. *Infinite Mixed* is `P0` post-FTUE; Quick Play defaults to one-tap. Contextual recommendations are non-blocking; after campaign completion, the primary CTA becomes *Play Infinitum* with unfinished *Enigma* highlighted. Welcome-back is `P1` at `7/30` days. Instrument first valid solve, FTUE flow exit/complete, exposure, and return.

---

## 3. Low-Fidelity Screen Wireframe Concepts

Grayscale wireframes below use English for global UI examples. A preview toggle may switch to the proposed visual palette; these are conceptual references rather than final production designs (`DVS-006 · GDS`).

| Screen ID | Title | Key Copy & Elements |
| :--- | :--- | :--- |
| `HOM-01` | **Home** | `9:41 · 100%` · *The art of thinking — DA VINCI SENSE* · *Choose your next discovery*: `Quick Play · Mixed Discovery`, `Daily Mystery · 7 puzzles`, `Chronicle · Choose a Codex` · Nav: `Home · Explore · My Mind · More` |
| `CDX-01` | **Codex Library** | *The collection — The Codices*: `01 · Curiositas (36 / 50)`, `02 · Observatio (8 / 50)`, `03 · Forma (2 / 50)`, `04 · Numerus (Available · 0 / 50)`, `05 · Littera (Unlock at 50 solved)` · Nav: `Home · Explore · My Mind · More` |
| `GMP-02` | **Gameplay · Numbers** | `< Experiment 037 · ◇ 120` · *What is missing?* `2 · 6 · 12 · 20 · 30 · ?` · Options: `36 · 40 · 42 · 48` · Actions: `Hint · Skip · Share` |
| `GMP-07` | **Correct Answer** | `Experiment 037 / solved` · *A discovery!* `42 is correct. Each term is n × (n + 1).` · `+8 Insight · Progress saved` · Actions: `Next · Mixed Discovery`, `Challenge a friend` |
| `MOD-01` | **Daily Mystery** | *One mystery. Every day.* `Daily Mystery` · `18 Nov 2026 · UTC · 7 puzzles · no timer` · `Streak: 4 days` · CTA: `Begin challenge` · Nav: `Home · Explore · My Mind · More` |
| `MND-01` | **Mind Profile** | *Your identity — My Mind*: `The Architect · D22` · `Spatial · Analytical` · *You see structure within chaos.* · `Structured thinking · Spatial awareness` · CTA: `Share my identity` · Nav: `Home · Explore · My Mind · More` |
| `MST-01` | **Lost Manuscript** | *The unknown — Lost Manuscript*: `9 / 21 Knowledge Seals` · *Clues from any available Codex* · CTA: `View fragments` · Nav: `Home · Explore · My Mind · More` |
| `GMP-09` | **Hint / Rewarded Offer** | `Experiment 037` · *Need inspiration?* `Reveal one clue` · `Watch ad · reveal hint` · `Use 20 Insight` · `Continue thinking` |
| `SOC-01` | **Share Puzzle** | *Share without spoilers* · *Can you solve this?* `A · C · F · J · ?` · `DA VINCI SENSE · Think beyond the obvious.` · Actions: `Share puzzle card`, `Copy store link`, `Share challenge` |
| `MND-02` | **Mind Identity Reveal** | *Your mind is revealed*: `The Architect` · `D22 · Spatial / Analytical` · *You see structure where others see chaos.* · CTA: `Share identity` · Disclosure: `Not an IQ test` |
| `ARC-01` | **Codex Archive** | *The collection — Codex Archive*: `9 / 21 Codices collected` · CTA: `View Knowledge Seals` · Nav: `Home · Explore · My Mind · More` |
| `MND-04` | **Mind Evolution** | *Your journey — Mind Evolution*: `Current · The Architect`, `Earlier · The Observer`, `Initial · The Logician` · CTA: `View history` |
| `MST-05` | **Final Enigma** | *The final mystery — The Da Vinci Enigma*: `21 / 21 Knowledge Seals · full campaign + Act Seals + clues required` · CTA: `Open clue journal` · `No purchase required` |
| `CDX-05` | **Codex Completion** | `Codex I · Curiositas` · *Seal discovered* · `50 / 50 solved · +100 Insight` · CTA: `Choose next Codex / Quick Play` |
| `SOC-02` | **Identity Share** | *Certificate of Mind Identity*: `The Visionary` · `D08 · Intuition / Exploratory` · *What is your mind personality?* · CTA: `Share card` |
| `ARC-02` | **Act Completion** | `ACT I COMPLETE · The Awakening` · `7 / 7 Codices · Act Seal acquired` · CTA: `Continue Act II` · Nav: `Home · Explore · My Mind · More` |
| `CMP-01` | **The Compendium** | *THE LIBRARY — The Compendium*: `Knowledge · Identity · Enigma` · CTA: `Explore philosophy` · Nav: `Home · Explore · My Mind · More` |
| `CMP-05` | **Codex Philosophy** | `CODEX III · Forma` · *Everything begins with form.* · CTA: `Back to archive` · Nav: `Home · Explore · My Mind · More` |
| `CMP-11` | **Personality Detail** | `GEOMETRIA MENTIS · D22 · The Architect` · `Spatial · Analytical · Your identity` · CTA: `View philosophy` · Nav: `Home · Explore · My Mind · More` |
| `INF-01` | **Infinitum** | *BEYOND THE UNKNOWN — Infinitum*: `2,847 solved · Depth 187` · CTA: `Continue ∞` · Nav: `Home · Explore · My Mind · More` |
| `ARC-04` | **Mastery Status** | `CODEX III · Mastery`: `45 / 50 independently solved` · CTA: `Begin new trial` · Nav: `Home · Explore · My Mind · More` |
| `JRN-01` | **Discovery Journal** | *PERSONAL RECORD — Discovery Journal*: `21 mandatory clues · optional secrets` · CTA: `Review clue` · Nav: `Home · Explore · My Mind · More` |
| `ATL-01` | **The Atelier** | *MAKE IT YOURS — The Atelier*: `Themes · Frames · Effects · Cards` · CTA: `Preview themes` · Nav: `Home · Explore · My Mind · More` |
| `ATL-04` | **Mind Report** | *PERSONAL GAME REPORT — The Portrait of Your Mind*: `Thinking patterns · qualitative portrait` · CTA: `Preview report` · Nav: `Home · Explore · My Mind · More` |

---

## 4. Navigation Model

| Entry | Destination | Behavior |
| :--- | :--- | :--- |
| **Home** | Quick Play *(primary CTA)*, Chronicle, Daily Mystery, basic Infinitum *(when released)* | Resume pending puzzle; otherwise select next story candidate; chapter-complete / *Coming Soon* fallback. |
| **Explore** | Chronicle / Infinitum / Trials / The Lost Experiments; links to Archive and Compendium | `P1`/`P2` content appears only when available. |
| **My Mind** | Profile, Mind Journey, Achievements; link to Compendium | Accountless; local state. |
| **More** | The Compendium, The Atelier, Insight, Settings | Root bottom navigation; hidden during active gameplay. |

Tap target areas must be `>= 48 dp` for standard controls; small puzzle clues must still maintain reasonable hit areas. Support text scaling on non-puzzle screens; size- or color-dependent puzzles lock relative proportions and provide accessibility alternatives without leaking answers. Android Back navigates back or pauses—never losing progress.

The Chronicle library displays the `21` Codices along a continuous bottom-to-top cartographic path with strict sequential unlocking (`v1.3.0`: **Codex 1** initially unlocked, `+1` sequential Codex per `25` unique valid solves across `1 -> 21`), real-time per-Codex progress rings, seal/completion badges, and *Coming Soon* for unreleased packs.

> [!NOTE]
> **`v1.3.0` Production Navigation & Screen Alignment:** The root bottom navigation bar from `v1.0.0` concepts is superseded by the asymmetric **Hub-and-Spoke** architecture (`Quick Play / Atelier` hub connecting to `Chronicle`, `Infinitum`, `My Mind`, `Solar Almanac`, `Compendium`, `Challenge Code`, `Pass & Play 2P Duel`, and `Legal & Support`), prefixed by a branded Vitruvian `SplashScreen` and accompanied by `RevelationOverlay` celebration modals. All in-puzzle prompts above the visual canvas are omitted for clean text-free deduction.

---

## 5. Screen & State Inventory (`97` Total)

Total inventory comprises `97` screen and state IDs; shortcuts and comparison states may share the same route. `P1` and `P2` items are not required for soft launch. Quick Play reuses `HOM-01`, `CDX-01–05`, and `GMP-01–10`; resume, unlock notifications, and unresolved reviews are sub-states of existing routes and do not add new IDs to the `97`-screen inventory.

### 5.1 `ONB` · Onboarding (`4`)

| ID | Screen / State | Purpose | Priority |
| :--- | :--- | :--- | :---: |
| `ONB-01` | Splash | Brand identity and local initialization | `P0` |
| `ONB-02` | Introduction | Brief premise; skippable | `P0` |
| `ONB-03` | Language Selection | `EN` / `ID` selection | `P0` |
| `ONB-04` | Interactive Tutorial | FTUE three distinct mechanics using stable story IDs; skip tips and resume | `P0` |

### 5.2 `HOM` · Main Navigation (`2`)

| ID | Screen / State | Purpose | Priority |
| :--- | :--- | :--- | :---: |
| `HOM-01` | Home | Quick Play primary CTA; contextual resume/milestones; post-campaign Play Infinitum + highlight Enigma; `P1` welcome-back state | `P0` |
| `HOM-02` | Explore | Modes and mystery hub | `P0` |

### 5.3 `CDX` · Codex & Level (`5`)

| ID | Screen / State | Purpose | Priority |
| :--- | :--- | :--- | :---: |
| `CDX-01` | Codex Library | Per Act; unlocked, locked, Coming Soon, solved | `P0` |
| `CDX-02` | Codex Detail | Progress and description | `P0` |
| `CDX-03` | Level Selection | Frontier, pending, solved, skipped, revealed | `P0` |
| `CDX-04` | Locked Codex | Milestone + availability / Coming Soon state | `P0` |
| `CDX-05` | Codex Completion | One-time seal grant; choose another Codex / Quick Play | `P0` |

### 5.4 `GMP` · Core Gameplay (`10`)

| ID | Screen / State | Purpose | Priority |
| :--- | :--- | :--- | :---: |
| `GMP-01` | Geometry | Shape canvas | `P0` |
| `GMP-02` | Numbers | Numbers and options | `P0` |
| `GMP-03` | Letters | Letters and patterns | `P0` |
| `GMP-04` | Colors | Actual colors | `P0` |
| `GMP-05` | Typography | Size / font attributes | `P0` |
| `GMP-06` | Hidden Interaction | UI-embedded clues | `P0` |
| `GMP-07` | Correct Answer | Short explanation + optional detail; reward, then manual default / opt-in auto-next | `P0` |
| `GMP-08` | Incorrect Answer | Retry feedback | `P0` |
| `GMP-09` | Hint & Skip | Hint / skip / free guided recovery states | `P0` |
| `GMP-10` | Pause & Exit | Resume / save state | `P0` |

### 5.5 `MOD` · Game Modes (`6`)

| ID | Screen / State | Purpose | Priority |
| :--- | :--- | :--- | :---: |
| `MOD-01` | Daily Mystery | Daily puzzle set | `P0` |
| `MOD-02` | Infinitum Entry (`INF-01`) | Explore shortcut to basic `INF-01` after FTUE | `P0` |
| `MOD-03` | Brain Madness | `60s` active run; post-run review; assisted practice separate | `P1` |
| `MOD-04` | Zen Mind | After FTUE; manual tier, no forced ads during session | `P1` |
| `MOD-05` | The Impossible | Tier `8–10` challenge | `P2` |
| `MOD-06` | Mode Result | Session summary | `P0` |

### 5.6 `MND` · Mind Profile (`6`)

| ID | Screen / State | Purpose | Priority |
| :--- | :--- | :--- | :---: |
| `MND-01` | Mind Profile | Active identity, seal, philosophy, qualitative tendencies | `P0` |
| `MND-02` | Mind Personality | Unknown / Awakening / First Revelation; optional Mind Discovery `P0` reuses modal/route | `P0` |
| `MND-03` | Mind Journey | Qualitative journey and perspective shifts; never a personality collection | `P1` |
| `MND-04` | Mind Evolution | Checkpoint and changed identity | `P0` |
| `MND-05` | My Journey · Gameplay Statistics | Gameplay milestones, solved count, streak, Depth; never identity scores | `P1` |
| `MND-06` | Achievements | Gameplay-only milestone catalog; never personality collection | `P0` |

### 5.7 `MST` · Mystery & Discovery (`5`)

| ID | Screen / State | Purpose | Priority |
| :--- | :--- | :--- | :---: |
| `MST-01` | Lost Manuscript | `21` Knowledge Seals / fragments overview | `P0` |
| `MST-02` | Fragment Collection | Fragment list | `P0` |
| `MST-03` | Fragment Discovered | Milestone notification | `P0` |
| `MST-04` | Secret Chamber | Hidden puzzle | `P1` |
| `MST-05` | Final Mystery | Three-stage Enigma; available at `G4` full story; no ads, free guidance | `G4 / P2` |

### 5.8 `DLY` · Daily Engagement (`4`)

| ID | Screen / State | Purpose | Priority |
| :--- | :--- | :--- | :---: |
| `DLY-01` | Daily Reward | Optional `+10` daily grant; period ledger, reuses daily result | `P0` |
| `DLY-02` | Daily Streak | Streak calendar | `P0` |
| `DLY-03` | Weekly Challenge | `14`-puzzle ISO UTC weekly set; archived practice state | `P1` |
| `DLY-04` | Challenge History | Local history | `P1` |

### 5.9 `SOC` · Social & Viral (`5`)

| ID | Screen / State | Purpose | Priority |
| :--- | :--- | :--- | :---: |
| `SOC-01` | Share Puzzle | Preview + OS share sheet | `P0` |
| `SOC-02` | Share Mind Profile | Share geometric identity | `P0` |
| `SOC-03` | Share Result | Spoiler-free; reuses template for `P1` achievement cards | `P0` |
| `SOC-04` | Generate Challenge | Seed code generation | `P1` |
| `SOC-05` | Enter Challenge | Validate challenge code | `P1` |

### 5.10 `ECO` · Economy (`5`)

| ID | Screen / State | Purpose | Priority |
| :--- | :--- | :--- | :---: |
| `ECO-01` | Insight Store | Balance and simple ledger | `P0` |
| `ECO-02` | Earn Insight | Earn and hint options | `P0` |
| `ECO-03` | Rewarded Ads Offer | Opt-in / unavailable state | `P0` |
| `ECO-04` | Remove Ads | Non-consumable; billing security gate | `P1` |
| `ECO-05` | Purchase Result | Success / pending / error / restore | `P1` |

### 5.11 `SET` · Settings (`5`)

| ID | Screen / State | Purpose | Priority |
| :--- | :--- | :--- | :---: |
| `SET-01` | Settings | Language, privacy, local-save warning, reset | `P0` |
| `SET-02` | Audio & Haptic | Audio and haptic toggles | `P0` |
| `SET-03` | Appearance & Accessibility | Contrast and text scaling | `P0` |
| `SET-04` | How to Play | Gestures and hints guide | `P0` |
| `SET-05` | About & Legal | Credits and privacy policy | `P0` |

### 5.12 `SYS` · System States (`3`)

| ID | Screen / State | Purpose | Priority |
| :--- | :--- | :--- | :---: |
| `SYS-01` | Offline State | Non-blocking service notice | `P0` |
| `SYS-02` | Ad Unavailable | Retry later / free alternative | `P0` |
| `SYS-03` | Reset Progress | Destructive confirmation; verified permanent entitlement restore separate | `P0` |

### 5.13 `ARC` · Collection (`5`)

| ID | Screen / State | Purpose | Priority |
| :--- | :--- | :--- | :---: |
| `ARC-01` | Codex Archive | `21` Codices grouped by Act, `25`-seal progress | `P0` |
| `ARC-02` | Act Completion | Act Seal and reward | `P0` |
| `ARC-03` | Seal Detail | Ownership and Compendium link | `P0` |
| `ARC-04` | Mastery Status | Completed / Mastered / Perfected | `P1` |
| `ARC-05` | Mastery Trial | `50` equivalent slots; Standard vs. Assisted Practice | `P1` |

### 5.14 `CMP` · Compendium (`15`)

| ID | Screen / State | Purpose | Priority |
| :--- | :--- | :--- | :---: |
| `CMP-01` | The Compendium | Knowledge / Identity / Enigma hub | `P0` |
| `CMP-02` | Knowledge Overview | `3` Acts overview | `P0` |
| `CMP-03` | Act Detail | Act philosophy | `P0` |
| `CMP-04` | Codex Encyclopedia | `21` readable entries | `P0` |
| `CMP-05` | Codex Philosophy Detail | Symbol, meaning, and focus | `P0` |
| `CMP-06` | Identity Overview | `8` dimensions and `3` orientations | `P0` |
| `CMP-07` | Eight Mind Dimensions | Dimension definitions | `P0` |
| `CMP-08` | Mind Dimension Detail | Qualitative tendency and practice | `P0` |
| `CMP-09` | Three Mind Orientations | Orientation approaches | `P0` |
| `CMP-10` | The Twenty-Four Minds | All readable; only active identity highlighted | `P0` |
| `CMP-11` | Mind Personality Detail | Philosophy and seal | `P0` |
| `CMP-12` | Enigma Overview | Lore and progress | `P0` |
| `CMP-13` | Enigma Symbol & Philosophy | `21–24–8–1` | `P0` |
| `CMP-14` | Hidden Truth | Spoiler-locked state | `P1` |
| `CMP-15` | Final Revelation | Post-solve state | `P1` |

### 5.15 `INF` · Infinite Play (`7`)

| ID | Screen / State | Purpose | Priority |
| :--- | :--- | :--- | :---: |
| `INF-01` | Infinitum Hub | *Infinite Mixed* `P0` after FTUE; other presets staged | `P0` |
| `INF-02` | Dimension Select | `8` filters / mixed | `P1` |
| `INF-03` | Infinite Session | Generated puzzle; mixed `P0`, extra variants staged | `P0` |
| `INF-04` | Difficulty / Preset | Tier and mode | `P1` |
| `INF-05` | Run Result | Basic run result/streak and Depth; variants staged | `P0` |
| `INF-06` | Depth of Knowledge | XP and record; basic `P0` | `P0` |
| `INF-07` | Hardcore / Madness Result | *Madness* `P1`; *Hardcore* `P2`; records per tier/rules | `P1 / P2` |

### 5.16 `JRN` · Discovery (`3`)

| ID | Screen / State | Purpose | Priority |
| :--- | :--- | :--- | :---: |
| `JRN-01` | Discovery Journal | Mandatory clues + optional secrets | `P0` |
| `JRN-02` | Clue Detail | Review / replay source | `P0` |
| `JRN-03` | Mind Journey · Comparison State (`MND-03`) | Reusable `MND-03`: qualitative milestones; no duplicate route or numeric identity chart | `P1` |

### 5.17 `ATL` · Atelier (`7`)

| ID | Screen / State | Purpose | Priority |
| :--- | :--- | :--- | :---: |
| `ATL-01` | Atelier Home | Themes, frames, effects, cards | `P1` |
| `ATL-02` | Theme Preview | Equip / earn / buy | `P1` |
| `ATL-03` | Cosmetic Detail | Unlock and ownership | `P1` |
| `ATL-04` | Premium Report | Preview / PDF export | `P2` |
| `ATL-05` | Expansion Library | Pack details & availability | `P2` |
| `ATL-06` | Collector Edition | Bundle and purchase state | `P2` |
| `ATL-07` | Restore Purchases | Reconcile entitlements | `P1` |

Commercial status details are specified in `../02-systems-and-specifications/03-economy-monetization-and-commercial.md`.
