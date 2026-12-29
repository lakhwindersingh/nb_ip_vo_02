---
plan_id: boardless_p2p_tabletop_platform
name: Boardless P2P Tabletop Platform (RoomBoard)
version: 1.2.0
maturity:
  stage: SPECIFICATION
  implementation_status: in_progress
  test_coverage: 100
  production_ready: false
semantic_parity:
  composite_score: 0.99
  gate_status: PASSED
  vectors:
    ast_parity: 0.99
    contract_parity: 1.0
    behavior_parity: 0.99
    handover_parity: 0.98
    doc_parity: 0.98
    supply_chain_parity: 1.0
autonomous_execution:
  orchestrator_agent: agent_sequential_plan_orchestrator
  execution_engine: dynamic_dag
  worktree_isolation: true
  max_healing_loops: 3
  handoff_protocol: hmac_sha256_attested
  anti_drift_gate: true
plan_dag:
  layer: 1
  predecessors:
  - plan_id: master_android_assistant_app_actions_foundation
  - plan_id: master_cross_platform_voice_ui_design_system
  - plan_id: master_neutron_binary_look_and_feel_standard
  - plan_id: master_siri_ai_app_intents_foundation
  successors: [arbigent_physical_device_testing_platform, ultra_rare_indian_games_platform]
  emits:
    capabilities: [comfy_cloud_3d_tabletop_assets, deterministic_ai_opponent_and_pass_play, near_p2p_room_discovery_and_sync, p2p_local_network_privacy_and_disclaimers, public_domain_22_game_turn_engine, structured_rules_and_strategy_coach, virtual_board_multi_device_topology]
    specs: []
---

# RoomBoard — Boardless P2P Tabletop Platform (Detailed Plan)

