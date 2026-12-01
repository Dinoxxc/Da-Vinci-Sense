# DVS-001 · PRD — Economy, Monetization & Commercial Products

| Field | Specification |
| :--- | :--- |
| **Document ID** | `DVS-001 · PRD` |
| **Section** | `02 · Systems & Specifications — Economy, Monetization & Commercial Products` |
| **Document Version** | `v1.0.0` |
| **Status** | `[Locked]` Design Locked · Aligned |
| **References** | `02-identity-infinitum-and-retention.md`, `DVS-002 · GDD Ch. 34`, `DVS-004 · GEDD`, `DVS-005 · TDD` |

---

## 1. Insight Economy & Virtual Currency Principles

**Insight** is a single, non-transferable virtual currency with no cash value and no cash-out mechanism. **Knowledge XP** and **Seals** are progression and collection artifacts, not currencies.

Core economic invariants:
- **Non-Negative Balance:** The Insight balance (`B`) shall never become negative (`B >= 0`). Debits are committed only when the wallet holds sufficient balance and the requested service is delivered atomically.
- **Zero-Deadlock Assistance:** Free retry and offline assistance follow the rules defined in `../01-foundations-and-models/02-core-gameplay-and-puzzle-system.md`, ensuring players with `0 Insight` are never blocked from progression.
- **Idempotent Grants:** Every reward and entitlement uses a unique one-time key to prevent duplicate grants.
- **Multiplier Scope:** Bonus multipliers apply exclusively to the actual eligible base solve reward (`5` Insight + optional `3` first-attempt bonus), never to Knowledge XP, Seals, real-money purchases, or IAP currency grants.
- **Identity Neutrality:** Changing or evolving a *Mind Personality* grants no economic reward.

### 1.1 Insight Sources & Sinks Ledger

| Source / Sink | Amount | Rule |
| :--- | :--- | :--- |
| **Initial Balance** | `+100` | Granted once upon profile creation |
| **Level Solved** | `+5` | Granted once per unique eligible level |
| **First Attempt Correct** | `+3` | One-time bonus; requires zero hints and zero skips |
| **Daily Mystery Complete** | `+20` | Granted once per UTC day |
| **Codex Complete** | `+100` | Granted once per Codex upon reaching `50/50` solved |
| **Achievement** | `+25` | Proposed standard; one-time automatic grant; no duplicate economic reward for overlapping milestones |
| **Rewarded Earn** | `+30` | Granted after verified ad reward callback; proposed maximum `5` grants per UTC day |
| **Reveal Hint** | `-20` | First hint |
| **Advanced Hint** | `-30` | Second hint |
| **Skip Puzzle** | `-50` | Requires explicit player confirmation |
| **Reveal Answer** | `-75` | Marks puzzle as unsolved/revealed; grants no solve reward |
| **Daily Reward** | `+10` | Granted once per UTC day |
| **Weekly Enigma** | `+50` | Granted once per UTC week |
| **Act Complete** | `+300` | Granted once per Act |
| **Mastery Achievement** | `+50 / +100` | Proposed: first Mastered `+50`, first Perfected `+100`; cumulative only if unclaimed; Standard Run only; final balancing governed by GEDD |
| **Double Insight** | `+ actual base reward` | Extra grant issued once after verified ad callback |
| **Theme Trial** | `-50` | Optional; equivalent to an ad-based theme trial |
| **Standard Frame** | `-250` | Owned permanently once acquired |
| **Standard Theme** | `-400` to `-1,000` | Owned permanently once acquired |
| **Card Style** | `-300` to `-750` | Owned permanently once acquired |
| **Seal Animation** | `-500` to `-1,000` | Owned permanently once acquired |

### 1.2 Ledger Rules, Procedural Cap, & Anti-Duplication

