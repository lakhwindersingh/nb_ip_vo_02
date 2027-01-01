---
plan_id: master_neutron_binary_look_and_feel_standard
name: Neutron Binary Accessible Cross-Platform Visual & Asset Standard
version: 2.1.0
status: active
owner: percipience-design-systems
layer: master
maturity:
  stage: IMPLEMENTATION_READY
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
    handover_parity: 0.99
    doc_parity: 0.99
    supply_chain_parity: 1.0
autonomous_execution:
  orchestrator_agent: agent_sequential_plan_orchestrator
  execution_engine: dynamic_dag
  worktree_isolation: true
  max_healing_loops: 3
  handoff_protocol: hmac_sha256_attested
  anti_drift_gate: true
plan_dag:
  layer: 0
  predecessors: []
  successors: [arbigent_physical_device_testing_platform, boardless_p2p_tabletop_platform, crossword_and_word_hunt_platform, indian_circular_card_games_platform, indian_heritage_board_and_war_games_platform, logic_puzzle_deduction_platform, progressive_maze_games_platform, spatial_packing_and_dissection_puzzle_platform, tactile_knot_and_mechanical_puzzle_platform, ultra_rare_indian_games_platform]
  emits:
    capabilities: [aspect_preserving_image_and_sprite_scaling_with_explicit_light_dark_variant_handling, asset_provenance_records_for_generated_art_with_no_paid_or_local_generation_without_an_identified_asset_gap_and_scoped_approval, dark_and_increased_contrast_token_pairs_with_automated_ratio_validation_and_no_whole_app_certification_claim, document_current_platform_and_screenshot_inspection_limits_instead_of_claiming_pixel_parity, preserve_app_specific_themes_and_board_game_identities_while_reusing_semantic_roles, responsive_status_review_step_board_and_game_controls_using_native_dynamic_type_font_scale_and_reduced_motion_behavior, shared_semantic_surfaces_typography_roles_contrast_palettes_spacing_and_48pt_48dp_targets_generated_deterministically_for_swiftui_and_compose]
    specs: [.nb/context/contracts/cross_platform_design_tokens_contract.yaml, workplace/config/puzzle_design_tokens.yaml]
---

# Neutron Binary Accessible Cross-Platform Visual & Asset Standard (Detailed)

## 1. Semantic appearance foundation
The canonical cross-platform design-token contract at `.nb/context/contracts/cross_platform_design_tokens_contract.yaml` supplies semantic light/dark and increased-contrast roles, system typography, spacing, motion, and a 48pt/48dp minimum interactive target. The generated SwiftUI and Compose token files are deterministic; a consuming app may use its established palette while mapping those semantic roles. Contrast calculations apply to generated token pairs only and do not certify every screen.

## 2. Asset and provenance requirements
- Preserve existing app and game artwork when it meets the product's visual and accessibility needs; keep game identities distinct.
- Display images and pieces with aspect-preserving fit or geometry-derived rendering. Never stretch a raster asset to fill an incompatible board cell.
- For a newly generated asset, record the asset identifier, source/provider, model or workflow, prompt, seed when applicable, creation date, source/output hashes, and the light/dark or recoloring method.
- Reuse existing provenance manifests and source masters. Do not start a local or paid Comfy Cloud job unless a specific asset gap is documented and the generation scope is authorized.
- Theme-aware colors must retain legibility in light, dark, and increased-contrast states; piece identity and game-specific visual language remain intact.

## 3. Responsive component and interaction rules
- Prefer platform-native typography (`Dynamic Type` and Compose system font scale) and content-driven layouts; do not hard-code a universal 32pt/32dp target.
- Shared interactive controls use the generated 48pt/48dp minimum target. Non-interactive decorative layers do not intercept hit testing or cover controls.
- Use `ViewThatFits`, flexible stacks, or equivalent Compose constraints where controls may wrap at larger text scales. Keep aspect-locked boards square and preserve logical coordinates.
- Honor system reduced motion in SwiftUI. Compose components that do not animate state changes need no animation workaround.
- Do not impose a universal startup-splash duration, tab-banner height, keypad row, 3D glass treatment, or fixed score/status layout across unlike apps.

## 4. Existing asset evidence and platform boundaries
The repository has app-level banner provenance in `workplace/docs/app_hero_banner_generation_manifest.json` and module-specific manifests/source masters for generated assets. These record only the assets and variants listed in each manifest; they do not prove that every historic catalog asset has complete provenance. Android's system high-contrast setting has no public getter in the current SDK, so the shared Compose foundation exposes increased contrast as an app preference. Car/lock-screen integration, screenshot pixel parity, and blanket WCAG certification are outside this standard.

## 5. Verification
- Run `python3 workplace/scripts/generate_cross_platform_design_tokens.py --check` and the token contrast/determinism tests.
- Run Swift package tests, Android library unit/instrumentation tests, and supported app-target builds.
- Verify accessibility-facing state labels and 48pt/48dp component contracts in tests. Record manual device screenshots, VoiceOver/TalkBack sessions, and platform-specific checks separately; do not claim them when they were not run.
- For assets added or modified by this work, check appearance variants, provenance entries, and aspect-preserving scaling. No assets were added or modified; historic assets absent from manifests remain provenance-unknown and are not counted as complete.