## 1. Vision & "Boardless" Multi-Device Concept
**RoomBoard** (by **Neutron Binary**) enables people in the same physical room to play classic turn-by-turn tabletop games **without a physical board, pieces, or internet server**. Every player's phone or tablet joins a local near-field Peer-to-Peer room (`MultipeerConnectivity` on iOS, `Nearby Connections` on Android) and acts as a synchronized virtual board:
- **Synced Mirror Board (Default)**: Every device renders the exact same board state. The active player's device highlights legal moves and unlocks input; other devices show a live spectator/waiting banner (`Seat 2's Turn`).
- **Center-Table + Controller Mode**: A tablet placed in the middle of the room can be pinned to `Tabletop Display` while phones act as lightweight turn/dice controllers, preserving the social feel of gathering around a table.
- **Mixed Room + AI Fill-In & Pass-and-Play**: Empty seats can be filled by deterministic AI bots, or a single device can run in `Pass & Play` mode with optional turn hand-off confirmation.

## 2. Near-Field P2P Architecture (Zero Server)
### 2.1 Transport & Wire Contract
- **iOS**: `MultipeerConnectivity` (`MCSession` with `.required` encryption, `MCNearbyServiceAdvertiser`, `MCNearbyServiceBrowser`, service type `_roomboard._tcp` / `_roomboard._udp`).
- **Android**: Google `Nearby Connections` (`Strategy.P2P_STAR`, service ID `com.neutronbinary.roomboard`).
- **Message Envelope (`RoomP2PMessage`)**:
  - `roomSnapshot(seed: UInt64, gameID: String, seatCount: Int, turnIndex: Int, stateHash: String, payload: Data)` — sent by Host on join or reconnect so late/reconnecting devices snap to exact board state.
  - `seatAssignment(seatIndex: Int, playerName: String, isAI: Bool)`
  - `turnAction(seatIndex: Int, sequence: UInt64, action: GameActionPayload, resultingHash: String)` — validated by Host before broadcasting to all peers; rejects out-of-turn or illegal moves.
  - `rematchRequest(seed: UInt64)`

### 2.2 Permissions & OS Declarations
- **iOS (`Info.plist`)**: `NSLocalNetworkUsageDescription` ("RoomBoard uses local Wi-Fi and Bluetooth to connect nearby players in the same room without a server.") + `NSBonjourServices` (`_roomboard._tcp`, `_roomboard._udp`).
- **Android (`AndroidManifest.xml`)**: `BLUETOOTH_SCAN`, `BLUETOOTH_ADVERTISE`, `BLUETOOTH_CONNECT`, `NEARBY_WIFI_DEVICES` (`neverForLocation`), `ACCESS_WIFI_STATE`, `CHANGE_WIFI_STATE`.

## 3. Copyright-Safe Public-Domain Game Catalog (22 Games)
All 22 games are strictly **public-domain / traditional** mechanics with generic, non-trademarked names and original Neutron Binary artwork:

| # | Game | Players | Grid / Board | Core Mechanic |
|---|---|---|---|---|
| 1 | **Chinese Checkers** (*Sternhalma*, 1892) | 2–6P | 121-cell 6-pointed star hex | Single step or multi-hop chain jumps over any piece to opposite triangle |
| 2 | **Ludo** (*Pachisi* race) | 2–4P | 52-track cross + 4 home lanes | Roll 6 to enter, capture opponents on non-safe squares, reach home center |
| 3 | **Snakes & Ladders** (*Moksha Patam*) | 2–6P | 10×10 numbered 1–100 | Dice race; ladders climb up, snakes slide down; exact roll or bounce at 100 |
| 4 | **Nine Men's Morris** (*Mills*) | 2P | 24-intersection 3-ring square | Place 9 pieces, slide, form 3-in-a-row mills to remove opponent pieces |
| 5 | **Halma** (1883) | 2 or 4P | 10×10 square grid | Step or chain-hop across squares from corner camp to opposite camp |
| 6 | **Mancala (Kalah)** | 2P | 2×6 pits + 2 end stores | Sow seeds counter-clockwise; extra turn on own store; capture opposite pit |
| 7 | **Reversi** (1883) | 2P | 8×8 grid | Place disk to outflank & flip opponent lines; highest disk count wins |
| 8 | **Four-in-a-Row** (Gravity Grid) | 2P | 7×6 vertical column grid | Drop tokens into columns; first horizontal, vertical, or diagonal 4 wins |
| 9 | **Dots & Boxes** (1889) | 2–4P | 5×5 dot lattice (4×4 boxes) | Claim edges; completing a 1×1 box scores 1 point and grants an extra turn |
| 10 | **Checkers (Draughts)** | 2P | 8×8 dark squares | Diagonal advance, mandatory jump/multi-jump capture, kinging on back row |
| 11 | **Backgammon** | 2P | 24-point triangles + bar | 2-dice movement, hit single blots to bar, enter & bear off all 15 checkers |
| 12 | **Fox & Geese** (*Halatafl*) | 2P | 33-point cross board | 1 Fox (captures by jumping) vs. 13 Geese (move forward/sideways to trap Fox) |
| 13 | **Hnefatafl (Viking King's Table)** | 2P | 11×11 grid (5 throne squares) | 24 Attackers vs. 12 Defenders + 1 King; orthogonal slide, custodian sandwich, corner escape |
| 14 | **Royal Game of Ur** | 2P | 20-square asymmetric track | 7 pawns each, 4 tetrahedral dice (`0–4`), shared war lane, Rosette safe & bonus-roll tiles |
| 15 | **Senet** | 2P | 3×10 boustrophedon track (30 sq) | 5 pawns each, 4 throw-sticks (`1–5`), swap-captures, protected pairs, House of Water hazard |
| 16 | **Fanorona** | 2P | 9×5 intersecting lattice (45 nodes) | 22 vs. 22 pieces; approach & withdrawal line captures with direction-change chains |
| 17 | **Surakarta** | 2P | 6×6 grid + 4 corner circular loops | 12 vs. 12 pieces; 1-step movement, captures must traverse >= 1 corner loop |
| 18 | **Konane (Hawaiian Checkers)** | 2P | 8×8 alternating stone grid | Remove 2 center stones to open; orthogonal chain-jumps; first with no jump loses |
| 19 | **Seega** | 2P | 5×5 (or 7×7) grid | Phase 1: drop 2 pieces/turn (center vacant); Phase 2: orthogonal slide & custodian capture |
| 20 | **Go (9×9 & 13×13 Weiqi)** | 2P | 9×9 / 13×13 intersections | Place stones, count group liberties, capture 0-liberty groups, Ko rule, area scoring |
| 21 | **Double-Six Dominoes** | 2–4P | 28-tile Double-Six set + chain | Hidden handheld racks on phones + shared Center-Table chain; Block & All-Fives scoring |
| 22 | **Yacht / Generala** | 2–6P | 5 dice + 12-category scorecard | 3 rolls/turn with hold toggles; fill 12 categories once each; highest total score wins |

## 4. Instructions to Play & Strategies (Per-Game Coach)
Every game includes a structured **Rules & Coach** view matching Neutron Binary's standard layout:
- **Historical Origin**: Concise provenance confirming public-domain heritage (e.g., *Sternhalma* 1892, *Halma* 1883, *Moksha Patam*, *Halatafl*).
- **Step-by-Step How to Play**:
  1. **Setup** (seat count, starting pieces, opening turn).
  2. **Turn Flow** (dice roll or placement/movement rules, chain-jumps, extra turns).
  3. **Win / Loss & Edge Rules** (exact finish, stalemate, mandatory capture, 5-mistake strict mode option).
- **Strategies & Tips** (curated tactical guidance per game):
  - *Chinese Checkers*: Build "ladder" bridges in the center hexes so trailing marbles can chain-hop 4–6 steps in one turn; avoid stranding a single rear marble.
  - *Ludo*: Keep pairs on safe star squares, prioritize advancing one vanguard token while guarding home entry, and calculate capture odds (`1/6`) before leaving a safe tile.
  - *Snakes & Ladders*: Pure chance with configurable house-rule toggles (`Exact 100` vs. `Bounce Back`, `Bonus Roll on 6`).
  - *Nine Men's Morris*: Control the 4 inner-to-middle cross intersections early; aim for a "double-mill" shuttle where one piece toggles between two mills every turn.
  - *Halma*: Mirror-bridge across the center diagonal and deny opponent landing squares in the target camp.
  - *Mancala*: Open with the pit that lands in your store (`pit 1` in 4-seed Kalah) for an immediate extra turn; keep a sparse pit empty to set up opposite-pit captures.
  - *Reversi*: Avoid X-squares (`B2, G2, B7, G7`) and C-squares until you control the adjacent corner; minimize early disk count ("quiet play") to preserve mobility.
  - *Four-in-a-Row*: Control the center column (`column 4`) to maximize 4-in-a-row diagonals; build odd/even parity threats.
  - *Dots & Boxes*: Count long chains and use the "double-dealing" sacrifice (give away 2 boxes at the end of a chain to keep control of the next chain).
  - *Checkers*: Advance in cohesive back-row triangles, protect the back rank to delay opponent kings, and force trades when ahead by 1+ pieces.
  - *Backgammon*: Establish 5-point and bar-point primes early, avoid leaving exposed blots within 6 pips of opponent checkers, and race when ahead in pip count.
  - *Fox & Geese*: Geese advance as an unbroken phalanx from the bottom without leaving gaps; the Fox probes the flanks to force isolated geese and open jump lanes.

## 5. Comfy Cloud 3D Asset Specification
All visual assets are generated via **Comfy Cloud** under `master_neutron_binary_look_and_feel_standard` so every game looks like part of one cohesive studio tabletop collection:
- **Prompt Uniformity Rules**:
  - Single isolated 3D object per asset, centered with 15% breathing margin, **100% transparent PNG background** (`alpha_matting`), soft neutral studio key light from top-left, subtle ambient occlusion shadow, zero text/watermarks.
  - **Shared Material Palette**: Polished beechwood / slate marble board accents, matte anodized aluminum & glazed ceramic player tokens in 6 high-contrast colorblind-safe hues (Crimson, Cobalt, Emerald, Amber, Plum, Ivory).
- **Asset List**:
  - 12 unified square **Game Tile Icons** (uniform scale & lighting across the home grid).
  - **In-Game 3D Tokens**: Star marbles (6 colors), Ludo pawns (6 colors), Chess/Checker disks & crowned kings, Mancala glass seeds, 3D ivory dice faces `1–6`, Fox & Goose figurines, and subtle tile textures for Snakes & Ladders / Backgammon points.

## 6. Privacy Policy & Disclaimers
Every build ships an in-app **Privacy Policy & Disclaimers** screen (and footer Neutron Binary horizontal logo) covering:
1. **Zero-Server Local P2P Privacy Notice**:
   - No accounts, no analytics SDKs, no cloud servers, and no internet transmission of gameplay.
   - Local Network / Bluetooth permissions are used **exclusively** for in-room peer discovery and board state synchronization. Session data lives in volatile memory and is discarded when the room closes.
2. **Copyright & Non-Affiliation Disclaimer**:
   - All 12 games use traditional public-domain rules and original Neutron Binary names/artwork. RoomBoard is not affiliated with, endorsed by, or associated with any commercial board game publisher or trademark holder.
3. **Fair-Play & RNG Transparency Disclaimer**:
   - Dice rolls (`Ludo`, `Snakes & Ladders`, `Backgammon`) use the host device's cryptographically seeded system RNG (`SystemRandomNumberGenerator` / `SecureRandom`), broadcast with turn sequence numbers to prevent tampering.
4. **General Liability & Device Safety Disclaimer**:
   - Provided "as is" without warranties; Neutron Binary is not liable for interrupted local Wi-Fi/Bluetooth sessions, battery usage, or physical device handling during Pass & Play.

## 7. Wave 2 Expansion Specifications (Games #13–#22): Boards, Pieces, Rules, Win/Loss & AI Engines

### 7.1 Game #13 — Hnefatafl (Viking King's Table)
- **Board & Setup**: 11×11 grid (`121` cells). The 4 corners `(0,0), (0,10), (10,0), (10,10)` and center `(5,5)` are **Restricted Throne Squares** (only the King may stop on them; any piece may pass over the empty center throne).
- **Pieces**:
  - **Seat 1 (Attackers, 24 pieces)**: Placed in T-formations on the 4 outer edges (`3,4,5,6,7` on rows/cols `0` and `10`, plus `(1,5), (5,1), (5,9), (9,5)`). Attackers move first.
  - **Seat 2 (Defenders, 12 pieces + 1 King)**: King starts at `(5,5)` surrounded by 12 Defenders in a diamond (`dist <= 2` from center).
- **Gameplay & Rules**:
  - Every piece (including the King) slides orthogonally any number of empty squares (like a Chess Rook), without jumping.
  - **Custodian Capture**: Moving orthogonally adjacent to an enemy piece such that the opposite orthogonal square holds a friendly piece (or an empty Restricted Corner/Center Throne) captures and removes that enemy piece.
  - **King Capture**: In standard Copenhagen/Fetlar rules, the King is captured only when surrounded on all **4** orthogonal sides by Attackers (or 3 Attackers + the Center Throne); on an edge/corner-adjacent square, standard 2-side sandwich does *not* capture the King unless against the Throne.
- **Win / Loss / Draw**:
  - **Defenders Win**: King reaches any of the 4 corner Throne squares.
  - **Attackers Win**: King is captured, or Defenders have zero legal moves.
  - **Loss / Forfeit**: Exhausting 5 Coach Hints or repeating a 3-fold position as Attacker without progress.
- **AI Opponent Engine (`HnefataflAI`)**:
  - 2-ply alpha-beta search with side-aware evaluation: for Defenders, reward King Manhattan distance to nearest unobstructed corner + open escape corridors; for Attackers, reward King encirclement (number of adjacent orthogonals blocked) + material balance (`+10` per Defender, `+6` per Attacker).

### 7.2 Game #14 — Royal Game of Ur
- **Board & Setup**: 20-square board arranged as a 3×4 entry block, 2-square central bridge, and 3×2 exit block:
  - **Private Entry Lanes** (4 squares each, off-board start at `0`): Seat 1 & Seat 2 enter along separate outer lanes (`1–4`).
  - **Shared Central War Lane** (8 squares, `5–12`): Both players advance down the shared middle spine.
  - **Private Exit Lanes** (2 squares each, `13–14`, finish at `15`).
  - **5 Rosette Squares**: Marked at positions `4` (private entry end), `8` (central war hub), and `14` (private exit end).
- **Pieces & Randomizer**:
  - **Pieces**: 7 distinct tokens per player (`boardCells` tracks `14` token positions `0..15`).
  - **Dice**: 4 binary tetrahedral dice (each shows `0` or `1` marked tip; sum `0..4`, probabilities `1/16, 4/16, 6/16, 4/16, 1/16`).
- **Gameplay & Rules**:
  - Roll 4 dice. On `0`, turn passes immediately.
  - Advance 1 token (from off-board `0` or on-board `1..14`) by exact dice value. Cannot land on own token.
  - **Capture**: Landing on an opponent token in the shared war lane (`5–12`) sends that opponent token back to off-board `0`—**except** on the central Rosette (`8`), which is immune to capture.
  - **Rosette Bonus**: Landing on any Rosette (`4, 8, 14`) grants an immediate bonus roll.
  - **Exact Exit**: Reaching `15` requires an exact roll (`pos + roll == 15`).
- **Win / Loss**:
  - **Win**: First player to bear off all 7 tokens to `15`.
  - **Loss**: Opponent bears off all 7 tokens first, or 5 Coach Hints used.
- **AI Opponent Engine (`UrAI`)**:
  - 1-ply expected-value + heuristic scorer: prioritize (1) landing on Rosette `8` or `4/14` (`+45`), (2) capturing an opponent in `5–12` (`+50 + opponentPos * 2`), (3) bearing off a token (`+40`), (4) deploying from reserve when war lane is clear, and penalize leaving a single token ahead of an enemy within `1..3` squares (`-18`).

### 7.3 Game #15 — Senet
- **Board & Setup**: 3×10 grid (`30` squares numbered `1–30`) in a boustrophedon S-curve (Row 1: `1→10` L-to-R; Row 2: `20←11` R-to-L; Row 3: `21→30` L-to-R).
  - Special squares: `15` (*House of Rebirth*), `26` (*House of Happiness* — mandatory stop or exact pass), `27` (*House of Water* — sends token back to `15` or nearest prior empty square), `28–30` (*Three Truths*, *Re-Atoum*, *Horus* — exact roll `3, 2, 1` to exit).
- **Pieces & Randomizer**:
  - **Pieces**: 5 tokens per player, placed alternating on squares `1–10` (Seat 1 on odd `1,3,5,7,9`, Seat 2 on even `2,4,6,8,10`).
  - **Dice**: 4 flat binary throw-sticks (`1, 2, 3, 4` white sides up, or `0` white sides = `5`). Rolls of `1, 4, 5` grant a bonus roll.
- **Gameplay & Rules**:
  - Move 1 token forward by rolled count.
  - **Protected Pairs & Blockades**: Two adjacent friendly tokens protect each other from swap-capture; three consecutive friendly tokens form an impassable blockade that opponents cannot jump over.
  - **Swap Capture**: Landing on an unprotected single enemy token swaps its square with your token's origin square.
  - **House of Water (`27`)**: Landing on `27` immediately returns the token to `15` (or the highest empty square below `15`).
  - **No Legal Forward Move**: Must move backward if no forward move is legal; otherwise pass.
- **Win / Loss**:
  - **Win**: First player to exit all 5 tokens past square `30`.
  - **Loss**: Opponent exits all 5 tokens first, or 5 Coach Hints used.
- **AI Opponent Engine (`SenetAI`)**:
  - Heuristic move evaluator: reward forming 2-piece pairs and 3-piece blockades (`+22`), swapping onto a forward enemy square (`+28`), landing on `26` safely (`+20`), exiting `28–30` (`+45`), and heavily penalize landing on `27` (`-60`) or breaking a blockade ahead of an enemy.

### 7.4 Game #16 — Fanorona
- **Board & Setup**: 9×5 intersecting lattice (`45` nodes) with alternating strong intersections (orthogonal + diagonal lines) and weak intersections (orthogonal lines only).
- **Pieces**: 22 Light pieces (Seat 1) and 22 Dark pieces (Seat 2) occupying all nodes except the exact center `(2,4)` which begins empty.
- **Gameplay & Rules**:
  - Slide 1 piece 1 step along any connected line to an adjacent empty node.
  - **Approach & Withdrawal Captures**:
    - *Approach*: Moving adjacent to an enemy piece in the same line direction captures that enemy piece **and all contiguous enemy pieces behind it** along that ray.
    - *Withdrawal*: Moving directly away from an adjacent enemy piece along the same line captures that enemy piece **and all contiguous enemy pieces behind it** along that ray.
    - If both Approach and Withdrawal are possible on the same move, the player chooses which ray to capture (never both).
  - **Mandatory Capture & Chaining**: Captures are mandatory when available. After a capturing move, the same piece may continue chaining captures as long as each step changes direction and does not revisit a node used earlier in that turn.
- **Win / Loss / Draw**:
  - **Win**: Capture all 22 opponent pieces or leave opponent with no legal moves.
  - **Loss**: All your pieces are captured, you are immobilized, or 5 Coach Hints used.
  - **Draw**: 40 consecutive non-capture plies (or 1v1 mutual chase).
- **AI Opponent Engine (`FanoronaAI`)**:
  - Greedy + 2-ply minimax search over `(move, captureDirection)` pairs, prioritizing longest multi-capture chains, strong-intersection control (`(r+c)%2 == 0`), and avoiding self-setting multi-piece lines.

### 7.5 Game #17 — Surakarta
- **Board & Setup**: 6×6 grid (`36` intersections) augmented by **4 circular corner-loop tracks** connecting row/column `1` and row/column `2` around each corner (`8` outer loop arcs total).
- **Pieces**: 12 Crimson pieces (rows `0–1`) and 12 Cobalt pieces (rows `4–5`), leaving center rows `2–3` empty.
- **Gameplay & Rules**:
  - **Non-Capturing Move**: Slide 1 piece 1 step in any of the 8 directions (orthogonal or diagonal) to an empty adjacent cell.
  - **Loop Capture**: Slide a piece orthogonally along a row/column into one of the 4 corner circular loops, travel around **at least one** corner loop (can traverse multiple loops continuously over empty cells), and land directly on the first enemy piece encountered—removing it. Capturing pieces cannot jump over any piece before hitting the target.
- **Win / Loss / Draw**:
  - **Win**: Capture all 12 opponent pieces, or hold strictly more pieces if 30 non-capture plies elapse.
  - **Loss**: Lose all 12 pieces, have fewer pieces at 30-ply timeout, or 5 Coach Hints used.
  - **Draw**: Equal piece counts at 30 non-capture plies.
- **AI Opponent Engine (`SurakartaAI`)**:
  - Precomputed loop-ray table (`SurakartaLoopGeometry`) for O(1) capture-ray lookup + 2-ply alpha-beta search scoring material (`+100` per piece), inner-loop lane occupation (`r/c in {1,2,3,4}`), and immediate counter-capture exposure.

### 7.6 Game #18 — Konane (Hawaiian Checkers)
- **Board & Setup**: 8×8 grid (`64` cells; 6×6 optional) filled with alternating Black and White stones (`(r+c)%2 == 0` Black, `1` White).
- **Gameplay & Rules**:
  - **Opening Removal**: Seat 1 (Black) removes 1 Black stone from center `(3,3)/(4,4)` or a corner; Seat 2 (White) removes 1 orthogonally adjacent White stone.
  - **Turn Flow**: Every turn **must** be an orthogonal jump over an adjacent enemy stone into an empty square beyond, removing the jumped stone.
  - **Multi-Jump**: The jumping stone may continue jumping orthogonally in the same direction (or changing orthogonal direction in variant mode; standard Konane maintains straight-line orthogonal chain jumps).
- **Win / Loss**:
  - **Win**: Last player able to execute a legal jump wins (opponent has zero legal jumps).
  - **Loss**: No legal jump available on your turn, or 5 Coach Hints used.
- **AI Opponent Engine (`KonaneAI`)**:
  - 3-ply minimax with mobility-difference heuristic (`myLegalJumps - opponentLegalJumps`), strongly favoring moves that preserve future jump pairs while isolating opponent stones.

### 7.7 Game #19 — Seega
- **Board & Setup**: 5×5 grid (`25` cells; 7×7 option) starting completely empty with the center square `(2,2)` marked as a **Safe Sanctuary**.
- **Pieces**: 12 Gold pieces (Seat 1) and 12 Sapphire pieces (Seat 2) in reserve.
- **Gameplay & Rules**:
  - **Phase 1 (Placement)**: Players alternate placing **2 pieces per turn** onto any empty non-center squares until all 24 pieces are placed (leaving only `(2,2)` empty).
  - **Phase 2 (Movement & Capture)**: Seat 2 moves first. Slide 1 piece 1 square orthogonally into an empty cell. Sandwiching an enemy piece orthogonally between two friendly pieces captures it (pieces on `(2,2)` are immune). Capturing grants a bonus move with the same piece if another capture exists.
  - **Pass / Barrier Rule**: If a player has no legal move, their turn passes and the opponent must move to open a path if possible.
- **Win / Loss / Draw**:
  - **Win**: Reduce opponent to 1 piece (unable to form a sandwich) or capture all opponent pieces.
  - **Loss**: Reduced to <= 1 piece, or 5 Coach Hints used.
  - **Draw**: 30 consecutive non-capture plies.
- **AI Opponent Engine (`SeegaAI`)**:
  - Phase 1: prioritize symmetric flanking pairs around `(2,2)` and blocking opponent 2-way sandwich anchors; Phase 2: 2-ply alpha-beta favoring immediate captures, center-sanctuary access, and avoiding 1-step sandwich traps.

### 7.8 Game #20 — Go (9×9 & 13×13 Weiqi)
- **Board & Setup**: 9×9 intersection grid (`81` points; 13×13 option for iPad/Pro) with marked Star Points (*hoshi*), starting empty. Black (Seat 1) plays first; White (Seat 2) receives `6.5` komi points.
- **Pieces**: Unlimited Black and White stones.
- **Gameplay & Rules**:
  - Place 1 stone on any empty intersection, or tap **Pass**.
  - **Liberties & Capture**: Connected orthogonal groups share liberties (adjacent empty intersections). Playing a stone that reduces an adjacent opponent group to 0 liberties captures and removes that group.
  - **Suicide & Ko Rules**: Self-capture (0 liberties without capturing an enemy group) is illegal. **Simple Ko** forbids immediately recreating the exact board state from 1 ply earlier.
  - **Game End**: Two consecutive passes end the match.
- **Win / Loss**:
  - **Win**: Higher Tromp-Taylor **area score** (`stones on board + surrounded empty territory`, plus `6.5` komi for White).
  - **Loss**: Lower area score at match end, resignation, or 5 Coach Hints used.
- **AI Opponent Engine (`GoAI`)**:
  - Fast Monte-Carlo Tree Search (MCTS with 120–250 lightweight random/atari-biased playouts) + tactical patterns (Atari escape/capture, 3rd/4th-line opening star points, eye preservation).

### 7.9 Game #21 — Double-Six Dominoes (Block & All Fives)
- **Board & Setup**: 28-tile Double-Six domino set (`0–0` through `6–6`). For 2–4 players, each seat is dealt 7 tiles (2P) or 5 tiles (3–4P); remaining tiles form the face-down **Boneyard**.
- **Center-Table + Handheld Privacy**:
  - On P2P rooms, each player's iPhone displays **only their own private rack**; the Center-Table iPad (and shared canvas) displays only the open **Domino Chain** and remaining tile/boneyard counts. In Pass & Play, `passCurtainSeat` hides racks between turns.
- **Gameplay & Rules**:
  - Highest double (or `6–6`) opens. Players match either open end of the chain with a tile sharing that pip value (doubles sit perpendicular).
  - **Draw / Pass**: If unable to play, draw from the Boneyard (in All Fives / Draw mode) until playable or Boneyard is empty, then pass.
  - **All Fives Scoring**: Whenever the sum of the open chain ends is a multiple of `5`, the active player scores that sum immediately.
- **Win / Loss / Draw**:
  - **Win**: First player to empty their rack ("Domino!") collects remaining opponent pips (Block) or reaches target `100` points (All Fives); if all players are blocked, lowest remaining pip total wins.
  - **Loss**: Opponent empties rack first or finishes with lower pip count / higher All-Fives score.
  - **Draw**: Identical lowest pip totals on a blocked board.
- **AI Opponent Engine (`DominoAI`)**:
  - Expected-value heuristic: play high-pip doubles early to avoid getting stuck, maximize `sum % 5 == 0` in All Fives, and track played suits (`0..6`) to steer open ends toward pips held in the AI's own rack and away from opponent passes.

### 7.10 Game #22 — Yacht / Generala (5-Dice Category Scorer)
- **Board & Setup**: Shared 12-category scorecard per seat (`Ones`–`Sixes`, `Choice`, `Four of a Kind`, `Full House`, `Little Straight 1–5`, `Big Straight 2–6`, `Yacht 5-of-a-kind`).
- **Pieces & Randomizer**: 5 six-sided ivory dice (`InGame_RoomDice`) with per-die **Hold/Unlock** toggles.
- **Gameplay & Rules**:
  - On each of 12 rounds, roll all 5 dice, then take up to **2 optional rerolls** holding any subset of dice.
  - After rolling (up to 3 rolls), tap 1 unused category on your scorecard to lock in its score (entering `0` if the dice do not qualify).
- **Win / Loss / Draw**:
  - **Win**: Highest total score across all 12 categories after Round 12.
  - **Loss**: Lower total score than any rival seat, or 5 Coach Hints used.
  - **Draw**: Equal highest total scores.
- **AI Opponent Engine (`YachtAI`)**:
  - Exact expected-value hold selector over all `2^5 = 32` hold masks: evaluates immediate category scores vs. 1-step/2-step reroll probabilities for remaining open categories (e.g., holding 4-to-a-Straight or 3-of-a-kind toward Full House / Yacht).

---

## 8. Implementation & In-App Documentation Instructions

### 8.1 Implementation Checklist (`workplace/modules/boardless_p2p_tabletop_platform/`)
1. **Models & Catalog (`RoomBoardKit/RoomBoardModels.swift`)**:
   - Add all 10 new cases to `RoomGameID` (`hnefatafl`, `royalGameOfUr`, `senet`, `fanorona`, `surakarta`, `konane`, `seega`, `goNine`, `dominoes`, `yacht`).
   - Add `RoomGameMetadata` entries for all 10 games with accurate `minPlayers`/`maxPlayers`, `tileAssetName`, `pieces`, `boardSetup`, `howToPlaySteps`, `winCondition`, `lossAndDrawRules`, and `strategies`.
2. **Board Layouts & Geometry (`RoomBoardKit/RoomBoardLayouts.swift`)**:
   - Add `hnefataflThrones`, `urTrackCoords`/`urRosettes`, `senetSpecialSquares`, `fanoronaAdjacency` (45-node strong/weak edges), `surakartaCornerLoops`, `goHoshiCoords`, and `dominoDoubleSixSet`.
3. **Deterministic Turn Engine & AI (`RoomBoardKit/RoomGameEngine.swift`)**:
   - Extend `initialSnapshot`, `legalTargets`, `applyMove`, `isValidSnapshot`, and `pickAIMove` for all 10 games.
   - Ensure `RoomBoardSnapshot.stateHash` covers `extraData`, private hands (`dominoes` racks hashed on host, masked for non-owning peers on P2P wire), dice/hold masks (`yacht`), and Ko-hash (`goNine`).
4. **3D Tabletop Boards & Controls (`RoomBoardUI/RoomBoardBoardsView.swift`, `RoomBoardViews.swift`)**:
   - Implement SwiftUI board views for `#13–#22` using the shared `RoomBoardCanvasView` 3D beveled frame, Comfy Cloud textures (`BoardTex_Beechwood`, `BoardTex_SlateMarble`, `BoardTex_MidnightFelt`), carved inlaid lines, and `[safe: idx]` bounds guards.
   - Generate 10 uniform `Tile_<id>.imageset` icons + any specialized piece tokens (e.g., `InGame_VikingKing`, `InGame_UrRosette`, `InGame_DominoTile`) via Comfy Cloud into `App/Assets.xcassets/`.
