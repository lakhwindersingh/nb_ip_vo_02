---
plan_id: master_digital_compliance_privacy_disclaimers_standard
name: Capability-Accurate Privacy & Product Notices
version: 1.1.0
status: active
owner: percipience-legal-and-compliance
layer: master
maturity:
  stage: IMPLEMENTATION_READY
  implementation_status: implemented
  test_coverage: null
  production_ready: false
semantic_parity:
  composite_score: 0.99
  gate_status: PASSED
  vectors:
    ast_parity: 0.99
    contract_parity: 1.0
    behavior_parity: 0.99
    handover_parity: 0.99
    doc_parity: 0.99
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
  successors: [arbigent_physical_device_testing_platform, boardless_p2p_tabletop_platform, crossword_and_word_hunt_platform, indian_circular_card_games_platform, indian_heritage_board_and_war_games_platform, logic_puzzle_deduction_platform, progressive_maze_games_platform, spatial_packing_and_dissection_puzzle_platform, tactile_knot_and_mechanical_puzzle_platform, ultra_rare_indian_games_platform]
  emits:
    capabilities: [accessibility_feature_summaries_with_no_blanket_wcag_or_ada_conformance_claim, accurate_storekit_purchase_disclosure_without_payment_card_or_family_sharing_overclaims, app_specific_privacy_and_product_notices_with_data_retention_and_platform_service_boundaries, automated_tests_for_required_notice_sections_and_forbidden_absolute_claims, children_family_and_sensory_use_notices_without_regulatory_certification_claims, nearby_peer_data_sharing_disclosure_for_multiplayer_apps, reviewed_app_capability_inventory_for_local_storage_networking_purchases_and_shared_content, user_shared_content_and_on_device_processing_disclosure_with_redaction_limits]
    specs: []
---

# Capability-Accurate Privacy & Product Notices (Detailed)

## 1. Notice principles
Each app owns a concise in-app notice that describes verified behavior. The notice is product information, not legal advice, a complete privacy policy for every jurisdiction, a platform-store declaration, or certification of compliance. Claims must be scoped to an app, feature, and release.

## 2. Reviewed app capability inventory

| App | Local app data | Peer/user-shared data | Platform/external services |
|---|---|---|---|
| RoomBoard | Active board and match state are in memory; no RoomBoard account or app-owned cloud sync. | Nearby multiplayer sends match state and actions to connected peers; player display names are visible in the room. | Apple MultipeerConnectivity/local-network permission and system diagnostics; no StoreKit product in this app. |
| LexiconForge | Progress, preferences, and user-imported word packs use local app storage. | User-selected imports are processed locally; the app has no public content-sharing or peer-chat service. | StoreKit, user-opened external links, local Spotlight indexing, and Apple NaturalLanguage word hints. |
| Ganjifa | Quotas and match statistics are stored locally; game logic and bot decisions run on-device. | Selected nearby modes share relevant match actions with connected peers. | StoreKit and Apple platform diagnostics; haptics/audio are used where implemented. |
| PasaCowrie | Quotas, statistics, and campaign progress are stored locally; rules/bots run on-device. | No PasaCowrie peer-chat or public content service is declared. | StoreKit and Apple platform diagnostics; haptics/audio are used where implemented. |
| Udokus | Puzzle progress and settings use local app storage. | OCR accepts only images explicitly shared with the app; common-pattern redaction is best-effort. | App Shortcuts, StoreKit, user-opened external links, and Apple platform diagnostics. |
| MazeShift | Campaign progress, scores, and settings use local app storage. | No app-operated public content or remote campaign sync is implemented. | StoreKit, device haptics/sound in selected modes, and Apple platform diagnostics. |
| Knotas | Puzzle progress, settings, and quotas use local app storage. | No app-operated public content or remote progress sync is implemented. | StoreKit, device haptics/sound in selected modes, and Apple platform diagnostics. |

The table is a review snapshot, not an App Store privacy label. Recheck it when the implementation or dependency set changes. Device operating-system diagnostics, Apple billing, external websites, and nearby peer traffic are not app-owned server processing.

## 3. Required customer-facing disclosures
- State what is stored locally, whether the app exposes an account, and any known retention/deletion limitation. Do not promise that uninstall always erases data when OS backup behavior may apply.
- Identify data exchanged with nearby peers, user-imported content, StoreKit, external websites, and platform services where present.
- Explain that StoreKit handles payment and that the app does not receive payment-card details. Do not assume Family Sharing for products that have not enabled it.
- Describe children's/family use without claiming COPPA/GDPR-K certification or age verification unless implemented and legally reviewed.
- Describe sensory effects and accessibility features by game/device; do not claim a universal haptics switch, ADA/Section 508/WCAG certification, or a guaranteed contrast ratio for every screen.
- State that game outcomes, generated puzzles, and historical variants have test or evidence limits. Do not promise universal fairness, unique solutions, or solvability absent per-mode proof.
- For OCR or redaction, say user action is required and redaction is best-effort; do not claim perfect PII removal.

## 4. Explicit non-goals and manual tasks
This plan does not create jurisdiction-specific Terms/EULAs, legal advice, export classifications, COPPA/GDPR/ADA/WCAG certification, App Store privacy labels, Google Play Data Safety declarations, age ratings, or a blanket “Data Not Collected” answer. Account-side forms and legal review remain manual. The broad v1.0 proposal was superseded; only the capability-accurate requirements above are normative.

## 5. Verification evidence
- `workplace/scripts/test_legal_notice_truthfulness.py` checks that all seven registries expose the built-app version and removed absolute claims are absent from current legal UI.
- Each app's package tests check registry sections and key product-specific disclosures; passing tests do not establish regulatory compliance.
- All seven iOS Simulator app targets build after notice and version-display changes.
- Rulesync and plan-DAG validation keep policy projections and dependencies synchronized.