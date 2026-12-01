# DVS-002 · GDD — Requirements & Acceptance Traceability

| Field | Specification |
| :--- | :--- |
| **Document ID** | `DVS-002 · GDD` |
| **Section** | `04 · Appendices & Traceability — Requirements & Acceptance Traceability` |
| **Document Version** | `v1.0.0` |
| **References** | `DVS-001 · PRD v1.7` (`FR-001`–`FR-076`), `AC-001`–`AC-040` |

---

## 1. Overview

This matrix maps all `76` requirement IDs from `DVS-001 · PRD v1.7` (`76 / 76`) while preserving all `40` existing Acceptance Criteria (`AC-001`–`AC-040`). The mapping demonstrates design relationships rather than guaranteeing full test coverage or verified test results. Technical, compliance, billing, and asset requirements require dedicated acceptance by their respective owners.

---

## 2. Traceability Matrix (`FR-001`–`FR-076`)

| PRD ID | Priority | Feature | GDD Chapter | Formula | Related AC | Lead Owner / Handoff | Coverage Status |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `FR-001` | `P0` | Onboarding | Ch. `06` | — | `AC-001`, `AC-002` | `GDD` | Related AC; further QA required |
| `FR-002` | `P0` | Session resume | Ch. `10`, Ch. `13`, Ch. `35` | — | `AC-005`, `AC-035` | `TDD` | Related AC; further QA required |
| `FR-003` | `P0` | Content load | Ch. `13`, Ch. `15`, Ch. `35` | — | `AC-015`, `AC-036` | `TDD` | Related AC; further QA required |
| `FR-004` | `P0` | Puzzle render | Ch. `07`, Ch. `08` | — | `AC-039`, `AC-040` | `GDS`/`PDD` | Related AC; further QA required |
| `FR-005` | `P0` | Input | Ch. `07`, Ch. `09` | — | `AC-008`, `AC-040` | `GDS`/`TDD` | Related AC; further QA required |
| `FR-006` | `P0` | Answer validator | Ch. `08`, Ch. `09` | — | `AC-007`, `AC-008`, `AC-011`, `AC-017` | `PDD`/`TDD` | Related AC; further QA required |
| `FR-007` | `P0` | Feedback | Ch. `09` | — | `AC-008`, `AC-012` | `GDS` | Related AC; further QA required |
| `FR-008` | `P0` | Solution reveal | Ch. `09`, Ch. `11` | — | `AC-011`, `AC-012` | `GDD` | Related AC; further QA required |
| `FR-009` | `P0` | Hint | Ch. `11` | — | `AC-009`, `AC-012` | `GEDD` | Related AC; further QA required |
| `FR-010` | `P0` | Skip / reveal | Ch. `10`, Ch. `11` | — | `AC-010`, `AC-011`, `AC-012` | `GDD` | Related AC; further QA required |
| `FR-011` | `P0` | Progression | Ch. `13`, Ch. `15` | `F-07`–`10` | `AC-003`, `AC-004`, `AC-013`, `AC-014` | `GDD` | Related AC; further QA required |
| `FR-012` | `P0` | Insight ledger | Ch. `34`, Ch. `35` | `F-23`–`25` | `AC-007`, `AC-031`, `AC-032`, `AC-035` | `GEDD`/`TDD` | Related AC; further QA required |
| `FR-013` | `P0` | Mind profile | Ch. `21`, Ch. `23`, Ch. `24` | `F-11`–`18` | `AC-019`, `AC-020`, `AC-022` | `GDD` | Related AC; further QA required |
| `FR-014` | `P0` | Mind Identity & achievements | Ch. `22`, Ch. `32` | — | `AC-021`, `AC-022` | `GDD` | Related AC; further QA required |
| `FR-015` | `P0` | Manuscript | Ch. `25`, Ch. `26` | — | `AC-013`, `AC-014`, `AC-037` | `PDD` | Related AC; further QA required |
| `FR-016` | `P0` | Daily set | Ch. `30` | `G-04`–`05` | `AC-027`, `AC-028` | `GDD` | Related AC; further QA required |
| `FR-017` | `P0` | Streak | Ch. `30`, Ch. `32` | — | `AC-027`, `AC-028` | `GDD` | Related AC; further QA required |
| `FR-018` | `P0` | Share | Ch. `32` | — | `AC-022` | `GDS`/`TDD` | Related AC; further QA required |
| `FR-019` | `P0` | Rewarded Ads | Ch. `34` | — | `AC-032`, `AC-033`, `AC-034` | `GEDD`/`TDD` | Related AC; further QA required |
| `FR-020` | `P0` | Interstitial | Ch. `34` | `F-26` | `AC-033`, `AC-034` | `GEDD`/`TDD` | Related AC; further QA required |
| `FR-021` | `P1` | Remove Forced Ads | Ch. `34` | — | `AC-034` | `GEDD`/`TDD` | Related AC; further QA required |
| `FR-022` | `P0` | Privacy | Ch. `34`, Ch. `36` | — | `AC-033`, `AC-034` | `TDD`/`GDS` | Related AC; further QA required |
| `FR-023` | `P0` | Settings | Ch. `07`, Ch. `35` | — | `AC-039`, `AC-040` | `GDS`/`TDD` | Related AC; further QA required |
| `FR-024` | `P0` | Reset | Ch. `35` | — | `AC-035`, `AC-036` | `TDD` | Related AC; further QA required |
| `FR-025` | `P0` | Analytics | Ch. `32`, Ch. `36` | `F-31` | `AC-022` | `TDD` | Related AC; further QA required |
| `FR-026` | `P1` | Challenge code | Ch. `30` | `G-04` | `AC-017` | `TDD` | Related AC; further QA required |
| `FR-027` | `P1` / `P2` | Extra modes | Ch. `29`, Ch. `30` | — | `AC-029`, `AC-030` | `GDD` | Related AC; further QA required |
| `FR-028` | `P1` | Secrets | Ch. `26`, Ch. `28` | — | `AC-037`, `AC-038` | `PDD` | Related AC; further QA required |
| `FR-029` | `P2` | Premium packs | Ch. `31` | — | Specialized QA pending | `GEDD`/`TDD` | Reference / owner handoff |
| `FR-030` | `P2` | Cloud save | Ch. `35` | — | Specialized QA pending | `TDD` | Reference / owner handoff |
| `FR-031` | `P0` | `21` Codices | Ch. `14`, Ch. `15` | `F-07`–`10` | `AC-003`, `AC-004`, `AC-013`, `AC-014` | `GDD` | Related AC; further QA required |
| `FR-032` | `P0` | Geometric Mind Seals | Ch. `19`, Ch. `22` | — | `AC-013`, `AC-022` | `GDS` | Related AC; further QA required |
| `FR-033` | `P0` | Mind Evolution | Ch. `24` | `F-15`–`18` | `AC-021` | `GDD` | Related AC; further QA required |
| `FR-034` | `P0` | Single identity / share | Ch. `22`, Ch. `24`, Ch. `32` | — | `AC-022` | `GDS` | Related AC; further QA required |
| `FR-035` | `G4` / `P2` | Final Enigma | Ch. `28` | `G-03` | `AC-037`, `AC-038` | `PDD` | Related AC; further QA required |
| `FR-036` | `P0` | Codex Archive | Ch. `19` | `F-09`–`10` | `AC-013`, `AC-014`, `AC-038` | `GDD` | Related AC; further QA required |
| `FR-037` | `P0` | Compendium | Ch. `27` | — | `AC-022` | `GDS` | Related AC; further QA required |
| `FR-038` | `P0` | Discovery Journal | Ch. `26` | — | `AC-013`, `AC-037` | `PDD` | Related AC; further QA required |
| `FR-039` | `P1` | Mind Journey | Ch. `24` | — | `AC-021`, `AC-022` | `GDS`/`TDD` | Related AC; further QA required |
| `FR-040` | `P0` | Infinitum generator | Ch. `29` | `F-22` | `AC-017` | `PDD`/`TDD` | Related AC; further QA required |
| `FR-041` | `P0` | Adaptive difficulty | Ch. `29` | `F-19` | `AC-018` | `GDD` | Related AC; further QA required |
| `FR-042` | `P1` / `P2` | Infinite modes | Ch. `29` | `F-19` | `AC-029`, `AC-030` | `GDD` | Related AC; further QA required |
| `FR-043` | `P1` | Mastery | Ch. `20`, Ch. `30` | `G-01` | `AC-023`, `AC-024` | `GDD` | Related AC; further QA required |
| `FR-044` | `P0` | Depth XP | Ch. `20`, Ch. `34` | `F-20`–`21` | `AC-025`, `AC-026` | `GEDD` | Related AC; further QA required |
| `FR-045` | `P1` | Atelier | Ch. `31`, Ch. `32` | — | `AC-040` | `GDS`/`GEDD` | Related AC; further QA required |
| `FR-046` | `P1` | Extended ad placements | Ch. `34` | — | `AC-032`, `AC-033`, `AC-034` | `GEDD` | Related AC; further QA required |
| `FR-047` | `P2` | Native/rewarded interstitial | Ch. `34` | `F-26` | `AC-034` | `GEDD`/`TDD` | Related AC; further QA required |
| `FR-048` | `P2` | Premium report | Ch. `24`, Ch. `31` | — | `AC-022` | `GEDD`/`GDS`/`TDD` | Related AC; further QA required |
| `FR-049` | `P2` | Expansion & bundle | Ch. `31` | — | Specialized QA pending | `GEDD`/`TDD` | Reference / owner handoff |
| `FR-050` | `P0` | Billing release gate | Ch. `34`, Ch. `36` | — | Specialized QA pending | `TDD` | Reference / owner handoff |
| `FR-051` | `P0` | Infinite content QA | Ch. `29`, Ch. `36` | `F-22`, `G-06` | `AC-017`, `AC-039`, `AC-040` | `PDD`/`TDD` | Related AC; further QA required |
| `FR-052` | `P0` | Identity output privacy | Ch. `21`, Ch. `23`, Ch. `24` | — | `AC-022` | `TDD`/`GDS` | Related AC; further QA required |
| `FR-053` | `P0` | Positive language | Ch. `02`, Ch. `09` | — | `AC-008`, `AC-040` | `GDS` | Related AC; further QA required |
| `FR-054` | `P0` | Hybrid casual gameplay | Ch. `01`, Ch. `05`, Ch. `07` | — | `AC-001`, `AC-008` | `GDD` | Related AC; further QA required |
| `FR-055` | `P0` / `P1` | Mode architecture & achievements | Ch. `04`, Ch. `29`, Ch. `30`, Ch. `32` | — | `AC-013`, `AC-024` | `GDD` | Related AC; further QA required |
| `FR-056` | `P0` | Quick Play · Mixed Discovery | Ch. `16`, Ch. `17`, Ch. `18` | `F-01`–`06` | `AC-006`, `AC-016` | `GDD` | Related AC; further QA required |
| `FR-057` | `P0` | Anti-repetition | Ch. `18` | `F-01`–`06` | `AC-016` | `GDD` | Related AC; further QA required |
| `FR-058` | `P0` | Codex content variety | Ch. `14` | — | `AC-016` | `PDD` | Related AC; further QA required |
| `FR-059` | `P0` | Independent Codex save & content availability | Ch. `10`, Ch. `13`, Ch. `15`, Ch. `35` | `F-07` | `AC-005`, `AC-015`, `AC-035`, `AC-036` | `TDD` | Related AC; further QA required |
| `FR-060` | `P0` | Narrative independence & campaign handoff | Ch. `25`, Ch. `26`, Ch. `28`, Ch. `33` | — | `AC-013`, `AC-014`, `AC-037`, `AC-038` | `GDD` | Related AC; further QA required |
| `FR-061` | `P0` | FTUE | Ch. `06` | — | `AC-001`, `AC-002` | `GDD` | Related AC; further QA required |
| `FR-062` | `P0` | Recovery assistance | Ch. `10`, Ch. `11`, Ch. `28` | — | `AC-008`, `AC-009`, `AC-010`, `AC-011`, `AC-012` | `GDD` | Related AC; further QA required |
| `FR-063` | `P0` | Identity evidence | Ch. `21`, Ch. `23`, Ch. `24` | `F-11`–`18` | `AC-019`, `AC-020`, `AC-021`, `AC-022` | `GDD` | Related AC; further QA required |
| `FR-064` | `P0` / `P1` | Period reward ledger | Ch. `30`, Ch. `35` | `G-05` | `AC-027`, `AC-028` | `TDD` | Related AC; further QA required |
| `FR-065` | `P0` | Ad budgets | Ch. `34` | `F-26` | `AC-032`, `AC-033`, `AC-034` | `GEDD`/`TDD` | Related AC; further QA required |
| `FR-066` | `P0` | Save disclosure | Ch. `35` | — | `AC-035`, `AC-036` | `TDD` | Related AC; further QA required |
| `FR-067` | `P0` | Release gates | Ch. `15`, Ch. `36` | `F-07` | `AC-004`, `AC-014`, `AC-015` | `GDD` | Related AC; further QA required |
| `FR-068` | `P1` | Quick Play preferences | Ch. `16`, Ch. `17` | `F-05` | `AC-006`, `AC-016` | `GDD` | Related AC; further QA required |
| `FR-069` | `P1` | Eternal Manuscript | Ch. `33` | — | `AC-037`, `AC-038` | `GDD` | Related AC; further QA required |
| `FR-070` | `P0` | Audience release gate | Ch. `34`, Ch. `36` | — | Specialized QA pending | `TDD` | Reference / owner handoff |
| `FR-071` | `P0` | Mind Discovery | Ch. `23`, Ch. `24` | `F-14`–`15` | `AC-019`, `AC-020` | `GDD` | Related AC; further QA required |
| `FR-072` | `P0` | Procedural reward cap | Ch. `34`, Ch. `35` | `F-23` | `AC-007`, `AC-025`, `AC-026` | `GEDD`/`TDD` | Related AC; further QA required |
| `FR-073` | `P0` / `P1` | Contextual journey | Ch. `06`, Ch. `32` | — | `AC-002`, `AC-006`, `AC-015` | `GDS` | Related AC; further QA required |
| `FR-074` | `P0` / `P1` / `P2` | Special trial rules | Ch. `20`, Ch. `29`, Ch. `30` | `G-04`–`05` | `AC-023`, `AC-027`, `AC-029`, `AC-030` | `GDD` | Related AC; further QA required |
| `FR-075` | `P0` | Completion integrity | Ch. `10`, Ch. `35` | `F-25` | `AC-007`, `AC-025`, `AC-032`, `AC-035` | `TDD` | Related AC; further QA required |
| `FR-076` | `P0` / `P1` | Organic retention & share | Ch. `32` | `F-31` | `AC-022`, `AC-027` | `GDS`/`TDD` | Related AC; further QA required |

