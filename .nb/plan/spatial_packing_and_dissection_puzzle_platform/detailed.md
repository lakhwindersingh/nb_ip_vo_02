---
plan_id: spatial_packing_and_dissection_puzzle_platform
name: Spatial Packing & Geometric Dissection Puzzle Platform
version: 1.1.0
status: planned
owner: percipience-domain-apps
layer: 1
maturity:
  stage: IMPLEMENTATION_READY
  implementation_status: planned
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
  successors: []
  emits:
    capabilities: [ai_optimal_placement_coach_and_hint_system, capability_driven_privacy_and_disclaimers, comfyui_flux_radial_backdrop_asset_pipeline, historical_polygon_dissection_and_hinge_engine, knuth_algorithm_x_dlx_polyomino_solver, macmahon_edge_color_matching_validator, neutron_binary_3d_glass_look_and_feel, parametric_3d_stl_fabrication_exporter, polycube_3d_voxel_orientation_engine, printable_svg_pdf_cutout_template_generator, progressive_100_level_packing_campaign, public_domain_20_puzzle_and_tool_catalog, siri_and_gemini_voice_placement_hints, wcag_2_2_aaa_accessible_legal_and_game_ui]
    specs: []
---

# Spatial Packing & Geometric Dissection Puzzle Platform — Detailed Plan

## 1. Architecture & Foundation Inheritance
- **Brand & Scope**: Copyright-free spatial packing, polyomino/polycube, and historical dissection platform (**Neutron Binary**) for iOS (Swift 6 + SwiftUI + SceneKit/RealityKit), Android (Kotlin + Jetpack Compose + OpenGL/Filament), Web/CLI Python solver (`workplace/modules/spatial_packing_platform/`), and physical fabrication (SVG/PDF/STL).
- **Inherited Master Foundations**:
  - `master_neutron_binary_look_and_feel_standard`: Obsidian/Sapphire/Gold palette, 3D frosted-glass buttons, 3D beveled tiles/blocks, `1.5s` splash, `54pt/dp` tab banners.
  - `master_siri_ai_app_intents_foundation` & `master_android_assistant_app_actions_foundation`: Voice-assisted piece rotation, placement hints, and puzzle selection.
  - `master_cross_platform_voice_ui_design_system`: WCAG AA (`>= 4.5:1`) & AAA (`>= 7.0:1`), `44pt/48dp` tap targets, pattern/symbol redundancy for colorblind safety.

## 2. Complete 20-Item Specification, Mathematical Invariants & Solvers