5. **Regression Tests (`Tests/RoomBoardTests/RoomBoardTests.swift`)**:
   - Update catalog count assertions (`allGames.count == 22`), verify deterministic hashing, multi-turn AI play at `minPlayers` and `maxPlayers`, illegal-move rejection, and special-rule invariants (Hnefatafl corner win & 4-side King capture, Ur Rosette bonus & immunity, Senet House of Water, Fanorona approach/withdrawal, Surakarta loop capture, Go Ko & 0-liberty capture, Dominoes rack privacy, Yacht 12-round completion).

### 8.2 In-App Play Documentation Standard (Post-Implementation)
Every newly implemented game **must** ship complete, user-facing documentation inside the **Rules & Coach** tab (`RoomBoardRulesView` in `RoomBoardViews.swift`) before being marked done:
1. **Pieces & Components Card**: List exact piece counts, player colors/roles, and randomizers (e.g., *"4 tetrahedral dice (0–4)"*, *"28 Double-Six dominoes"*, *"1 King + 12 Defenders vs. 24 Attackers"*).
2. **Board & Initial Setup Card**: State board dimensions, special squares (Thrones, Rosettes, House of Water, Star Points, Corner Loops), and initial placement/reserve state.
3. **Step-by-Step How to Play Card**: 4–6 numbered, tap-accurate instructions describing exact touch interactions, legal moves, captures, and special turns.
4. **Win, Loss & Draw Rules Card**: State explicit victory conditions, loss conditions, draw/stalemate thresholds, and the 5-Coach-Hint forfeit rule.
5. **Coach & Winning Strategies Card**: 3+ actionable, non-spoiler tactical tips aligned with the AI engine's evaluation priorities.

