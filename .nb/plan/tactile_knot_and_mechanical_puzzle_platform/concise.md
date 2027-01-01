---
plan_id: tactile_knot_and_mechanical_puzzle_platform
name: Tactile Knot, Tower & Mechanical Puzzle Platform (Knotas)
version: 1.2.0
status: planned
owner: percipience-domain-apps
layer: 1
maturity:
  stage: IMPLEMENTATION_READY
  implementation_status: production_runtime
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
    capabilities: [ai_optimal_move_coach_and_10_hint_cap, capability_driven_privacy_and_disclaimers, comfyui_flux_radial_backdrop_asset_pipeline, five_mistake_or_par_loss_evaluator, gf2_lights_out_and_coupled_gear_solvers, guaranteed_solvable_seeded_scrambler, knot_and_planar_intersection_engine, neutron_binary_3d_glass_look_and_feel, recursive_hanoi_and_gray_code_engine, siri_and_gemini_voice_move_hints, sliding_block_and_tube_sort_validators, storekit2_and_play_billing_auto_activation, tactile_20_game_taxonomy_catalog, wcag_2_2_aaa_accessible_legal_and_game_ui]
    specs: []
---

# Tactile Knot, Tower & Mechanical Puzzle Platform — Concise Plan

## 1. Vision & Differentiation
While **Dokus** focuses on static pencil-and-paper deduction grids, **Knotas** (by **Neutron Binary**) delivers **20 tactile, state-transition, topological, and mechanical puzzles** where players drag ropes, move discs, slide blocks, pour tubes, toggle switches, and mesh gears.

## 2. 20-Game Roster (4 Categories × 5 Games)
1. **Knot, Rope & Planar Untangling**: Untangle (Planarity), Knot & Rope Loop Unlink, Chinese Rings (Baguenaudier), Wire-Loop Maze, Cat's Cradle String Re-Weave.
2. **Recursive Towers, Pegs & Sliding Blocks**: Tower of Hanoi, Reve's Puzzle (4-Peg Hanoi), Peg Solitaire, Klotski (Huarong Dao), Rush Hour.
3. **Sorting, Pouring & State-Transfer Mechanics**: Water Sort (Tube Pour), 15-Puzzle, Lights Out, River Crossing (Fox/Goose/Beans), Frog Leap Swap.
4. **Gears, Mirrors, Polyominoes & Mechanical Locks**: Gear Train Ratio Lock, Laser & Mirror Deflection, Tangram / Pentomino Packing, Knight's Tour, Cryptex Coupled-Dial Lock.

## 3. Core Engineering & Look-and-Feel Standards
- **Guaranteed Solvable Seeding**: Every level (`Beginner`, `Intermediate`, `Expert`) generates fresh boards via reverse-scrambling from solved states, parity checks (15-Puzzle), or exact planar/recursive invariants, re-randomizing on both **New** and difficulty switching.
- **AI Optimal-Move Coach**: Domain-specific solvers (Planar geometry, Frame-Stewart, BFS/A* shortest path, GF(2) Gaussian elimination, Gray-code parity) power a **10-hint-per-game** coach.
- **5-Mistake / Illegal-Move Rule**: Illegal or rule-violating moves count toward a **5-mistake** cap (`Mistakes: X / 5`) that triggers Game Over and records Win:Loss history.
- **Standardized 3D Look & Feel + ComfyUI Visual Assets**: Inherits `master_neutron_binary_look_and_feel_standard` — Obsidian/Sapphire/Gold palette, `1.5s` splash, `54pt` tab banners, 3D frosted-glass buttons, 3D beveled boards/tiles, striped 3D cards across **Discover**, **Play**, **Rules & Coach**, **Privacy**, and **Disclaimers**, plus automatic **StoreKit 2 / Play Billing v7** Pro activation. Uses local ComfyUI (`sd_xl_base_1.0.safetensors` at `127.0.0.1:8188`) or `comfy_cloud` (with deterministic Pillow/CoreGraphics fallback) to generate Light/Dark `KnotasAppIcon`, `KnotasHeroBanner`, 4 category illustrations (`CategoryKnotsRopes`, `CategoryTowersBlocks`, `CategorySortingState`, `CategoryGearsLocks`), and subtle `BoardTrayTexture` assets.

## Accessibility, Responsive Layout & Appearance Gate
- Keep controls at least `44pt` on iOS and `48dp` on Android; provide VoiceOver/TalkBack-operable alternatives for drag-only or dense-cell interactions.
- Give interactive puzzle pieces, cells, tubes, dials, and game-state changes meaningful names, values, and hints; do not rely on color alone for puzzle state.
- Support larger text, compact/regular devices, and high-contrast appearances; prevent action rows and instructions from shrinking or clipping.
- Size boards to available space while preserving aspect ratios and artwork; verify representative puzzle families in light, dark, and increased-contrast modes.
- Reuse existing artwork when it remains clear across themes; generate new assets only for a documented accessibility or contrast deficiency.

## Look & Feel v2.0.0 & Newer Game Enhancements
- **Cross-Platform Design & ComfyUI v2.0**: Inherits `master_neutron_binary_look_and_feel_standard` (`v2.0.0`) — Light (`#F7F5F0`), Dark (`#0B0E14`), and High-Contrast AAA (`>= 7.0:1`, Material You disabled in AAA); ComfyUI `flux1-dev.safetensors` / `sd_xl_base_1.0.safetensors` (with deterministic Pillow/CoreGraphics fallback) using Uniform Asset Grammar (`45°` isometric, `62%` framing) and `#0B0E14` radial backdrop normalization.
- **3D Frosted Glass & Gameplay UX**: `1.5s` splash, `54pt/dp` `TabBanner`, `36pt/dp` & `32pt/dp` 3D frosted-glass buttons (`3.5pt/dp` extruded lip, `2.5pt/dp` spring press), `DokusStripedCardChrome` across Discover, Play, Rules & Coach, Privacy Policy, and Disclaimers & Terms, `10`-hint cap, `5`-mistake/rule-check guard, `TimelineView`-isolated timers, difficulty-switch board re-randomization, and automatic StoreKit 2 / Play Billing v7 Pro activation.

## Privacy, Disclaimers & Regulatory Compliance
- Inherits `master_digital_compliance_privacy_disclaimers_standard` (`v1.0.0`): capability-driven legal deduction, on-device sandbox & zero telemetry (`Data Not Collected`), offline-first `DokusStripedCardChrome` legal cards, StoreKit 2 / Play Billing v7 Family Sharing terms, and automated CI legal invariant tests.
- **Domain-Specific Warranties**: Mathematical solvability & reverse-scramble warranty, CoreHaptics sensory/ergonomic comfort toggle, clean-room traditional mechanical puzzle attribution, and on-device AI optimal-move coach advisory.
