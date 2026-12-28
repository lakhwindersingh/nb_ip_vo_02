# Engineering & Ludological Plan: Ultra-Rare Indian Board Games (Archaeological, Temple & Regional Rarities)

**Author**: Neutron Binary Context Engineering  
**Platform Target**: `workplace/modules/indian_games_platform` (**PasaCowrie**) & `workplace/modules/boardless_p2p_tabletop_platform` (**RoomBoard**)  
**Runtime**: Swift 6.0+, SwiftUI, Metal Procedural Shaders, Combine / Modern Concurrency  
**Ludological Sources**: Epigraphic Surveys of the Archaeological Survey of India (ASI), *Ancient Indian Boardgames Archive* (Dr. Souvik Mukherjee), *Ancient Games of India* (K.M. Ganesh), *A History of Board-Games Other Than Chess* (H.J.R. Murray), *Board and Table Games from Many Civilizations* (R.C. Bell).

---

## 1. Executive Summary & Cultural Mission

Neutron Binary's cultural preservation mission is to rescue ancient board and tabletop games from extinction by reverse-engineering their gameplay rules, board topologies, piece geometries, and strategic depth from stone floor etchings, temple flagstones, Palm-leaf manuscripts (*Tala-patra*), and surviving oral traditions.

While classical games like Chaturanga, Pachisi, and Aadu Puli Aattam have gained modern visibility, a deeper stratum of **ultra-rare games** survives solely as weather-worn petroglyphs in cave sanctuaries, temple flagstones in Southern India, specialized community heritage circles, or esoteric philosophical manuscripts.

This plan details the complete mathematical modeling, rule formalization, SwiftUI/Metal UI rendering, heuristic AI development, and automated testing for **13 ultra-rare games** across three curated volumes:
- **Volume I: Temple-Carved & Archaeological Games** (5 games)
- **Volume II: Regional & Community Rarities** (5 games)
- **Volume III: Sectarian Cosmic Boards of Gyan Chaupar** (3 games)

```mermaid
graph TD
    subgraph Vol1["Volume I: Temple-Carved & Archaeological"]
        T1["Tablan (Ellora Caves)"]
        T2["Pancha Keliya (Karnataka/TN)"]
        T3["Nakshatra Vilayattu (Chennai)"]
        T4["Ashtapada & Dashapada (Buddhist Era)"]
        T5["Four-Row Pallanguzhi (Mahabalipuram)"]
    end

    subgraph Vol2["Volume II: Regional & Community Rarities"]
        R1["Dadu (Bohra Community)"]
        R2["Solah Seedhi (Kolhapur Temple)"]
        R3["Kattam Vilayattu (Tamil Alignment)"]
        R4["Panchi / Vimana (Temple Chariot)"]
        R5["Early Indian Backgammon / Nard (Ellora Cave 21)"]
    end

    subgraph Vol3["Volume III: Sectarian Gyan Chaupar"]
        G1["Vaishnava Board (72 Cells - 8x9)"]
        G2["Jain Board (84 Cells - Lokapurusha)"]
        G3["Sufi Board (360 Stations - Shatranj al-Arifin)"]
    end

    subgraph Core["PasaCowrie Engine Core"]
        Catalog["IndianCatalog & Stage Progression"]
        Engine["IndianSpecsAndEngines (State Machines)"]
        UI["TempleStoneBoardView & Metal Shaders"]
        AI["Minimax / MCTS Heuristic Opponents"]
    end

    Vol1 --> Core
    Vol2 --> Core
    Vol3 --> Core
```

---

## 2. Exhaustive Ludological Specification & Rule Formalization

### Volume I: Temple-Carved & Archaeological Games

#### 1. Tablan / Taabla — Complete GDD, Asset Specification & Rulebook

> **Archaeological & Royal Heritage**: While ancient 3×12 board variants exist etched into 9th-century Jain Cave floors at Ellora, the complete, balanced, and playable ruleset of **Tablan** (also known as *Taabla*) was meticulously preserved in Mysore and documented by ludologists H.J.R. Murray, R.C. Bell (*Board and Table Games from Many Civilizations*), and Cyningstan. Its $4 \times 12$ grid structure (48 cells) and mathematical stick-dice distribution make it fiercely tactical, deadlock-free, and ideally suited for digital reconstruction and tabletop P2P play.

##### A. Required Assets & Board Geometry
- **The Board ($4 \times 12$ Grid / 48 Squares)**:
  - **Row 1 (Bottom, Rank 1)**: Player A’s Home Row (White/Light, squares `A1` through `L1`).
  - **Row 2 & Row 3 (Ranks 2–3)**: The Central Battleground (24 squares).
  - **Row 4 (Top, Rank 4)**: Player B’s Home Row (Black/Dark, squares `A4` through `L4`).
- **Player Pieces (24 Total)**:
  - **12 White pieces** for Player A.
  - **12 Black pieces** for Player B.
  - *Strict Occupancy*: Exactly one piece may occupy a square at any time. Stacking multiple pieces on one square is forbidden.
- **Binary Stick-Dice (*Taabla Kocchu*)**:
  - 4 flat, oblong split bamboo/rosewood sticks (or cowrie shells/two-sided coins).
  - Each stick has one **Plain (Blank/Flat)** side and one **Painted (Marked/Rounded)** side.

##### B. Movement Path (Boustrophedon Ox-Plow Track)
Both players traverse an "ox-plow" (boustrophedon) S-curve across the 48 squares, marching parallel in a continuous running battle rather than colliding head-on:
```
Player B Start (Black Home Row):  [L4] ← [K4] ← ... ← [B4] ← [A4]  (Player A Finish Zone)
                                    ↓
Player B Turn 1 / Player A Turn 3: [A3] → [B3] → ... → [K3] → [L3]
                                    ↑                           ↓
Player B Turn 2 / Player A Turn 2: [A2] ← [B2] ← ... ← [K2] ← [L2]
                                                                ↑
Player A Start (White Home Row):  [A1] → [B1] → ... → [K1] → [L1]  (Player B Finish Zone)
```
- **Player A's Path (White)**:
  1. Rank 1 (Home): Moves **Left to Right** (`A1 → L1`).
  2. Rank 2: Steps up to `L2`, moves **Right to Left** (`L2 → A2`).
  3. Rank 3: Steps up to `A3`, moves **Left to Right** (`A3 → L3`).
  4. Rank 4: Steps up to `L4`, moves **Right to Left** into Player B’s Home Row (`L4 → A4`).
