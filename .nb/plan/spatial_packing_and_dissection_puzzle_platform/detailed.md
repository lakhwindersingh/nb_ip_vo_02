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

# Spatial Packing & Geometric Dissection Puzzle Platform (iOS) — Detailed Plan

## 1. Architecture & Foundation Inheritance
- **Brand & Scope**: Implement the spatial packing, polyomino/polycube, and geometric-dissection app for iOS only, using Swift 6, SwiftUI, and a system 3D renderer only where required. The iOS module is `workplace/modules/spatial_packing_and_dissection_platform/`; Android, web/CLI, printable SVG/PDF, and STL fabrication remain future tracks, not acceptance criteria for this app.
- **Catalog & Rights**: The app targets the 17 named puzzle families in Tracks A and B. Public-domain mathematical rules do not make third-party diagrams, solution databases, photographs, text, or generated assets public domain; use original geometry/artwork and record sources/licenses for imported material.
- **Inherited Master Foundations**: Resolve the five plan-DAG predecessors before the spatial target. Reuse the established semantic light/dark palette, responsive layouts, accessible controls, and capability-driven privacy/disclaimer practices; do not copy obsolete Dokus-specific chrome or claim standards that have not been verified.
- **Interaction Standard**: Provide at least `44pt` iOS targets, VoiceOver-operable rotate/flip/place/undo/hint actions, Dynamic Type-friendly instructions, high-contrast state indicators, and Reduce Motion-aware transitions. Dragging is an optional shortcut, never the only way to play.

## 2. iOS Puzzle Catalog, Mathematical Invariants & Solvers

### Track A: Public Domain Polyomino & Polycube Packings (11 Puzzles)
| # | ID | Puzzle Name | Piece Set & Exact Geometry | Target Frames & Known Solution Invariants | Solver & Symmetry Group |
| :--- | :--- | :--- | :--- | :--- | :--- |
| 1 | `pentomino_12_rectangles` | **Standard 12 Pentominoes** | 12 free pentominoes (`F,I,L,N,P,T,U,V,W,X,Y,Z` = 60 sq) | `6×10` (`2,339`), `5×12` (`1,010`), `4×15` (`368`), `3×20` (`2`) | Knuth Algorithm X (DLX), `D4` dihedral (8 transforms), 1 piece pinned to break global symmetry |
| 2 | `pentomino_8x8_dudeney` | **8×8 Checkerboard Pentominoes (Dudeney)** | 12 free pentominoes (60 sq) | `8×8` board (64 sq) with one fixed, published 4-cell mask; do not offer alternative masks without separate solvability checks | DLX with pre-excluded hole columns + checkerboard parity check |
| 3 | `pentomino_18_onesided` | **One-Sided Pentominoes (18 Pieces)** | 18 one-sided pentominoes (`F,L,N,P,Y,Z` chiral pairs + 6 achiral = 90 sq) | `9×10` (`46`+ solutions) and `6×15` frames | DLX restricted to `C4` rotations only (`0°, 90°, 180°, 270°`; reflection forbidden) |
| 4 | `polyomino_order_1_5_complete` | **Order 1–5 Complete Polyomino Set** | 21 pieces: 1 monomino + 1 domino + 2 trominoes + 5 tetrominoes + 12 pentominoes (89 sq) | `9×10` frame with 1 designated hole | DLX with 21 piece-identity columns + 89 cell columns |
| 5 | `hexomino_35_free` | **35 Free Hexominoes** | 35 distinct 6-square pieces (210 sq) | Non-rectangular symmetrical polygons, crosses, Aztec diamonds (rectangles provably impossible via parity coloring) | DLX with `D4` transforms + checkerboard parity pre-validator rejecting impossible frames |
| 6 | `pentacube_3d_box` | **3D Pentacube Box Packing** | 12 flat pentominoes extruded to 3D `5`-cube blocks (60 cubes) | `6×5×2` and `5×4×3` solid rectangular prisms | 3D DLX over `24` proper rotations (`SO(3)` cube group) |
| 7 | `pentacube_29_all_3d` | **29 Pentacubes (All 3D 5-Cube Shapes)** | All 29 distinct 3D 5-cube shapes (145 cubes) | A `5×5×5` box is impossible (125 cells). Candidate only: `6×5×5` box (150 cells) with a specified 5-cell void (145 usable cells); do not ship until that exact void has a solver-verified packing. A `29×5×1` slab is invalid for non-planar pieces. | 3D DLX with exact volume and a stored, reproducible solution certificate |
| 8 | `conway_cube_packing` | **Conway's Cube Puzzle** | Rectangular cuboid blocks staggered in perpendicular orientations (e.g., `1×2×4`, `1×1×3`, `1×2×2`, `1×1×1` sets) | `4×4×4` (`64` cubes) or `5×5×5` (`125` cubes) via perpendicular axis staggering | 3D DLX over 6 axis-aligned cuboid orientations + volume parity guard |
| 9 | `slothouber_graatsma_3x3x3` | **Slothouber–Graatsma Puzzle** | Six `1×2×2` blocks + three `1×1×1` unit cubes (`27` cubes) | `3×3×3` cube (**1 unique solution** up to rotation/reflection) | 3D DLX / backtracking with `1×1×1` body-diagonal symmetry invariant |
| 10 | `hoffman_packing_puzzle` | **Hoffman's Packing Puzzle (Research Candidate)** | 27 identical `A×B×C` cuboids with unequal positive dimensions | The stated cube of side `A+B+C` is not an exact packing: its volume is strictly greater than `27ABC` when dimensions are unequal. Keep this entry non-playable until a historically grounded, exact-volume target and packing certificate are established. | Candidate generator must reject volume mismatch before search; no UI claim until a verified fixture exists |
| 11 | `macmahon_squares_24` | **MacMahon Squares (24 Tiles)** | 24 squares divided into 4 edge-triangles using 3 colors | `4×6` rectangle where all touching edges match color and outer border is 1 solid color | Backtracking with edge-color constraint propagation + border-color bitmask |

