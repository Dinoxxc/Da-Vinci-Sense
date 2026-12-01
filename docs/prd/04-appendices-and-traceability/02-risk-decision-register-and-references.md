# DVS-001 · PRD — Risk, Decision Register & References

| Field | Specification |
| :--- | :--- |
| **Document ID** | `DVS-001 · PRD` |
| **Section** | `04 · Appendices & Traceability — Risk, Decision Register & References` |
| **Document Version** | `v1.0.0` |
| **Status** | `[Locked]` Design Locked · Aligned |
| **References** | `../00-governance/01-scope-authority-and-glossary.md`, `DVS-002 · GDD`, `DVS-003 · PDD`, `DVS-004 · GEDD`, `DVS-005 · TDD`, `DVS-006 · GDS` |

---

## 1. Risk Register

| Risk | Impact | Mitigation |
| :--- | :--- | :--- |
| **Rapidly Repetitive Puzzles** | High | Mixed `50:30:20` curation; Quick Play + anti-repetition rules; playtest prior to scaling content |
| **Ambiguous Answers** | High | Unique-solution validator + mandatory editorial review |
| **Excessive Advertising** | High | Global frequency caps (`3/session`, `6/UTC day`), retention guardrails, opt-in rewarded formats |
| **Offline Progress Loss** | Medium | Atomic transactional saves; Android Auto Backup (best effort); privacy-aware backup evaluated in later phases |
| **Local Storage Tampering** | Medium | Zero global leaderboards or cash value; limit economy claims |
| **In-App Entitlement Without Backend** | Medium | Billing validation/acknowledge/restore lifecycle; review fraud risk and future server verification |
| **Brand / Name Similarity** | Medium | Trademark and store search prior to public launch |
| **Protected Content / Visual Similarity** | Medium | Programmatic art or rights-cleared resources; attribution where required |
| **Offline KPI Bias** | Medium | Report telemetry coverage explicitly; complement with qualitative playtesting |
| **Unclear Target Audience** | High | Confirm declared age audience; review Google Play Families policy if applicable |
| **Deadlock / Staged Content Confusion** | High | Separate eligibility from availability; bounded fallback, unresolved review, and release-boundary regression |

---

## 2. Decision Register

| Decision | Baseline / Status | Validation / Owner Action |
| :--- | :--- | :--- |
| **Campaign & Collection** | Agreed: `3` Acts, `21` Codices, `1,050` puzzles; one active personality, no personality collection | `25` collectible seals / `49` core symbols proposed baseline; validate art and content |
| **Mind Identity & Visualization** | Agreed: `24` equal identities (`8×3`), one active; private performance vs. behavioral tendency; zero assessment numbers in player output | GDD/PDD/TDD validate behavioral evidence, opportunity fairness, `40/5` coverage, two-checkpoint margin, and positive language |
| **Lore** | Locked: fragmented *The Lost Manuscript*, `21` mandatory fragments, `3` Enigma stages, optional secrets; single open-ended ending | PDD authors clue set, mini-puzzles, and solutions; GDS assets; zero paid or identity gates |
| **Game Modes & Generation** | Locked: four hubs, `12` presets, `7` trials; progressive `25/100`; staged `P0`–`P2`; `24` proposed achievements | PDD validates templates, `10`-tier calibration, reward/record eligibility; GEDD balances; zero additional game engines |
| **Launch Scope & Staffing** | Alpha `150`; soft launch min `250` / ideal `350` + Infinite Mixed; public `500`–`700` (Closed Beta II) / `1,050` (`G4`); `240` templates full target | Re-estimate content throughput/staffing (`8`-week sketch historical); budget and dates uncommitted |
| **Audience & Localization** | Android-first; `EN`/`ID`; proposed `13+` general audience (not final rating/declaration) | Finalize target age groups, regional privacy/consent, and ad setup before store release |
| **Engineering & Purchases** | Flutter / Sense Engine; 100% offline core; Option A Zero-Backend at `G4`; ads-only default until verification decision | Approve minimal verification backend vs. strict zero-backend; refund/restoration design and fraud review; cloud save optional, not `P0` |
| **Ad Rules** | Zero forced FTUE ads; proposed `5` solves / `120s` / `3` per session / `6` per day; rewarded `12/day` incl. `5` earn, `30s` spacing, per-action dedup | GEDD validates balancing and retention; policy/target audience gates prior to launch |
| **Commercial Pricing & Entitlements** | Pricing, pack quantities, and projections are hypotheses; zero subscriptions; *Premium Portrait* is qualitative; SKU/bundle retained | GEDD/GDS/TDD validate regional pricing, bundle overlap, and entitlements; zero score disclosure in premium/PDF; gate billing |
| **Visual Accessibility** | *Renaissance* light; *Nocturne* dark access; *Monochrome* free; other themes staged | Font licensing, color semantic invariants, contrast, text scaling, and `>= 48 dp` tap targets |
| **Long-Term Growth** | Funding, partners, print channels, licensing terms, costs/dates, and commercial KPI gates undetermined | Validate demand and unit economics; legal clearance prior to launch/manufacturing |
| **Hybrid Casual Puzzle; Personality Without Hierarchy** | Direction approved; public identity scores prohibited | PRD / GDS / QA |
| **Five Loops, Seven Codex Display States, Four Hubs, Achievements** | Design locked in GDD `v1.0`; `24` initial achievements proposed; zero scope removal | GDD/PDD/GEDD/GDS validate implementation |
| **Semi-Linear Campaign & Quick Play** | Agreed: `3` initial, `+1` per `25` unique solved, shared progress, independent solves; Quick Play primary CTA; `50:30:20`; anti-repetition | GDD/PDD validate thresholds/weights, tier curve, category spread, unresolved, and release gates; TDD/GDS persist and present consistently |

