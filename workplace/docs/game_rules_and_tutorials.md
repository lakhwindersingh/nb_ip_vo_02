# No-Guessing Logic Puzzles — Rules, Instructions & AI-Guided Tutorials

This guide documents the rules, forbidden states, no-guessing deduction techniques, and AI-guided starter tutorials for every puzzle family supported by the **Logic Puzzle Deduction Platform**.

---

## 1. Closest Number & Grid Cousins

### Killer Sudoku
- **Setup**: `9×9` grid with `3×3` boxes and dashed cages labeled with a target sum.
- **Rules**: Every row, column, and `3×3` box must contain `1–9` once. Each cage must sum to its target with **no repeated digits inside a cage**.
- **No-Guessing Strategy**:
  1. **Rule of 45**: Any complete row, column, or `3×3` box sums to `45`. Compare cages wholly inside a house to find "innies" or "outies".
  2. **Unique Cage Partitions**: `2-cell 3 = {1,2}`, `2-cell 4 = {1,3}`, `2-cell 16 = {7,9}`, `2-cell 17 = {8,9}`, `3-cell 6 = {1,2,3}`, `3-cell 24 = {7,8,9}`.

### Kakuro
- **Setup**: Crossword-style grid of black clue cells and white entry cells.
- **Rules**: Fill white cells with `1–9` so each across/down run sums to its clue with **no repeated digits in a run**.
- **No-Guessing Strategy**: Intersect unique across-run partitions with unique down-run partitions at shared cells.

### KenKen / CalcuDoku
- **Setup**: `N×N` grid (`4×4` to `9×9`) with heavy-bordered cages showing target + operator (`+`, `-`, `×`, `÷`).
- **Rules**: Each row and column contains `1..N` once. Subtraction/division are order-independent (`|a-b| = target`, `max/min = target`). **Digits may repeat inside a cage** if in different rows/columns.
- **No-Guessing Strategy**: Fill single-cell freebies first; use prime factorization on `×` cages.

### Futoshiki
- **Setup**: `N×N` grid (`4×4` to `7×7`) with `>` / `<` inequality signs between adjacent cells.
- **Rules**: Latin-square uniqueness (`1..N` per row/column) plus all `>`/`<` neighbor inequalities.
- **No-Guessing Strategy**: Propagate chains (`A > B > C` on `4×4` forces `A ∈ {3,4}`, `C ∈ {1,2}`). `1` can never sit on the `>` side; `N` can never sit on the `<` side.

### Skyscrapers
- **Setup**: `N×N` grid with edge visibility clues.
- **Rules**: Latin-square uniqueness (`1..N`). A building is visible from an edge iff it is strictly taller than all buildings in front of it.
- **No-Guessing Strategy**: Clue `1` forces `N` adjacent; clue `N` forces `1, 2, ..., N` in ascending order.

---

## 2. Visual & Loop Logic Grids

### Nonograms (Picross)
- **Setup**: `R×C` grid with ordered run-length clues per row and column.
- **Rules**: Shade cells to match each row/column's run-length sequence in order, separated by at least one unshaded (`×`) cell.
- **No-Guessing Strategy**: **Overlap (Mercury) Rule** — for a single clue `k > N/2`, the middle `2k - N` cells are always shaded.

### Slitherlink
- **Setup**: Dot lattice around cells with clues `0–3`.
- **Rules**: Draw horizontal/vertical segments to form **one single, continuous, non-crossing closed loop** (every visited dot has degree `2`), matching every cell's edge count.
- **No-Guessing Strategy**: `0` eliminates all 4 edges; corner `3` forces both outer corner edges; never close a small sub-loop prematurely.

### Nurikabe
- **Setup**: `R×C` grid with numbered island cells.
- **Rules**: Each number `k` belongs to an orthogonally connected unshaded island of area `k` containing only that number. All shaded cells ("sea") form **one connected component** with **no `2×2` shaded blocks**.
- **No-Guessing Strategy**: Surround `1`s with sea immediately; separate nearby islands with sea; prevent `2×2` sea squares by leaving the 4th cell unshaded.

### Hashi (Bridges)
- **Setup**: Grid of numbered islands (`1–8`).
- **Rules**: Connect islands with `1` or `2` orthogonal non-crossing bridges so each island's total bridges match its number and all islands form **one connected graph**.
- **No-Guessing Strategy**: Saturate corner `4`s, edge `6`s, and interior `8`s first; avoid isolated 2-island pairs.

---

## 3. Sudoku Variants, Daily Web Routines & Tabletop/Indies

- **Sudoku X**: Standard `9×9` Sudoku + both main diagonals contain `1–9` once.
- **Jigsaw Sudoku**: `9×9` row/column uniqueness + 9 irregular 9-cell polyomino regions (use Law of Leftovers).
- **Samurai Sudoku**: Five overlapping `9×9` grids sharing four corner `3×3` boxes.
- **Daily Web Routines**: *NYT Pips* (domino/pip region constraints), *Clues by Sam* (relational grid deduction), *Wordle*, *Connections*.
- **Tabletop & Indies**: *Colorku* (9-color physical Sudoku), *Tiwanaku* (terrain + `1–5` deduction board game), *Rondoku* (ring-based number placement).

---

## 4. AI-Guided Tutorials & Voice Commands

The AI Tutorial Coach (`tutorial_coach.py`) supports:
1. **Interactive Starter Walkthroughs**: 3–5 step mini-puzzles (`4×4` KenKen, `4×4` Futoshiki, `5×5` Nonogram, `5×5` Slitherlink, `4×4` Skyscrapers).
2. **Socratic No-Guessing Hints**: *"Give me a no-guessing hint"* — identifies the next forced deduction and explains the rule without spoiling blindly.
3. **Guess & Mistake Guard**: *"Why can't 4 go here?"* — explains the violated row/column/cage/inequality invariant.
4. **Hands-Free Voice Control**: Works via iOS Siri AI (`AppIntents`) and Android Gemini (`androidx.appfunctions`), respecting silent AirPods/Bluetooth chime mode or expressive spoken readbacks.