---

## 3. Acceptance Criteria Summary (`AC-001`–`AC-040`)

All `40` initial acceptance scenarios (`AC-001`–`AC-040`) are defined in full within [02-balancing-playtesting-and-acceptance.md](file:///e:/Project/Da%20Vinci%20Sense/docs/gdd/03-operations-and-controls/02-balancing-playtesting-and-acceptance.md) and remain `[Pending]` until implementation verification:

- **`P0` Core & Offline Integrity (`29` ACs):** `AC-001`–`AC-013`, `AC-015`–`AC-022`, `AC-025`–`AC-028` (Daily), `AC-031`–`AC-036`, `AC-039`–`AC-040`.
- **`P1` / `G2` Extended Modes & Mastery (`5` ACs):** `AC-014` (`G2` ideal), `AC-023`–`AC-024` (Mastery), `AC-027` (Weekly), `AC-029` (Brain Madness).
- **`P2` / `G4` Hardcore & Finale (`3` ACs):** `AC-030` (Hardcore), `AC-037`–`AC-038` (Final Enigma).
- **Specialized Owner Handoffs (`4` FRs):** `FR-029`, `FR-030`, `FR-049`, `FR-050`, `FR-070` require dedicated billing, cloud, and compliance QA by `GEDD` and `TDD`.
