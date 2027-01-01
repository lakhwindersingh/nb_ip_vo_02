---
plan_id: ultra_rare_indian_games_platform
name: Ultra-Rare Indian Heritage Board Games Platform (PasaCowrie Expansion)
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
  layer: 2
  predecessors:
  - plan_id: boardless_p2p_tabletop_platform
  - plan_id: indian_heritage_board_and_war_games_platform
  - plan_id: master_digital_compliance_privacy_disclaimers_standard
  - plan_id: master_neutron_binary_look_and_feel_standard
  successors: []
  emits:
    capabilities: [capability_driven_privacy_and_disclaimers, classical_ashtapada_twin_stacking_engine, comfyui_flux_radial_backdrop_asset_pipeline, dadu_bohra_team_race_and_king_reset_engine, ellora_cave_nard_backgammon_engine, four_row_mahabalipuram_pallanguzhi_engine, kattam_vilayattu_dynamic_shift_alignment_engine, nakshatra_vilayattu_pentagram_star_engine, neutron_binary_3d_glass_look_and_feel, pancha_keliya_bent_track_race_engine, panchi_vimana_stepped_pyramid_engine, procedural_stone_basalt_granite_metal_shaders, sectarian_gyan_chaupar_cosmic_overshoot_engine, solah_seedhi_37_node_war_game_engine, tablan_boustrophedon_race_engine, wcag_2_2_aaa_accessible_legal_and_game_ui]
    specs: []
---

# Ultra-Rare Indian Heritage Board Games Platform (Detailed Plan)

**Author**: Neutron Binary Context Engineering  
**Platform Target**: `workplace/modules/indian_games_platform` (**PasaCowrie**) & `workplace/modules/boardless_p2p_tabletop_platform` (**RoomBoard**)  
**Runtime**: Swift 6.0+, SwiftUI, Metal Procedural Shaders, Combine / Modern Concurrency  
**Ludological Sources**: Epigraphic Surveys of the Archaeological Survey of India (ASI), *Ancient Indian Boardgames Archive* (Dr. Souvik Mukherjee), *Ancient Games of India* (K.M. Ganesh), *A History of Board-Games Other Than Chess* (H.J.R. Murray), *Board and Table Games from Many Civilizations* (R.C. Bell), Ludii General Game System.

---

## 1. Executive Summary & Cultural Mission
Neutron Binary's cultural preservation mission is to rescue ancient board and tabletop games from extinction by reverse-engineering their gameplay rules, board topologies, piece geometries, and strategic depth from stone floor etchings, temple flagstones, Palm-leaf manuscripts (*Tala-patra*), and surviving oral traditions.

While classical games like Chaturanga, Pachisi, and Aadu Puli Aattam have gained modern visibility, a deeper stratum of **ultra-rare games** survives solely as weather-worn petroglyphs in cave sanctuaries, temple flagstones in Southern India, specialized community heritage circles, or esoteric philosophical manuscripts.

This plan details the complete mathematical modeling, rule formalization, SwiftUI/Metal UI rendering, heuristic AI development, and automated testing for **13 ultra-rare games** across three curated volumes:
- **Volume I: Temple-Carved & Archaeological Games** (5 games)
- **Volume II: Regional & Community Tabletop Rarities** (5 games)
- **Volume III: Sectarian Cosmic Boards of Gyan Chaupar** (3 games)

---

## 2. Exhaustive Ludological Specification & Game Design Documents

### Volume I: Temple-Carved & Archaeological Games

