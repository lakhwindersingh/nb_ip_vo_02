---
plan_id: master_siri_ai_app_intents_foundation
name: iOS 26/27 Siri AI & App Intents Shared Foundation
version: 1.0.0
status: active
owner: percipience-ios-architecture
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
    capabilities: [appintent_appentity_protocol_substrate, cross_app_chaining_adapter, multi_turn_conversational_follow_up_disambiguation_engine, onscreen_awareness_visual_context_extraction_pipeline, privacy_first_on_device_entity_redaction_permission_governance, silent_airpods_expressive_voice_response_synthesizer, storekit_2_monetization_entitlement_subscription_kit]
    specs: [.nb/context/contracts/incremental_plan_and_code_contract.yaml, .nb/context/contracts/siri_foundation_kit_contract.yaml, .nb/context/invariants/incremental_change_invariants.md]
---

# iOS 26/27 Siri AI & App Intents Shared Foundation (Detailed)

## 1. Executive Context & Problem Statement
Modern iOS (26/27) enables Siri AI to execute multi-step actions inside third-party apps, reason over onscreen context, and chain tasks across Apple's built-in apps. This master plan establishes `SiriFoundationKit`, a modular Swift 6 package providing shared contracts, invariants, and runtime adapters for downstream L1 domain plans.

## 2. System Architecture & Module Breakdown

### 2.1 `SiriIntentsCore`
- **Typed Domain Models**: Base protocols `VaultedEntity: AppEntity, IndexedEntity` and `VoiceActionIntent: AppIntent` with `openAppWhenRun = false` by default for zero-friction background execution.
- **Shortcut Registration**: `AppShortcutsProvider` templates supporting parameterized natural-language phrases, Action Button bindings, and CarPlay voice triggers.
- **Idempotency & Ledger**: Every voice-triggered mutation carries a deterministic `intentInvocationID: UUID` and SHA-256 payload digest to prevent duplicate writes on Siri retries.

### 2.2 `ScreenContextExtractor`
- **Onscreen Awareness**: Implements `Transferable` representations and `AssistantSchemas` conformance so Siri can pass active screen text, images, or URLs directly into an intent.
- **Vision OCR Pipeline**: On-device `VNRecognizeTextRequest` (fast/accurate) paired with regex + FoundationModels/CoreML entity parsers.
- **Latency & Memory Invariants**: OCR pipeline bounded to <= 400ms on A17+ / M-series silicon and <= 128 MB peak RAM envelope.

### 2.3 `ConversationalRouter`
- **Multi-Turn Slot Filling**: Uses `IntentDialog` and `@Parameter` resolution (`needsValue`, `disambiguation`) to handle follow-up refinements.
- **Audio Output Policy**:
  - `AudioMode.silentAirPods`: Checks `AVAudioSession.sharedInstance().currentRoute` for Bluetooth HFP/A2DP headphones; emits concise non-intrusive spoken or chime confirmation.
  - `AudioMode.expressive`: Full natural-language readback for hints, steps, and summaries.

### 2.4 `CrossAppChainingKit`
- **EventKit & Reminders Bridge**: Transactional creation of calendar reminders and follow-up tasks with rollback on permission denial.
- **Communication Context Bridge**: Permission-gated `Messages` / `Mail` snippet lookup via Apple Intelligence personal context APIs, strictly opt-in per L1 app.
- **Location & CarPlay Bridge**: `CLLocationManager` and `CPTemplateApplicationSceneDelegate` voice-first CarPlay surface.

### 2.5 `PrivacyAndMonetizationKit`
- **Security & Privacy Invariants**: Local encrypted `SwiftData` containers, zero third-party telemetry of voice transcripts or PII, explicit TCC preflight checks.
- **StoreKit 2 Entitlements**: Unified `EntitlementService` supporting Freemium + One-Time Pro Unlock, Monthly/Annual Subscriptions, and IAPs with offline receipt verification.

## 3. Implementation Phases
- **Phase 1**: Core AppIntents & AppEntity Substrate (`SiriFoundationKit`).
- **Phase 2**: Onscreen Awareness & Multi-Turn Dialog (`ScreenContextExtractor`, `ConversationalRouter`).
- **Phase 3**: Cross-App Chaining & Audio Feedback (`EventKitBridge`, `RemindersBridge`, `LiveActivityKit`).
- **Phase 4**: Privacy, StoreKit 2 & Verification (`PrivacyRedactor`, `TCCPreflight`, `StoreKit2EntitlementService`, Swift Testing suite >= 95% coverage).
