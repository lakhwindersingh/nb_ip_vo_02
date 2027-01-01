---
plan_id: master_neutron_binary_look_and_feel_standard
name: Neutron Binary Cross-Platform Look & Feel Standard (iOS + Android + ComfyUI)
version: 2.0.0
status: active
owner: percipience-design-systems
layer: master
maturity:
  stage: IMPLEMENTATION_READY
  implementation_status: production_proven
  test_coverage: 100
  production_ready: true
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
    capabilities: [1_5s_startup_splash_screen_with_hero_banner_subtle_attribution, banner_integrated_root_tab_headers, comfyui_automated_asset_pipeline, human_readable_filter_capsule_dropdowns, light_dark_high_contrast_aaa_color_mode_parity, normalized_compact_button_single_row_keypad_styles, obsidian_prussian_sapphire_solar_gold_palette_tokens, sectioned_spatial_grids_32pt_32dp_edge_hit_targets, uniform_1_based_rule_check_messaging_win]
    specs: [.nb/context/contracts/cross_platform_design_tokens_contract.yaml, workplace/config/puzzle_design_tokens.yaml]
---

# Neutron Binary Cross-Platform Look & Feel Standard (Concise)

## 1. Purpose
Standardize the visual identity, Light/Dark/AAA color modes, ComfyUI-powered asset pipeline, compact button/keypad sizing, banner-integrated navigation, spatial grid ergonomics, and legal/status messaging across **both iOS (SwiftUI) and Android (Jetpack Compose Material 3)**.

## 2. Core Standards
1. **Cross-Platform Color Modes (`light_dark_aaa_color_mode_parity`)**:
   - **Light**: Alabaster Vellum (`#F7F5F0`) + Pure Ivory (`#FFFFFF`) + Prussian Sapphire (`#0F4C81`) + Solar Gold (`#D97706`).
   - **Dark**: Deep Obsidian (`#0B0E14`) + Graphite Slate (`#151A24`) + Sky Sapphire (`#38BDF8`) + Bright Gold (`#FBBF24`).
   - **High-Contrast AAA**: `#FFFFFF`/`#000000` (`>= 7.0:1`), disabling Android Material You dynamic color so brand tokens stay uniform.
2. **ComfyUI Asset Pipeline (`comfyui_cross_platform_asset_pipeline`)**:
   - Generates Light/Dark banners, adaptive app icons, unique per-game artwork (`Game_<id>`), and in-game tactile sprites (`InGame_*`) via Comfy Cloud (`cloud.comfy.org`, `flux1-dev.safetensors`) or local ComfyUI (`127.0.0.1:8188`), with deterministic Pillow/CoreGraphics fallback.
   - **Uniform Asset Grammar & Backdrop Normalization**: Every prompt locks a single `45°` isometric studio camera, `62%` object framing, shared Prussian Sapphire (`#0F4C81`) / Solar Gold (`#D97706`) / frosted glass materials, and passes through deterministic `#0B0E14` radial backdrop normalization so all assets belong to one cohesive visual world.
3. **Splash, Banners & Subtle Branding**: `1.5s` splash screen + `54pt/54dp` `TabBanner` replacing redundant root navigation bars, with muted `"by Neutron Binary"` attribution.
4. **Normalized 3D Frosted-Glass Buttons & Dropdowns**: `36pt/dp` Primary, `32pt/dp` Secondary/Toggle (`isActive`), `36–38pt/dp` single-row Keypad with frosted `.ultraThinMaterial` glass, diagonal tint wash, top specular sheen, dual outlines (`1.5pt` inner highlight + `1pt` outer stroke), `3.5pt/dp` extruded 3D bottom lip, and `2.5pt/dp` spring press depression; plus `displayName` filter capsules.
5. **3D Boards, Tiles, Striped Lists & Legal Cards**:
   - **3D Boards & Tiles**: Extruded `4pt/dp` board tablet frames (`Dokus3DBoardModifier`) and lightweight `1–2pt/dp` beveled tiles (`Dokus3DTileModifier`) with crisp outlines (no per-cell offscreen `.shadow` passes), plus 3D glossy marble tokens (`RadialGradient` specular highlight + spherical rim) on a 9-way high-contrast palette.
   - **Striped 3D Cards (`DokusStripedCardChrome`)**: Alternating Prussian Sapphire (`#0F4C81`) and Solar Gold (`#D97706`) card washes with `4.5pt/dp` left accent stripes, `.rounded` bold embossed titles, `1.5pt/dp` bottom lip, and plain hidden-divider lists applied uniformly across **Discover**, **Play**, **Rules & Coach**, **Privacy Policy**, and **Disclaimers & Terms**.
6. **Spatial Grids, Hints, StoreKit 2 & Performance**: `3,3,3 × 3,3,3` / `2,2 × 2,2` sectioning, `32pt/dp` edge hit targets, `"[Name] — [Rule]: [1-based Detail]"` messaging, `10`-hint per-game cap, automatic StoreKit 2 `Transaction.updates` / `Transaction.currentEntitlements` Pro activation, `TimelineView`-isolated solve timers, and level-switch board re-randomization.
