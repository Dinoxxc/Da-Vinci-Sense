# DVS-003 · PDD — Gate G0 Thirty-Puzzle Blueprint (FTUE + Codex I)

| Attribute | Formal Specification |
| :--- | :--- |
| **Section** | `02-templates-and-calibration` |
| **Document Version** | `v1.0.0` |
| **References** | `PRD §04, §21`, `GDD Ch. 06, 14`, `Gate G0 (30 Puzzles)` |
| **Voice Standard** | Modern, poetic, mysterious, Renaissance-inspired (`EN` Default, `ID` Parity) |

---

## 1. FTUE — Three Opening Experiments (`DVS-000001`–`DVS-000003`)

| ID | Template | Mechanic | Tier | Dimension | Visual Setup & Answer | Prompt (`EN` Default / `ID`) & Explanation |
| :-: | :--- | :--- | :---: | :--- | :--- | :--- |
| `001` | `TPL-GEO-001` | `single_tap` | `T1` | `perception` | 3 rotated triangles, **1 square** | **EN:** *"Three keep the same angular harmony; one quietly departs. Touch the outlier."*<br>**ID:** *"Tiga menjaga harmoni sudut yang sama; satu menyimpang dalam diam. Sentuh yang berbeda."*<br>**Solution:** Three figures hold three sides; only the square carries four. |
| `002` | `TPL-TYP-001` | `double_tap` | `T2` | `creativity` | 4 Roman tablets (`I, II, III, IV`); double-tap **`II`** | **EN:** *"One tap is observation; two taps are conviction. Affirm your choice upon the echo of two."*<br>**ID:** *"Satu ketukan adalah pengamatan; dua ketukan adalah keyakinan. Teguhkan pilihan pada cerminan angka dua."*<br>**Solution:** Trains double-tap interaction on a single target. |
| `003` | `TPL-NUM-002` | `sequential_pair` | `T2` | `numerical` | 4 number stones (`2, 5, 6, 9`); pair summing to `8` (**`2` & `6`**) | **EN:** *"Two separated fragments hold the balance of eight. Connect both in sequence."*<br>**ID:** *"Dua pecahan terpisah menyimpan keseimbangan delapan. Hubungkan keduanya secara berurutan."*<br>**Solution:** `2 + 6 = 8` (trains sequential pair selection). |

## 2. Codex I — *Curiositas: The Awakening of Form* (`DVS-000004`–`DVS-000030`)

