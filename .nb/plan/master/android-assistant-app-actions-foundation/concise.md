---
plan_id: master_android_assistant_app_actions_foundation
name: Android Assistant & Compose Shared Foundation
version: 1.1.0
status: active
owner: percipience-android-architecture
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
  successors: [boardless_p2p_tabletop_platform, crossword_and_word_hunt_platform, indian_heritage_board_and_war_games_platform, logic_puzzle_deduction_platform, progressive_maze_games_platform, spatial_packing_and_dissection_puzzle_platform, tactile_knot_and_mechanical_puzzle_platform]
  emits:
    capabilities: [android_shortcuts_and_androidx_appfunctions_1_0_substrate_for_authorized_system_callers, google_play_billing_9_client_adapter_that_requires_trusted_purchase_verification_before_entitlement, idempotent_appfunction_dispatch_and_bounded_confirmation_state_without_ambient_audio_capture, local_delta_journal_export_contract_with_no_network_synchronization, room_sqlcipher_local_persistence_with_android_keystore_protected_database_key, user_confirmed_android_calendar_intent_handoff_without_calendar_data_access, user_shared_text_image_ingestion_with_bounded_on_device_ml_kit_ocr]
    specs: [.nb/context/contracts/android_assistant_kit_contract.yaml]
---

# Android Assistant & Compose Shared Foundation (Concise)

## 1. Purpose
Provide a reusable Android assistant foundation using AGP 9.4's built-in Kotlin 2.2.10, Jetpack Compose Material 3, Android Shortcuts, AndroidX AppFunctions 1.0, user-shared content, on-device OCR, local encrypted persistence, and a Play Billing client boundary. The sample targets `minSdk 29`, `compileSdk 37.1`, and `targetSdk 36`; AppFunctions execution is available only on supported Android 16+ devices and to authorized system callers.

## 2. Core Architectural Pillars
1. **Shortcuts & AppFunctions**: `shortcuts.xml` App Actions and `@AppFunctionDeclaration` service declarations; validate every request and expose only user-expected, bounded workflows.
2. **User-Shared OCR**: Handle explicit `Intent.ACTION_SEND` text/images with on-device ML Kit Text Recognition v2; never scrape screen contents or open the camera automatically.
3. **Voice Confirmation State**: A bounded, testable confirmation router for app actions; TTS, Bluetooth routing, and ambient audio capture are not implemented.
4. **Local Privacy**: Room + SQLCipher with an Android Keystore-protected database key, local-only delta journaling, and pattern-based PII redaction that is not described as complete.
5. **Billing Boundary**: Google Play Billing 9 product/purchase client adapter; no entitlement is granted until a trusted verifier accepts a purchase, and no Play Console/backend credentials are embedded.

## 3. Explicitly Deferred
Google Tasks/Keep APIs, Health Connect, location, Android Auto, background live updates, remote delta synchronization, and production purchase verification need separate product scope, user permissions, OAuth/Play Console configuration, or a trusted backend. Calendar handoff is an explicit user-confirmed Android intent; the foundation does not read or write calendar data directly.
