---
plan_id: spatial_packing_and_dissection_puzzle_platform
name: Spatial Packing & Geometric Dissection Puzzle Platform (iOS)
version: 1.3.0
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

# Spatial Packing & Geometric Dissection Puzzle Platform (iOS) — Detailed Plan

## 1. Scope and package structure
Implement an iOS-only Swift 6 package/app at `workplace/modules/spatial_packing_and_dissection_platform/`, with `SpatialPackingKit`, `SpatialPackingUI`, an iOS app target, and `SpatialPackingTests`. Use integer-cell geometry and a system 3D renderer only if a shipped puzzle needs depth. Android, web/CLI, PDF/SVG fabrication, and STL export are excluded.

The named families are catalog taxonomy and research candidates, not a promise of 17 playable boards. The initial playable subset contains only problem definitions that pass exact-volume, legal-orientation, and solution-certificate validation. Imported diagrams, solution counts, wording, and artwork require provenance review; historical rules alone do not grant rights to third-party material.

## 2. Model invariants
- `LatticeDimension` is 2D or 3D. `GridCoordinate` contains bounded integer coordinates; a piece is a stable-ID set of unique cells normalized to an origin.
- `BoardMask` is an explicit set of usable cells. A board can contain holes, but the mask is part of the puzzle definition and certificate.
- `PackingProblem` validates unique piece IDs, positive versions, legal transforms, and overflow-safe `totalPieceCellCount == boardMask.cellCount` before placement generation.
- 2D orientation generation returns unique D4 transforms for free pieces and rotation-only transforms for one-sided pieces. 3D orientation generation returns the 24 proper cube rotations; reflection is not implicitly allowed.
- Placements bind exactly one piece ID, orientation, translation, and sorted occupied cells. Validation rejects cells outside the mask, overlap, duplicate piece use, and incomplete coverage.
- The current polygon validator supports bounded integer-grid convex polygons, exact doubled-area totals, boundary checks, and non-overlap validation. Rational coordinates, concave pieces, continuous hinges, and unrestricted real-coordinate motion are deferred.
- MacMahon tiles carry four named edge colors; each adjacency and optional border rule is checked independently. Do not expose a MacMahon board UI until edge colors also have a non-color symbol/pattern encoding.

## 3. Exact-cover search and certificates
Use deterministic Algorithm X over generated placement rows. Select the most constrained uncovered cell/piece column, iterate candidate rows in a stable order, and unwind state on every branch. The solver accepts a node/placement budget and cooperative cancellation; it returns `solution`, `unsatisfiable`, `budgetExceeded`, or `cancelled` distinctly.

`SolutionCertificate` stores puzzle ID/version, a canonical problem digest, and placements (piece, orientation, translation, occupied cells). A verifier replays the certificate against the current definition, rechecks bounds/overlap/coverage/volume, and recomputes the digest. The UI and campaign must not trust a cached certificate that fails verification.

## 4. Puzzle inventory and quarantine
The 17 names in Track A/B are candidate families. Solver fixtures should start with small, known exact-cover cases (such as two dominoes covering a 2×2 board and eight monominoes covering a 2×2×2 cube), then add sourced larger fixtures.

**29 pentacubes:** the 29 five-cube shapes contain `145` cells; `5×5×5` has only `125` and is impossible. A `6×5×5` frame with five blocked cells has exact usable volume, but it stays non-playable until the specific mask is documented and a reproducible 145-cell certificate is found. Do not add two monominoes silently, call volume equality a solution, or claim a one-cell-thick slab.

**Hoffman candidate:** the commonly stated side-`A+B+C` cube does not match the volume of 27 unequal `A×B×C` cuboids. Keep the candidate hidden until a historically grounded exact-volume frame and verified certificate exist. Do not report literature solution counts unless a cited source and the solver agree.

## 5. iOS package and campaign boundary
- `SpatialPackingKit` owns geometry, transforms, placement generation, validation, exact-cover search, and certificate serialization. Solver work runs off the main actor and observes cancellation/bounds.
- `SpatialPackingUI` and the app provide selection, rotate/flip where legal, tap-to-place, coordinate-based placement, undo/reset, and solver-backed hints. Dragging is optional.
- Use at least `48pt` controls, VoiceOver labels/values, Dynamic Type, reduced-motion behavior, aspect-locked board sizing, and non-color encodings.
- Campaign content may later reach 100 stages only when every start/solution has a versioned verified certificate. Steps 38–41 distinguish solver foundation, UI/campaign, integration, and final validation.
- Reuse shared semantic appearance tokens. Prefer vector board/piece geometry and current assets; no Comfy Cloud request is implied.
- Privacy notices follow the capability-accurate predecessor and disclose only actual storage, purchases, App Intents, and network behavior.

## 6. Step 38 tests
- Exact-volume acceptance and rejection, including `145` versus `125` for the pentacube candidate.
- D4 and 24-rotation uniqueness; one-sided reflection exclusion; coordinate normalization and invalid-transform rejection.
- Known 2D/3D exact-cover fixtures with reproducible certificates, certificate replay, malformed placements, overlap, holes, incomplete coverage, and unsatisfiable fixtures.
- Search budget exhaustion and cancellation are distinguishable from an unsatisfiable result; repeated runs return the same deterministic certificate and hint.
- MacMahon edge adjacency, polygon area/non-overlap, and safe invalid dimensions are independently tested before those families become playable.