#### 1. Tablan / Taabla — Complete GDD, Asset Specification & Rulebook
- **Archaeological & Royal Heritage**: While ancient 3×12 board variants exist etched into 9th-century Jain Cave floors at Ellora, the complete, balanced, and playable ruleset of **Tablan** (also known as *Taabla*) was meticulously preserved in Mysore and documented by ludologists H.J.R. Murray, R.C. Bell (*Board and Table Games from Many Civilizations*), and Cyningstan. Its $4 \times 12$ grid structure (48 cells) and mathematical stick-dice distribution make it fiercely tactical, deadlock-free, and ideally suited for digital reconstruction and tabletop P2P play.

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
| Throw Outcome | Plain Up | Painted Up | Move Value | Split Option | Probability | Turn Result |
| :--- | :---: | :---: | :---: | :---: | :---: | :--- |
| **Duga (Two)** | **1** | 3 | **2 spaces** | **1 + 1** (Unlocks 2 pieces) | $4/16 = \mathbf{25.00\%}$ | Execute move $\rightarrow$ **Roll again** |
| **Ashta (Eight)** | **4** | 0 | **8 spaces** | **4 + 4** | $1/16 = \mathbf{6.25\%}$ | Execute move $\rightarrow$ **Roll again** |
| **Bara (Twelve)** | **0** | 4 | **12 spaces** | **6 + 6** | $1/16 = \mathbf{6.25\%}$ | Execute move $\rightarrow$ **Roll again** |
| **Bust / Blank** | **2 or 3** | 2 or 1 | **0 spaces** | None | $10/16 = \mathbf{62.50\%}$ | **Turn Ends** immediately |

##### D. Core Gameplay, Balance & Fairness Rules
1. **Opening a Piece (The "Duga / 2" Rule)**: A piece cannot leave its starting square on the Home Row until a **2 (Duga)** is rolled. Once opened, it advances with 2, 8, or 12.
2. **Splitting Moves**: Any valid scoring throw can move one piece in full or be divided equally between two pieces (`1+1`, `4+4`, `6+6`).
3. **Mandatory Full Use**: If a legal move exists, the full roll must be used. Both halves of a split must be playable.
4. **Stacking & Jumping**: Pieces can jump over friendly or enemy pieces, but cannot land on an occupied friendly square.
5. **Running Fight Captures**: Landing by exact count permanently captures an enemy piece. Home-row protection applies: players cannot capture enemies on their own starting home row, but invading pieces reaching the end of the track can capture un-opened enemies.
6. **Finish Zone & Sequential Filling**: Reaching the opponent's home row immobilizes and protects the piece safely, filling sequentially (`A4 \to L4` for White, `L1 \to A1` for Black).

##### E. Victory Condition
The game concludes when all surviving pieces of one player reach the finish zone (or an army is eliminated); 1 point per piece safely stationed, highest score wins (tie breaker: first to finish).

---

#### 2. Pancha Keliya — The Bent-Track Race (GDD, Asset Spec & Rulebook)
- **Archaeological Provenance**: Hoysala and Chola temple flagstones in Karnataka and Tamil Nadu; 31-space bent track with corner sanctuaries.
- **Track Geometry**: 9-square base row (`1–9`), vertical ascent (`10–14`), right turn (`15–19`), upward spire (`20–24`), diagonal dog-leg (`25–28`), descent to sanctum (`29–31`). Corners `5, 14, 19, 24, 28` marked with `X` (Sanctuaries).
- **Pieces & Dice**: 3 pieces per player; 6 cowrie shells. Rolls of **1, 5, or 6** grant bonus throws and enter pieces.
- **Exact-Overshoot Exit**: Exiting requires rolling **exactly 1 more than remaining spaces** (e.g. from space 30, needs a 2; from space 31, needs a 1).

---

#### 3. Nakshatra Vilayattu / Panch Kone — 5-Pointed Star Solitaire & Duel
- **Board Topology**: Pentagram graph with 10 intersections (5 outer tips + 5 inner pentagon vertices).
- **Mode A (Solitaire)**: 9 counters; straight-line jumping captures until 1 counter remains.
- **Mode B (Competitive Duel)**: 4 Light vs. 4 Dark counters; Drop Phase followed by straight-line sliding and jumping captures. First to reduce opponent to 1 piece wins.

---

