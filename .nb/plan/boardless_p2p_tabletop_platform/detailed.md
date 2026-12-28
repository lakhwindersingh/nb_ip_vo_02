---
plan_id: boardless_p2p_tabletop_platform
name: Boardless P2P Tabletop Platform (RoomBoard)
version: 1.1.0
maturity:
  stage: SPECIFICATION
  implementation_status: planned
  test_coverage: 0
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
    capabilities: [comfy_cloud_3d_tabletop_assets, deterministic_ai_opponent_and_pass_play, near_p2p_room_discovery_and_sync, p2p_local_network_privacy_and_disclaimers, public_domain_12_game_turn_engine, structured_rules_and_strategy_coach, virtual_board_multi_device_topology]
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

## 3. Copyright-Safe Public-Domain Game Catalog (12 Games)
All 12 games are strictly **public-domain / traditional** mechanics with generic, non-trademarked names and original Neutron Binary artwork:

| # | Game | Players | Grid / Board | Core Mechanic |
|---|---|---|---|---|
| 1 | **Chinese Checkers** (*Sternhalma*, 1892) | 2–6P | 121-cell 6-pointed star hex | Single step or multi-hop chain jumps over any piece to opposite triangle |
| 2 | **Ludo** (*Pachisi* race) | 2–4P | 52-track cross + 4 home lanes | Roll 6 to enter, capture opponents on non-safe squares, reach home center |
| 3 | **Snakes & Ladders** (*Moksha Patam*) | 2–6P | 10×10 numbered 1–100 | Dice race; ladders climb up, snakes slide down; exact roll or bounce at 100 |
| 4 | **Nine Men's Morris** (*Mills*) | 2P | 24-intersection 3-ring square | Place 9 pieces, slide, form 3-in-a-row mills to remove opponent pieces |
| 5 | **Halma** (1883) | 2 or 4P | 16×16 square grid | Step or chain-hop across squares from corner camp to opposite camp |
| 6 | **Mancala (Kalah)** | 2P | 2×6 pits + 2 end stores | Sow seeds counter-clockwise; extra turn on own store; capture opposite pit |
| 7 | **Reversi** (1883) | 2P | 8×8 grid | Place disk to outflank & flip opponent lines; highest disk count wins |
| 8 | **Four-in-a-Row** (Gravity Grid) | 2P | 7×6 vertical column grid | Drop tokens into columns; first horizontal, vertical, or diagonal 4 wins |
| 9 | **Dots & Boxes** (1889) | 2–4P | 5×5 or 6×6 dot lattice | Claim edges; completing a 1×1 box scores 1 point and grants an extra turn |
| 10 | **Checkers (Draughts)** | 2P | 8×8 dark squares | Diagonal advance, mandatory jump/multi-jump capture, kinging on back row |
| 11 | **Backgammon** | 2P | 24-point triangles + bar | 2-dice movement, hit single blots to bar, enter & bear off all 15 checkers |
| 12 | **Fox & Geese** (*Halatafl*) | 2P | 33-point cross board | 1 Fox (captures by jumping) vs. 13 Geese (move forward/sideways to trap Fox) |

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

## 7. Implementation Milestones
1. **Milestone 1 — `RoomP2PService` & Wire Protocol**: iOS `MultipeerConnectivity` + Android `Nearby Connections` host-authoritative sync, snapshot recovery, and unit-tested `RoomP2PMessage` codec.
2. **Milestone 2 — 12-Game Deterministic Turn Engine**: Pure Swift (`RoomBoardKit`) & Kotlin engines for all 12 games, plus heuristic AI bots and legal-move validators.
3. **Milestone 3 — Comfy Cloud 3D Asset Pipeline**: Generate and bundle transparent 3D tokens, dice, and 12 uniform game tiles.
4. **Milestone 4 — SwiftUI / Compose UI, Rules & Disclaimers**: Synced Mirror Board, Center-Table mode, Pass & Play curtain, `Rules & Coach` (How to Play + Strategies), and `Privacy & Disclaimers` views.
5. **Milestone 5 — Verification & Parity Gate**: 100% unit test pass rate across all 12 engines + P2P state hashing, simulator/emulator launch, and `percipience gate` / `validate_dag.py` green.

## 8. Accessibility, Responsive Layout & Appearance Gate
- Keep controls at least `44pt` on iOS and `48dp` on Android; provide usable alternatives where dense board cells or edge controls cannot meet that size.
- Give interactive cells, pieces, dice, and actions contextual VoiceOver/TalkBack names and values for position, owner, legal/selected state, and turn; do not rely on color alone.
- Support larger text, compact/regular devices, and high-contrast appearances; keep action groups visible and navigable without clipping.
- Fit board geometry to available space without distorting assets; verify representative games in light, dark, and increased-contrast modes.
- Reuse existing tabletop textures and tokens when they meet clarity needs; generate replacements only for a documented deficiency.
