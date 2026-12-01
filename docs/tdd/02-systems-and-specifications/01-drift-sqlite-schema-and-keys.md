# DVS-005 · TDD — Drift/SQLite Schema & Idempotency Keys

| Attribute | Formal Specification |
| :--- | :--- |
| **Section** | `02-persistence-and-schema` |
| **Document Version** | `v1.0.0` |
| **References** | `PRD §18`, `GDD Ch. 35`, `AC-007`, `AC-028`, `AC-031`, `AC-035`, `AC-036` |

---

## 1. Authoritative Local Tables

| Table | Primary / Unique Key | Core Columns & Invariants |
| :--- | :--- | :--- |
| `player_profile` | `local_id` (PK) | `locale`, `content_version`, `scoring_version`, `ftue_step`, `ftue_completed`, `created_at` |
| `level_progress` | `puzzle_id` (PK) | `act`, `codex`, `status` (`unresolved`/`assisted`/`independent`), `first_attempt_clean`, `wrong_count`, `hints_used`, `revealed`, `solved_at` |
| `puzzle_attempts` | `attempt_id` (PK) | `puzzle_id`, `entry_path` (`manual`/`quick`), `mode`, `result`, `active_duration_ms`, `assessment_eligible`, `scoring_version`, `created_at` |
| `codex_progress` | `codex_id` (PK) | `local_frontier`, `pending_attempt_id`, `unlock_eligible`, `highest_mastery` |
| `active_campaign_session` | `id` (PK, singleton) | `entry_path`, `current_puzzle_id`, `attempt_id`, `current_act`, `updated_at` |
| `selection_history` | `episode_id` (PK) | `puzzle_id`, `codex_id`, `category`, `mechanic`, `template_id`, `tier`, `outcome`, `closed_at` (retains `>= 15` episodes) |
| `insight_wallet` | `profile_id` (PK) | `balance` (`CHECK (balance >= 0)`), `updated_at` |
| `insight_transactions` | `idempotency_key` (UNIQUE) | `transaction_id`, `delta`, `source`, `reference_id`, `created_at` |
| `knowledge_xp_ledger` | `event_id` (UNIQUE) | `delta`, `signature`, `origin`, `scoring_version`, `created_at` |
| `daily_challenges` | `(profile_id, claim_type, utc_period)` (UNIQUE) | `pack_version`, `seed`, `completed_at`, `reward_claimed_at` |
| `knowledge_seals` / `act_seals` | `codex_id` / `act_id` (UNIQUE) | `seal_id`, `granted_at`, `content_version` |
| `clue_journal` / `achievements` | `clue_id` / `item_id` (UNIQUE) | `codex_id`, `unlocked_at`, `claimed_at` |
| `mind_identity_history` | `snapshot_id` (PK) | `type_id`, `orientation`, `tendency_json`, `performance_json`, `evidence_counts_json`, `checkpoint`, `scoring_version`, `created_at` |
| `infinite_runs` / `procedural_outcomes` | `run_id` / `signature` (UNIQUE) | `mode`, `seed`, `generator_version`, `tier`, `assisted`, `date_utc`, `reward_granted` |
| `mastery_runs` | `run_id` (PK) | `codex_id`, `slots_json` (50 slots), `best_status` |
| `ad_ledger` | `action_id` (UNIQUE) | `placement`, `utc_date`, `session_impressions`, `day_impressions`, `rewarded_day_count`, `active_elapsed_ms` |
| `purchase_entitlements` / `cosmetic_inventory` | `product_id` / `item_id` (PK) | `owned`, `source`, `equipped`, `cached_state`, `last_verified_at` |

## 2. Atomic Transactions & Recovery (`AC-035`)
- All resolution updates execute inside `db.transaction(() async { ... })`.
- Distinct `episode_id`, `completion_key`, `assessment_outcome_key`, and `idempotency_key` prevent double grants under force-close (`AC-035`), replay (`AC-007`), and clock rollback (`AC-028`).
