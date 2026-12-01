# DVS-005 · TDD — Drift Column Definitions, Types, & Indices

| Attribute | Formal Specification |
| :--- | :--- |
| **Section** | `02-persistence-and-schema` |
| **Document Version** | `v1.0.0` |
| **References** | `PRD §18`, `TDD §02`, `AC-035`, `AC-036` |

---

## 1. Core Table Column Specifications (SQLite / Drift)

### `level_progress`
| Column | SQLite Type | Constraints | Purpose |
| :--- | :--- | :--- | :--- |
| `puzzle_id` | `TEXT` | `PRIMARY KEY` | Stable story ID (`DVS-XXXXXX`) |
| `act` | `INTEGER` | `NOT NULL CHECK (act BETWEEN 1 AND 3)` | Story Act index |
| `codex` | `INTEGER` | `NOT NULL CHECK (codex BETWEEN 1 AND 21)` | Codex index |
| `status` | `TEXT` | `NOT NULL` | `unresolved` / `assisted` / `independent` |
| `first_attempt_clean` | `INTEGER` | `NOT NULL DEFAULT 0` | Boolean (`0`/`1`) |
| `wrong_count` | `INTEGER` | `NOT NULL DEFAULT 0` | Recovery trigger counter (`3` / `5`) |
| `hints_used` | `INTEGER` | `NOT NULL DEFAULT 0` | Bitmask/count of delivered hints |
| `revealed` | `INTEGER` | `NOT NULL DEFAULT 0` | Boolean (`1` blocks solve credit) |
| `content_version` | `TEXT` | `NOT NULL` | Metadata only; never forms second PK |
| `solved_at` | `INTEGER` | `NULL` | UTC epoch milliseconds |

**Indices:** `idx_lp_act_status ON level_progress(act, status)`, `idx_lp_codex_status ON level_progress(codex, status)`.

### `insight_wallet` & `insight_transactions`
- `insight_wallet`: `profile_id TEXT PK`, `balance INTEGER NOT NULL CHECK (balance >= 0)`, `updated_at INTEGER NOT NULL`.
- `insight_transactions`: `transaction_id TEXT PK`, `idempotency_key TEXT UNIQUE NOT NULL`, `delta INTEGER NOT NULL`, `source TEXT NOT NULL`, `reference_id TEXT NOT NULL`, `created_at INTEGER NOT NULL`.
- **Index:** `idx_itx_created ON insight_transactions(created_at DESC)`.

### `procedural_outcomes`
- `signature TEXT PK`, `template_id TEXT NOT NULL`, `tier INTEGER NOT NULL`, `assisted INTEGER NOT NULL`, `date_utc TEXT NOT NULL`, `reward_granted INTEGER NOT NULL`, `created_at INTEGER NOT NULL`.
- **Index:** `idx_proc_date_reward ON procedural_outcomes(date_utc, reward_granted)` (enforces `100/UTC day` cap in `O(log n)`).