- **Player B's Path (Black)**:
  1. Rank 4 (Home): Moves **Right to Left** (`L4 → A4`).
  2. Rank 3: Steps down to `A3`, moves **Left to Right** (`A3 → L3`).
  3. Rank 2: Steps down to `L2`, moves **Right to Left** (`L2 → A2`).
  4. Rank 1: Steps down to `A1`, moves **Left to Right** into Player A’s Home Row (`A1 → L1`).

##### C. Dice Mechanics, Probability & Action Table
On each turn, the active player casts all 4 sticks (*Taabla Kocchu*). The binomial probabilities create sharp risk-reward dynamics between high-speed leaps and conservative piece unlocking:

| Throw Outcome | Plain Up | Painted Up | Move Value | Split Option | Probability | Turn Result |
| :--- | :---: | :---: | :---: | :---: | :---: | :--- |
| **Duga (Two)** | **1** | 3 | **2 spaces** | **1 + 1** (Unlocks 2 pieces) | $4/16 = \mathbf{25.00\%}$ | Execute move $\rightarrow$ **Roll again** |
| **Ashta (Eight)** | **4** | 0 | **8 spaces** | **4 + 4** | $1/16 = \mathbf{6.25\%}$ | Execute move $\rightarrow$ **Roll again** |
| **Bara (Twelve)** | **0** | 4 | **12 spaces** | **6 + 6** | $1/16 = \mathbf{6.25\%}$ | Execute move $\rightarrow$ **Roll again** |
| **Bust / Blank** | **2 or 3** | 2 or 1 | **0 spaces** | None | $10/16 = \mathbf{62.50\%}$ | **Turn Ends** immediately |

*Statistical Note*: $37.5\%$ of throws yield valid movement and grant a consecutive bonus throw, while $62.5\%$ end the turn without movement.

##### D. Core Gameplay, Balance & Fairness Rules
1. **Opening a Piece (The "Duga / 2" Rule)**:
   - A piece cannot leave its starting square on the Home Row until a **2 (Duga)** is rolled.
   - Once a piece has made its first move off its starting square, it is "opened/unlocked" and can advance using any valid roll (**2, 8, or 12**).
2. **Splitting Moves**:
   - Any valid scoring throw can either be applied entirely to **one piece**, or **split equally between two pieces**:
     - Roll **2**: Move 1 piece 2 spaces, or **two pieces 1 space each** (essential for unlocking two home pieces simultaneously).
     - Roll **8**: Move 1 piece 8 spaces, or **two pieces 4 spaces each**.
     - Roll **12**: Move 1 piece 12 spaces, or **two pieces 6 spaces each**.
3. **Mandatory Full Use**:
   - A player must utilize the full value of a roll if any legal move exists.
   - If splitting, both halves must be legally executable; partial utilization is forbidden.
   - If no legal move can be made with the roll, it is forfeited and the turn ends.
4. **Stacking & Jumping Rules**:
   - A moving piece may jump over friendly or opposing pieces freely along the track without penalty.
   - A piece cannot land on a square already occupied by a friendly piece (single-occupancy invariant).
5. **Capturing Mechanics ("Running Fight")**:
   - Landing by exact count on a square occupied by an opposing piece **captures and permanently removes** that piece from the game.
   - **Home Row Capture Protection Invariant**: A player *cannot* capture enemy pieces that are still sitting on their own starting Home Row (e.g., White cannot capture Black pieces on Row 1 while White is traversing Row 1).
   - **End-Track Infiltration**: However, pieces still sitting on their starting Home Row *can* be captured by an invading opponent reaching the end of their track (e.g., White reaching Rank 4 captures any un-opened Black pieces on Row 4).
6. **The Finish Zone & Sequential Filling**:
   - Once a piece reaches the opponent's Home Row (Row 4 for White, Row 1 for Black), it enters the **Finish Zone** and becomes **immobilized and safe**—it can no longer move and can never be captured.
   - **Sequential Filling Protocol**: To prevent strategic griefing (cluttering the entrance to trap the opponent), pieces entering the enemy Home Row must fill sequentially: White's first arriving piece must land on `A4`, second on `B4`, third on `C4`, etc. (and Black filling `L1`, `K1`, `J1`...).

##### E. Victory & Scoring Conditions
The match concludes as soon as one player has moved **all of their surviving pieces** into the opponent's Home Row, or when one player has suffered total elimination (0 surviving pieces).
- **Scoring**: Each player earns **1 point per piece** safely stationed in the opponent's Home Row.
- **Winner**: The player with the highest point total wins. In the event of a tie in piece count, the player who finished first is declared the victor.

#### 2. Pancha Keliya — The Bent-Track Race (GDD, Asset Spec & Rulebook)

> **Archaeological Provenance**: Documented across Hoysala and Chola temple flagstones in Karnataka and Tamil Nadu (Belur, Halebidu, Thanjavur), as well as ethnographic field records in Sri Lanka by H. Parker (*Ancient Ceylon*). Features an asymmetric serpent track with corner sanctuaries and exact-overshoot exit mechanics.

