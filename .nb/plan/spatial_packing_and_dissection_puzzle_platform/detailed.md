---
plan_id: spatial_packing_and_dissection_puzzle_platform
name: Spatial Packing & Geometric Dissection Puzzle Platform (iOS)
version: 1.4.0
status: active
owner: percipience-domain-apps
layer: 1
maturity:
  stage: IMPLEMENTATION
  implementation_status: implemented
  test_coverage: null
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
    capabilities: [17_named_candidate_families_with_explicit_solver_playability_gate, bounded_solver_backed_hints_without_remote_ai, capability_driven_privacy_and_disclaimers, deterministic_bounded_exact_cover_solver_2d_and_3d, integer_polygon_dissection_model_and_nonoverlap_validator, ios_accessible_adaptive_spatial_gameplay, ios_app_intents_puzzle_selection, ios_appearance_aware_game_surfaces, macmahon_edge_color_matching_validator, polycube_3d_voxel_orientation_engine, progressive_solver_certified_campaign_levels, responsive_48pt_voiceover_game_interaction]
    specs: []
---

# Spatial Packing & Geometric Dissection Puzzle Platform (iOS — iPhone & iPad) — Detailed Plan

## 1. Scope and Universal iOS Package Structure
Implement a universal **iPhone + iPad** Swift 6 package and app at `workplace/modules/spatial_packing_and_dissection_platform/`, with:
- **`SpatialPackingKit`**: Pure Swift 6 geometry, transforms, placement generation, validation, deterministic Algorithm X exact-cover search, MacMahon/polygon validators, and `SolutionCertificate` serialization.
- **`SpatialPackingUI`**: Adaptive SwiftUI + SceneKit/Canvas playable views (`SpatialPackingHomeView`, `SpatialPackingGameView`, `SpatialPackingRulesAndCoachView`, `SpatialPackingPrivacyAndDisclaimersView`), `PackingGameSession`, `SpatialTrainingCatalog`, `SpatialPracticeProgressStore`, and `SpatialPackingLegalRegistry`.
- **`SpatialPackingApp` (`SpatialPackingApp.xcodeproj`)**: Universal iOS target (iPhone + iPad, Portrait/Landscape, iPad Split View & Stage Manager) with `SpatialPackingIntents` (Siri & App Intents).
- **`SpatialPackingTests`**: Unit, solver-certificate, MacMahon/polygon, and adaptive UI verification suites.
- *Exclusions*: Android, web/CLI, PDF/SVG fabrication, and STL export are excluded from this iOS deliverable.

The 17 named families are catalog taxonomy and research candidates, not an automatic promise of 17 shipped boards. Every playable board must pass exact-volume, legal-orientation, and `SolutionCertificate` verification before appearing in the playable catalog. Imported diagrams, solution counts, wording, and artwork require provenance review; historical rules alone do not grant rights to third-party material.

## 2. Adaptive iPhone & iPad Playable UX
### 2.1 iPhone Layout (Compact Width — Portrait & Landscape)
- **Top Chrome**: `1.5s` startup splash → native navigation titles and the app tab bar (`Spatial Form`, `Play`, `Rules & Coach`, `Privacy & Terms`). Keep the hero artwork on the splash rather than repeating a large banner on every tab. Place Marble/Sandalwood/Jade selection in Rules & Coach → Board Appearance, not in the Play controls.
- **Single-Column Playfield**: Aspect-locked board viewport (`<= 58%` of screen height in portrait) with live ghost-piece preview, recessed hole/obstacle wells, and a `TimelineView`-isolated solve timer + `Hints: X / 10` + `Mistakes: X / 5` status pills.
- **Piece Tray Carousel**: Horizontal scrollable tray of `>= 48pt` piece cards showing piece ID, cell count, and remaining/placed badge.
- **Action Bar**: flat, filled primary and outlined/tinted secondary controls in LexiconForge’s editorial style. All controls retain at least `48pt` hit targets, wrap or scroll without clipping at larger text sizes, and preserve the existing Rotate, Flip, Undo, Hint, and Reset availability rules.

### 2.2 iPad Layout (Regular Width — Portrait, Landscape, Split View & Stage Manager)
- **Two-Pane Adaptive Workspace (`NavigationSplitView` / adaptive `HStack`)**:
  - **Primary Canvas (Left/Center)**: Expanded aspect-locked 2D/3D playfield with coordinate rulers (`Row 1..N`, `Col 1..M`), magnetic snap guides, and multi-touch/trackpad/Apple Pencil support.
  - **Inspector & Piece Palette (Right Rail, `320–380pt`)**: Multi-column piece grid (all remaining pieces visible without excessive scrolling), explicit `Rotate 90°` / `X-Y-Z Axis` buttons, `Flip` toggle, 3D **Layer-Slice Scrubber** (`Z = 0..depth-1`), coordinate-step placement picker, and live AI Coach explanation card.
