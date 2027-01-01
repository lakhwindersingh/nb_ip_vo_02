---
plan_id: boardless_p2p_tabletop_platform
name: Boardless P2P Tabletop Platform (RoomBoard)
version: 1.4.0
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
  - plan_id: master_digital_compliance_privacy_disclaimers_standard
  - plan_id: master_neutron_binary_look_and_feel_standard
  - plan_id: master_siri_ai_app_intents_foundation
  successors: [arbigent_physical_device_testing_platform, ultra_rare_indian_games_platform]
  emits:
    capabilities: [capability_driven_privacy_and_disclaimers, comfy_cloud_3d_tabletop_assets, comfyui_flux_radial_backdrop_asset_pipeline, deterministic_ai_opponent_and_pass_play, near_p2p_room_discovery_and_sync, neutron_binary_3d_glass_look_and_feel, p2p_local_network_privacy_and_disclaimers, public_domain_22_game_turn_engine, structured_rules_and_strategy_coach, virtual_board_multi_device_topology, wcag_2_2_aaa_accessible_legal_and_game_ui]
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
| 18 | **Konane (Hawaiian Checkers)** | 2P | 8×8 alternating stone grid | Black removes an eligible center/corner stone, White removes an adjacent stone; orthogonal straight jumps; no-jump player loses |
| 19 | **Seega** | 2P | 5×5 grid | Phase 1: place 2 pieces/turn (center vacant); Phase 2: orthogonal slide and custodian captures |
| 20 | **Go (9×9 & 13×13 Weiqi)** | 2P | 9×9 / 13×13 intersections | Tromp–Taylor-style area scoring, positional superko, legal suicide, and liberty capture |
| 21 | **Double-Six Dominoes** | 2–4P | 28-tile Double-Six set + chain | Hidden handheld racks on phones + shared Center-Table chain; Block & All-Fives scoring |
| 22 | **Yacht** (five-dice scorecard game) | 2–6P | 5 dice + 12-category scorecard | Up to 3 rolls/turn with hold toggles; fill 12 categories once each; highest total score wins. Generala is a distinct variant and is not included. |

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

## 7. Wave 2 Expansion Specifications (Games #13–#22): Boards, Pieces, Rules, Outcomes & AI

