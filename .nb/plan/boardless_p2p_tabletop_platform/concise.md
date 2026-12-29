---
plan_id: boardless_p2p_tabletop_platform
name: Boardless P2P Tabletop Platform (RoomBoard)
version: 1.3.0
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

# RoomBoard — Boardless P2P Tabletop Platform (Concise Plan)

## Objective
Deliver **RoomBoard** (by **Neutron Binary**), a zero-server, near-field peer-to-peer ("boardless") tabletop app for iOS and Android. Multiple devices in the same room connect directly over local Wi-Fi / Bluetooth (`MultipeerConnectivity` on iOS, `Nearby Connections` on Android) to act as synchronized virtual boards—eliminating the need for physical boards, dice, or pieces.

## Copyright-Safe Public-Domain Game Roster (22 Games)
1. **Chinese Checkers** (*Sternhalma*, 1892) — 2–6P star hex hop race.
2. **Ludo** (*Pachisi* derivative) — 2–4P cross-and-circle dice race.
3. **Snakes & Ladders** (*Moksha Patam*) — 2–6P numbered grid race with chutes & climbs.
4. **Nine Men's Morris** (*Mills*) — 2P 3-in-a-row mill & capture.
5. **Halma** (1883) — 2 or 4P 10×10 square-grid hop race.
6. **Mancala (Kalah)** — 2P pit count-and-capture sowing game.
7. **Reversi** (1883) — 2P 8×8 disk-flipping territorial game.
8. **Four-in-a-Row** (traditional gravity grid) — 2P 7×6 vertical connect race.
9. **Dots & Boxes** (1889) — 2–4P edge-drawing box capture.
10. **Checkers (Draughts)** — 2P 8×8 diagonal capture & kinging.
11. **Backgammon** — 2P 24-point race & bearing-off.
12. **Fox & Geese** (*Halatafl*) — 2P asymmetric hunt & blockade.
13. **Hnefatafl (Viking King's Table)** (*Tafl*, 400–1100 CE) — 2P 11×11 asymmetric King-escape & custodian capture.
14. **Royal Game of Ur** (Mesopotamia, c. 2600 BCE) — 2P 20-square race with 4 tetrahedral dice & Rosette safe/bonus tiles.
15. **Senet** (Ancient Egypt, c. 3100 BCE) — 2P 3×10 boustrophedon race with 4 throw-sticks, swaps & House of Water.
16. **Fanorona** (Madagascar, 17th c.) — 2P 9×5 intersecting approach/withdrawal line-capture war game.
17. **Surakarta** (Java, Indonesia) — 2P 6×6 board with 4 circular corner-loop capture tracks.
18. **Konane (Hawaiian Checkers)** (Ancient Hawaii) — 2P 8×8 orthogonal chain-jump elimination.
19. **Seega** (Ancient Egypt / Nubia) — 2P 5×5 two-phase drop-then-custodian-sandwich capture.
20. **Go (9×9 & 13×13 Weiqi)** (Ancient China) — 2P Tromp–Taylor-style area scoring, positional superko, and liberty capture.
21. **Double-Six Dominoes** — 2–4P hidden handheld tile racks with separate Block and All Fives scoring modes.
22. **Yacht** — 2–6P five-dice hold-and-reroll scorecard game; Generala is a distinct variant and is not included.

## Core Architecture
- **Near P2P Transport (`RoomP2PService`)**: Host-authoritative turn ledger with deterministic state hash, automatic seat assignment, reconnect/resync snapshot, and zero backend servers.
- **Virtual Board Topologies**:
  - **Synced Mirror Board**: Every device displays the full board; only the active seat's device accepts moves.
  - **Center-Table + Controller Mode**: One shared tablet displays the board while phones act as turn/dice controllers.
  - **Pass & Play + AI Bot Fill-In**: Play solo or mix human peers with AI bots in the same room.
- **Comfy Cloud 3D Assets**: Unified transparent PNG tokens, pawns, dice, and 3D game tiles following `master_neutron_binary_look_and_feel_standard`.
- **Rules, Strategies, Privacy & Disclaimers**: Built-in step-by-step `How to Play`, `Strategy & Tips`, local-network P2P privacy notice, and public-domain / non-affiliation / liability disclaimers.

## Accessibility, Responsive Layout & Appearance Gate
- Keep controls at least `44pt` on iOS and `48dp` on Android; provide usable alternatives where dense board cells or edge controls cannot meet that size.
- Give interactive cells, pieces, dice, and actions contextual VoiceOver/TalkBack names and values for position, owner, legal/selected state, and turn; do not rely on color alone.
- Support larger text, compact/regular devices, and high-contrast appearances; keep action groups visible and navigable without clipping.
- Fit board geometry to available space without distorting assets; verify representative games in light, dark, and increased-contrast modes.
- Reuse existing tabletop textures and tokens when they meet clarity needs; generate replacements only for a documented deficiency.