- **Hardware Keyboard & Pointer Shortcuts (iPadOS)**: `R` (Rotate), `F` (Flip), `Z` / `⌘Z` (Undo), `H` (Hint), Arrow keys (step target cell), `Return`/`Space` (place/remove piece).

### 2.3 Universal Input & Ergonomics
- **Three Equivalent Ways to Play**:
  1. **Tap-to-Select + Tap-to-Place** (primary, zero-fatigue on both iPhone and iPad).
  2. **Drag-and-Snap** with live valid/invalid ghost highlight and optional haptic tick (`CoreHaptics` / `UIImpactFeedbackGenerator`, toggleable in settings).
  3. **Coordinate-Step & VoiceOver Placement** (`Row / Col / Layer` steppers) so every puzzle is 100% playable without dragging.

## 3. Playable Game Mechanics by Family
### 3.1 2D Polyomino & Checkerboard Packing (`LatticeDimension.twoD`)
- **Playable Candidates** (unlocked as each `SolutionCertificate` is verified):
  - `pentomino_12_rectangles` (`6×10`, `5×12`, `4×15`, `3×20`), `pentomino_8x8_dudeney` (`8×8` with 4 designated holes), `pentomino_18_onesided` (`9×10` / `6×15`, `C4` rotations only, `Flip` disabled), `polyomino_order_1_5_complete` (21 pieces in `9×10` with 1 hole), and `hexomino_35_free` (symmetrical non-rectangular frames passing parity checks).
- **Board Rendering**: a matte, theme-aware surface with restrained border and shadow, inspired by LexiconForge’s `LexiconBoardBackdrop`; preserve Spatial Form’s Marble, Sandalwood, and Jade choices, its 9-way piece palette, piece-ID glyphs, and clearly marked `BoardMask` holes. Do not apply Dokus’ extruded board or beveled-tile chrome.

### 3.2 3D Polycube & Cuboid Packing (`LatticeDimension.threeD`)
- **Playable Candidates**: `pentacube_3d_box` (`6×5×2`, `5×4×3`), `slothouber_graatsma_3x3x3` (six `1×2×2` + three `1×1×1`), and `conway_cube_packing` (exact-volume verified cuboid sets).
- **Dual 3D + Layer-Slice Playability**:
  - **Interactive 3D Orbit Viewport (`SceneKit`)**: Drag to orbit, pinch to zoom, tap voxel to inspect; translucent wireframe bounds for unoccupied cells.
  - **2D Layer-Slice Scrubber (`Z = 0..D-1`)**: Synchronized 2D cross-section grid for effortless interior voxel placement on iPhone and iPad, paired with `Rotate X`, `Rotate Y`, `Rotate Z` (`24` proper cube rotations; reflection excluded).

### 3.3 MacMahon 24 Color-Matched Tiles (`MacMahonValidator`)
- **Interactive `4×6` Tray**: Each tile displays 4 triangular edge quadrants.
- **Non-Color Redundancy (Mandatory)**: Every `MacMahonEdgeColor` is paired with a distinct geometric emblem/pattern (e.g., circle, stripe, chevron, diamond) so edge matching and single-color outer-border rules are 100% legible in High-Contrast AAA and colorblind modes.
- **Live Feedback**: Touching edges highlight green/gold on match or pulse warning on mismatch; outer border progress pill tracks border uniformity.

### 3.4 Historical Polygon Dissections (`PolygonDissectionValidator`)
- **Playable Candidates**: `tangram_7_piece`, `stomachion_archimedes`, `dudeney_haberdasher`, `sam_loyd_5_piece`, `four_ts_puzzle`, and `greek_cross_to_square` (scoped to verified `IntegerPolygon` definitions).
- **Interactive Canvas**: `45°` / `90°` quantized rotation dial, vertex-snap grid highlights, real-time `PolygonDissectionValidator` non-overlap & exact doubled-area check, and silhouette target outline. Rational coordinates, concave pieces, and continuous hinges remain deferred until their geometry validators are promoted.