- **Global Procedural Cap:** Procedural *Insight* rewards are capped at `100` eligible first unique solves per UTC day globally across all procedural modes, enforced via canonical signature deduplication across presets.
- **Story Exemption:** First completions of curated story puzzles are not subject to the procedural daily cap.
- **Over-Cap Consumption:** A first procedural completion occurring beyond the daily `100`-solve cap is still consumed as solved; no retroactive *Insight* grant is issued on a subsequent day. **Knowledge XP** may still be earned when signature qualification is met.
- **Rewarded Ad Budget:** Rewarded *Insight* earn grants (`+30`) are capped at a maximum of `5` grants per UTC day, nested within the global cap of `12` rewarded ad grants per UTC day.
- **Non-Eligible Modes:** Archived practice, replays, and paid retries grant no additional per-puzzle *Insight* or XP rewards. Premium expansion *Insight* and XP policies remain pending GEDD approval.
- **Period Keys:** Daily reward, Daily Mystery, and Weekly Enigma claims use distinct period type keys that exclude the content pack version, preventing duplicate claims after pack updates.

### 1.3 Economic Formulas (`F-23` – `F-25`)

**`F-23` · Daily Insight Sources**

```text
E = 5N_s + 3N_f + 30N_r + 10D + 20M + 50W + G
```

Where `N_s` = reward-eligible unique solves (story solves + capped procedural solves); `N_f` = independent first-attempt subset of `N_s` (no hints or skips); `N_r` = rewarded earn ad grants (`N_r <= 5`); `D, M, W` = eligible one-time daily reward (`D`), Daily Mystery (`M`), and Weekly Enigma (`W`) claim flags (`0` or `1`); `G` = other unique milestone grants, eligible double-reward grants, or verified cosmetic/bundle currency grants.

**`F-24` · Planned Sinks**

```text
C = 20H + 30A + 50S + 75R + X
```

Where `H` = paid basic hints; `A` = paid advanced hints; `S` = paid puzzle skips; `R` = paid answer reveals; `X` = other actual committed debits (e.g., Atelier cosmetics, theme trials). Free guidance is excluded.

**`F-25` · Wallet Conservation**

```text
B_next = B_prev + E_actual − C_committed
```

Only affordable debits are committed (`B >= 0`). Silent clamping that grants an unaffordable service is prohibited. Planned net `E − C` may be negative in analytical models; unmet spending demand must be modeled separately.

*Illustrative Example:* `30` solves (`150`), `24` first-attempt bonuses (`72`), `2` earn ads (`60`), plus daily reward (`10`) and Daily Mystery (`20`) yield `312` Insight; subtracting `2` basic hints (`40`) results in a net gain of `+272` Insight/day before other expenses.

### 1.4 Mode Eligibility Matrix (`GDD Ch. 34` Alignment)

Only the first eligible valid completion qualifies for per-puzzle grants. Paid or rewarded retries, replays, and archived practice grant no new per-puzzle rewards. Applicable milestone or period keys remain separate. Premium expansion policy is pending GEDD approval and is not assumed active.

| Game Mode | Story Credit | Insight Grant | Knowledge XP | Identity Evidence |
| :--- | :--- | :--- | :--- | :--- |
| **Chronicle / Quick Play** | Yes | Eligible | Eligible | Qualified |
| **Infinite Mixed / Dimension Presets** | No | Eligible | Eligible | Qualified |
| **Zen** | No | Eligible | Eligible | Conditional comparable |
| **Brain Madness / Hardcore** | No | Eligible | Eligible | No |
| **Daily / Weekly** | No | Eligible | Eligible | No |
| **Mastery** | No | Milestones only | No | No |
| **Memory Chamber / Impossible / Mind Training** | No | Eligible | Eligible | No |
| **Challenge Code / Archived Practice** | No | No | No | No |
| **Premium Expansion** | No | GEDD pending | GEDD pending | No |
| **Final Enigma** | Final gate | Applicable achievement only | No | No |

---

## 2. Monetization Philosophy & Advertising Strategy