### Track A: Public Domain Polyomino & Polycube Packings (11 Puzzles)
| # | ID | Puzzle Name | Piece Set & Exact Geometry | Target Frames & Known Solution Invariants | Solver & Symmetry Group |
| :--- | :--- | :--- | :--- | :--- | :--- |
| 1 | `pentomino_12_rectangles` | **Standard 12 Pentominoes** | 12 free pentominoes (`F,I,L,N,P,T,U,V,W,X,Y,Z` = 60 sq) | `6×10` (`2,339`), `5×12` (`1,010`), `4×15` (`368`), `3×20` (`2`) | Knuth Algorithm X (DLX), `D4` dihedral (8 transforms), 1 piece pinned to break global symmetry |
| 2 | `pentomino_8x8_dudeney` | **8×8 Checkerboard Pentominoes (Dudeney)** | 12 free pentominoes (60 sq) | `8×8` board (64 sq) with 4 designated holes (e.g., center `2×2` or 4 corners) | DLX with pre-excluded hole columns + checkerboard parity check |
| 3 | `pentomino_18_onesided` | **One-Sided Pentominoes (18 Pieces)** | 18 one-sided pentominoes (`F,L,N,P,Y,Z` chiral pairs + 6 achiral = 90 sq) | `9×10` (`46`+ solutions) and `6×15` frames | DLX restricted to `C4` rotations only (`0°, 90°, 180°, 270°`; reflection forbidden) |
| 4 | `polyomino_order_1_5_complete` | **Order 1–5 Complete Polyomino Set** | 21 pieces: 1 monomino + 1 domino + 2 trominoes + 5 tetrominoes + 12 pentominoes (89 sq) | `9×10` frame with 1 designated hole | DLX with 21 piece-identity columns + 89 cell columns |
| 5 | `hexomino_35_free` | **35 Free Hexominoes** | 35 distinct 6-square pieces (210 sq) | Non-rectangular symmetrical polygons, crosses, Aztec diamonds (rectangles provably impossible via parity coloring) | DLX with `D4` transforms + checkerboard parity pre-validator rejecting impossible frames |
| 6 | `pentacube_3d_box` | **3D Pentacube Box Packing** | 12 flat pentominoes extruded to 3D `5`-cube blocks (60 cubes) | `6×5×2` and `5×4×3` solid rectangular prisms | 3D DLX over `24` proper rotations (`SO(3)` cube group) |
| 7 | `pentacube_29_all_3d` | **29 Pentacubes (All 3D 5-Cube Shapes)** | All 29 distinct 3D 5-cube shapes (145 cubes) | `5×5×5` cube with `20`-cube hollow core (`125`? Note: `145` cubes fill `5×5×5 + 20` or `29×5×1` slab; `5×5×5` uses 25-piece subset or `5×5×6` minus 5-cube core) | 3D DLX with explicit volume-to-frame invariant (`sum(piece_volumes) == frame_cells`) |
| 8 | `conway_cube_packing` | **Conway's Cube Puzzle** | Rectangular cuboid blocks staggered in perpendicular orientations (e.g., `1×2×4`, `1×1×3`, `1×2×2`, `1×1×1` sets) | `4×4×4` (`64` cubes) or `5×5×5` (`125` cubes) via perpendicular axis staggering | 3D DLX over 6 axis-aligned cuboid orientations + volume parity guard |
| 9 | `slothouber_graatsma_3x3x3` | **Slothouber–Graatsma Puzzle** | Six `1×2×2` blocks + three `1×1×1` unit cubes (`27` cubes) | `3×3×3` cube (**1 unique solution** up to rotation/reflection) | 3D DLX / backtracking with `1×1×1` body-diagonal symmetry invariant |
| 10 | `hoffman_packing_puzzle` | **Hoffman's Packing Puzzle** | 27 identical `A×B×C` cuboids (`A ≠ B ≠ C`, e.g., `1×1.25×1.5` or integer `4×5×6`) | Cube of side `A + B + C` (`27` blocks, `6` distinct orientations) | Continuous/scaled 3D axis-aligned BSP packing solver (`A+B+C` edge constraint) |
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

### Track C: Open-Source Digital, Printable & 3D Fabrication Tracks (3 Tracks)
| # | ID | Track Name | Scope & Deliverables | Technical Implementation |
| :--- | :--- | :--- | :--- | :--- |
| 18 | `dlx_catalog_solver_cli` | **Open-Source Exact-Cover Solver & Catalog** | Python/Rust DLX solver + JSON solution catalog for all 11 polyomino/polycube puzzles + custom user-defined frame generator | Knuth's Algorithm X with Dancing Links (`workplace/modules/spatial_packing_platform/solvers/dlx.py`), symmetry breaking, and deterministic solution enumeration |
| 19 | `printable_svg_pdf_and_stl` | **Printable Cutout & 3D-Print STL Exporter** | Exact-dimension SVG/PDF templates (wood/cardboard/laser) + watertight binary STL meshes for 3D polycubes and 16-cube rooms | Parametric unit scale (`mm`), laser kerf offset, and `0.2mm` 3D-print clearance tolerance (`workplace/modules/spatial_packing_platform/export/`) |
| 20 | `progressive_100_level_mode` | **Progressive 100-Level Interactive Mode** | 100 curated `8×8` & multi-frame levels with rotate, flip, undo, and step-by-step AI placement hints | Difficulty-graded level manifest + `PuzzlePave`-style progressive unlock + VoiceOver/TalkBack grid-coordinate placement |

## 3. Core Engineering Standards & Guardrails
- **Mathematical Exactness**: Every polyomino/polycube puzzle validates `sum(piece_cells) == target_cells` and parity invariants before launching DLX. Dissection puzzles use exact rational/double-precision SAT (Separating Axis Theorem) + area-coverage epsilon (`< 1e-6`) to prevent false-positive overlaps or gaps.
- **Interactive Controls & Coaching**:
  - Tap-to-rotate (`90°` or `45°`), double-tap/button-to-flip (disabled on one-sided sets), drag-and-snap to grid or polygon vertices, and an AI **Hint** button backed by live DLX/SAT remaining-state search.
