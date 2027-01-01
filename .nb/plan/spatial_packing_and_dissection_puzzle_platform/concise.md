---
plan_id: spatial_packing_and_dissection_puzzle_platform
name: Spatial Packing & Geometric Dissection Puzzle Platform (iOS)
version: 1.2.0
status: planned
owner: percipience-domain-apps
layer: 1
maturity:
  stage: PLANNING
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
  - plan_id: master_digital_compliance_privacy_disclaimers_standard
  - plan_id: master_neutron_binary_look_and_feel_standard
  - plan_id: master_siri_ai_app_intents_foundation
  successors: []
  emits:
    capabilities: [ai_optimal_placement_coach_and_hint_system, capability_driven_privacy_and_disclaimers, historical_polygon_dissection_and_hinge_engine, ios_accessible_adaptive_spatial_gameplay, ios_app_intents_puzzle_selection, ios_appearance_aware_game_surfaces, knuth_algorithm_x_dlx_polyomino_solver, macmahon_edge_color_matching_validator, polycube_3d_voxel_orientation_engine, progressive_100_level_packing_campaign, responsive_44pt_voiceover_game_interaction, validated_17_puzzle_ios_catalog]
    specs: []
---

# Spatial Packing & Geometric Dissection Puzzle Platform (iOS) — Concise Plan

## 1. Vision & iOS Scope
Deliver a responsive, accessible iOS app for validated discrete polyomino/polycube packings and geometric dissections. The app targets the 17 named puzzle families; its on-device solver and 100-level campaign are platform capabilities, not additional games. Mathematical rules may be old or public domain, but imported diagrams, solution collections, wording, and artwork still require provenance and license review. Android, web/CLI, printable templates, and STL output are outside this app's implementation scope.

## 2. iOS Puzzle Catalog & Capabilities
1. **Public Domain Polyomino & Polycube Packings (11 Puzzles)**:
   - Standard 12 Pentominoes (`6×10`, `5×12`, `4×15`, `3×20`), 8×8 Checkerboard Pentominoes with one fixed four-cell mask, One-Sided Pentominoes (18 pieces into `9×10` / `6×15`), Order 1–5 Complete Polyomino Set, 35 Free Hexominoes, 3D Pentacube Box Packing (`6×5×2` and `5×4×3`), 29 Pentacubes (145 cells; candidate `6×5×5` with an exact five-cell void only after a solution certificate; never a 5×5×5 box or one-cell-thick slab), Conway's Cube, Slothouber–Graatsma, Hoffman packing as a research candidate pending exact-volume correction, and MacMahon Squares.
2. **Historical Public Domain Dissection Puzzles (6 Puzzles)**:
   - Tangram (7 pieces), Stomachion / Archimedes' Square (14 pieces, 536 solutions), Dudeney's Haberdasher's Problem (1902, 4-piece hinged/loose triangle ↔ square), Sam Loyd's 5-Piece Square Dissection (1901 → cross/rectangle/right triangle), The Four T's Puzzle (45° cut T-shapes → square), and Greek Cross to Square (4-piece rotational dissection).
3. **iOS App Capabilities (not extra catalog games)**:
   - **Exact-Cover Solver**: Deterministic, bounded and cancellable 2D/3D search for curated discrete puzzle frames.
   - **Accessible Interaction**: Rotate, flip where legal, tap-to-place, coordinate-based placement, undo, reset, and hints.
   - **Progressive Campaign**: Up to 100 curated levels, shipped only when each start and solution has a reproducible solver certificate.

## 3. Core Engineering & Look-and-Feel Standards
- **Exact Solvers & Symmetry Deduplication**: DLX exact-cover matrix construction with dihedral (`D4`) / octahedral (`O_h`) symmetry canonicalization and Burnside/mirror filtering for one-sided vs. free sets.
- **iOS Visual System**: Inherit semantic surfaces, light/dark/high-contrast palettes, board materials, and reusable controls from the completed shared look-and-feel foundation; do not force isometric art or 3D surfaces onto flat boards.
- **Asset Policy**: Prefer vector geometry and existing licensed assets. Use Comfy Cloud only for demonstrated visual gaps and preserve the generated asset provenance; no artwork job is implied by this plan alone.

## Accessibility, Responsive Layout & Appearance Gate
- Keep controls at least `44pt` on iOS; provide VoiceOver-operable rotate, flip, and coordinate-placement alternatives so dragging is optional.
- Give every polyomino, polycube, dissection polygon, and MacMahon edge meaningful labels, coordinates, and non-color pattern/symbol encodings (never rely on color alone).
- Support Dynamic Type / larger text, compact/regular devices, and high-contrast light/dark modes without clipping action rows or board aspect ratios.

## Newer Cross-App Enhancements
- **Adaptive Gameplay**: Reuse compact/regular sizing, accessible 44pt controls, explicit enabled states, and VoiceOver descriptions; board geometry must not stretch or hide pieces.
- **Visual Consistency**: Reuse shared semantic tokens and subdued themed board surfaces. The 3D view is limited to puzzles that benefit from actual depth; no Dokus-specific components, hint budget, mistake-loss rules, or purchase behavior are inherited implicitly.

## Privacy, Disclaimers & Regulatory Compliance
- Inherit capability-driven legal copy from `master_digital_compliance_privacy_disclaimers_standard`; disclose only observed storage, analytics, network, permissions, purchases, and user-shared content behavior.
- Do not claim `Data Not Collected`, zero telemetry, universal public-domain status, legal certification, or universal solvability without evidence. Only solver-certified levels may be advertised as solvable.