##### A. Required Assets & Track Geometry
- **The Board (31-Space Bent Track)**:
  - Shaped like a bent serpent spanning 31 sequential track cells:
    1. **Base Row**: Horizontal track of 9 squares (`Squares 1–9`).
    2. **Vertical Ascent**: Rises vertically from the center (`Square 5`) for 5 spaces (`Squares 10–14`).
    3. **Right Turn**: Extends right for 5 spaces (`Squares 15–19`).
    4. **Upward Spire**: Turns upward for 5 spaces (`Squares 20–24`).
    5. **Diagonal Dog-Leg**: Traverses diagonally up-left for 4 spaces (`Squares 25–28`).
    6. **Descent to Sanctum**: Traverses diagonally down-left for 3 spaces (`Squares 29–31`).
  - **Castle Squares (`X`)**: The **5 corner-turn squares** (`Squares 5, 14, 19, 24, 28`) are marked with an `X` (Sanctuaries immune to capture).
- **Player Pieces**: **3 Light pieces** (Player A) vs. **3 Dark pieces** (Player B) (6 pieces total).
- **Dice (6 Cowrie Shells)**: Count mouths up (`1` to `6`; all mouths face down = `0` / Bust).

##### B. Dice Scoring & Entry Protocol
- **Entry Throws**: Rolls of **1, 5, or 6** grant a bonus throw and are the **only rolls that permit entering a piece** from reserve onto the player's home entry square.
- **Throw Values**:
  - 1 mouth up = **1 space** $+$ Bonus throw (can enter a piece).
  - 2, 3, 4 mouths up = **2, 3, 4 spaces** (advance only; turn ends).
  - 5 mouths up = **5 spaces** $+$ Bonus throw (can enter a piece).
  - 6 mouths up = **6 spaces** $+$ Bonus throw (can enter a piece).
  - 0 mouths up (all backs) = **0 / Bust** (no move, turn ends).

##### C. Movement, Captures & Exit Rule
- **Path**:
  - Player A enters on `Square 1` (left end of base row) and moves rightward toward `Square 5`.
  - Player B enters on `Square 9` (right end of base row) and moves leftward toward `Square 5`.
  - At `Square 5`, both players merge and ascend the shared 26-space central track (`Squares 5–31`).
- **Full Allocation**: Each throw must be applied in full to a single piece (no move splitting).
- **Running Captures**: Landing by exact count on an opponent's piece on any unmarked square captures it and returns it to reserve. Pieces stationed on `X` corner squares are completely immune.
- **Exact-Overshoot Exit Rule**: To bear a piece off the board from `Square 31`, a player must roll **exactly 1 more than the remaining spaces** (e.g., a piece sitting on `Square 30` requires an exact roll of **2** to bear off; on `Square 31`, it requires an exact roll of **1**).
- **Victory**: First player to bear off all 3 pieces wins.

---

#### 3. Nakshatra Vilayattu / Panch Kone — 5-Pointed Star Solitaire & Duel (GDD & Rulebook)

> **Archaeological Provenance**: Etched into granite mandapa floors at the Kundrathur Murugan and Kapaleeshwarar temples in Chennai; documented in temple folk surveys as *Panch Kone* (Five Corners).

##### A. Required Assets & Star Topology
- **The Board (Pentagram Network Graph)**:
  - A 5-pointed star drawn with 5 intersecting straight lines, producing **10 playable intersections**:
    - **5 Outer Star Tips**: Vertices $\{V_1, V_2, V_3, V_4, V_5\}$.
    - **5 Inner Pentagon Vertices**: Intersections $\{P_1, P_2, P_3, P_4, P_5\}$.
  - Every inner vertex connects to two outer tips and two neighboring inner vertices along straight lines.
- **Counters**:
  - **Mode A (Solitaire)**: 9 stone counters.
  - **Mode B (Competitive Duel)**: 4 Light counters vs. 4 Dark counters.

##### B. Mode A: Classic Temple Solitaire (1 Player)
1. **Setup**: Place 9 counters on any 9 intersections, leaving exactly **1 intersection vacant**.
2. **Jump Capture**: Select any counter and jump in a straight line over an adjacent occupied intersection into the vacant intersection immediately beyond. Remove the jumped counter from the board.
3. **Objective**: Continue straight-line jumping captures until **exactly 1 counter remains** on the board.

##### C. Mode B: Competitive 2-Player Duel (2 Players)
1. **Drop Phase**: Players alternate placing 1 counter onto any empty intersection until all 8 counters are placed (leaving 2 intersections vacant).
2. **Shift & Capture Phase**:
   - Players alternate turns sliding 1 counter along a straight line to an adjacent vacant intersection, or executing a straight-line jumping capture over an enemy piece.
   - Multi-jump captures along connected straight lines are permitted.
3. **Victory Condition**: Reduce the opponent to **1 counter**, or completely immobilize all opposing counters with zero legal moves.

---

#### 4. Ashtapada — 8×8 Twin-Stacking Spiral Race (GDD, Asset Spec & Rulebook)

> **Archaeological Provenance**: Cited in the early Buddhist *Vinaya Pitaka* (5th c. BCE) as *Atthapadam*; direct ancestor of Chaturanga and Chess. Reconstructed per epigraphic surveys, Murray, Bell, and the Ludii General Game System.

##### A. Required Assets & Board Topology
- **The Board (Uncheckered $8 \times 8$ Grid / 64 Squares)**:
  - An uncheckered $8 \times 8$ grid featuring **16 Castle Safe Squares (`X`)**:
    - **4 Corners**: `a1`, `h1`, `h8`, `a8`.
    - **Central Keep ($2 \times 2$)**: `d4`, `e4`, `d5`, `e5`.
    - **8 Ring Sanctuaries**: Symmetric edge and inner castles (`d1`, `e1`, `a4`, `a5`, `h4`, `h5`, `d8`, `e8`).
- **Pieces**: **4 pieces per player** (2 to 4 players; Light vs. Dark).
- **Dice (4 Cowrie Shells)**:
  - 1 mouth up = **1** | 2 mouths up = **2** | 3 mouths up = **3** | 4 mouths up = **4** | 0 mouths up = **8**.
  - **Accumulation Rule**: Rolling **1, 4, or 8** grants a consecutive bonus throw. A player accumulates all dice values in their pool until a **2 or 3** is rolled, then distributes the accumulated values across their pieces in any order.