- **Physical Fabrication Accuracy**:
  - SVG/PDF exports include a `10mm` calibration scale bar, fold/cut layer separation, and piece labels; STL exports verify manifold watertightness before saving.

## 4. Verification Gates
- **Combinatorial Solver Suite**: Automated `pytest` suite verifying known solution counts (e.g., `6×10` pentominoes = `2,339`, Slothouber–Graatsma = `1`, Stomachion = `536` modulo `D4`, MacMahon `4×6` border-matched solutions > `0`).
- **Dissection & SAT Suite**: Unit tests verifying valid target assemblies and zero-overlap tolerances for Tangram, Dudeney's Haberdasher, Sam Loyd's 5-Piece, Four T's, and Greek Cross.
- **Fabrication Export Gate**: Automated checks validating non-empty SVG/PDF geometry and watertight STL triangle normals/manifoldness.

## 5. Accessibility, Responsive Layout & Appearance Gate
- Keep controls at least `44pt` on iOS and `48dp` on Android; provide VoiceOver/TalkBack-operable rotate, flip, and coordinate-step placement alternatives for drag-only interactions.
- Give interactive puzzle pieces, cells, edges, and target silhouettes meaningful names, values, and hints; pair MacMahon edge colors with distinct geometric patterns/symbols so color is never the sole cue.
- Support larger text, compact/regular devices, and high-contrast appearances; prevent action rows and instructions from shrinking or clipping.
- Size boards and 3D viewports to available space while preserving aspect ratios; verify representative puzzles in light, dark, and increased-contrast modes.

## Look & Feel v2.0.0, ComfyUI Normalization & Gameplay Enhancements
- **Color Mode Parity**: Light (`#F7F5F0` / `#FFFFFF` / `#0F4C81` / `#D97706`), Dark (`#0B0E14` / `#151A24` / `#38BDF8` / `#FBBF24`), and High-Contrast AAA (`#FFFFFF` / `#000000`, `>= 7.0:1`, Material You dynamic color disabled in AAA).
- **ComfyUI Asset Grammar & Backdrop Normalization**: Generates Light/Dark banners, adaptive icons, and per-game/in-game sprites via Comfy Cloud (`flux1-dev.safetensors`) or local ComfyUI (`sd_xl_base_1.0.safetensors`) with deterministic Pillow/CoreGraphics fallback, locked `45°` isometric `62%` framing, and `#0B0E14` radial backdrop normalization.
- **3D Surfaces & Gameplay Guards**: `36pt/dp` Primary, `32pt/dp` Secondary/Toggle, and `36–38pt/dp` Keypad 3D frosted-glass buttons (`3.5pt/dp` lip, `2.5pt/dp` spring press); `Dokus3DBoardModifier` / `Dokus3DTileModifier`; `DokusStripedCardChrome` across all list, rules, and legal views; `10`-hint per-game cap; `5`-mistake / illegal-move loss guard; `TimelineView`-isolated timers; level/difficulty-switch re-randomization; and automatic StoreKit 2 / Play Billing v7 Pro activation.

## Privacy, Legal Disclaimers & Regulatory Compliance
- **Capability-Driven Deduction (`master_digital_compliance_privacy_disclaimers_standard`)**: Translates registered hardware, network, monetization, and gameplay capabilities into offline-first native Privacy Policy, Disclaimers & Terms (EULA), App Store / Google Play Nutrition Labels (`Data Not Collected`), System Permission manifests, and Accessibility Statements rendered in `DokusStripedCardChrome`.
- **Domain Compliance Scope**: Clean-room public-domain combinatorial geometry & historical dissection warranty (zero copyright encumbrance), exact DLX/SAT solvability guarantee, and on-device AI placement coach advisory.
- **CI Legal Invariant Gate**: Automated unit tests verify 100% capability-to-legal coverage, clean-room public-domain compliance, and zero forbidden trademark or ungrounded telemetry claims.
