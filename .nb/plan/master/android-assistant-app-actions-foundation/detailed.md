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

# Android Assistant & Compose Shared Foundation (Detailed)

## 1. Scope and platform contract
Create a standalone Android Gradle project under `workplace/modules/android_assistant_app_actions_foundation`, with the reusable `:android-assistant-kit` Android library and a small integration sample app. The sample uses AGP 9.4.0's built-in Kotlin 2.2.10, the matching Compose compiler plugin, Gradle 9.8.1, Compose BOM 2026.12.00, `minSdk 29`, `compileSdk 37.1`, and `targetSdk 36`. Keep the built-in Kotlin and new Android DSL enabled; KSP2.3.15 is pinned for Room and AppFunctions code generation. AppFunctions 1.0 can be indexed and invoked only on supported Android 16/API 36+ systems; access to another package's functions is restricted to authorized system callers.

Use the stable AndroidX AppFunctions compiler/runtime and KSP2, Android Shortcuts (`shortcuts.xml`) for the documented `OPEN_APP_FEATURE` Built-in Intent, ML Kit Text Recognition v2 for explicitly user-shared images, Room 2.8.5 + SQLCipher 4.22.0 for local encrypted storage, and Play Billing 9.2.1 for the purchase client boundary. Pin dependency versions in the build and verify them through Gradle resolution.

## 2. Components
- **`AssistantActionsCore`**: validates app-action inputs, uses a canonical request digest and bounded idempotency window, and separates AppFunctions from UI routing. Function KDoc describes actual data use; functions do not infer consent or access other apps' private data.
- **`UserSharedContext`**: accepts only explicit `ACTION_SEND` text and `content://` image URIs, applies byte/dimension/character bounds, and does not persist the URI or capture screens/camera. The ML Kit model runs on-device; common-pattern PII redaction is best-effort, not a guarantee.
- **`VoiceDialogRouter`**: stores a bounded, typed puzzle-confirmation state machine. TTS, Bluetooth route detection, and ambient audio capture are not implemented.
- **`LocalAssistantStore`**: `EncryptedAssistantDatabase.open` requires `LocalDataConsent.USER_CONFIRMED` before accessing a key or database. A random SQLCipher passphrase is wrapped by Android Keystore and is not placed in resources, preferences, logs, or source. Local delta records support ordered local export only; no remote sync is implemented. The sample app does not open the store.
- **`CalendarHandoff`**: launches a prefilled `ACTION_INSERT` calendar intent after explicit user action; the app does not request calendar read/write permissions or inspect calendar contents.
- **`PlayBillingAdapter`**: queries products and purchase state, launches a caller-selected product flow through Billing 9, reports pending/unavailable states, and passes purchase tokens to an injected verifier boundary. This repository has no Play Console products or trusted backend, so it never treats a client callback as verified entitlement.

## 3. Privacy and excluded integrations
No Messages/Mail search, ambient screen/camera capture, location collection, Health Connect data, direct Google Tasks/Keep access, Android Auto service, or background/Live Update feature is included. Each would need separate product scope, app-specific permission and disclosure review, or account-side configuration. No Google API key, OAuth client secret, Play service credential, billing product ID, or server signing key belongs in this project. Calendar handoff is an explicit user-confirmed system intent, not silent cross-app data access.

## 4. Validation
- JVM tests cover request validation, digest stability, idempotency, privacy redaction limits, OCR input bounds, voice-dialog transitions, delta replay, and billing-verification state mapping.
- Android unit/build tests compile the AppFunctions sample and Compose UI. Verify the generated AppFunctions service/schema and merged `shortcuts.xml` in the built APK; on the API 37 emulator, inspect AppFunctions indexing with the system command when available. Invocation from a real Assistant remains an authorized-caller/account integration check.
- Exercise SQLCipher open/reopen and wrong-key behavior on an Android runtime; verify that no plaintext database path is used. Do not claim performance targets as achieved without device measurements.
- Document unavailable Play Console product setup, server purchase verification, Assistant/App Actions registration, remote sync, and device-specific OCR latency/RAM measurements as release prerequisites.