##### B. Spiral Movement & The "Twin" (*Jodi*) Mechanic
- **Spiral Trajectory**:
  1. Pieces enter on their designated corner Castle on an accumulated roll of **1**.
  2. Travel **counter-clockwise** around the outer 28-cell perimeter.
  3. Upon completing the outer circuit, step inward one ring and spiral **clockwise** toward the center.
  4. Enter the central $2 \times 2$ **Keep** by exact count.
- **Forming Twins (*Jodis*)**:
  - When a piece lands by exact count on a square occupied by another friendly piece, they **merge into a Twin**.
  - A Twin moves together as a single unit using full dice rolls.
  - A player may voluntarily split a Twin on any subsequent turn by moving only one of the pieces.
  - *Strict Limit*: Triplets or higher stacks are forbidden.
- **Capture Rules**:
  - Landing on a single enemy piece outside a Castle captures it, returns it to reserve, and grants an immediate **bonus turn**.
  - Pieces on `X` Castle squares are completely immune.
  - **Twin Invulnerability**: A single piece **cannot capture a Twin**; if a single piece lands on an enemy Twin, it shares the square peacefully. Only an enemy Twin landing by exact count can capture a Twin!

##### C. Victory & Bearing Off
- Once in the central Keep, Twins automatically dissolve into separate single pieces.
- To bear off from the Keep, a player must spend an accumulated roll of **1 per piece**.
- First player to bear off all 4 pieces wins.

#### 5. Four-Row Pallanguzhi (Mahabalipuram Shore Temple)
- **Archaeological Provenance**: Discovered carved into the granite bedrock adjacent to the 8th-century Shore Temple at Mahabalipuram (Mamallapuram), reflecting Pallava and Chola maritime trade with Southeast Asia and East Africa.
- **Board Topology**: 4 parallel rows of 7 pits (28 pits total) plus 2 larger storage pits (*Kasi* / *Mane*).
- **Piece Complement**: 112 cowrie shells or tamarind seeds (4 seeds per pit at setup).
- **Sowing & Relay Mechanics**:
  - Unlike standard 2-row Pallanguzhi, sowing follows a 4-tier boustrophedon loop (Row 1 left-to-right $\rightarrow$ Row 2 right-to-left $\rightarrow$ Row 3 left-to-right $\rightarrow$ Row 4 right-to-left).
  - Relay sowing continues by picking up seeds from the pit following the pit where the last seed dropped.
  - When the last seed lands immediately before an empty pit, the contents of the pit directly opposite across the central divide are captured.
  - Accumulation of exactly 4 seeds in any pit during sowing converts it into a *Pasu* (Sacred Cow), immediately claimed by the pit's row owner.

---

### Volume II: Regional & Community Tabletop Rarities

#### 6. Dadu — Bohra Team Race with King-Kill Reset (GDD, Asset Spec & Rulebook)

> **Cultural Provenance**: Preserved across generations within the Dawoodi Bohra community in Gujarat and Mumbai. An intense, cooperative team race played on a serpentine track where capturing the enemy King completely wipes out the opposing team's active board progress.

##### A. Required Assets & Track Geometry
- **The Board (42-Square Serpentine Track)**:
  - A continuous track of **42 squares** arranged in **7 perpendicular segments of 6 squares each**.
  - **Sanctuaries (`X`)**: The **1st and 6th square of every 6-square segment** is marked with an `X` (Castle/Safe Square).
- **Player Pieces & Team Composition**:
  - 2 opposing alliances: **Team A** vs. **Team B** (4 to 16 players total).
  - Each team commands **8 Regular Pawns + 1 King piece** (9 pieces per team, 18 pieces total).
- **Dice (5 Cowrie Shells)**:
  - 1, 2, 3, or 4 mouths up = **1, 2, 3, or 4 spaces**.
  - 5 mouths up = **10 spaces** $+$ Bonus Throw.
  - 1 mouth up = **1 space** $+$ Bonus Throw.
  - 0 mouths up (all backs) = **0 / Bust** — immediately **cancels all accumulated throws** from that turn and ends the turn.

##### B. Core Rules & Tactical Invariants
1. **Team Turn Order**:
   - Teams alternate turns as an entire collective.
   - Every active member of Team A rolls and moves before the turn passes to Team B.
2. **Entry & Stacking**:
   - A roll of **1** is strictly required to enter a piece from reserve onto the team's starting square.
   - **Friendly Stacking**: Friendly pieces (pawns and King) may stack freely on any square to form mobile barricades.
3. **Combat & Running Captures**:
   - Landing by exact count on an enemy piece on an unmarked square captures it and returns it to reserve.
   - Enemy pieces on `X` Castle squares cannot be captured or entered if already occupied by an opponent.
4. **The King Invariant & Board-Wipe Reset**:
   - Regular pawns stacked on the same square as their King serve as **bodyguards** and must be captured first.
   - If an unprotected **King** is captured, **every piece belonging to that team currently on the board is wiped and sent back to reserve**!
   - **King-on-King Annihilation**: If a King directly captures an opposing King, even opposing pieces that had already successfully finished and exited are wiped and reset!
5. **The Blood-Gate Invariant**:
   - A team is barred from entering the opponent's final 6-square home segment until that team has executed **at least one enemy capture**.
6. **Victory Condition**:
   - Pieces traverse the full 42 squares, enter the central holding pen at the opponent's start square, and bear off by rolling a **1** (only usable when no unentered pieces remain in reserve).
   - The first team to bear off all 9 pieces (8 pawns + King) wins.

---

#### 7. Solah Seedhi / Sixteen Sepoys (GDD, Asset Spec & Complete Ruleset)