### Track B: Historical Public Domain Dissection Puzzles (6 Puzzles)
| # | ID | Puzzle Name | Piece Set & Geometry | Target Silhouettes & Solution Count | Solver & Interaction Engine |
| :--- | :--- | :--- | :--- | :--- | :--- |
| 12 | `tangram_7_piece` | **Tangram (7-Piece Dissection)** | 5 right triangles (2 large, 1 medium, 2 small), 1 square, 1 parallelogram | Classic square + 100+ silhouette frames | `45°` quantized rotation + flip (parallelogram) + vertex-snap polygon containment |
| 13 | `stomachion_archimedes` | **Stomachion (Archimedes' Square)** | 14 polygonal pieces cut from a `12×12` integer-grid square | `12×12` square (**536 distinct assemblies** modulo `D4` symmetry) | Exact rational-coordinate polygon placement solver on `12×12` lattice |
| 14 | `dudeney_haberdasher` | **Dudeney's Haberdasher's Problem (1902)** | 4 polygonal pieces (hinged or loose) | Equilateral triangle ↔ perfect square | Continuous rotation / hinged-chain kinematic solver + snap-to-target |
| 15 | `sam_loyd_5_piece` | **Sam Loyd's 5-Piece Square Dissection (1901)** | 5 irregular polygonal cuts from a unit square | Greek cross, rectangle, and right triangle targets | Multi-target polygon containment & non-overlap SAT (Separating Axis Theorem) validator |
| 16 | `four_ts_puzzle` | **The Four T's Puzzle** | 4 identical capital "T" shapes with `45°` beveled cuts | Solid square frame | `45°` step rotation + edge-alignment snap validator |
| 17 | `greek_cross_to_square` | **Greek Cross to Square (4-Piece)** | 4 identical quadrilateral pieces cut from a symmetrical Greek cross | Solid square via inward rotation | Rotational symmetry (`C4`) & SAT overlap check |

### Track C: iOS Platform Capabilities (3 Tracks)
| # | ID | Track Name | Scope & Deliverables | Technical Implementation |
| :--- | :--- | :--- | :--- | :--- |
| 18 | `ios_exact_cover_solver` | **On-Device Exact-Cover Solver** | Deterministic 2D/3D placement generation, validation, hints, and cancellable search for supported discrete puzzles | Swift DLX/backtracking with canonical orientation sets, bounds, cancellation, and verified fixtures |
| 19 | `ios_accessible_puzzle_interaction` | **Accessible Spatial Interaction** | Responsive boards, piece manipulation, coordinate placement, rotation/flip, undo, and clear status feedback | SwiftUI controls plus SceneKit/RealityKit only for spatial views that need depth; test alternatives to drag gestures |
| 20 | `ios_progressive_campaign` | **Progressive 100-Level Campaign** | Curated levels with local progression; only publish levels with exact geometry and solver certificates | Seeded level manifest and accessibility-operable placement, reset, undo, and hint actions |

## 3. Core Engineering Standards & Guardrails
- **Mathematical Exactness**: Every discrete puzzle validates `sum(piece_cells) == usable_frame_cells`, legal orientations, and applicable parity invariants before search. Dissection validation uses exact rational coordinates where practical and bounded tolerances otherwise. Any printed solution count is a regression fixture only after the solver and an identified source reproduce it.
- **Solver Safety**: Bound search depth, placement counts, and memory; support task cancellation; reject malformed dimensions and integer overflow; never block the main actor during exact-cover search.
- **Content Safety**: Store a fixed board mask, piece set, provenance, and a solver-generated certificate for every shipped level. Research candidates with unresolved geometry remain hidden from the playable catalog.
- **Interactive Controls & Coaching**:
  - Tap-to-rotate (`90°` or `45°`), double-tap/button-to-flip (disabled on one-sided sets), drag-and-snap to grid or polygon vertices, and an AI **Hint** button backed by live DLX/SAT remaining-state search.
- **Physical Fabrication Accuracy**:
  - SVG/PDF exports include a `10mm` calibration scale bar, fold/cut layer separation, and piece labels; STL exports verify manifold watertightness before saving.

## 4. Verification Gates
- **Combinatorial Solver Suite**: Swift unit tests verify exact-cover solutions, invalid-volume rejection, deterministic generation, and known counts only when sourced and independently reproduced.
- **Dissection Suite**: Unit tests verify polygon area coverage, non-overlap, legal transforms, and valid target assemblies for each shipped dissection fixture.
- **iOS App Gate**: Build the app for Simulator and verify campaign routing, persistence, accessible interaction state, and appearance-aware layout; simulator tests do not substitute for VoiceOver review.

## 5. Accessibility, Responsive Layout & Appearance Gate
- Keep controls at least `44pt` on iOS; provide VoiceOver-operable rotate, flip, and coordinate-step placement alternatives for drag-only interactions.
- Give interactive puzzle pieces, cells, edges, and target silhouettes meaningful names, values, and hints; pair MacMahon edge colors with distinct geometric patterns/symbols so color is never the sole cue.
- Support larger text, compact/regular devices, and high-contrast appearances; prevent action rows and instructions from shrinking or clipping.
- Size boards and 3D viewports to available space while preserving aspect ratios; verify representative puzzles in light, dark, and increased-contrast modes.

## Look, Feel & Gameplay Enhancements
- **Appearance**: Reuse the completed shared visual foundation's semantic colors and surface rules; support light, dark, and increased-contrast appearance. Do not copy another app's chrome or force a 3D look onto flat 2D geometry.
- **Assets**: Prefer crisp vector geometry and existing reusable materials. Generate Comfy Cloud assets only if a verified visual need cannot be met with vectors or existing licensed assets; preserve provenance and do not distort board geometry or piece identity.
- **Controls & Campaign**: Meet the inherited 44pt target; use game-specific legal move availability, visible undo/reset/hint states, bounded hints, meaningful accessibility values, and cancellable stage changes. Do not inherit unrelated mistake/loss or StoreKit rules unless this app actually implements them.

## Privacy, Legal Disclaimers & Regulatory Compliance
- **Capability-Driven Notices**: Follow `master_digital_compliance_privacy_disclaimers_standard` and describe the actual iOS app's local persistence, StoreKit use, permissions, network behavior, and optional App Intents accurately. Never claim `Data Not Collected`, zero telemetry, encryption, or certifications without evidence.
- **Puzzle Content & Solver Disclaimer**: Cite provenance for historical rules and imported content. Do not warrant that every historical reconstruction is authoritative; advertise solvability only for levels with a passing solver certificate.
- **Privacy Tests**: Verify that OCR is on-device, user-shared content is not persisted by default, and no unimplemented network, camera, contact, message, mail, or location access is disclosed as enabled.
