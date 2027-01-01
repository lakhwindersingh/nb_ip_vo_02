---
plan_id: indian_heritage_board_and_war_games_platform
name: Indian Heritage Board & War Games Platform (Varga)
version: 1.1.0
status: planned
owner: percipience-domain-apps
maturity:
  stage: SPECIFICATION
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
  successors: [arbigent_physical_device_testing_platform, ultra_rare_indian_games_platform]
  emits:
    capabilities: [asymmetric_tiger_goat_crow_hunt_engine, capability_driven_privacy_and_disclaimers, chaturanga_and_ashtapada_strategy_engine, comfy_cloud_indian_heritage_3d_assets, comfyui_flux_radial_backdrop_asset_pipeline, cowrie_race_mancala_and_karma_engine, historical_evidence_and_rule_reconstruction_ledger, indian_board_and_war_games_catalog, indian_war_games_leap_capture_engine, minimax_alpha_beta_ai_opponent_and_10_hint_coach, neutron_binary_3d_glass_look_and_feel, wcag_2_2_aaa_accessible_legal_and_game_ui]
    specs: []
---

# Indian Heritage Board & War Games Platform (Varga) — Concise Plan

## 1. Scope & Historical Mission
**Varga** (by **Neutron Binary**) revives **18 classic Indian board and war games** sourced from `Category:Indian_board_games` and `Category:Indian_war_games`. Because many folk and ancient Indian games survive only through fragmentary ethnographic notes (e.g., H.J.R. Murray, R.C. Bell, regional oral traditions), each game includes a **3-part Rule Reconstruction**:
1. **Historical Evidence** (board geometry, starting piece counts, cowrie/dice mechanics).
2. **Ambiguity Review** (multi-jump chaining, mandatory capture, circular-arc vs radial moves, safe castle squares).
3. **Common-Sense Deduced Rules** (clean, deadlock-free deterministic state machines with optional historical variant toggles).

## 2. 18-Game Roster (4 Categories)
1. **Indian War Games — Leap-Capture & Concentric Circles (6)**: Dash-guti, Egara-guti, Gol-skuish, Lau kata kati, Pretwa, Terhüchü.
2. **Asymmetric Hunt Games (3)**: Aadu Puli Aattam (Sher-bakar), Bagh-Bandhi, Kaooa.
3. **Chaturanga & Alignment Strategy (3)**: Chaturanga, Ashtapada, Tant Fant.
4. **Cross-Circle Race, Mancala & Karma (6)**: Pachisi, Chaupar, Dayakattai, Pallanguzhi, Gyan Chauper (Moksha Patamu), Carrom Strike.

## 3. Core Platform & Visual Standards
- Inherits `master_neutron_binary_look_and_feel_standard` (Obsidian/Sapphire/Gold palette, 3D frosted-glass buttons, 3D beveled boards/tiles, striped 3D cards, `1.5s` splash, `54pt` tab banners, Privacy/Disclaimers).
- Uses **Comfy Cloud** (`flux1-dev.safetensors`) under the **"One Studio World"** grammar (`#0B0E14` normalized) for bespoke Indian brass/sandalwood/sapphire/ivory game assets.
- Enforces **10-hint-per-game** AI coaching (Alpha-Beta / MCTS), **5-mistake illegal-move** guards, `TimelineView`-isolated timers, Win:Loss history, and automatic **StoreKit 2 / Play Billing v7** Pro activation.

## Look & Feel v2.0.0 & Newer Game Enhancements
- **Cross-Platform Design & ComfyUI v2.0**: Inherits `master_neutron_binary_look_and_feel_standard` (`v2.0.0`) — Light (`#F7F5F0`), Dark (`#0B0E14`), and High-Contrast AAA (`>= 7.0:1`, Material You disabled in AAA); ComfyUI `flux1-dev.safetensors` / `sd_xl_base_1.0.safetensors` (with deterministic Pillow/CoreGraphics fallback) using Uniform Asset Grammar (`45°` isometric, `62%` framing) and `#0B0E14` radial backdrop normalization.
- **3D Frosted Glass & Gameplay UX**: `1.5s` splash, `54pt/dp` `TabBanner`, `36pt/dp` & `32pt/dp` 3D frosted-glass buttons (`3.5pt/dp` extruded lip, `2.5pt/dp` spring press), `DokusStripedCardChrome` across Discover, Play, Rules & Coach, Privacy Policy, and Disclaimers & Terms, `10`-hint cap, `5`-mistake/rule-check guard, `TimelineView`-isolated timers, difficulty-switch board re-randomization, and automatic StoreKit 2 / Play Billing v7 Pro activation.

## Privacy, Disclaimers & Regulatory Compliance
- Inherits `master_digital_compliance_privacy_disclaimers_standard` (`v1.0.0`): capability-driven legal deduction, on-device sandbox & zero telemetry (`Data Not Collected`), offline-first `DokusStripedCardChrome` legal cards, StoreKit 2 / Play Billing v7 Family Sharing terms, and automated CI legal invariant tests.
- **Domain-Specific Warranties**: App Store Guideline 5.3 simulated board/dice play (zero real-money wagering), clean-room cultural heritage & public-domain attribution (Pachisi, Chaupar, Moksha Patam, Ashtapada, Bagha-Chal), and on-device AI opponent/coach advisory.

## Accessibility, Responsive Layout & Appearance Gate
- Keep controls at least `44pt` on iOS and `48dp` on Android; provide VoiceOver/TalkBack-operable alternatives for drag-only or dense-cell interactions.
- Give interactive puzzle pieces, cells, cards, tokens, dials, and game-state changes meaningful names, values, and hints; do not rely on color alone for game state.
- Support Dynamic Type / larger text, compact/regular devices, and Light, Dark, and High-Contrast AAA (`>= 7.0:1`) appearances without clipping action rows or instructions.
- Size boards to available space while preserving aspect ratios and artwork; verify representative game families across Light, Dark, and increased-contrast modes.
- Reuse existing artwork when it remains clear across themes; generate new assets only for a documented accessibility or contrast deficiency.