**Da Vinci Sense** adopts an ads-first hybrid monetization model complemented by paid convenience and cosmetic expression. The entire main story, *Geometria Mentis* identity, Archive, Compendium, and Final Enigma remain 100% free.

| Revenue Stream | Potential (Hypothesis) | Priority | Mechanism |
| :--- | :--- | :--- | :--- |
| **Rewarded Ads** | Very High | `P0` | Opt-in hint, earn, retry, and double Insight; granted via verified callback |
| **Interstitial Ads** | Very High | `P0` | Natural breaks only; governed by global frequency caps |
| **Remove Forced Ads** | High | `P1` | Lifetime non-consumable entitlement; verified purchase |
| **Native Ads** | Medium | `P2` | Clearly labeled non-clue Compendium placement test only |
| **Rewarded Interstitial** | Medium | `P2` | Explicit intro and decline option; capped; disabled for ad-free buyers |
| **Theme Store** | High | `P1` | Earned and paid cosmetic themes |
| **Insight Purchase** | Medium | `P2` | Consumable currency; no cash value, non-transferable |
| **Premium Puzzle Pack** | High | `P1` candidate / `P2` release | Additional curated content only |
| **Premium Mind Report** | Medium | `P2` | Extended local report and PDF export entitlement |
| **Identity Card Customization** | Medium | `P1` | Optional export visual styles; never alters personality |
| **Collector's Edition** | High | `P1` candidate / `P2` release | One-time bundle; released only when all component conditions are met |
| **Brand Sponsorship** | Medium | `P3` | Clearly labeled optional challenge or collaboration |
| **Merchandise** | Medium | `P3` | Physical geometric apparel and accessories |
| **Physical Puzzle Book** | Medium | `P3` | Print puzzle book and answer guide |
| **Game Licensing** | Medium | `P3` | Commercial contract for distribution or branded use |

*Note:* Potential ratings represent internal product hypotheses rather than empirical market data. `P1 candidate` indicates items eligible for early validation; packs and bundles remain `P2` on the current roadmap until content, billing security, and QA are complete.

### 2.1 Advertising Guardrails & `F-26` Eligibility

- **FTUE Protection:** The First-Time User Experience (FTUE) is 100% free of automatic ads and forced ad offers.
- **Eligibility Thresholds:** Automatic fullscreen ads are permitted only after FTUE completion, at a natural break, with `>= 5` valid solves and `>= 120` active seconds since the last fullscreen ad.
- **Global Caps:** Maximum `3` automatic fullscreen impressions per session (`30` minutes inactivity reset) and `6` per UTC day globally. Counters persist across hubs, app restarts, and UTC day boundaries as applicable.
- **Protected Moments:** Automatic ads are strictly prohibited at app launch, during active puzzles, on wrong answers, during solution explanations, during revelations or celebrations, during active *Brain Madness* or *Hardcore* runs, during *Zen* sessions, and inside *Archive*, *My Mind*, or *Final Enigma*.
- **Commit Before Continuation:** Celebrations and base rewards must be committed before eligible continuation transitions.
- **Graceful Degradation:** If no ad is filled, the device is offline, consent is absent, or the ad is not ready, gameplay continues immediately without blocking.
- **Ad-Free Entitlement:** *Remove Forced Ads* disables all automatic fullscreen formats, including `P2` rewarded interstitials, while preserving voluntary rewarded ads.
- **Excluded Formats:** Banner ads and app-open ads are prohibited. `P2` native and rewarded interstitial formats remain gated.

**`F-26` · Automatic Fullscreen Eligibility**

```text
Eligible = F ∧ N >= 5 ∧ A >= 120 ∧ I_s < 3 ∧ I_d < 6 ∧ G
```

Where `F` = FTUE completed; `N` = valid solves since the last fullscreen ad; `A` = active seconds since the last fullscreen ad (or initial session start); `I_s / I_d` = automatic fullscreen impressions served in the current session / current UTC day; `G` = consent granted, ad ready, permitted transition, no ad-free entitlement, and no ad stacking. Eligibility must be checked and reserved atomically before display, and only actual served impressions increment the counters.