#### 4. Ashtapada — 8×8 Twin-Stacking Spiral Race
- **Board Topology**: Uncheckered $8 \times 8$ grid (64 squares) featuring 16 Castle Safe Squares (`X`) including 4 corners, 8 ring sanctuaries, and central $2 \times 2$ **Keep** (`d4, e4, d5, e5`).
- **Pieces & Randomizer**: 4 pieces per player; 4 cowries (1, 2, 3, 4, 8). Rolls 1, 4, 8 grant bonus throws accumulated in pool until 2 or 3 is rolled.
- **Twin (*Jodi*) Stacking**: Landing on friendly piece merges them into a Twin moving as a single unit. Single pieces cannot capture Twins; only enemy Twins can capture Twins.
- **Bear-off**: Spend an accumulated roll of 1 per piece from the Keep. First to bear off all 4 pieces wins.

---

#### 5. Four-Row Pallanguzhi (Mahabalipuram Shore Temple)
- **Board Topology**: 4 parallel rows of 7 pits (28 pits total) plus 2 storage pits (*Kasi*). 112 seeds (4 per pit).
- **Sowing & Capture**: 4-tier boustrophedon relay sowing; landing before an empty pit captures the pit directly opposite. Accumulating 4 seeds converts to a *Pasu* (Sacred Cow) claimed by the row owner.

---

### Volume II: Regional & Community Tabletop Rarities

#### 6. Dadu — Bohra Team Race with King-Kill Reset
- **Board Topology**: 42-square serpentine track (7 segments of 6 squares; 1st & 6th marked with `X`).
- **Teams & Pieces**: Team A vs. Team B (4–16 players); 8 Pawns + 1 King per team (18 total).
- **Dice**: 5 cowries (1–4, 5 = 10 + bonus, 1 = 1 + bonus, 0 = bust cancelling all accumulated throws).
- **Bodyguards & King-Kill**: Pawns on King act as bodyguards. Capturing unprotected King wipes all active team pieces back to reserve. King capturing enemy King wipes even finished pieces.
- **Blood-Gate**: Must make at least 1 capture before entering opponent's final home segment.

---

#### 7. Solah Seedhi / Sixteen Sepoys
- **Board Topology**: Central $5 \times 5$ Alquerque grid + 2 triangular wings (37 nodes, 72 edges).
- **Pieces & Setup**: 16 Light vs. 16 Dark; only center node vacant at setup.
- **Combat**: Step moves along lines; mandatory straight-line jumping captures and mandatory multi-jumps.
- **Anti-Stall**: 30 plies without capture awards win to piece-lead player.

---

#### 8. Kattam Vilayattu / Siru Kattam — Dynamic Alignment
- **Boards**: $3 \times 3$ (Siru Kattam, 3 pieces) or $4 \times 4$ (Periya Kattam, 4 pieces).
- **Two Phases**: Drop Phase (alternate placing pieces) $\to$ Shift Phase (slide along lines to adjacent empty intersection). Eliminates draws.

---

#### 9. Panchi / Vimana (Temple Chariot Spire Race)
- **Board Topology**: 5-tier stepped pyramid mimicking temple spire (*Vimana*); 5 chariot tokens per player; 6 cowrie shells.
- **Ascension**: Circle each tier before earning right to ascend via portal squares.

---

#### 10. Early Indian Backgammon / Nard (Ellora Cave 21)
- **Board Topology**: 2 rows of 12 points (24 points); 15 counters per player; 2 cubical stone dice (1–6).
- **Mechanics**: Contrary directional race, hitting lone *blotts* to bar, bearing off.

---

### Volume III: Sectarian Cosmic Boards of Gyan Chaupar

#### 11. Vaishnava Gyan Chaupar (72-Square Cosmic Ascension)
- **Board Architecture**: $8 \times 9$ grid (72 squares). Vaikuntha at `Square 68`. 10 virtue ladders, 10 vice snakes.
- **Cosmic Overshoot**: Rolling past 68 advances into upper celestial planes (`Squares 69–72`), where pride snakes on `70, 71, 72` plunge players back down.

#### 12. Jain Gyan Chaupar (84 Squares - Lokapurusha)
- **Board Architecture**: 84 cells in cosmic man silhouette; traversing 14 *Gunasthanas* to *Siddhashila*.