---

## 3. GDD Alignment Register — Product-Level Delta

The detailed `221`-entry register resides in `DVS-002 · GDD` to avoid conflicting copies. The `15` final alignment decisions below provide product-level traceability (`206` original entries remain referenced in GDD).

| Alignment | Product Impact / PRD Location |
| :--- | :--- |
| **FTUE Resolution** | `01-foundations-and-models/02-core-gameplay-and-puzzle-system.md`, `03-ux-direction-and-screen-inventory.md`, `01-requirements-and-acceptance-traceability.md`: zero auto-solve, optional tips |
| **Progression State** | `02-systems-and-specifications/01-knowledge-codices-and-enigma.md`, `03-operations-and-controls/01-technical-architecture-and-analytics.md`: separate frontier, attempt, exploration, completion |
| **Mind Discovery** | `02-systems-and-specifications/02-identity-infinitum-and-retention.md`, `01-foundations-and-models/03-ux-direction-and-screen-inventory.md`, `01-requirements-and-acceptance-traceability.md`, `03-operations-and-controls/02-qa-acceptance-and-release-roadmap.md`: `P0`, free choices |
| **Identity Comparability** | `02-systems-and-specifications/02-identity-infinitum-and-retention.md`: defer if incomparable |
| **Assessment Dedup** | `02-systems-and-specifications/02-identity-infinitum-and-retention.md`, `03-operations-and-controls/01-technical-architecture-and-analytics.md`: first qualified outcome only |
| **Procedural Cap** | `02-systems-and-specifications/03-economy-monetization-and-commercial.md`: zero retroactive reward |
| **Archived Practice** | `02-systems-and-specifications/02-identity-infinitum-and-retention.md`, `03-economy-monetization-and-commercial.md`: zero new period/XP/Insight |
| **Advertising Budget** | `02-systems-and-specifications/03-economy-monetization-and-commercial.md`: automatic `3/session`, `6/day`; rewarded `12` incl. `5` earn |
| **Mastery Integrity** | `02-systems-and-specifications/02-identity-infinitum-and-retention.md`: standard vs. assisted practice |
| **Premium Eligibility** | `02-systems-and-specifications/03-economy-monetization-and-commercial.md`: GEDD pending |
| **Generator QA** | `03-operations-and-controls/02-qa-acceptance-and-release-roadmap.md`: `10k/template` AND `1k/tier` |
| **Acceptance Phase** | `03-operations-and-controls/02-qa-acceptance-and-release-roadmap.md`: `40` scenarios mapped by release |
| **Release Baseline** | `03-operations-and-controls/02-qa-acceptance-and-release-roadmap.md`: `150` / `250`–`350` / `500`–`700` / `1,050` |
| **Formula Governance** | `01-requirements-and-acceptance-traceability.md`: versioned SSOT; `F-01`–`F-32` retained |
| **GDD Language** | `DVS-002` Indonesian and English game terms; PRD `EN`/`ID` product locale unchanged |

---

## 4. Long-Term Business Opportunity (`P3`)

**Da Vinci Sense** has the long-term potential to expand from an offline mobile brain puzzle into a broader intellectual entertainment brand beyond in-app advertising and IAP. All opportunities below represent conditional `P3` explorations contingent on validated market demand—not launch commitments—and exert zero impact on core development or in-game collectible counts.

### 4.1 Candidate `P3` Brand Extensions

