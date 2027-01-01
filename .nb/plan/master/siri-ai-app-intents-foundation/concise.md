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

# iOS App Intents & User-Shared Context Foundation (Concise)

## 1. Purpose
Provide a Swift 6 foundation (`SiriFoundationKit`) for supported App Intents, user-initiated voice actions, and on-device puzzle-image ingestion. All use of personal context is explicit and opt-in; the kit does not access arbitrary screen contents, camera feeds, Messages, Mail, or location in the background.

## 2. Core Architectural Pillars
1. **App Intents & AppEntity Substrate**: Typed `AppEntity`, `EntityQuery`, and `AppShortcutsProvider` examples with user-visible, domain-specific shortcuts.
2. **User-Shared Context & OCR**: `Transferable` text/image handoff and bounded, on-device Vision OCR only after an explicit user action; no automatic screen/camera capture.
3. **Conversational Routing**: Deterministic parameter validation and disambiguation; intents request confirmation before irreversible actions.
4. **Permission-Gated Adapters**: EventKit/reminder adapters behind system authorization and user action. Transferable payloads support a host app's explicit import flow; there is no private inbox search or background location.
5. **Audio Policy**: Respect the user’s requested spoken response and current audio route; never promise whispered AirPods output, silent confirmation, or haptics when the platform cannot guarantee them.
6. **Privacy & StoreKit 2 Kit**: Redact user-shared text before processing, keep puzzle ingestion on device, and derive entitlements only from verified StoreKit transactions. Any encrypted persistence uses an explicitly encrypted file/key design, not an unsupported “encrypted SwiftData” claim.

## 3. Verification Gates
- `swift test` unit and mock-intent coverage for supported behavior; report measured coverage rather than asserting an unmeasured percentage.
- Instrument intent dispatch and OCR duration plus sampled process working set; treat the performance numbers as measured goals, not universal guarantees.
- Tests confirm no network path for OCR/context processing and no persistence of unredacted user-shared content by default.