#### 13. Sufi Gyan Chaupar (360 Spiritual Stations)
- **Board Architecture**: 360-station celestial chart traversing *Nasut*, *Malakut*, *Jabarut* to *Fana/Baqa*.

---

## 3. Swift Engine Architecture & State Machine Design

Integrated into `workplace/modules/indian_games_platform/Sources/IndianGamesKit/` and `IndianGamesUI/`:

```swift
import Foundation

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

## 4. Visual Shaders, AI Heuristics & Test Validation
- **Metal Shaders**: `ElloraBasalt.metal` (volcanic rock), `ShoreTempleGranite.metal` (wind-weathered granite).
- **AI Heuristics**: Alpha-Beta with Transposition Tables for `Solah Seedhi` and `Kattam Vilayattu`; Expectiminimax for `Tablan` and `Ellora Nard`.
- **Dual-Device P2P**: MultipeerConnectivity integration in `boardless_p2p_tabletop_platform` (`RoomBoard`).

## Look & Feel v2.0.0, ComfyUI Normalization & Gameplay Enhancements
- **Color Mode Parity**: Light (`#F7F5F0` / `#FFFFFF` / `#0F4C81` / `#D97706`), Dark (`#0B0E14` / `#151A24` / `#38BDF8` / `#FBBF24`), and High-Contrast AAA (`#FFFFFF` / `#000000`, `>= 7.0:1`, Material You dynamic color disabled in AAA).
- **ComfyUI Asset Grammar & Backdrop Normalization**: Generates Light/Dark banners, adaptive icons, and per-game/in-game sprites via Comfy Cloud (`flux1-dev.safetensors`) or local ComfyUI (`sd_xl_base_1.0.safetensors`) with deterministic Pillow/CoreGraphics fallback, locked `45°` isometric `62%` framing, and `#0B0E14` radial backdrop normalization.
- **3D Surfaces & Gameplay Guards**: `36pt/dp` Primary, `32pt/dp` Secondary/Toggle, and `36–38pt/dp` Keypad 3D frosted-glass buttons (`3.5pt/dp` lip, `2.5pt/dp` spring press); `Dokus3DBoardModifier` / `Dokus3DTileModifier`; `DokusStripedCardChrome` across all list, rules, and legal views; `10`-hint per-game cap; `5`-mistake / illegal-move loss guard; `TimelineView`-isolated timers; level/difficulty-switch re-randomization; and automatic StoreKit 2 / Play Billing v7 Pro activation.

## Privacy, Legal Disclaimers & Regulatory Compliance
- **Capability-Driven Deduction (`master_digital_compliance_privacy_disclaimers_standard`)**: Translates registered hardware, network, monetization, and gameplay capabilities into offline-first native Privacy Policy, Disclaimers & Terms (EULA), App Store / Google Play Nutrition Labels (`Data Not Collected`), System Permission manifests, and Accessibility Statements rendered in `DokusStripedCardChrome`.
- **Domain Compliance Scope**: App Store Guideline 5.3 simulated heritage play (zero real-money wagering), clean-room historical & regional Indian game attribution, local P2P LAN isolation, and on-device AI coach advisory.
- **CI Legal Invariant Gate**: Automated unit tests verify 100% capability-to-legal coverage, clean-room public-domain compliance, and zero forbidden trademark or ungrounded telemetry claims.

## Accessibility, Responsive Layout & Appearance Gate
- Keep controls at least `44pt` on iOS and `48dp` on Android; provide VoiceOver/TalkBack-operable alternatives for drag-only or dense-cell interactions.
- Give interactive puzzle pieces, cells, cards, tokens, dials, and game-state changes meaningful names, values, and hints; do not rely on color alone for game state.
- Support Dynamic Type / larger text, compact/regular devices, and Light, Dark, and High-Contrast AAA (`>= 7.0:1`) appearances without clipping action rows or instructions.
- Size boards to available space while preserving aspect ratios and artwork; verify representative game families across Light, Dark, and increased-contrast modes.
- Reuse existing artwork when it remains clear across themes; generate new assets only for a documented accessibility or contrast deficiency.
