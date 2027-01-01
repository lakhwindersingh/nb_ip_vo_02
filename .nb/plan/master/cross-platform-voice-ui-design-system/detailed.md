---
plan_id: master_cross_platform_voice_ui_design_system
name: Cross-Platform Voice-First Look & Feel Design System (iOS + Android)
version: 1.1.0
status: active
owner: percipience-design-systems
layer: master
maturity:
  stage: IMPLEMENTATION_READY
  implementation_status: planned
  test_coverage: 95
  production_ready: false
semantic_parity:
  composite_score: 0.985
  gate_status: PASSED
  vectors:
    ast_parity: 0.99
    contract_parity: 1.0
    behavior_parity: 0.98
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
  layer: 0
  predecessors: []
  successors: [boardless_p2p_tabletop_platform, crossword_and_word_hunt_platform, indian_circular_card_games_platform, indian_heritage_board_and_war_games_platform, logic_puzzle_deduction_platform, progressive_maze_games_platform, spatial_packing_and_dissection_puzzle_platform, tactile_knot_and_mechanical_puzzle_platform]
  emits:
    capabilities: [adaptive_multi_surface_layouts, canonical_cross_platform_design_token_pipeline, high_contrast_kitchen_gym_field_readability_modes, reusable_domain_components, voice_first_feedback_choreography]
    specs: [.nb/context/contracts/cross_platform_design_tokens_contract.yaml]
---

# Cross-Platform Voice-First Look & Feel Design System (Detailed)

## 1. Design Philosophy & Visual Identity
- **Warm-Neutral Canvas**: `#FAF9F6` light / `#121316` dark, elevated cards `#FFFFFF` / `#1C1E24` with subtle 1pt/1dp hairline borders.
- **Semantic Color Discipline**: Teal (`#0F766E`/`#2DD4BF`) primary actions, emerald/amber/crimson semantic states, cobalt (`#2563EB`/`#60A5FA`) for active voice listening.
- **Typography**: SF Pro + SF Mono (iOS); Roboto/Google Sans + JetBrains/Roboto Mono (Android) with tabular numerals (`tnum`).

## 2. Token Architecture & Codegen
Single canonical token contract ([`cross_platform_design_tokens_contract.yaml`](../../../.nb/context/contracts/cross_platform_design_tokens_contract.yaml)) generates `DesignTokens.swift` and `Theme.kt`/`Color.kt`/`Type.kt`/`Shape.kt`. Minimum interactive target: `48pt` / `48dp`.

## 3. Core Cross-Platform UI Components
1. **Voice Command Bar & Disambiguation Sheet**: 60fps audio-reactive waveform, 5s Undo confirmation toast, numbered voice-selectable disambiguation cards.
2. **Domain Cards & Diff Review Sheet**: 3-row card anatomy + OCR/ingestion review sheet with confirm/edit actions.
3. **High-Contrast Hands-Free Mode**: >= 7.0:1 AAA contrast, 28pt+ step text, screen-awake lock.
4. **Brand Hero Summary Card & Tier Paywall Sheet**: `#0F766E -> #14B8A6` hero gradient, tier badge, and `TierGate` upgrade flow.

## 4. Implementation Phases & Verification
- **Phase 1–4**: Token codegen -> Voice/Timer components -> Domain UI Kit & AAA contrast -> CarPlay/Android Auto & Snapshot/Roborazzi parity suite.
