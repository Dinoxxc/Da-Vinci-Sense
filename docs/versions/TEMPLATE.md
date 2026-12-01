# Documentation Delta Template (`docs/versions/vX.Y.Z.md`)

> Utilize this standard 5-block template for every version increment (`PATCH`, `MINOR`, `MAJOR`). Version files record **only deltas** relative to the preceding version, while authoritative files in `docs/` are updated concurrently to remain the Living Single Source of Truth.

---

# Documentation Release Notes `vX.Y.Z`

## 1. Version Metadata
| Attribute | Specification |
| :--- | :--- |
| **Version** | `vX.Y.Z` |
| **Effective Date** | `YYYY-MM-DD` |
| **Supersedes** | `vA.B.C` |
| **Change Type** | `PATCH` / `MINOR` / `MAJOR` |
| **Status** | `[Locked]` / `[Draft]` |

## 2. Delta Summary
- **Added:** *(New specifications or artifacts)*
- **Changed:** *(Modifications to existing contracts or rules)*
- **Fixed:** *(Consistency or defect resolutions)*
- **Deprecated / Removed:** *(Retired specifications)*

## 3. Detailed Changes & Rationale (*Before -> After*)
- **[Item ID / Topic]:**
  - **Before:** ...
  - **After:** ...
  - **Rationale:** ...

## 4. Impacted Files
- [Document Name](../path/to/file.md)

## 5. Implementation & Acceptance Impact (`AC` / `test/`)
- Specify impacts on Drift schemas, formulas (`F-xx`/`G-xx`), and acceptance scenarios (`AC-001`–`AC-040`).
