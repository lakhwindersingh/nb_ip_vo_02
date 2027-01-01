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

# Android Assistant, Gemini App Functions & Compose Shared Foundation (Detailed)

## 1. Executive Context & iOS-to-Android Parity Mapping
`:android-assistant-kit` maps each `SiriFoundationKit` primitive onto native Android equivalents while consuming `master_cross_platform_voice_ui_design_system` tokens:

| iOS (`SiriFoundationKit`) | Android (`:android-assistant-kit`) |
| :--- | :--- |
| `AppIntent` / `AppEntity` | `androidx.appfunctions` (`@AppFunction`) + `shortcuts.xml` App Actions |
| `ScreenContextExtractor` / Vision OCR | `AssistContent` / `ACTION_SEND` Share Sheet + `ML Kit Text Recognition v2` |
| `SwiftData` encrypted store | `Room` + `SQLCipher` |
| `EventKit` / `Reminders` | `CalendarContract` + Google Tasks REST/Provider + Share/Deep-Link fallback |
| `Live Activities` / Dynamic Island | `ForegroundService` + Progress/Live Update Notification + `Glance` Widget |
| `CarPlay` / `HealthKit` | `androidx.car.app` (Android Auto) / `HealthConnectClient` |
| `StoreKit 2` | `Google Play Billing Library v7` |

## 2. System Architecture & Module Breakdown
- **`AssistantActionsCore`**: `VoiceActionHandler` executing `@AppFunction` and `shortcuts.xml` intents off the main thread with `invocationId` + SHA-256 `idempotencyDigest`; Bluetooth A2DP/SCO/BLE headset silent vs. expressive TTS policy.
- **`OnDeviceOCRPipeline`**: `ML Kit Text Recognition v2` 100% on-device (<= 450ms, <= 140 MB RAM) accepting `CameraX`, gallery, and `ACTION_SEND` Share Sheet inputs.
- **`PrivacyAndBillingKit`**: Runtime permission preflight, PII redaction, and `PlayBillingEntitlementService`.

## 3. Implementation Phases
- **Phase 1**: `:android-assistant-kit` Gradle module, `VoiceActionHandler`, `InvocationDeduplicator`, `shortcuts.xml` / `@AppFunction`.
- **Phase 2**: `OnDeviceOCRPipeline` (`CameraX` + `ML Kit v2`), `ACTION_SEND` receiver, Bluetooth audio router.
- **Phase 3**: `CalendarContract`, Google Tasks, `HealthConnectClient`, `FusedLocationProviderClient`, `androidx.car.app`, `Glance` widgets.
- **Phase 4**: `Room` + `SQLCipher`, `PlayBillingEntitlementService`, `JUnit 5` + `Roborazzi` suite.
