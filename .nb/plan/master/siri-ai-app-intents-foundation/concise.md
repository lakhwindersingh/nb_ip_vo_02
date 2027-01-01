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

# iOS 26/27 Siri AI & App Intents Shared Foundation (Concise)

## 1. Purpose
Provide a single, production-grade Swift 6 / iOS 26–27 foundation (`SiriFoundationKit`) that powers hands-free, high-friction voice capture, onscreen OCR, and multi-app chaining across downstream L1 domain plans.

## 2. Core Architectural Pillars
1. **App Intents & AppEntity Substrate**: Typed `AppEntity`, `EntityQuery`, `IndexedEntity`, and `AppShortcutsProvider` registrations so Siri AI indexes domain objects for Spotlight, Shortcuts, Action Button, and CarPlay.
2. **Onscreen Awareness & Visual Extraction**: `Transferable` + `AssistantSchemas` + on-device Vision OCR pipeline to extract structured entities from active screens or camera views.
3. **Multi-Turn Conversational Engine**: Deterministic slot-filling via `@Parameter` + `requestDisambiguation` + `requestConfirmation` for follow-up refinements without opening the app.
4. **Cross-App Chaining Adapters**: Sandboxed bridges to `EventKit`, `Reminders`, `Messages`/`Mail`, `HealthKit`, `CoreLocation`, and `CarPlay`.
5. **Silent & Expressive Audio Policy**: Context-aware `IntentResult` dialog routing—silent/haptic or whispered AirPods confirmation during focus mode, expressive voice readbacks when requested.
6. **Privacy & StoreKit 2 Kit**: On-device PII redaction before any optional cloud LLM call, TCC permission preflight, and unified Freemium / IAP / Subscription entitlement verification.

## 3. Verification Gates
- `swift test` unit & mock-intent coverage >= 95%.
- Deterministic latency budget: intent dispatch <= 150ms, on-device OCR <= 400ms.
- Zero network exfiltration of unredacted PII; full offline SwiftData persistence.
