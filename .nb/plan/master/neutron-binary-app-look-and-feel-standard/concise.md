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

# Neutron Binary Accessible Cross-Platform Visual & Asset Standard (Concise)

## Purpose
Define reusable, accessible visual roles and asset-handling rules for supported SwiftUI and Jetpack Compose consumers. Preserve app-specific palettes, game identity, board geometry, and artwork instead of imposing a single visual style on every game.

## Core standards
1. **Semantic tokens**: Reuse the canonical cross-platform design-token contract for light/dark surfaces, text, status colors, typography roles, spacing, motion, and increased-contrast alternatives. Token-pair contrast targets are not a whole-app WCAG certification.
2. **Usable controls**: Shared interactive components provide at least `48pt`/`48dp` targets, native Dynamic Type/font scaling, accessible state descriptions, and reduced-motion behavior.
3. **Responsive layouts**: Use content-first width constraints, `ViewThatFits`/Compose adaptive arrangements, and preserve board or image aspect ratios. Do not prescribe global splash durations, fixed compact button heights, or grid geometry that conflicts with game rules.
4. **Appearance-aware assets**: Keep game-specific artwork and existing light/dark variants. Scale images with aspect-preserving fit; never stretch artwork to fill a mismatched frame.
5. **Asset provenance**: Record a source or generation manifest for new generated assets. Submit Comfy Cloud jobs only after an existing-asset gap is demonstrated and paid scope is authorized.
6. **Validation scope**: Build supported targets and test token contrast, semantic states, and target-size contracts. Document simulator, screenshot, VoiceOver/TalkBack, and unsupported-platform checks that were not performed.