- **01 / Print — Physical Puzzle Book:** Original curated puzzles, explanations, and themed editions. Validate via sample PDF or preorder demand test; print only after unit-margin validation. *Revenue model:* unit sales / retail and distribution.
- **02 / Collectible — Mind Personality Cards:** `24` geometric identities produced as an educational/reference art deck (never a gameplay collection requirement), complete with descriptions and game links. *Revenue model:* deck sales via limited print test.
- **03 / Apparel — Mind Merchandise:** T-shirts, notebooks, stickers, and accessories featuring rights-cleared original seals. Validate via print-on-demand prior to holding inventory. *Revenue model:* margin per order / royalty.
- **04 / Art — Geometric Art Prints:** Codex and personality seal posters in monochrome and premium palettes as physical licensed artwork. *Revenue model:* direct sales / wholesale.
- **05 / Partnership — Brand Sponsorship:** Optional, clearly labeled sponsor features or challenges outside the main story, with zero sponsored clues or forced purchases. *Revenue model:* fixed campaign fee / contract.
- **06 / Licensing — Game Licensing:** Licensed puzzle engine or content for educational institutions, publishers, or entertainment partners under separate rights, scope, support, and territory agreements. *Revenue model:* license fee / royalties.

### 4.2 Business Opportunity Matrix & Non-Negotiable Commercial Principles

| Opportunity | Minimum Viable Test | Economics to Validate | Entry Gate / Risk |
| :--- | :--- | :--- | :--- |
| **Puzzle Book** | Free sample + waitlist or print sample | Retail price − print − shipping − distributor − returns | Original authored content, proofreading, rights clearance |
| **Mind Cards** | Render mock deck and test demand | Price − packaging − print − fulfillment | Zero clinical positioning; original seal rights |
| **Merchandise** | Print-on-demand `1`–`2` designs | Contribution margin per order | Quality samples, returns, brand/trademark clearance |
| **Art Prints** | Small poster set, preorder | Price − production − logistics | Print quality and color consistency |
| **Sponsorship** | One optional, labeled campaign pilot | Fee − production − support − moderation | Ad disclosure, target age, privacy, platform policy |
| **Licensing** | One B2B pilot / proof of concept | License fee − customization − support − royalties | Legal terms for scope, ownership, territory, maintenance |

Market entry follows the Integrated Release Gates (`G5 / P3`). The main story, Compendium, core identity, all free *Infinitum* access, and the `25` core collectible seals remain permanently free. *Da Vinci Sense* will never sell *Mind Personalities*, assessment scores, Knowledge XP, or Mastery status, and includes no subscriptions in the current baseline. Sponsorship, physical goods, and licensing revenues are excluded from in-app financial forecasts unless independently validated.

---

## 5. External References & Internal Design Authority

### 5.1 Framework, Advertising, & Privacy References

- [Flutter Casual Games Toolkit](https://docs.flutter.dev/resources/games-toolkit)
- [Flutter Google Mobile Ads Quick Start](https://developers.google.com/admob/flutter/quick-start)
- [Google Play Better Ads Experiences](https://support.google.com/googleplay/android-developer/answer/12271244?hl=en)
- [AdMob Flutter UMP Privacy](https://developers.google.com/admob/flutter/privacy)
- [Google Play User Data Policy](https://support.google.com/googleplay/android-developer/answer/10144311?hl=en)
- [Google Play Developer Program Policy](https://support.google.com/googleplay/android-developer/answer/18265346)

### 5.2 Billing & Commercial Implementation References

- [Google Play Billing Integration](https://developer.android.com/google/play/billing/integrate)
- [Purchase Verification & Fraud Prevention](https://developer.android.com/google/play/billing/security)
- [One-Time Purchase Lifecycle](https://developer.android.com/google/play/billing/lifecycle/one-time)
- [Google Play Payments Policy](https://support.google.com/googleplay/android-developer/answer/9858738)
- [Google Play Service Fees](https://support.google.com/googleplay/android-developer/answer/112622)
- [AdMob Policies for Rewarded Ads](https://support.google.com/admob/answer/7313578)
- [AdMob Interstitial Guidance](https://support.google.com/admob/answer/6066980)
- [Rewarded Interstitial Format](https://support.google.com/admob/answer/9884467)

External references are reviewed for technical and advertising compliance; all economic rules, visual systems, scope, KPIs, narrative, and estimates represent internal product design rather than empirical market facts. All symbol illustrations and mockups are produced programmatically using SVG/Canvas/text without unverified external assets.

### 5.3 Internal Design Authority

`DVS-002 · Da Vinci Sense GDD v1.0` (18 November 2026) references `PRD v1.6` as its source baseline. This `DVS-001 · PRD` (`v1.0.0` synchronized baseline / `v1.7` scope alignment) aligns product scope and requirement gates to the locked GDD design. Detailed GDD mechanics, actual PDD content, GEDD economic values, TDD implementation, and GDS production assets remain governed by their respective master documents. All external compliance references must be re-verified prior to public launch.