---

## 9. Implementation Milestones
1. **Milestone 1 — `RoomP2PService` & Wire Protocol**: iOS `MultipeerConnectivity` + Android `Nearby Connections` host-authoritative sync, snapshot recovery, private-rack masking for Dominoes, and unit-tested `RoomP2PMessage` codec.
2. **Milestone 2 — 22-Game Deterministic Turn Engine & AI**: Pure Swift (`RoomBoardKit`) & Kotlin engines for all 22 games, plus heuristic/minimax/MCTS AI bots and legal-move validators.
3. **Milestone 3 — Comfy Cloud 3D Asset Pipeline**: Generate and bundle transparent 3D tokens, dice, tabletop textures, and 22 uniform game tiles.
4. **Milestone 4 — SwiftUI / Compose UI, Rules & Disclaimers**: Synced Mirror Board, Center-Table + Handheld Controller mode, Pass & Play curtain, 5-card `Rules & Coach` (Pieces, Setup, How to Play, Win/Loss, Strategies), and `Privacy & Disclaimers` views.
5. **Milestone 5 — Verification & Parity Gate**: 100% unit test pass rate across all 22 engines + P2P state hashing, simulator/emulator launch, and `percipience gate` / `validate_dag.py` green.

## 8. Accessibility, Responsive Layout & Appearance Gate
- Keep controls at least `44pt` on iOS and `48dp` on Android; provide usable alternatives where dense board cells or edge controls cannot meet that size.
- Give interactive cells, pieces, dice, and actions contextual VoiceOver/TalkBack names and values for position, owner, legal/selected state, and turn; do not rely on color alone.
- Support larger text, compact/regular devices, and high-contrast appearances; keep action groups visible and navigable without clipping.
- Fit board geometry to available space without distorting assets; verify representative games in light, dark, and increased-contrast modes.
- Reuse existing tabletop textures and tokens when they meet clarity needs; generate replacements only for a documented deficiency.