**Rewarded Ad Opt-In Cap:**
- Proposed maximum of `12` successful rewarded grants per UTC day across all placements, including a maximum of `5` earn grants (`+30` Insight).
- Minimum `30` active seconds spacing between voluntary fullscreen rewarded offers, with per-action deduplication (one per puzzle/hint-index or result/run/trial as applicable).
- Free retry and guidance remain available when caps are reached.
- Any fullscreen ad (including voluntary rewarded ads) resets the `120`-second active cooldown for automatic fullscreen ads, preventing immediate automatic follow-up.
- `P2` rewarded interstitials count toward both the automatic cap and applicable reward cap; declining carries zero penalty.

### 2.2 Placement Matrix & Rewarded Catalogue

| Placement | Rewarded | Forced Interstitial | Native |
| :--- | :--- | :--- | :--- |
| **Home / Store** | Optional earn | No | No |
| **Gameplay** | Voluntary hint/skip only | No | No |
| **Level / Mode Result** | Double Insight / assisted practice retry only | After explanation, on permitted transitions if cap-eligible; never Zen/Enigma | No |
| **Codex / Act Completion** | Optional eligible bonus after ceremony | After celebration/reward and explicit continuation if cap-eligible | No |
| **Daily / Weekly Result** | Optional bonus | Cap-eligible | No |
| **Archive / My Mind / Enigma** | No | No | No |
| **Compendium** | No | No | `P2` labeled only |

| Placement | Reward | Trigger | Fallback if Declined / Unavailable |
| :--- | :--- | :--- | :--- |
| **Reveal Hint** | Basic hint | Before hint delivery | Free retry / Insight / emergency fallback |
| **Advanced Hint** | Advanced hint | Before advanced hint delivery | Insight or retry |
| **Skip Experiment** | Temporary skip | Before skip confirmation | Free emergency skip / Insight; marked unsolved |
| **Reveal Solution** | Answer explanation | After explicit confirmation | Insight or keep trying; no solve credit |
| **Double Insight** | Extra grant equal to actual base reward | Eligible solve result | Claim base reward |
| **Daily Bonus** | Separate Insight bonus | Daily offer | Standard daily claim remains free |
| **Brain Madness Retry** | Optional assisted practice | After run ends | Free fresh Standard Run; no standard record advantage |
| **Endless Mind Continue** | *DEFERRED* · no valid failure state in Infinite Mixed | Not active in release scope | Infinite Mixed is unlimited; free continuation |
| **Mastery Trial Retry** | Assisted Practice only | After run ends | Free fresh Standard Run; no mastery qualification |
| **Bonus Experiment** | Bonus puzzle | Result or Explore | Core content remains free |
| **Theme Trial** | Preview premium theme | Atelier | Free static preview; optional limited trial |
| **Bonus Puzzle Pack** | Free bonus sample | Expansion detail | Preview sample; not mandatory; paid pack remains separate |

Twelve candidate placements are retained for traceability, with *Endless Mind Continue* deferred (`11` remaining candidates). Retries and continues provide convenience only and cannot improve unassisted records, grant paid Knowledge XP, award Mastery seals, or alter *Mind Personality*. One ad event yields at most one grant via verified reward callback (never on impression alone), and no rewards are granted for ad clicks. Implement Google Mobile Ads SDK with regional UMP consent, test ads during QA, user privacy controls, accurate Play Data Safety declarations, and target audience disclosures. `P0` operates ads-only until the billing verification gate is approved.

### 2.3 Optimization & Revenue Simulation Formulas (`F-27` – `F-29`)