| ID | Template | Mechanic | Tier | Dimension | Concept & Prompt (`EN` Default) |
| :-: | :--- | :--- | :---: | :--- | :--- |
| `004` | `TPL-GEO-001` | `single_tap` | `T1` | `perception` | 3 true circles, 1 thin ellipse — *"Perfection of the circle belongs to three; touch the one pressed by time."* |
| `005` | `TPL-NUM-001` | `single_tap` | `T1` | `numerical` | `3, 6, 9, ?` (options `11, 12, 13, 15`) — *"Each step ascends by three. Which number completes the cadence?"* |
| `006` | `TPL-LET-001` | `single_tap` | `T2` | `logic` | `A, C, E, G, ?` (options `H, I, J, K`) — *"Each letter leaps past its shadow. Choose the true successor."* |
| `007` | `TPL-COL-001` | `single_tap` | `T2` | `precision` | 3 `(Cobalt+Vertical Hatch)`, 1 `(Cobalt+Horizontal Hatch)` — *"Color may deceive the eye, yet the etched line keeps its oath. Touch the betrayer."* |
| `008` | `TPL-GEO-002` | `single_tap` | `T2` | `spatial` | Standard L-form vs 3 reflections + 1 `90°` rotation — *"Turn the form within your mind, never across the mirror."* |
| `009` | `TPL-LET-002` | `single_tap` | `T2` | `perception` | Letters `A, M, T, R` — *"Three stand symmetrical before an upright axis; one refuses balance."* (Answer: `R`). |
| `010` | `TPL-MEM-001` | `sequential_pair` | `T3` | `memory` | 4 cards conceal after 2s; select `Triangle` then `Circle` — *"Recall where light lingered before the vellum closed."* |
| `011` | `TPL-NUM-001` | `single_tap` | `T2` | `numerical` | `2, 4, 8, 16, ?` — *"Each generation doubles its inheritance. Claim the fifth."* |
| `012` | `TPL-PRE-001` | `double_tap` | `T3` | `precision` | 5 intersecting lines forming 6 nodes — *"Count every meeting of the lines, then double-tap the matching tablet."* |
| `013` | `TPL-LOG-001` | `single_tap` | `T3` | `logic` | 3 elimination clues across 4 symbols (*Sun, Moon, Star, Compass*) — *"Neither ruler of noon nor guide of the north..."* |
| `014` | `TPL-NUM-002` | `sequential_pair` | `T4` | `numerical` | `[Triangle·6], [Square·8], [Pentagon·10], [Triangle·9]` — *"Select two tablets that faithfully double their number of sides."* |
| `015` | `TPL-GEO-001` | `single_tap` | `T3` | `perception` | 3 acute polygons pointing inward, 1 outward — *"Three gaze toward the center; one turns away."* |
| `016` | `TPL-TYP-001` | `double_tap` | `T3` | `creativity` | Emphasized clause (*"DO NOT touch the grand; affirm the smallest shadow twice"*) — double-tap smallest item. |
| `017` | `TPL-INT-001` | `single_tap` | `T4` | `intuition` | `3×3` dot matrix (`+1` across rows, `+2` down columns) — *"Order advances quietly right and downward; complete the final corner."* |
| `018` | `TPL-LET-001` | `single_tap` | `T3` | `logic` | `Z, X, V, T, ?` — *"Retreat two paces with every breath of the alphabet. Which letter awaits?"* |
| `019` | `TPL-COL-001` | `single_tap` | `T3` | `precision` | Alternating *(Gold/Circle, Cobalt/Square)* with 1 swapped cell — *"The rhythm of hue and form fractures at one point. Touch the flaw."* |
| `020` | `TPL-GEO-002` | `single_tap` | `T4` | `spatial` | Asymmetric 5-dot figure rotated `180°` vs 3 mirror distractors — *"Only one turns whole without inverting space."* |
| `021` | `TPL-NUM-001` | `single_tap` | `T3` | `numerical` | Second-order sequence `1, 2, 4, 7, 11, ?` — *"The interval grows by one at every stride. Select the sixth number."* |
| `022` | `TPL-MEM-001` | `sequential_pair` | `T4` | `memory` | 6 symbol tiles revealed briefly; match the twin pair — *"Two kindred marks hide beneath the mist; unite them."* |
| `023` | `TPL-LOG-001` | `single_tap` | `T4` | `logic` | 3 positional statements (*Left, Center, Right*) — *"Truth dwells neither on the margin nor within four corners."* |
| `024` | `TPL-PRE-001` | `double_tap` | `T4` | `precision` | Nested intersecting triangles — *"Count every triangle born of these intersections, then double-tap the true sum."* |
| `025` | `TPL-LET-002` | `single_tap` | `T3` | `perception` | 4 short serif words; 1 hides an inverted `M`/`W` — *"One inscription conceals a quiet inversion."* |
| `026` | `TPL-INT-001` | `single_tap` | `T5` | `intuition` | `3×3` clock-needle rotation (`0°, 45°, 90°...`) — *"The hand of time turns steadily across each row; choose its final bearing."* |
| `027` | `TPL-NUM-002` | `sequential_pair` | `T4` | `numerical` | 4 cards (`3, 7, 12, 19`); select pair with difference `9` (**`3` & `12`**) — *"Two numbers stand separated by a measure of nine."* |
| `028` | `TPL-TYP-001` | `double_tap` | `T4` | `creativity` | Chapter header hints Roman `IV`; numeric options mislead — *"Sometimes truth hides in plain margin—double-tap the echo of IV."* |
| `029` | `TPL-GEO-002` | `single_tap` | `T5` | `spatial` | 2D cube net; select face opposite the star — *"Fold the parchment in thought; which face meets the star opposite?"* |
| `030` | `TPL-INT-001` | `single_tap` | `T5` | `intuition` | Codex I capstone (`unexpected` twist): polygon sides mapped to letters (`Triangle=C, Square=D, Pentagon=?` → **`E`**) — *"Form and letter speak one tongue. Which fifth mark holds the key?"* |