> **Archaeological Provenance**: Etched into stone platforms at the Mahalakshmi Temple in Kolhapur, Maharashtra; documented pan-India by H.J.R. Murray as *Solah Guti*. A deterministic, zero-luck perfect-information war game played on a topological network graph.

##### A. Required Assets & Graph Topology
- **The Board (37-Node Tactical Network Graph)**:
  - Central **$5 \times 5$ Alquerque grid** (25 intersections) with all orthogonal and diagonal chords.
  - Flanked on top and bottom by **two triangular wings/fortresses** (each wing adds 2 rows of 3 intersections = 6 nodes per wing), yielding **37 total playable nodes**.
  - Total connecting line segments: 72 bidirectional edges.
- **Pieces**:
  - **16 Light Sepoys/Pawns** for Player A.
  - **16 Dark Sepoys/Pawns** for Player B (32 pieces total).

##### B. Initial Setup & Empty Center
- Player A places their 16 pieces on all nodes of their home triangular wing and the first two rows of the $5 \times 5$ grid.
- Player B places their 16 pieces symmetrically on their home wing and the opposite two rows.
- **Center Node Opening**: Exactly **one node remains vacant** at setup: the central intersection at **Row 3, Column 3** (or Row 5, Column 3 in full coordinate space).

##### C. Movement, Captures & Multi-Jump Chains
1. **Standard Step Move**: A player moves 1 piece along any drawn line to an adjacent vacant node.
2. **Jumping Capture**: If an enemy piece occupies an adjacent connected node and the node immediately beyond it in a straight line is empty, the player **must leap over and permanently remove** the enemy piece.
3. **Mandatory Multi-Jumps**: If after a jump the piece lands in position to execute another straight-line capture, it **must continue chaining captures** in the same turn until no further leaps exist.

##### D. Anti-Stall Rule & Victory Condition
- **30-Move Anti-Stall Rule**: If 30 consecutive half-moves (plies) elapse without any capture, the match concludes immediately and the player with the greater number of surviving pieces wins (or a draw is declared if piece counts are identical).
- **Victory**: A player wins by capturing all 16 opposing sepoys, or by completely trapping and immobilizing the opponent so that no legal move or leap remains.

---

#### 8. Kattam Vilayattu / Siru Kattam — Dynamic Alignment (GDD & Rulebook)

> **Archaeological Provenance**: Ancient Tamil Nadu temple steps and courtyard flagstones; documented in Southern folk surveys as *Siru Kattam* (3-piece) and *Periya Kattam* (4-piece). Eliminates draws inherent to Tic-Tac-Toe through a dynamic drop-then-shift transition.

##### A. Required Assets & Grid Varieties
- **Boards**:
  - **Siru Kattam ($3 \times 3$ Webbed Grid)**: 9 intersections with 8 boundary lines and 2 diagonal cross-chords.
  - **Periya Kattam ($4 \times 4$ Webbed Grid)**: 16 intersections with orthogonal lines and diagonal cross-lines.
- **Pieces**:
  - Siru Kattam: **3 Light counters** vs. **3 Dark counters**.
  - Periya Kattam: **4 Light counters** vs. **4 Dark counters**.

##### B. Two-Phase Gameplay (Drop Phase $\rightarrow$ Shift Phase)
1. **Phase 1: Drop Phase**:
   - Players alternate placing 1 counter at a time onto any vacant intersection until all counters are on the board.
   - If a player forms an orthogonal or diagonal 3-in-a-row (or 4-in-a-row on Periya Kattam) during the drop phase, they win immediately.
2. **Phase 2: Shift Phase (Dynamic Movement)**:
   - If neither player achieved alignment during the Drop Phase, play transitions directly into the Shift Phase.
   - Players alternate turns **sliding 1 of their pieces along a connecting line to an adjacent empty intersection**.
   - Jumping over pieces is forbidden.
3. **Victory**: First player to form a complete straight line of 3 (or 4) pieces along an orthogonal or diagonal line wins. Stalemating the opponent (blocking all their pieces from sliding) also awards victory.

#### 9. Panchi / Vimana (Temple Chariot Spire Race)
- **Provenance**: Traditional Deccan tabletop race documented in Thanjavur and Mysore palaces; board mimics the stepped architectural silhouette of a temple *Vimana* (tower/spire).
- **Board Topology**: Stepped pyramid with 5 tiers (Base: 16 squares, Tier 2: 12, Tier 3: 8, Tier 4: 4, Apex: 1).
- **Randomizer**: 6 cowrie shells.
- **Piece Complement**: 5 distinct wooden chariot tokens (*Panchi*) per player.
- **Ascension Mechanics**: Pieces circle each tier before earning the right to ascend to the next tier via designated portal squares. Landing on an opponent's chariot sends it tumbling down one tier.
- **Victory Condition**: First player to ascend all 5 Panchi tokens to the *Kalasha* summit wins.

#### 10. Early Indian Backgammon / Nard (Ellora Cave 21 Reliefs)
- **Archaeological Provenance**: Depicted in 6th-century CE rock-cut reliefs of Lord Shiva and Goddess Parvati playing dice in Ellora Cave 21 (Rameshwar Cave); described in Banabhatta's *Harshacharita* (7th century CE) as *Pashaka*.
- **Board Topology**: 2 parallel rows of 12 triangular points (24 points total), divided into four 6-point quadrants.
- **Randomizer**: 2 cubical ivory or stone dice (values 1–6).
- **Piece Complement**: 15 counters per player.
- **Mechanics**: Players enter from opposing quadrants and march in contrary directions around the board, hitting lone *blotts* to the central divider bar, and bearing off upon gathering all 15 in the final quadrant.
- **Victory Condition**: First player to bear off all 15 counters wins.

---

### Volume III: Sectarian Cosmic Boards of Gyan Chaupar

#### 11. Vaishnava Gyan Chaupar — 72-Square Cosmic Ascension (GDD, Asset Spec & Rulebook)