| Strategy | Objective | Validation Signal |
| :--- | :--- | :--- |
| **Ad Mediation** | Increase demand competition once volume scales | Actual eCPM, fill rate, latency, revenue / DAU |
| **Regional Pricing** | Match local purchasing power | Net conversion and refund rate by region |
| **Localization** | Expand global market reach | Install-to-first-solve and retention by locale |
| **Ad Preloading** | Reduce missed eligible transitions | Ad ready rate; zero gameplay wait |
| **Frequency Capping** | Protect puzzle immersion | D1/D7 retention, post-ad session exits |
| **Placement A/B Testing** | Optimize actual served revenue | Revenue / DAU and retention holdout |
| **Product Bundling** | Increase average basket value | Incremental net revenue, overlap/refund rates |
| **Cross Promotion** | Acquire players for future titles | Attributed installs where consent permits |
| **Organic Sharing** | Reduce user acquisition cost | Share opens and attributable installs; zero PII |
| **Content Expansion** | Extend player lifetime value | Expansion pack conversion and replay rate |

**`F-27` · Monthly Ad Revenue:** `R_ads = 30 × DAU × o × FX × (re_r + ie_i / 1000)` (`o` = eligible online share `0–1`, `r` / `i` = served rewarded/interstitial impressions per eligible DAU/day, `e_r` / `e_i` = format eCPMs in USD, `FX` = IDR/USD exchange rate, `30`-day month).

**`F-28` · Monthly IAP Proceeds:** `MAU = round(DAU × k); B = round(MAU × c)` (`k >= 1`, `c` = buyer conversion `0–1`, `B` = unique paying users).

**`F-29` · Hybrid Total:** `R_total = R_ads + B × ARPPU × (1 − f)` (`f` = assumed store fee; excludes taxes, refunds, UA, and dev costs; for ads-only, `B = 0`).

*Illustrative Example (Modeling Assumption, Not Forecast):* `DAU = 10,000`, `o = 0.7`, `r = i = 2`, `e_r = $3.00`, `e_i = $1.50`, `FX = 16,500` yields `Rp31,185,000` in monthly ads-only revenue.

---

## 3. In-App Purchases (IAP) & Collector's Edition

All in-app purchases are one-time transactions; subscriptions are excluded from the current baseline. `NC` denotes non-consumable and `C` denotes consumable. IDR and USD figures are regional pricing hypotheses; actual checkout prices must always be retrieved dynamically from Play Billing.

| Proposed SKU | Product | IDR (Rp) | USD ($) | Type | Gate | Entitlement / Value |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `dvs_remove_forced_ads` | Remove Forced Ads | `49,000` | `2.99` | `NC` | `P1` | Disables all automatic fullscreen formats; voluntary rewarded ads remain |
| `dvs_insight_100` | Insight 100 | `15,000` | `0.99` | `C` | `P2` | `100` Insight |
| `dvs_insight_300` | Insight 300 | `39,000` | `2.49` | `C` | `P2` | `300` Insight |
| `dvs_insight_750` | Insight 750 | `79,000` | `4.99` | `C` | `P2` | `750` Insight |
| `dvs_insight_2000` | Insight 2,000 | `149,000` | `8.99` | `C` | `P2` | `2,000` Insight |
| `dvs_theme_imperium` | Premium Theme: Imperium | `15,000` | `0.99` | `NC` | `P1` | Permanent theme entitlement |
| `dvs_theme_amethyst` | Premium Theme: Amethyst | `15,000` | `0.99` | `NC` | `P1` | Permanent theme entitlement |
| `dvs_theme_aureum` | Exclusive Theme: Aureum | `29,000` | `1.99` | `NC` | `P1` | Permanent theme entitlement |
| `dvs_frame_pack_01` | Geometric Frame Pack | `15,000` | `0.99` | `NC` | `P1` | `3` cosmetic frames (proposed) |
| `dvs_card_pack_01` | Identity Card Pack | `29,000` | `1.99` | `NC` | `P1` | `3` export styles (proposed) |
| `dvs_mind_report` | Premium Mind Report | `29,000` | `1.99` | `NC` | `P2` | Regenerate extended local report |
| `dvs_exp_mirror` | The Mirror Manuscript | `29,000` | `1.99` | `NC` | `P2` | `75` additional experiments |
| `dvs_exp_numbers` | The Forbidden Numbers | `29,000` | `1.99` | `NC` | `P2` | `100` additional experiments |
| `dvs_exp_paradox` | The Chamber of Paradox | `29,000` | `1.99` | `NC` | `P2` | `100` additional experiments |
| `dvs_exp_chaos` | The Geometry of Chaos | `39,000` | `2.49` | `NC` | `P2` | `125` additional experiments |
| `dvs_exp_alphabet` | The Silent Alphabet | `29,000` | `1.99` | `NC` | `P2` | `75` additional experiments |
| `dvs_exp_infinite` | The Infinite Mind | `39,000` | `2.49` | `NC` | `P2` | `150` additional experiments |
| `dvs_theme_bundle_01` | Premium Theme Bundle | `79,000` | `4.99` | `NC` | `P2` | Active only when bundle value exceeds standalone price; future palette set TBD |
| `dvs_collector_01` | Collector's Edition | `149,000` | `8.99` | `NC` | `P2` | Launch bundle plus one-time `1,000` Insight |

