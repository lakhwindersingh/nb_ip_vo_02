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

# Spatial Packing & Geometric Dissection Puzzle Platform (iOS) — Concise Plan

## 1. Scope and playability gate
Build the iOS Swift package/app in `workplace/modules/spatial_packing_and_dissection_platform/`. The 17 named puzzle families are a research/catalog taxonomy, not a promise that all 17 have playable content. A configuration is playable only when its exact piece inventory, usable board mask, legal orientations, volume/area, and a deterministic solution certificate agree. Android, web/CLI, printable templates, and STL fabrication are outside the app scope.

## 2. Mathematical invariants
- Model discrete 2D/3D pieces as normalized integer-cell sets with stable IDs. Validate non-empty shape, unique cells, dimensions, and overflow-safe volume/area.
- Model boards as explicit usable-cell masks. Require `sum(piece cells) == usable board cells` before generating placements or searching.
- Generate unique legal square/cube orientations (2D D4 where reflections are permitted; 3D proper cube rotations). One-sided sets exclude reflections.
- Build deterministic placement rows and run bounded, cancellation-aware Algorithm X/exact-cover search. Search limits or cancellation are reported distinctly from unsatisfiability.
- Serialize a solution certificate containing problem/catalog version, piece IDs, orientations, anchors, occupied cells, and a deterministic digest; re-validate every certificate before UI use.
- Keep integer-grid polygon dissections and MacMahon edge matching behind their own validators. Continuous hinged motion is not a packing solver and is deferred until its geometry and collision contract are specified.

## 3. Geometry quarantine
The 29 five-cube polycubes total `145` unit cubes; a `5×5×5` frame has only `125` cells and is impossible. A `6×5×5` frame with an exact five-cell void has matching volume, but it remains non-playable until the exact void and a solver-generated certificate are checked. Do not silently add two monominoes or claim the 29-piece set packs. The Hoffman candidate also remains non-playable until a historically grounded exact-volume frame is supplied and certified.

## 4. iOS foundation and validation
- Create `SpatialPackingKit` models, exact-cover placements/solver, cancellation and search budgets, and solver-verified test fixtures before UI/catalog gameplay.
- Use solver-backed hints only; no remote AI or player-profile telemetry is part of the spatial app.
- Match LexiconForge’s restrained editorial presentation: native navigation titles, non-striped cards, flat filled/outlined controls, and matte appearance-aware boards. Keep Spatial Form’s own category artwork and Marble/Sandalwood/Jade choices, with Board Theme under Rules & Coach → Board Appearance; do not use Dokus’ extruded board/button chrome.
- Reuse the completed semantic appearance contract; use at least `48pt` interactive targets, VoiceOver values, large-text layouts, reduced-motion behavior, and coordinate-based placement alternatives to dragging.
- Keep imported diagram/text/artwork provenance in catalog metadata. Prefer vector geometry and current assets; no Comfy Cloud job is implied without a demonstrated gap and scoped authorization.
- Validate exact-cover fixtures, malformed geometry, orientation uniqueness, invalid-volume rejection, deterministic certificates, cancellation, and bounds. Only solver-certified starts may later enter a campaign.