> **Historical Provenance**: 17th–18th century Rajasthan and Gujarat painted cloth scrolls (*Moksha Patamu*). Reconstructed from historical museum archives (National Museum, New Delhi) and the Ludii General Game System.

##### A. Required Assets & Board Architecture
- **The Board ($8 \times 9$ Grid / 72 Squares)**:
  - An $8 \times 9$ rectangular grid numbered `1` through `72` following a boustrophedon (ox-plow) serpentine path.
  - **Square 1**: *Janma* (Physical Birth / Starting Point).
  - **Square 68**: *Vaikuntha* (Abode of Lord Vishnu / Supreme Moksha / Winning Cell).
  - **Top Rank (Squares 65–72)**: Upper celestial realms (*Shiva-loka*, *Brahma-loka*, *Vaikuntha*, *Goloka*, *Tamoguna*).
- **Pieces & Dice**:
  - 1 token per player (2 to 6 players).
  - **1 Four-Sided Stick Die (*Pasha*)** marked `1, 2, 5, 6` (or standard D6).

##### B. The Karmic Network (Virtue Ladders & Vice Snakes)
- **10 Virtue Ladders (Spiritual Elevations)**:
  - *Dayá* (Compassion): `Sq 17 → Sq 69` (Brahma-loka).
  - *Bhakti* (Devotion): `Sq 54 → Sq 68` (Direct ascent to Vaikuntha).
  - *Dharma* (Righteousness): `Sq 22 → Sq 60`.
  - *Suvrata* (Ascetic Purity): `Sq 10 → Sq 42`.
  - Additional ladders at `12 → 49`, `28 → 50`, `32 → 58`, etc.
- **10 Vice Snakes (Karmic Plunges)**:
  - *Maya* (Illusion): `Sq 44 → Sq 9` (Naraka / Hell).
  - *Krodha* (Wrath): `Sq 52 → Sq 35`.
  - *Lobha* (Greed): `Sq 63 → Sq 13`.
  - *Ahankara / Mada* (Egoism / Spiritual Pride): `Sq 71 → Sq 51` and `Sq 72 → Sq 24`.

##### C. The Cosmic Overshoot Mechanic (Ego-Trap Endgame)
- **Winning on Vaikuntha (`Square 68`)**: A player must land on `Square 68` by **exact count** to attain liberation and win the match.
- **The Spiritual Overshoot Trap**:
  - Unlike modern European Snakes & Ladders (which often bounces the piece backward), historical Vaishnava Gyan Chaupar permits the piece to advance past `Square 68` into squares `69`, `70`, `71`, and `72`.
  - These top-tier squares represent subtle spiritual illusions and cosmic pride:
    - Landing on `Square 70` drops the player down via the Snake of *Mada* (Vanity).
    - Landing on `Square 71` sends the player plunging via the Snake of *Ahankara* (Ego) back down to `Square 51`.
    - Landing on `Square 72` (*Tamoguna* / Supreme Darkness) plunges the player all the way back down to `Square 24`.
  - A player who overshoots must circle the upper karmic cycle until they can re-enter or descend back toward Vaikuntha.

---

### Master Comparison & Asset Summary Table

| Game | Players | Board Topology | Pieces | Randomizer | Primary Skill / Mechanic |
| :--- | :---: | :--- | :---: | :---: | :--- |
| **Tablan (Taabla)** | 2 | $4 \times 12$ grid (48 squares) | 12 vs. 12 | 4 Stick Dice (*Taabla Kocchu*) | Boustrophedon race, Duga opening, split rolls, running fight. |
| **Solah Seedhi** | 2 | $5 \times 5$ grid + 2 triangles (37 nodes) | 16 vs. 16 | None (Deterministic) | Network line movement, mandatory chain-jump captures, 30-ply anti-stall. |
| **Ashtapada** | 2–4 | $8 \times 8$ grid + 16 `X` Castles | 4 per player | 4 Cowrie shells | Twin-piece (*Jodi*) stacking & immunity, spiral track, Keep bear-off. |
| **Pancha Keliya** | 2 | 31-space bent track + 5 `X` corners | 3 vs. 3 | 6 Cowrie shells | Exact-overshoot exit, corner sanctuaries, bonus-roll entries. |
| **Dadu** | 4–16 (2 teams) | 42-space serpentine (7 $\times$ 6 segments) | 8 Pawns + 1 King / team | 5 Cowrie shells | Team alliance resource sharing, bodyguard stacking, King-kill board wipes. |
| **Nakshatra Vilayattu** | 1 or 2 | 5-pointed star (10 nodes) | 9 (Solo) / 4v4 (Duel) | None (Deterministic) | Straight-line peg jumping, drop-then-shift competitive duel. |
| **Kattam Vilayattu** | 2 | $3 \times 3$ or $4 \times 4$ webbed grid | 3v3 or 4v4 | None (Deterministic) | Drop Phase followed by dynamic Shift Phase (zero draws). |
| **Gyan Chaupar (72)** | 2–6 | $8 \times 9$ grid (72 squares) | 1 per player | 4-sided *Pasha* or D6 | Push-your-luck karmic overshoot around Sq 68 (*Vaikuntha*). |
- **Cosmic Ascent**:
  - Starts in *Nasut* (The Mundane / Material Realm).
  - Traverses *Malakut* (The Angelic Realm of Virtues).
  - Enters *Jabarut* (The Realm of Divine Omnipotence).
  - Reaches *Lahut* (Divine Essence / *Fana fi Allah* — Dissolution in God) and *Baqa bi Allah* (Abiding in God).
- **Snakes & Ladders Equivalents**:
  - Ladders represent *Tawbah* (Repentance), *Sabr* (Patience), *Shukr* (Gratitude), and *Ishq* (Divine Love).
  - Snakes represent *Nafs al-Ammarah* (The Tyrannical Ego), *Ghaflah* (Heedlessness), and *Kibr* (Arrogance).

---

