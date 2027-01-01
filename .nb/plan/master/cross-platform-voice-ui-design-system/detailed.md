---
plan_id: master_cross_platform_voice_ui_design_system
name: Cross-Platform Voice Feedback & Accessible UI Foundation
version: 1.2.0
status: active
owner: percipience-design-systems
layer: master
maturity:
  stage: IMPLEMENTATION_READY
  implementation_status: implemented
  test_coverage: null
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
    capabilities: [accessible_in_app_voice_feedback_states_with_explicit_user_controlled_actions_and_no_ambient_audio_capture, adaptive_phone_and_tablet_layouts_that_respect_dynamic_type_font_scale_and_reduced_motion_preferences, deterministic_semantic_color_type_spacing_motion_and_touch_target_token_pipeline_for_swiftui_and_jetpack_compose, reusable_responsive_status_review_action_and_step_instruction_components_with_at_least_48_pt_dp_targets, standard_and_increased_contrast_semantic_palettes_with_automated_token_pair_contrast_checks_and_no_certification_claim]
    specs: [.nb/context/contracts/cross_platform_design_tokens_contract.yaml]
---

# Cross-Platform Voice Feedback & Accessible UI Foundation (Detailed)

## 1. Supported scope
Provide deterministic semantic design tokens and reusable in-app SwiftUI and Jetpack Compose components. Keep the existing app-specific appearance choices and board/game themes; consumers may override the base semantic palette while retaining the same role names and contrast behavior. The voice UI reflects explicit app state only: it does not capture ambient audio, promise a silent route, or claim that a system assistant integration is available.

## 2. Token architecture and generated outputs
The YAML contract at [`.nb/context/contracts/cross_platform_design_tokens_contract.yaml`](../../../.nb/context/contracts/cross_platform_design_tokens_contract.yaml) is the single source of truth for standard and increased-contrast light/dark color pairs, system typography roles, minimum target size, spacing, and motion. `workplace/scripts/generate_cross_platform_design_tokens.py` reads that contract, validates every foreground role against primary and elevated surfaces, and deterministically generates:
- `workplace/modules/ios_puzzle_platform/Sources/PuzzlePlatformUI/CrossPlatformVoiceTokens.swift`
- `workplace/modules/android_assistant_app_actions_foundation/android-assistant-kit/src/main/kotlin/com/neutronbinary/androidassistant/kit/design/CrossPlatformVoiceTokens.kt`

The generator supports a check-only mode for CI drift detection. Standard text token pairs target `4.5:1`; increased-contrast pairs target `7.0:1`. These calculations cover the generated palette only and are not a formal WCAG conformance or accessibility certification claim for an entire app.

## 3. Reusable components
- **`VoiceStatusPill`**: idle, listening, confirming, working, complete, and unavailable states with a textual label and VoiceOver/TalkBack state description. No continuous waveform or microphone permissions.
- **`StatusCard`**: title, prominent value, and supporting context using platform-native dynamic typography and semantic foregrounds.
- **`ReviewActionCard`**: a short summary and explicit confirm/edit buttons with a minimum `48pt`/`48dp` interactive height.
- **`StepInstructionCard`**: numbered instructions with readable hierarchy at increased text sizes and font scales.

SwiftUI derives appearance from `ColorScheme` and `colorSchemeContrast`; Compose derives dark mode from the system and increased contrast from an explicit app preference. Android's public SDK does not expose a system high-text-contrast getter, so the sample provides an accessible in-app toggle instead of claiming automatic system detection. SwiftUI observes Reduce Motion; Compose components do not animate state changes. Compose text uses `MaterialTheme` typography and platform font scaling; SwiftUI uses Dynamic Type styles.

## 4. Explicit exclusions
CarPlay, Android Auto, lock-screen/Live Activities/Live Updates, background voice capture, Bluetooth silence guarantees, audio-reactive animation, product paywalls, and pixel-identical screenshot parity are not delivered by this foundation. They require separate platform/account setup or product scope. Token contrast tests do not establish that every downstream app screen meets WCAG.

## 5. Validation
- Run the token generator in write mode and check-only mode; assert deterministic output and reject malformed colors or insufficient token-pair contrast.
- Run `swift test --package-path workplace/modules/ios_puzzle_platform`, `./gradlew :android-assistant-kit:testDebugUnitTest`, and the Android Compose instrumentation/UI tests.
- Build the iOS Simulator app and Android sample; automated tests cover generated contrast targets, the Android increased-contrast toggle, state labels, and the 48pt/48dp target contract. Components use native Dynamic Type/font scaling and reduced-motion behavior; manual VoiceOver/TalkBack sessions and side-by-side light/dark phone/tablet screenshot inspection were not run and remain follow-up validation rather than claimed results.