### 7.0 Shared contract and rule-profile status
- **Scope**: Games #13–#22 are planned additions; they do not replace the original twelve games. The current `RoomGameID` and catalog still contain only those twelve, so do not describe Wave 2 as implemented until its catalog, engines, UI, and tests are shipped.
- **Rule-profile language**: Implement the exact RoomBoard profile below. Traditional and ancient games often have multiple reconstructions or house-rule variants; the selected digital profile is not proof of a single historical ruleset. In particular, label Senet and the Royal Game of Ur as playable reconstructions. Do not call the Hnefatafl profile “the standard Copenhagen rules”: it borrows the 11×11 corner-escape setup but deliberately omits shieldwall capture, exit-fort victory, and encirclement victory.
- **Coordinates and actions**: Grid coordinates are zero-based `(row, column)` unless a game explicitly numbers its track from `1`. A turn is one accepted player action; extra rolls/moves remain with that player and have their own action sequence. The rules engine is authoritative for legal actions, captures, phase changes, and terminal results. Invalid or stale actions must not mutate state.
- **Randomness**: Dice and sticks are generated by the host from its system RNG, then the resulting face/count is broadcast with the accepted action sequence. Peers cannot submit their own authoritative roll. Inject a seeded RNG in tests so setups, rolls, and replay checks are reproducible.
- **AI limits**: AI selects only from the same legal-action list exposed to players. Search/playout counts are fixed and bounded per move, tie-breaking is deterministic, and a legal fallback is used if a search budget expires. Describe these AIs as heuristics, not solved or optimal play; tests assert legality and budget bounds rather than strategy strength claims.
- **Hint forfeit**: The five-hint limit is a RoomBoard product policy, not a traditional game rule. Count consumed hints per human seat; the fifth ends the match as a forfeit, with the remaining seat(s) or opposing side recorded as winner(s). It must not alter board contents or score, and the result model must represent multiple winners for free-for-all games.
- **Research anchors**: The selected profiles are informed by [Copenhagen Hnefatafl rules](https://aagenielsen.dk/Copenhagen_Hnefatafl_11x11.pdf), a [modern Ur reconstruction](https://genjam.org/wp-content/uploads/2021/09/rules.pdf), the [Royal Albert Memorial Museum Senet guide](https://rammuseum.org.uk/wp-content/uploads/2022/05/Make-and-play-Senet.pdf), [Fanorona rules](https://www.edgepedia.org/fanorona), [Surakarta rules](https://www.mastersofgames.com/rules/surakarta-rules.htm), the [National Park Service Konane guide](https://www.nps.gov/puho/learn/historyculture/upload/Konane-Rules-508.pdf), [Seega rules](https://boardgamegeek.com/boardgame/11347/seega), [Tromp–Taylor Go rules](http://www-2.cs.cmu.edu/~wjh/go/tmp/rules/TrompTaylor.html), [All Fives rules](https://cookoutdominoes.com/learn/how-to-play-fives-dominoes), and [Yacht scoring](http://www.dice-play.com/Games/Yacht.htm). These references document rule choices; they do not establish that one modern profile is historically universal.

### 7.1 Game #13 — Hnefatafl (11×11 Corner-Escape Profile)
- **Players & setup**: Two sides on an 11×11 board. Seat 1 has 24 attackers and moves first; Seat 2 has 12 defenders and one king. The king starts at `(5,5)`. Defenders occupy every other cell satisfying `abs(row - 5) + abs(column - 5) <= 2`. Attackers occupy `(0,c)` and `(10,c)` for `c = 3...7`, `(r,0)` and `(r,10)` for `r = 3...7`, plus `(1,5)`, `(5,1)`, `(5,9)`, and `(9,5)`.
- **Board & movement**: The four corners and `(5,5)` are restricted squares: only the king may finish a move there. Every piece slides any positive number of unobstructed orthogonal cells and may not jump. Any piece may cross the empty throne; only the king may stop on it. The throne is hostile to attackers at all times and to defenders only while empty; corners are hostile to both sides.
- **Captures**: A move captures each non-king enemy immediately sandwiched orthogonally between the moved side’s pieces or a hostile restricted square. A piece is not captured merely by moving between two enemies. The king may participate as a friendly capture partner. The king is captured on an interior cell when attackers occupy all four orthogonal neighbors; if it is adjacent to an empty throne, three attackers on its other neighbors suffice. The king cannot be captured on a board-edge cell.
- **Outcome**: Defenders win when the king reaches a corner. A side with no legal move loses; attackers also win when the king is captured. Three repetitions of the same board plus side-to-move are a draw; a 200-ply no-capture limit is also a draw. This profile has no shieldwall, exit-fort, or encirclement rule.
- **AI (`HnefataflAI`)**: Two-ply minimax under a fixed node-expansion budget; evaluate king escape routes, open lines, material, and immediate king-capture threats. Every candidate and reply must pass the shared legal-action validator.
- **Coach tips**: Keep at least one escape corridor open for the king; use defender pieces to complete captures; attackers should contest corners before the king reaches the edge.

### 7.2 Game #14 — Royal Game of Ur (Modern Playable Reconstruction)
- **Players & setup**: Two players, seven tokens each. The physical board has 20 cells: a 3×4 block, a two-cell middle-row bridge, and a 3×2 block. Define and test mirrored per-player routes of 14 numbered spaces: private entry `1–4`, shared lane `5–12`, and private exit `13–14`; `0` means off-board and `15` means borne off. The shared space `8` and each player’s private spaces `4` and `14` are the five physical rosettes.
- **Randomizer & move**: Roll four binary tetrahedral dice; count marked tips for `0–4` with probabilities `1/16, 4/16, 6/16, 4/16, 1/16`. A zero roll passes. Otherwise move one token by the exact count; entering from `0` lands on the route space equal to the roll. A token may not land on a friendly token. A move beyond `14` is legal only when it bears the token off exactly (`position + roll == 15`); overshoots and blocked moves are unavailable.
- **Captures & bonus**: Only shared-lane spaces `5–12` can capture an opposing token, returning it to `0`; the shared rosette at `8` is safe and blocks an opposing token from landing there. Landing on any rosette grants another roll, including when a legal move lands on a private rosette. If no token can use a nonzero roll, the turn passes.
- **Outcome & AI (`UrAI`)**: First player to bear off all seven tokens wins. Use a bounded one-ply heuristic for progress, safe rosettes, captures, and bearing off; deterministic tie-breaks are required. No AI score weights are contractual.
- **Coach tips**: Plan moves toward safe rosettes; use the shared lane to capture only when it does not strand your own tokens; keep another token positioned to use the extra roll earned by a rosette.

### 7.3 Game #15 — Senet (Explicit Digital Reconstruction)
- **Players & setup**: Two players with five tokens each on a 3×10 boustrophedon track numbered `1–30`: row 0 runs left-to-right `1–10`, row 1 right-to-left `11–20`, and row 2 left-to-right `21–30`. Seat 1 occupies `1,3,5,7,9`; Seat 2 occupies `2,4,6,8,10`. These are selected app rules, not a claim that the full ancient rules are known.
- **Randomizer & movement**: Toss four binary sticks; the count of marked sides is `1–4`, and zero marked sides scores `5`. Rolls `1`, `4`, and `5` grant one bonus roll after a completed move. Move one token forward by the roll; a token may not land on a friendly token. An unprotected single opposing token is swapped to the mover’s origin. An opposing protected pair cannot be landed on or swapped, but may be passed; three consecutive opposing tokens form a blockade that cannot be crossed. No backward moves are allowed; if no move is legal, the turn passes.
- **Special spaces & bearing off**: Space `15` is an ordinary track space and is the return target for the House of Water. Each token must land on `26` before it may pass beyond `26`; a move that jumps from below to above `26` before that token has visited it is illegal. The visit remains recorded if the token later returns to `15`. Landing on `27` sends the token to `15`, or to the highest vacant numbered space below `15` if `15` is occupied. From `28`, `29`, and `30`, only rolls `3`, `2`, and `1`, respectively, bear a token off; no overshoot is allowed. Other special-space naming is explanatory text, not an extra mechanic.
- **Outcome & AI (`SenetAI`)**: First to bear off all five tokens wins. Three repetitions of board, active seat, and bonus-roll state are a draw; 200 plies without a token being borne off are also a draw. AI uses a bounded legal-move heuristic for progress, blocks, swaps, and the `27` penalty.
- **Coach tips**: Build protected pairs without creating a blockade that traps your own pieces; plan to visit `26` before moving beyond it; avoid landing on `27` when a safe move is available.

### 7.4 Game #16 — Fanorona (Fanoron-Tsivy)
- **Players & setup**: Two players on 45 nodes arranged as five rows by nine columns. Every horizontal and vertical neighbor pair is connected; diagonal edges exist only at alternating strong intersections where `(row + column) % 2 == 0`. Seat 1 starts with rows `0–1` and row `2`, columns `0–3`; Seat 2 starts with rows `3–4` and row `2`, columns `5–8`. `(2,4)` is the only empty node. Each side has 22 pieces; Seat 1 moves first.
- **Moves & captures**: Slide one piece along one graph edge to an empty node. If any capture is available, a capture is mandatory. An approach capture removes the contiguous enemy line immediately beyond the destination in the movement direction; a withdrawal capture removes the contiguous enemy line immediately behind the origin, opposite the movement direction. Stop each ray at the first empty node, friendly piece, or board edge. If both capture types are available, choose exactly one. After a capture, continuation with the same piece is optional; if continued, each step must capture, cannot revisit a landing node, and cannot use the same direction as the preceding capture step.
- **Outcome & AI (`FanoronaAI`)**: Win by capturing all opposing pieces or leaving the opponent with no legal move. Three repeated board/side-to-move states or 100 non-capture plies draw. Use bounded search over legal move/capture-type pairs with a fixed node budget; do not describe a greedy heuristic as perfect play.
- **Coach tips**: Compare approach and withdrawal before committing; keep a route for optional capture continuation; protect strong intersections that offer multiple escape edges.

### 7.5 Game #17 — Surakarta
- **Players & setup**: Two players on a 6×6 intersection grid with 12 pieces each. Seat 1 occupies rows `0–1`; Seat 2 occupies rows `4–5`; rows `2–3` start empty. Seat 1 moves first. The board graph must explicitly enumerate all orthogonal grid edges and the eight corner-loop arcs (two concentric loop arcs at each corner); prose descriptions alone are not a sufficient geometry contract.
- **Moves & captures**: A quiet move goes to any adjacent empty intersection, including diagonals, and never captures. A capture follows only orthogonal grid edges and loop arcs; it must traverse at least one complete corner loop before landing on an enemy. Every visited intersection must be empty until the target; no piece may be jumped, and a friendly piece blocks the route. A capture may not end at an empty point or capture by a straight, non-loop route. Define the directed loop-edge table once and use it for drawing, legal-target generation, and move validation.
- **Outcome & AI (`SurakartaAI`)**: Capture all opposing pieces to win; a player with no legal move loses. Three repeated board/side-to-move states or 100 non-capture plies draw; do not infer a material win from an arbitrary timeout. Use a bounded search with mobility, legal loop captures, and immediate exposure features; precompute loop rays only from the canonical edge table.
- **Coach tips**: Keep more than one loop route open; use quiet diagonal moves to leave threatened capture lanes; check every loop path for an intervening piece before moving.

### 7.6 Game #18 — Kōnane (Konane)
- **Players & setup**: Two players on an 8×8 board filled with alternating Black and White stones. Seat 1 (Black) removes one of its stones from a central cell or corner that actually contains a Black stone; Seat 2 removes one of its own stones from an orthogonally adjacent cell. Seat 1 then takes the first jump. These opening cells are the RoomBoard profile; a 6×6 board is out of Wave 2 scope until separately specified.
- **Moves**: There are no quiet moves. A move jumps one piece orthogonally over an adjacent enemy stone into the empty cell immediately beyond and removes the jumped stone. In a multi-jump turn, the same piece may continue in the same straight direction; changing direction is illegal. The player may stop after any legal jump, so continuation is optional. Only the opening-removal phase may remove one of the mover’s own stones.
- **Outcome & AI (`KonaneAI`)**: The player with no legal jump on their turn loses; otherwise the last player able to jump wins. The game is finite because every jump removes a stone. AI uses a fixed node-expansion budget and maximum depth with legal-move generation shared with the engine.
- **Coach tips**: Preserve stones that can create future straight jumps; avoid leaving an opponent a long chain; use removals to create a jump lane without opening one for the other side.

### 7.7 Game #19 — Seega (5×5 Profile)
- **Players & setup**: Two players, 12 pieces each, on an initially empty 5×5 board. The center `(2,2)` cannot receive a placement and remains empty through the placement phase. Players alternate placing exactly two pieces per turn on empty non-center cells; Seat 1 starts, so Seat 2 places the final pair and takes the first movement turn. A 7×7 board is not part of this release; it requires its own piece-count and setup specification.
- **Movement & capture**: In the movement phase, slide one piece exactly one orthogonal cell into an empty cell. After the move, capture every enemy piece orthogonally sandwiched between the moved piece’s side and another friendly piece; all qualifying directions are resolved simultaneously. The center is immune as a target but may serve as a capturing friendly endpoint. If a move captures, the same piece must continue with another capturing move while one exists; it may not make a non-capturing continuation. If no legal move exists, the player passes; two consecutive passes end the game.
- **Outcome & AI (`SeegaAI`)**: Capture all opposing pieces to win. If two consecutive passes occur, the side with more pieces wins and equal counts draw. Three repeated board/phase/side states or 100 non-capture movement plies draw. AI uses bounded placement-phase scoring and bounded legal-move search during movement; every capture chain has a strict cap no greater than the number of opposing pieces present at chain start.
- **Coach tips**: Use placement to prepare multiple capture lines; occupy the center during movement when it improves access because it is safe; avoid exposing a piece between opposing anchors.

### 7.8 Game #20 — Go (Tromp–Taylor Mechanics with Selected 7.5 Komi)
- **Players & setup**: Two players; 9×9 is the default board and 13×13 is the larger option. Black (Seat 1) moves first; White receives `7.5` komi. Mark the standard star points appropriate to each size. This profile is Tromp–Taylor area scoring, not Japanese territory scoring.
- **Moves & capture**: Place one stone on an empty intersection or pass. Groups connect orthogonally and share liberties. After placement, remove every adjacent opponent group with no liberties; then remove the played side’s group if it has no liberties (suicide is legal in this profile). Reject a stone placement if it recreates any prior board position (positional superko); passing is always legal. Two consecutive passes end the game.
- **Scoring & outcome**: Score current stones plus empty regions bordered exclusively by one color; neutral regions touching both colors score neither side. White adds `7.5`. No dead-stone negotiation or post-game manual edit is required. Higher score wins; equal scores draw. The five-hint product forfeit remains separate from the Go score.
- **AI (`GoAI`)**: Use bounded MCTS with a fixed maximum of 250 playouts per move and a rollout cap of twice the board-point count; evaluate a rollout at the cap. Add tactical capture/escape features. Seed simulations for reproducible tests; stop at fixed budgets, not an unbounded loop or platform-dependent “until stable” condition. This is a small-board opponent, not a Go-solving claim.
- **Coach tips**: Connect groups to preserve liberties; capture adjacent groups only after checking all shared liberties; use passes only when no useful legal play remains.

### 7.9 Game #21 — Double-Six Dominoes (Separate Block and All Fives Modes)
- **Players & deal**: Two to four players use the 28 distinct tiles `0–0` through `6–6`. Deal seven tiles each for two players and five each for three or four; the rest are out of play in Block mode and form the hidden boneyard in All Fives mode. On the first hand, the holder of the highest double opens; if no hand contains a double, the holder of the highest pip-sum tile opens. Ties resolve by the room’s fixed seat order. Later hands are led by the previous hand winner, or by the next seat after the prior leader when the hand tied; that leader may open with any tile. The first tile establishes a linear chain; no spinner branches are used in this profile.
- **Common play**: The first tile of a hand has no matching-end requirement. Afterwards, in seat order, place a tile matching one open chain end and orient it so the matching value touches that end. A double is crosswise for presentation only and does not create extra branches. A player with no legal tile passes in Block mode. In All Fives mode, draw until a tile can be played or the boneyard is empty, then pass. The hand ends when a player empties their rack or every player passes with no drawable tiles.
- **Block mode scoring**: A player who empties their rack wins the hand and scores the sum of all opponents’ remaining pips. If blocked, the player with the lowest pip total wins and scores `max(0, sum(opponents’ pips) - own pips)`; tied lowest totals score no points. Check the `100`-point target immediately after each hand payout; a tied hand starts another deal.
- **All Fives mode scoring**: After each tile placement, sum the two exposed chain-end values; if the sum is a multiple of five, award that full sum to the active player. There is no separate end-of-hand pip bonus. A player reaching at least 100 cumulative points wins immediately. Otherwise, when a hand ends, retain all All Fives points already earned; a blocked hand adds no block-count score and starts another deal.
- **Private information & network contract**: The host retains the complete tile allocation and draw order. A peer receives the public chain, current seat, score, and remaining-tile count plus only that peer’s separately addressed private-rack payload. Never broadcast other racks, the boneyard order, a full-state digest, or any hash of hidden values to every peer; a low-entropy hand hash is guessable. Use a host-only full-state digest and a peer-visible digest over public state only; keep private-rack payloads separately addressed and out of the public digest. Pass-and-Play must hide the previous rack before revealing the next seat’s rack.
- **AI (`DominoAI`)**: Select only legal placements/draw/pass actions. Use bounded evaluation of pip exposure, endpoint flexibility, and immediate All Fives scoring; do not infer unseen opponent racks from public state.
- **Coach tips**: Count high-pip tiles before choosing an end; steer the open ends toward values you can play; in All Fives, compare the immediate multiple-of-five score with the opponent’s likely reply.

### 7.10 Game #22 — Yacht (Five-Dice Scorecard; not Generala)
- **Players & setup**: Two to six seats, each with a separate 12-category scorecard. This entry implements Yacht only; Generala has distinct scoring conventions and is not an alias or hidden mode. Each player takes one turn per category, in seat order, until all 12 categories are filled.
- **Turn flow**: Roll five six-sided dice. The player may stop and score after any roll, or take at most two rerolls, holding any subset of dice between rolls. Each die can be toggled held/unheld; unheld dice are rerolled. Choose one unused category after the final roll and record its score, including zero when it does not qualify. No bonus-roll or Yacht-bonus rule applies.
- **Exact category scoring**:

| Category | Score |
|---|---|
| Ones–Sixes | Sum of dice showing that face |
| Choice | Sum of all five dice |
| Four of a Kind | Sum of four matching dice when at least four match |
| Full House | Sum of all dice for exactly a three-of-a-kind plus a different pair |
| Little Straight | `1,2,3,4,5` scores 30 |
| Big Straight | `2,3,4,5,6` scores 30 |
| Yacht | Five matching dice score 50 |

- **Outcome & AI (`YachtAI`)**: After all seats fill all categories, highest total wins and tied highest totals are joint wins. The host generates and broadcasts dice results. AI evaluates all 32 hold masks using cached, bounded outcome distributions for the remaining rolls and open categories; tests verify scores, reroll limits, deterministic tie-breaking, and the fixed computation budget.
- **Coach tips**: Match rerolls to categories that remain open; preserve useful pairs or runs rather than rerolling every die; take a zero in a low-value category when it protects a strong combination for a better one.

### 7.11 Wave 2 Acceptance Tests
- For every game, validate the exact initial piece/seat/phase counts, deterministic seeded setup, legal opening action, rejected malformed/out-of-range/wrong-seat actions, unchanged state after rejection, and terminal-state input blocking.
- Add rule-specific positive and negative tests: Hnefatafl restricted-square passage/landing and king capture; Ur zero roll, safe shared rosette, capture, and exact bear-off; Senet protected pair, blockade, House of Water fallback, mandatory visit to `26`, and exact exits; Fanorona both capture rays, simultaneous-choice rule, optional chain, and no repeated node/direction; Surakarta diagonal quiet move, blocked loop path, and rejection of capture without a complete loop; Konane eligible-color center/corner opening, orthogonal-only jump, straight optional chain, and no-move loss; Seega placement count/center vacancy, simultaneous capture, center immunity, forced capture continuation, and two-pass result; Go capture, legal suicide, positional-superko rejection, two passes, and area/komi totals; Dominoes mode-separated deals/scoring, pass/draw/end conditions, and per-seat rack privacy; Yacht category truth table, zero score, hold/re-roll behavior, and final tie handling.
- Validate AI against generated legal actions and fixed search budgets for every catalog entry. Use deterministic seeds and avoid wall-clock-only assertions; test public peer projections separately from host-only and seat-private state.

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
   - Maintain a host-only full-state digest over `extraData`, hidden Dominoes racks/draw order, dice/hold masks (`yacht`), and Go repetition history (`goNine`). Never transmit that digest or its hidden inputs to peers; compute a separate peer-visible digest over public state only and send each private rack in a separately addressed payload.
4. **3D Tabletop Boards & Controls (`RoomBoardUI/RoomBoardBoardsView.swift`, `RoomBoardViews.swift`)**:
   - Implement SwiftUI board views for `#13–#22` using the shared `RoomBoardCanvasView` 3D beveled frame, Comfy Cloud textures (`BoardTex_Beechwood`, `BoardTex_SlateMarble`, `BoardTex_MidnightFelt`), carved inlaid lines, and `[safe: idx]` bounds guards.
   - Generate 10 uniform `Tile_<id>.imageset` icons + any specialized piece tokens (e.g., `InGame_VikingKing`, `InGame_UrRosette`, `InGame_DominoTile`) via Comfy Cloud into `App/Assets.xcassets/`.
5. **Regression Tests (`Tests/RoomBoardTests/RoomBoardTests.swift`)**:
   - Update catalog count assertions (`allGames.count == 22`), verify deterministic hashing, multi-turn AI play at `minPlayers` and `maxPlayers`, illegal-move rejection, and the rule-specific acceptance cases in §7.11 (including Hnefatafl restricted squares, Ur exact bear-off, Senet `26` visit state, Fanorona capture chains, Surakarta loop paths, Konane jump chains, Seega phases, Go positional superko/suicide/scoring, Dominoes private projections, and Yacht category scoring).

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

## Look & Feel v2.0.0, ComfyUI Normalization & Gameplay Enhancements
- **Color Mode Parity**: Light (`#F7F5F0` / `#FFFFFF` / `#0F4C81` / `#D97706`), Dark (`#0B0E14` / `#151A24` / `#38BDF8` / `#FBBF24`), and High-Contrast AAA (`#FFFFFF` / `#000000`, `>= 7.0:1`, Material You dynamic color disabled in AAA).
- **ComfyUI Asset Grammar & Backdrop Normalization**: Generates Light/Dark banners, adaptive icons, and per-game/in-game sprites via Comfy Cloud (`flux1-dev.safetensors`) or local ComfyUI (`sd_xl_base_1.0.safetensors`) with deterministic Pillow/CoreGraphics fallback, locked `45°` isometric `62%` framing, and `#0B0E14` radial backdrop normalization.
- **3D Surfaces & Gameplay Guards**: `36pt/dp` Primary, `32pt/dp` Secondary/Toggle, and `36–38pt/dp` Keypad 3D frosted-glass buttons (`3.5pt/dp` lip, `2.5pt/dp` spring press); `Dokus3DBoardModifier` / `Dokus3DTileModifier`; `DokusStripedCardChrome` across all list, rules, and legal views; `10`-hint per-game cap; `5`-mistake / illegal-move loss guard; `TimelineView`-isolated timers; level/difficulty-switch re-randomization; and automatic StoreKit 2 / Play Billing v7 Pro activation.

## Privacy, Legal Disclaimers & Regulatory Compliance
- **Capability-Driven Deduction (`master_digital_compliance_privacy_disclaimers_standard`)**: Translates registered hardware, network, monetization, and gameplay capabilities into offline-first native Privacy Policy, Disclaimers & Terms (EULA), App Store / Google Play Nutrition Labels (`Data Not Collected`), System Permission manifests, and Accessibility Statements rendered in `DokusStripedCardChrome`.
- **Domain Compliance Scope**: Ephemeral RAM-only AR/camera spatial plane detection (`NSCameraUsageDescription`, zero frame storage), zero-server local P2P mesh (`NSLocalNetworkUsageDescription`, `NSBluetoothAlwaysUsageDescription`), App Store Guideline 5.3 simulated tabletop play (zero real-money wagering), and clean-room heritage rules.
- **CI Legal Invariant Gate**: Automated unit tests verify 100% capability-to-legal coverage, clean-room public-domain compliance, and zero forbidden trademark or ungrounded telemetry claims.