### 3.1 Collector's Edition & Pricing Integrity

**Positioning:** *Da Vinci Sense Collector's Edition* — `Rp149,000 / US$8.99` (One-Time Purchase · No Subscription).

| Included Component | Standalone Reference | Entitlement |
| :--- | :--- | :--- |
| **Remove Forced Ads** | `Rp49,000` | Lifetime entitlement; disables all automatic fullscreen ads |
| **All Launch Premium Themes** | `Rp59,000` | *Imperium* + *Amethyst* + *Aureum*; excludes future themes |
| **Exclusive Geometric Frame** | Not sold separately | Collector-specific frame; cosmetic only |
| **Premium Mind Report** | `Rp29,000` | Permanent local report regeneration |
| **Exclusive Card Templates** | Not sold separately | Collector-specific presentation; preserves authentic seal |
| **1,000 Bonus Insight** | Bundle-only grant | Granted once per verified bundle transaction/account mapping |
| **First Expansion Pack** | `Rp29,000` | *The Mirror Manuscript*; other expansion packs excluded |

- **Pricing Integrity:** The standalone SKUs total `Rp166,000` (`49,000 + 59,000 + 29,000 + 29,000`). The `Rp149,000` bundle price represents `Rp17,000` savings across comparable standalone components; marketing copy must never claim percentage discounts on items without standalone prices. Component overlap must be disclosed prior to purchase.
- **Theme Bundle Pricing Conflict:** The `Rp79,000` Theme Bundle hypothesis remains recorded, but the three launch paid themes total only `Rp59,000` separately. The `Rp79,000` bundle must remain inactive unless additional real value is added and comparative pricing is re-validated.

### 3.2 Purchase Lifecycle, Option A Security, & `F-30`

| State / Case | Expected Behavior |
| :--- | :--- |
| **Offline / Billing Gate Disabled** | Hide buy CTA; display cached owned entitlements; all core modes remain playable |
| **Product Unavailable** | Display unavailable state; never fabricate or hardcode fallback purchase prices |
| **Pending / Cancelled** | Grant no entitlement or Insight; allow normal retry |
| **Purchased, Verified** | Commit atomic grant keyed by unique token; deduplicate callbacks; acknowledge or consume per product type |
| **App Closed Mid-Flow** | Resume reconciliation on next launch; prevent duplicate grants |
| **Restore on New Install** | Reconcile verified non-consumable ownership online; never promise restoration of spent consumables or local puzzle history |
| **Refund / Revocation** | Reconcile online and revoke affected premium entitlement; preserve story and earned progress; apply explicit consumable refund policy |
| **Bundle Owned Overlap** | Grant only missing persistent benefits; enforce one-time bonus ledger; prevent duplicate report or pack grants |
| **Chargeback or Fraud** | Review verification and grant controls; never revoke core free game access |