## 3. Swift Architecture & Module Implementation Plan

All 13 games will be integrated natively into `workplace/modules/indian_games_platform/` under two clean frameworks:
1. `IndianGamesKit`: Core data structures, deterministic state machines, randomizer protocols, and heuristic AI.
2. `IndianGamesUI`: SwiftUI views, Canvas geometry drawers, Metal procedural stone shaders, and haptic feedback.

```text
workplace/modules/indian_games_platform/
├── Sources/
│   ├── IndianGamesKit/
│   │   ├── IndianCatalog.swift            # Catalog metadata, historical descriptions
│   │   ├── IndianSpecsAndEngines.swift     # Core Engine Protocols & existing 20 games
│   │   ├── RareArchaeologicalEngines.swift # NEW: Tablan, Pancha Keliya, Nakshatra, 4-Row Pallanguzhi
│   │   ├── RareCommunityEngines.swift       # NEW: Dadu, Solah Seedhi, Kattam, Panchi, Ellora Nard
│   │   └── SectarianGyanChauparEngines.swift # NEW: 72-cell, 84-cell, 360-station boards
│   └── IndianGamesUI/
│       ├── IndianGameViews.swift           # Main Router & Container
│       ├── TempleStoneBoardView.swift      # NEW: Procedural stone/granite/cloth canvas boards
│       └── Shaders/
│           ├── ElloraBasalt.metal          # NEW: Basalt rock procedural texture
│           └── ShoreTempleGranite.metal    # NEW: Weathered Pallava granite texture
└── Tests/
    └── IndianGamesTests/
        └── UltraRareGamesTests.swift       # Comprehensive unit tests & invariant checks
```

### 3.1 State Machine Design (`RareArchaeologicalEngines.swift`)

```swift
import Foundation

// MARK: - Game Randomizer Protocol
public protocol IndianRandomizer: Sendable {
    associatedtype Result: Sendable
    func cast() -> Result
}

// MARK: - Binary Stick-Dice (Taabla Kocchu)
public struct TaablaKocchuDice: IndianRandomizer {
    public enum Outcome: Int, Sendable, Codable {
        case bust = 0
        case duga = 2
        case ashta = 8
        case bara = 12

        public var isScoring: Bool { self != .bust }
        public var grantsBonusRoll: Bool { self != .bust }
        
        public var splitMoveParts: (Int, Int)? {
            switch self {
            case .duga: (1, 1)
            case .ashta: (4, 4)
            case .bara: (6, 6)
            case .bust: nil
            }
        }
    }

    public struct ThrowResult: Sendable, Equatable {
        public let plainCount: Int    // 0 through 4
        public let paintedCount: Int  // 4 - plainCount
        public let outcome: Outcome
    }

    public init() {}

    public func cast() -> ThrowResult {
        let plain = (0..<4).reduce(0) { count, _ in count + (Bool.random() ? 1 : 0) }
        let painted = 4 - plain
        let outcome: Outcome = switch plain {
        case 1: .duga   // 25.0% probability (unlocks pieces)
        case 4: .ashta  // 6.25% probability
        case 0: .bara   // 6.25% probability
        default: .bust  // 62.5% probability (2 or 3 plain)
        }
        return ThrowResult(plainCount: plain, paintedCount: painted, outcome: outcome)
    }
}

// MARK: - Tablan 4x12 Board State & Boustrophedon Track Engine
public struct TablanBoardState: Sendable, Equatable {
    public static let rowCount = 4
    public static let colCount = 12
    public static let totalSquares = 48
    public static let piecesPerPlayer = 12

    public enum Player: String, Sendable, Codable {
        case white = "A" // Home Row 1 (Rank 0)
        case black = "B" // Home Row 4 (Rank 3)
    }

    public struct PieceState: Sendable, Equatable, Identifiable {
        public let id: Int
        public let owner: Player
        public var trackIndex: Int    // 0..<48 along boustrophedon path
        public var isOpened: Bool     // Must roll Duga (2) to leave start square
        public var isFinished: Bool   // Reached enemy home row (safe/immobilized)
        public var isCaptured: Bool   // Removed permanently from board
    }

    public var pieces: [PieceState]
    public var activePlayer: Player
    public var pendingRoll: TaablaKocchuDice.ThrowResult?

    /// Boustrophedon S-curve coordinate mapping for 48 track indices
    public static func coordinate(for trackIndex: Int, player: Player) -> (row: Int, col: Int) {
        let tier = trackIndex / 12
        let offset = trackIndex % 12
        switch player {
        case .white:
            switch tier {
            case 0: return (row: 0, col: offset)       // Row 1: Left to Right (0->11)
            case 1: return (row: 1, col: 11 - offset)  // Row 2: Right to Left (11->0)
            case 2: return (row: 2, col: offset)       // Row 3: Left to Right (0->11)
            case 3: return (row: 3, col: 11 - offset)  // Row 4: Finish Zone (11->0)
            default: return (row: 3, col: 0)
            }
        case .black:
            switch tier {
            case 0: return (row: 3, col: 11 - offset)  // Row 4: Right to Left (11->0)
            case 1: return (row: 2, col: offset)       // Row 3: Left to Right (0->11)
            case 2: return (row: 1, col: 11 - offset)  // Row 2: Right to Left (11->0)
            case 3: return (row: 0, col: offset)       // Row 1: Finish Zone (0->11)
            default: return (row: 0, col: 11)
            }
        }
    }
}
```

---

## 4. Visual & Audio Asset Pipeline

