# DVS-005 · TDD — Critical Sequence Flows (*Sense Engine* & Atomic Commits)

| Attribute | Formal Specification |
| :--- | :--- |
| **Section** | `01-architecture-and-engine` |
| **Document Version** | `v1.0.0` |
| **References** | `PRD §18, §20`, `GDD Ch. 10–11, 23–24, 35`, `AC-006`–`AC-036` |

---

## 1. Puzzle Resolution & Atomic Transaction Flow

```
[UI Canvas] ──(Tap Target)──▶ [ExperimentController]
                                      │
                                      ▼
                        [SenseEngine.validateAnswer()]
                                      │
                    ┌─────────────────┴─────────────────┐
                    ▼ (Invalid)                         ▼ (Valid)
       [Increment wrong_count]             [Start db.transaction()]
       • == 3 -> Unlock Free Hint          1. Verify idempotency_key (unused)
       • == 5 -> Unlock Emergency Skip     2. Update level_progress (independent/assisted)
       • 0 Insight debit                   3. Mutate insight_wallet + insight_transactions
                                           4. Mutate knowledge_xp_ledger
                                           5. Evaluate F-07 Unlock + Seal/Fragment
                                           6. Append selection_history (anti-repetition)
                                           7. Evaluate Identity Checkpoint (if eligible)
                                           [Atomic Commit] ──▶ [Show Explanation]
```

## 2. Zero-Deadlock Recovery Flow
1. **Wrong 1–2:** Subtle haptic/visual feedback; unlimited free retry (`AC-008`).
2. **Wrong 3:** **Free Hint** unlocks automatically once per puzzle (`AC-009`).
3. **Wrong 5:** **Emergency Skip** (no solve credit, `AC-010`) and free **Guided Recovery** (`assisted solve`, `AC-012`) unlock.
4. **Post-Skip Revisit (`FR-062`):** Solving a skipped-only puzzle independently grants `I=1` (`independent`) with `A=0` (no first-attempt bonus).

## 3. *Mind Assessment* & *2-Checkpoint Hysteresis* Flow (`AC-019`–`AC-022`)
1. Filter eligible first unique outcomes (`Quick Play` auto-selection never increments `V_d`/`X_d`, `AC-020`).
2. Enforce **Coverage Gate** (`>= 40` outcomes, `>= 5`/dimension, `>= 3` behavioral opportunities/dimension, `AC-019`).
3. At each checkpoint (`25` new outcomes or Codex completion), require `>= 3.0` point margin on changed components sustained across **2 consecutive eligible checkpoints** before replacing the incumbent (`AC-021`).
4. Emit `MindIdentityViewDto` (zero numeric scores, `AC-022`).