**Security Decision (Option A — Zero-Backend at `G4`):** Ads-only monetization is the default under a strict zero-backend architecture. Google recommends secure backend purchase verification; therefore, `P1`/`P2` IAP remains gated until the security design is approved. A minimal purchase-verification service may be evaluated in later phases without altering offline gameplay.

**`F-30` · SKU Margin Simulator:** `Net = u × p × (1 − r) × (1 − f)` (`u` = paid units, `p` = unit price, `r` = modeled refund share, `f` = assumed store fee). *Example:* `100` Collector's Edition units × `Rp149,000` × `0.98` × `0.85` = `Rp12,411,700` estimated proceeds before taxes and costs.

---

## 4. Premium Expansion: *The Lost Experiments*

*The Lost Experiments* comprises six optional curated expansion packs totaling `625` target experiments, strictly separate from the `1,050` story experiments, `21` Codices, `25` collectible seals, and Final Enigma prerequisites.

| Exp. | Title | Focus | Experiments | Scope | Proposed Price |
| :--- | :--- | :--- | :---: | :---: | :--- |
| **Exp. 01** | *The Mirror Manuscript* | Reflection & Illusion | `75` | `3 × 25` | `Rp29,000 · $1.99` |
| **Exp. 02** | *The Forbidden Numbers* | Numerical & Logic | `100` | `4 × 25` | `Rp29,000 · $1.99` |
| **Exp. 03** | *The Chamber of Paradox* | Mystery & Mind Tricks | `100` | `4 × 25` | `Rp29,000 · $1.99` |
| **Exp. 04** | *The Geometry of Chaos* | Spatial & Geometry | `125` | `5 × 25` | `Rp39,000 · $2.49` |
| **Exp. 05** | *The Silent Alphabet* | Letters & Cryptography | `75` | `3 × 25` | `Rp29,000 · $1.99` |
| **Exp. 06** | *The Infinite Mind* | Advanced Mixed Puzzles | `150` | `6 × 25` | `Rp39,000 · $2.49` |

### 4.1 Expansion Rules & Post-Launch Waves

- **Discovery & Preview:** Accessed via `Explore -> The Lost Experiments`; proposed `5` free sample experiments per pack (included within advertised count), playable offline when bundled.
- **Content Manifest & Offline Execution:** Includes `packId`, `version`, `locale`, `puzzle IDs`, answer validation, rationale, difficulty, and content hash. Executes 100% offline once installed; verification and restoration require online connectivity.
- **Reward & Progression Boundary:** Independent progress; zero core seals, story progression, *Mind Personality* advantage, or Final Enigma credit. *Insight* and *Knowledge XP* grants remain disabled until an approved GEDD configuration is active.
- **Conditional Waves:** **Wave A** (*The Mirror Manuscript*), **Wave B** (*The Forbidden Numbers* + *The Silent Alphabet*), **Wave C** (*The Chamber of Paradox* + *The Geometry of Chaos*), **Wave D** (*The Infinite Mind*). Release cadence is governed by retention, conversion, completion, refund rates, and QA sign-off.

---

## 5. The Atelier & Premium Identity Products

### 5.1 Nine Initial Visual Themes

Themes alter UI presentation only; they never modify gameplay rules, the `24` authentic *Mind Personality* seals, or puzzle color semantics. Every theme provides a free static preview, and free light, dark, and accessibility options remain permanently available without spending.