### 4.1 Metal Shaders & Stone Textures
Temple games etched into living rock require immersive historical aesthetics rather than flat digital vectors:
- **Ellora Basalt Shader** (`ElloraBasalt.metal`): Procedural dark-grey volcanic basalt with fine chisel marks and oil-rubbed temple sheen for *Tablan* and *Ellora Nard*.
- **Mahabalipuram Granite Shader** (`ShoreTempleGranite.metal`): Coarse salt-and-pepper weathered seaside granite with subtle wind-erosion noise for *Four-Row Pallanguzhi*.
- **Kolhapur Black Stone Shader**: Deep polished slate with chalk or vermilion line fills for *Solah Seedhi*.
- **Bohra Brocade Cloth Texture**: Rich crimson velvet with gold zari thread embroidery lines for *Dadu*.
- **Manuscript Patachitra Texture**: Aged palm leaf and handmade hemp paper with natural mineral pigments (indigo, cinnabar, orpiment) for the *Sectarian Gyan Chaupar* boards.

### 4.2 Physical Sound Design
- **Stone on Stone**: Authentic acoustic recordings of soapstone and river pebbles sliding across textured granite.
- **Binary Stick Clatter**: Crisp click of four dried bamboo or rosewood split sticks landing on hard flagstones.
- **Brass Pasa Roll**: Metallic chime of four-sided hollow brass dice tumbling over cloth.
- **Tamarind Seed Sowing**: Rhythmic wooden hollow thuds as seeds drop into stone depressions during Pallanguzhi relay sowing.

---

## 5. Solo Player Heuristic AI Architecture

Because all apps in the Neutron Binary ecosystem prioritize clean, offline, private solo play, each ultra-rare game features a bespoke offline computer opponent:

| Game | AI Strategy & Depth | Heuristic Evaluation Function |
| :--- | :--- | :--- |
| **Tablan** | Expectiminimax (Depth 4) | Piece lead $+10 \times \Delta\text{pieces}$, Safe square control $+4$, Race progress toward opponent row $+2$. |
| **Pancha Keliya** | Markov Decision Process (MDP) | Distance to sanctum, vulnerability penalty when resting outside safe pits. |
| **Nakshatra Vilayattu** | Alpha-Beta Pruning (Depth 5) | Potential 3-in-a-row alignments $+15$, Center *Bindu* occupation $+8$, Opponent mobility penalty $-5$. |
| **Solah Seedhi** | Alpha-Beta with Transposition Table (Depth 6) | Piece count $+20$, Multi-jump fork opportunities $+12$, Wing trapped penalty $-8$. |
| **Kattam Vilayattu** | Solved Game Tree (Minimax Depth 8) | Instant win on 4-alignment, fork creation, opponent line blocking. |
| **Ellora Nard** | 2-Ply Expectiminimax with Pip Count | Pip count difference, blot minimization, home-board prime blockade construction. |
| **Gyan Chaupar Variants** | Monte Carlo Simulation (Roll Path Optimization) | Shortest karmic path calculation to Vaikuntha / Siddhashila avoiding high-fall snakes. |

---

## 6. Implementation Checklist & Phased Roadmap

### Phase 1: Engine & Catalog Integration (Sprint 1)
- [ ] Add 13 new `IndianGameEntry` entries into `IndianCatalog.defaultEntries`.
- [ ] Implement `BinaryStickDice`, `CowrieFiveDice`, and `LongPasaDice` in `IndianSpecsAndEngines.swift`.
- [ ] Write deterministic state machines for Volume I:
  - `TablanEngine.swift`
  - `PanchaKeliyaEngine.swift`
  - `NakshatraVilayattuEngine.swift`
  - `AshtapadaDashapadaEngine.swift`
  - `FourRowPallanguzhiEngine.swift`
- [ ] Create unit test suite in `Tests/IndianGamesTests/UltraRareGamesTests.swift` (asserting 100% legal moves, dice distributions, and capture invariants).

### Phase 2: Regional Rarities & Gyan Chaupar Engines (Sprint 2)
- [ ] Write deterministic state machines for Volume II:
  - `DaduEngine.swift` (with 14-player alliance logic)
  - `SolahSeedhiEngine.swift` (with mandatory multi-jump capture chains)
  - `KattamVilayattuEngine.swift`
  - `PanchiVimanaEngine.swift`
  - `ElloraNardEngine.swift` (pip-count backgammon engine)
- [ ] Write deterministic state machines for Volume III:
  - `VaishnavaGyanChauparEngine.swift` (72 squares + Vaikuntha bounce)
  - `JainGyanChauparEngine.swift` (84 squares + Lokapurusha Gunasthanas)
  - `SufiGyanChauparEngine.swift` (360 spiritual stations)
- [ ] Add AI heuristic evaluation routines for all new engines.

### Phase 3: Visual Canvases, Metal Shaders & Audio (Sprint 3)
- [ ] Create `TempleStoneBoardView.swift` supporting 13 specialized board layouts in SwiftUI.
- [ ] Implement Metal shaders for Ellora Basalt, Shore Temple Granite, and Patachitra Parchment.
- [ ] Integrate sound effects for stone sliding, wooden split sticks, and cowrie clatter.
- [ ] Ensure full dark mode, high-contrast WCAG AAA, and dynamic type support.

### Phase 4: P2P Multiplayer in RoomBoard (Sprint 4)
- [ ] Expose selected two-player rarities (*Tablan*, *Solah Seedhi*, *Ellora Nard*, *Kattam Vilayattu*) to `workplace/modules/boardless_p2p_tabletop_platform` (`RoomBoard`).
- [ ] Add MultipeerConnectivity wire serialization for stone board state diffs between iPad and iPhone.

### Phase 5: Verification, Arbigent Automated Testing & Documentation (Sprint 5)
- [ ] Author Arbigent YAML scenarios for each game:
  - `user/plans/arbigent_scenarios/tablan_ellora_gameplay.yaml`
  - `user/plans/arbigent_scenarios/solah_seedhi_war_game.yaml`
  - `user/plans/arbigent_scenarios/vaishnava_gyan_chaupar_karma.yaml`
- [ ] Update `user/appstore_metadata/pasacowrie.md` with new catalog features.
- [ ] Run `.nb/bin/percipience gate` and `.nb/bin/percipience rulesync check` to enforce zero drift.
