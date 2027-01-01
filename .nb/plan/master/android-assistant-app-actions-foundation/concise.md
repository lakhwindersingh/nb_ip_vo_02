---
plan_id: master_android_assistant_app_actions_foundation
name: Android Assistant, Gemini App Functions & Compose Shared Foundation
version: 1.0.0
status: active
owner: percipience-android-architecture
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
  successors: [boardless_p2p_tabletop_platform, crossword_and_word_hunt_platform, indian_heritage_board_and_war_games_platform, logic_puzzle_deduction_platform, progressive_maze_games_platform, spatial_packing_and_dissection_puzzle_platform, tactile_knot_and_mechanical_puzzle_platform]
  emits:
    capabilities: [android_app_actions_gemini_app_functions_substrate, cross_app_chaining_adapter, encrypted_room_sqlcipher_local_persistence_delta_sync_substrate, google_play_billing_library_v7_monetization_entitlement_kit, multi_turn_voice_dialog_disambiguation_silent_bluetooth_audio_policy, onscreen_awareness_share_sheet_ml_kit_text_recognition_v2_ocr_pipeline]
    specs: [.nb/context/contracts/android_assistant_kit_contract.yaml]
---

# Android Assistant & Compose Shared Foundation (Concise)

## 1. Purpose
Mirror every capability of `master_siri_ai_app_intents_foundation` on Android 10+ (API 29–36) using Kotlin 2.1+, Jetpack Compose Material 3, Android App Actions, and Gemini App Functions (`androidx.appfunctions`).

## 2. Core Architectural Pillars
1. **App Actions & Gemini App Functions**: `shortcuts.xml` Built-in Intents + `@AppFunction` declarations for background voice execution without forcing full app launch.
2. **ML Kit OCR & Share/Screen Context**: On-device `ML Kit Text Recognition v2` + `Intent.ACTION_SEND` / `AssistContent` pipeline.
3. **Multi-Turn Dialog & Bluetooth Audio Policy**: Slot-filling prompts + `AudioManager` Bluetooth A2DP/HFP route detection for quiet/chime confirmations vs. expressive `TextToSpeech` readbacks.
4. **Cross-App Chaining**: Google Calendar (`CalendarContract`), Google Tasks / Keep / Reminders export, `HealthConnectClient`, `FusedLocationProviderClient`, and `androidx.car.app` (Android Auto).
5. **Encrypted Persistence & Play Billing v7**: `Room` + `SQLCipher` local database and unified Freemium / IAP / Subscription entitlement verification.
