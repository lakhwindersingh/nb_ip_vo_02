---
plan_id: master_siri_ai_app_intents_foundation
name: iOS App Intents & User-Shared Context Foundation
version: 1.1.0
status: active
owner: percipience-ios-architecture
layer: master
maturity:
  stage: IMPLEMENTATION_READY
  implementation_status: implemented
  test_coverage: 28.42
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
    capabilities: [appintent_appentity_protocol_substrate, multi_turn_conversational_follow_up_disambiguation_engine, privacy_first_on_device_entity_redaction_permission_governance, user_authorized_eventkit_reminder_bridge_and_transferable_import_models, user_requested_audio_response_policy, user_shared_context_on_device_vision_ocr_pipeline, verified_storekit_2_entitlement_subscription_kit]
    specs: [.nb/context/contracts/incremental_plan_and_code_contract.yaml, .nb/context/contracts/siri_foundation_kit_contract.yaml, .nb/context/invariants/incremental_change_invariants.md]
---

# iOS App Intents & User-Shared Context Foundation (Detailed)

## 1. Executive Context & Problem Statement
Apple App Intents let apps expose typed entities and user-selected actions to system surfaces; they do not grant arbitrary access to screen contents or other apps' private data. This master plan establishes `SiriFoundationKit`, a modular Swift 6 package for those supported APIs and on-device processing of content the user explicitly supplies.

## 2. System Architecture & Module Breakdown

### 2.1 `SiriIntentsCore`
- **Typed Domain Models**: Base protocols refine supported `AppEntity` and `AppIntent` contracts when App Intents is available; entities expose stable IDs and display representations.
- **Shortcut Registration**: `AppShortcutsProvider` templates use explicit, domain-specific phrases. App-specific targets choose foreground behavior; no background mutation occurs without authorization and confirmation.
- **Idempotency & Ledger**: Every voice-triggered mutation carries an `intentInvocationID: UUID` and a SHA-256 payload digest. Deduplication is bounded in memory and expires old invocation records.

### 2.2 `UserSharedContextExtractor`
- **Explicit Context Handoff**: Provides bounded `Transferable` models for host apps to integrate with a user-initiated import/share route. The foundation does not capture arbitrary app screens or start the camera.
- **Vision OCR Pipeline**: Runs `VNRecognizeTextRequest` on a supplied image on device, rejects oversized inputs, bounds output, masks common PII patterns, and does not persist the image. Callers remain responsible for releasing their input data.
- **Performance Evidence**: Reports OCR duration and sampled process working-set peak; 400ms and 128MB remain goals, not guaranteed limits across hardware or image sizes.

### 2.3 `ConversationalRouter`
- **Multi-Turn Slot Filling**: Uses supported `AppIntent` parameters and disambiguation prompts; validates all values before mutating a game and requests confirmation for consequential actions.
- **Audio Output Policy**: Can report a user-requested concise or expressive response. It may accept route hints from the host but never claims to whisper, bypass Focus, or guarantee private playback.

### 2.4 `UserAuthorizedSystemAdapters`
- **EventKit & Reminders Bridge**: Creates a calendar/reminder only after an explicit user request and successful system authorization; errors and denied permission leave app state unchanged.
- **Communication Context**: Downstream apps may accept user-shared text through a supported import route. There is no built-in Messages/Mail inbox integration or background personal-context collection.
- **CarPlay & Location**: Use only documented App Intents/shortcuts supported by the host app. This kit does not request location or claim a CarPlay UI/entitlement unless an app target separately implements and verifies it.

### 2.5 `PrivacyAndMonetizationKit`
- **Security & Privacy Invariants**: No third-party telemetry of voice transcripts or user-shared context. Permission prompts occur only for a feature the user selected. SwiftData is not represented as database-encrypted; if sensitive data must persist, use an explicitly encrypted payload with a Keychain-protected key and file protection, or do not persist it.
- **StoreKit 2 Entitlements**: Entitlements are granted only from verified, non-revoked StoreKit transactions/current entitlements. Missing products, network errors, and unsupported platforms fail closed; local test access requires explicit test configuration.

## 3. Implementation Phases
- **Phase 1**: Core AppIntents & AppEntity Substrate (`SiriFoundationKit`).
- **Phase 2**: User-Shared Context & Multi-Turn Dialog (`UserSharedPuzzleContext`, `OnDevicePuzzleOCR`, `ConversationalRouter`).
- **Phase 3**: Permission-Gated Reminders & Requested Audio Policy (`EventKitReminderBridge`, `VoiceDialogRouter`).
- **Phase 4**: Privacy, StoreKit 2 & Verification (`PrivacyRedactor`, `EncryptedLocalDataStore`, `StoreKit2EntitlementService`, Swift Testing coverage reported from the build).