| Theme | Access / Price | Visual Description | Primary Palette |
| :--- | :--- | :--- | :--- |
| **Renaissance** | Default / Free | Antique parchment, classic serif, warm ink | `#efe4cc` · `#8d714a` |
| **Nocturne** | Free Dark Access | Low luminance with readable gold and neutral contrast | `#1e2229` · `#d3bc91` |
| **Blueprint** | `600` Insight | Technical diagram, cool navy and cyan | `#163b65` · `#b3d9ee` |
| **Monochrome** | Free Accessibility | Neutral high contrast; non-color semantic alternatives | `#efefed` · `#343434` |
| **Imperium** | `Rp15,000 / $0.99` | Burgundy with muted gold | `#3d1c26` · `#e0c37d` |
| **Jade** | `400` Insight | Deep green and pale jade | `#193d38` · `#b5d3af` |
| **Amethyst** | `Rp15,000 / $0.99` | Violet ink and silver-lilac | `#342b47` · `#c9b9e3` |
| **Obsidian** | Achievement Unlock | Minimalist black and silver | `#101010` · `#b7b7b7` |
| **Aureum** | `Rp29,000 / $1.99` | Deep bronze and gold accent | `#322a1c` · `#e7bf62` |

### 5.2 Cosmetics Acquisition & Interaction Flow

| Category | Illustrative Content / Method | Pricing / Condition |
| :--- | :--- | :--- |
| **Interface Theme** | `9` initial palettes; achievement / Insight / purchase | Refer to Section 5.1 theme catalogue |
| **Typography Style** | Licensed serif / sans-serif pairs; default readability override | Earned or future cosmetic price TBD |
| **Profile Frame** | `3` geometric borders; preserves authentic identity seal | Standard `250` Insight; premium pack `Rp15,000` |
| **Identity Card Style** | `3` alternate card export layouts | `300`–`750` Insight; card pack `Rp29,000` |
| **Seal Animation** | Programmatic draw, pulse, reveal | `500`–`1,000` Insight; respects reduced-motion setting |
| **Puzzle Success Effect** | Subtle lines and particles; disable toggle available | Earned or future paid cosmetics; price TBD |
| **Sound Theme** | Optional short audio cues; background music optional | Earned or future pack; price TBD |
| **App Icon** | Alternate geometric icon if supported by Android launcher | Optional; subject to feasibility and release review |
| **Theme Trial** | Optional rewarded ad or `50` Insight; proposed `10` active minutes | Free static preview always; clear expiry, zero auto-charge |

**Atelier Interaction Flow:** `Browse (Theme / Frame / Effect / Card)` -> `Preview (Free sample; optional trial)` -> `Acquire (Achievement / Insight / verified IAP)` -> `Equip (Local preference & restore)`. Color-blind and high-contrast overrides always take precedence.

### 5.3 Premium Mind Report — *The Portrait of Your Mind*

**Product Profile:** `GEOMETRIA MENTIS · PERSONAL REPORT` (`Rp29,000 / $1.99`, also included in Collector's Edition), one-time report entitlement regenerated deterministically from local data.

- **Report Contents:** (1) Identity philosophy and eight dimensions (qualitative interpretation), (2) Natural tendencies and complementary perspectives to explore, (3) Approach to discovery, (4) Qualitative journey milestones, (5) Recommended practice challenges, (6) Local PDF export and premium identity card templates.
- **Free vs. Premium:** Core identity, geometric seal, 8-dimension qualitative descriptions, philosophy, basic card, and basic Mind Journey remain 100% free. Premium adds expanded gameplay trends, expanded qualitative narrative, detailed rule-based practice recommendations, PDF export, and premium report card templates.
- **Scientific & Privacy Guardrails:** Zero numeric identity scores, percentiles, confidence values, radar charts, or performance grades in any surface, PDF export, or accessibility tree. Insufficient sample coverage displays an explicit insufficient-discoveries state. Not an IQ test or clinical instrument.

### 5.4 Commercial Acceptance Criteria

Every visible product must map to its exact SKU and localized Play Billing price; only verified purchases grant entitlements; permanent entitlements restore online while offline launch works; theme bundle cannot ship at a price exceeding standalone items; and zero payment is required for any of the `21` story Codices, identity, Archive, Compendium, or Final Enigma. Cosmetics never increase Knowledge XP, records, Mastery status, or identity scores.
