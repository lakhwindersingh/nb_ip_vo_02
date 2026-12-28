---
plan_id: arbigent_physical_device_testing_platform
name: Arbigent Physical iOS Device AI Testing Platform
version: 1.0.0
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
  - plan_id: master_neutron_binary_look_and_feel_standard
  successors: []
  emits:
    capabilities: [arbigent_cli_and_maestro_wda_orchestrator, automated_video_and_annotated_screen_evidence_capture, ipad_split_view_and_tablet_scaling_test_suite, iphone_handheld_ergonomics_test_suite, multipeer_connectivity_dual_device_p2p_testing, storekit_paywall_and_quota_gate_verification, vision_llm_screenshot_reasoning_loop, wcag_aaa_contrast_and_dynamic_type_audit]
    specs: []
---

# Arbigent Physical iOS Device AI Testing Platform (Concise Plan)

## 1. Objective
Establish an autonomous, resilient, AI-driven E2E black-box UI testing pipeline for **Neutron Binary**'s 6 production iOS applications using **Arbigent** (`takahirom/arbigent`), **Maestro** / WebDriverAgent drivers, and multimodal vision LLMs (Gemini 2.0 Flash / GPT-4o) executing on connected physical **iPhone** and **iPad** devices.

## 2. Target Applications Under Test
1. **Udokus** (`com.neutronbinary.udokus`) — 21 Logic Grid Puzzles (Sudoku, Killer, Samurai, Kakuro).
2. **ChakraPatra** (`com.neutronbinary.chakrapatra`) — 16 Ganjifa Circular Card Games (Dashavatara, Mughal, Chhad).
3. **Knotas** (`com.neutronbinary.knotas`) — 20 Tactile & Mechanical Puzzles (Planar Untangle, Rope Loops, Intersections).
4. **LexiconForge** (`com.neutronbinary.lexiconforge`) — 25 Crossword & Word-Hunt Construction Games.
5. **PasaCowrie** (`com.neutronbinary.pasacowrie`) — 20 Indian Heritage Board Games (Pachisi, Chaturanga, Aadu Puli Aattam).
6. **RoomBoard** (`com.neutronbinary.roomboard`) — 12 Tabletop Games with Near-Field P2P Multipeer Connectivity.

## 3. Physical Hardware Roles & Dual-Device Matrix

| Application | iPhone (Handheld Testbed) | iPad (Tablet Testbed) | Dual-Device Synergy |
| :--- | :--- | :--- | :--- |
| **Udokus** | 9x9 grid thumb ergonomics, keypad reach, Dynamic Island clearance. | 21x21 Samurai Sudoku, candidate notes split panel. | Solo testing. |
| **ChakraPatra** | Circular 12-card hand fanning, trick discard pile visibility. | Multi-hand trick table, historical text sidebar, 10/12-suit decks. | Solo testing vs AI. |
| **Knotas** | Vertex drag precision on 4.7"–6.7" screens, haptic triggers. | High-vertex graph puzzles (30+ nodes), two-hand pinch-zoom. | Solo testing. |
| **LexiconForge** | Keyboard avoidance, on-screen clue scrolling, quick anagram tap. | Side-by-side Crossword grid & clue lists, Anagram wheel split. | Solo testing. |
| **PasaCowrie** | Cowrie shell throw tap target, board track auto-scrolling. | Full 2D/3D board rendering, multi-token piles. | Pass-and-play validation. |
| **RoomBoard** | Client room discovery, peer joining, move submission over local mesh. | Host room creation, table broadcast, referee state broadcast. | **Core Dual-Device Scenario**: MultipeerConnectivity local P2P sync. |

## 4. Scenario Catalog (`user/plans/arbigent_scenarios/`)
- `udokus_gameplay_and_notes.yaml`: Killer Sudoku dotted cages, candidate notes mode, number input, undo verification.
- `roomboard_p2p_dual_device.yaml`: Dual-device Near-Field P2P matchmaking, room advertising, turn handover sync.
- `chakrapatra_ganjifa_trick_play.yaml`: Dashavatara Ganjifa 10-suit deal, Raja/Pradhan lead, Day/Night trick resolution.
- `lexiconforge_crossword_and_paywall.yaml`: Crossword clue navigation, letter entry, StoreKit 2 paywall & legal links.
- `knotas_mechanical_untangle.yaml`: Planar graph vertex dragging, touch physics, red-to-gold untangle transition.
- `pasacowrie_board_mechanics.yaml`: Cowrie shell roll animation, score calculation, pawn selection, legal track moves.