## 4. Model Invariants & Exact-Cover Search
- `LatticeDimension` is 2D or 3D. `GridCoordinate` contains bounded integer coordinates; a piece is a stable-ID set of unique cells normalized to an origin.
- `BoardMask` is an explicit set of usable cells. Holes are part of the puzzle definition and `SolutionCertificate`.
- `PackingProblem` validates unique piece IDs, positive versions, legal transforms (`D4` for free 2D, `C4` rotation-only for one-sided 2D, `24` proper rotations for 3D), and overflow-safe `totalPieceCellCount == boardMask.cellCount` before placement generation.
- Placements bind one piece ID, orientation, translation, and sorted occupied cells. Validation rejects out-of-mask cells, overlap, duplicate piece use, and incomplete coverage.
- **Deterministic Algorithm X (`ExactCoverSolver`)**: Runs off the main actor with a node/placement budget and cooperative cancellation; returns `solution`, `unsatisfiable`, `budgetExceeded`, or `cancelled` distinctly.
- **`SolutionCertificate`**: Stores puzzle ID/version, canonical problem digest, and verified placements. Cached certificates and campaign levels are always re-verified before trust.
- **Solver-Backed Hints (`10`-hint cap)**: Computes the next valid placement from the player's *current* board state (or suggests removing a conflicting piece if the partial state has no completion) without remote AI calls.

## 5. Puzzle Inventory & Quarantine Rules
- **29 Pentacubes (`pentacube_29_all_3d`)**: 29 five-cube shapes total `145` cells (`5×5×5` has `125` and is impossible). A `6×5×5` frame with 5 blocked cells stays quarantined until the exact mask is documented and a reproducible 145-cell `SolutionCertificate` is verified.
- **Hoffman Candidate (`hoffman_packing_puzzle`)**: Side-`A+B+C` cube does not match the volume of 27 unequal `A×B×C` cuboids; stays hidden until a historically grounded exact-volume frame and verified certificate exist.

## 6. Campaign, Look & Feel, Voice & Privacy Integration
- **100-Level Progressive Campaign (`SpatialTrainingCatalog` + `SpatialPracticeProgressStore`)**: Stages unlock progressively (`Beginner`, `Intermediate`, `Expert`); every stage requires a versioned, verified `SolutionCertificate`.
- **Look & Feel (`master_neutron_binary_look_and_feel_standard`)**: match LexiconForge’s Light (`#F9F7F2`) and Dark (`#0E1117`) semantic surfaces, sapphire (`#144882` / `#38BDF8`) and gold (`#B86405` / `#F4B01E`) accents, and increased-contrast support. Use native navigation titles, consistent unstriped editorial cards, flat filled/outlined controls, subtle borders, and matte board surfaces across Discover, Play, Rules & Coach, Privacy, and gameplay. Keep Marble/Sandalwood/Jade controls under Rules & Coach → Board Appearance. Measure contrast for each state before making any blanket AAA claim; retain vector board/piece geometry and current assets (no Comfy Cloud dependency implied).
- **Siri & App Intents (`SpatialPackingIntents`)**: Open puzzle families, resume campaign stage, or request spoken coordinate placement hints.
- **Privacy & Disclaimers (`SpatialPackingPrivacyAndDisclaimersView` + `SpatialPackingLegalRegistry`)**: Capability-accurate offline-first legal cards disclosing local-only progress storage, StoreKit 2 entitlements (if enabled), App Intents, clean-room public-domain geometry warranty, exact solver solvability guarantee, and zero telemetry.

## 7. Verification Gates (iPhone, iPad & Solver)
- **Solver & Certificate Tests (`SpatialPackingTests`)**: Exact-volume acceptance/rejection (`145` vs `125`), `D4` and `24`-rotation uniqueness, one-sided reflection exclusion, reproducible 2D/3D certificates, certificate replay/tamper rejection, budget exhaustion/cancellation vs unsatisfiable, MacMahon adjacency/border checks, and `IntegerPolygon` area/non-overlap checks.
- **iPhone & iPad Layout & Accessibility Gate**: Verify `SpatialPackingHomeView` and `SpatialPackingGameView` across iPhone compact (portrait/landscape) and iPad regular (portrait/landscape/Split View) with `>= 48pt` controls, VoiceOver labels/values, Dynamic Type, reduced-motion fallbacks, Light/Dark/increased contrast, and non-color MacMahon/piece encodings. Compare catalog rows, information cards, gameplay HUD, buttons, and board surfaces with LexiconForge screenshots at the same device size and appearance; ensure no clipping or gameplay regressions.
- **60fps Interaction Gate**: Dragging, rotating, and 3D layer-slice scrubbing maintain `< 16ms` frame times with solver work off the main actor and `TimelineView`-isolated timers.
