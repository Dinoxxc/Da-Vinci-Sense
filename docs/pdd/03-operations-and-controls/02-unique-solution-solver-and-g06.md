# DVS-003 · PDD — Unique-Solution Solver & Generator QA (`G-06`)

| Attribute | Formal Specification |
| :--- | :--- |
| **Section** | `03-solver-and-qa` |
| **Document Version** | `v1.0.0` |
| **References** | `PRD §04, §20`, `GDD Ch. 29, 36`, `G-06`, `AC-017` |

---

## 1. Five-Gate Content Quality Pipeline

Every curated puzzle and procedural template shall pass five mandatory quality gates prior to release:
1. **Logical Validity:** Solution is strictly deducible from visible premises; zero random guessing.
2. **Generation Validity:** Deterministic generator never emits nulls, overlapping hit-boxes, or duplicate distractors.
3. **Explanation Validity:** `explanation_key` states the rule concisely and fairly.
4. **Experience Validity:** Verified via human playtesting across `T1`–`T10`.
5. **Presentation Validity:** Crisp legibility at `360 × 800 dp` across *Renaissance*, *Nocturne*, and *Monochrome* (`AC-040`).

## 2. *Unique-Solution Solver* & `G-06` Stress Testing

- Every procedural template in `lib/engine/puzzle/templates/` shall implement `verifyUniqueSolution(PuzzlePayload payload) -> SolverResult` proving **valid solution count `== 1`**.
- If `count != 1`, the generator performs deterministic sub-seed retries up to `maxRetries`, falling back to a pre-validated puzzle if exhausted (`AC-017`).
- **Formula `G-06` Minimum QA Volume:** Execute `N >= max(10000, 1000 * L)` simulations per template (`L` = supported tiers), with **each tier individually meeting `>= 1,000` seeds** before release.
