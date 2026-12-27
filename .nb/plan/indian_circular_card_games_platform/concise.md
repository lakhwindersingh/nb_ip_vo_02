---
plan_id: indian_circular_card_games_platform
name: Indian Card Games Platform (Chakra)
version: 1.2.0
maturity:
  stage: IMPLEMENTATION_READY
  implementation_status: production_runtime
  test_coverage: 100
  production_ready: false
semantic_parity:
  composite_score: 0.99
  gate_status: PASSED
  vectors:
    ast_parity: 0.99
    contract_parity: 1.0
    behavior_parity: 0.99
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
  layer: 1
  predecessors:
  - plan_id: master_cross_platform_voice_ui_design_system
  - plan_id: master_neutron_binary_look_and_feel_standard
  - plan_id: master_siri_ai_app_intents_foundation
  successors: []
  emits:
    capabilities: [court_piece_mendikot_trick_engines, dashabatar_10_suit_avatar_tas_engine, day_night_and_time_of_day_lead_resolver, dual_pip_ranking_ekka_daheli_validator, hukm_commanding_card_ai_opponent, indian_circular_card_catalog_and_variants, modern_indian_card_game_variants, mughal_8_suit_ganjifa_trick_engine, odishan_ganjapa_12_to_24_suit_engine, paplu_rummy_meld_validator, standard_deck_shared_card_visuals, teen_patti_hand_rank_engine]
    specs: []
---

# Chakra — Indian Card Games Platform (Concise Plan)

## Scope and catalog
- Chakra has 20 playable catalog entries: 16 existing Ganjifa-themed modes plus Teen Patti, Indian Rummy/Paplu, Court Piece/Rang, and Mendikot.
- The 16 existing entries are app configurations; do not present them as 16 separately verified historical games.
- Keep the four added rulesets distinct and source their historical/rules descriptions:
  - [Teen Patti](https://www.pagat.com/vying/teen_patti.html)
  - [Indian Rummy / Paplu](https://www.pagat.com/rummy/indian.html)
  - [Court Piece / Rang](https://www.pagat.com/whist/rang.html)
  - [Mendikot](https://www.pagat.com/pointtrk/mendikot.html)

## Rules and safety
- Preserve existing Ganjifa mechanics, assets, and the five-hint loss rule.
- Add standard-deck engines for trick-taking, Teen Patti hand ordering, and Paplu meld validation.
- Teen Patti and Paplu are practice-only: no real money, wagering, or cash-value prizes.
- Document Chakra-specific choices where sources describe variants; Mendikot's cited rules source notes that its published rules may be incomplete.

## Shared appearance and accessibility
- Use one scalable standard-card face/back component and consistent vector medallions across the four added games; preserve circular Ganjifa art and identity.
- Keep suit shape, rank text, accessible card names, legal-move state, and high-contrast outlines distinguishable without relying on color alone.
- Reuse existing assets and code-drawn art; use Comfy Cloud only if those cannot satisfy a documented need. No paid generation is required for this expansion.

## Verification
- Assert 20 unique entries and the correct route for each mechanic.
- Test deck/deal identity, follow-suit and trump resolution, partnership/tens scoring, Teen Patti ranks, and valid/invalid Paplu declarations.
- Keep source links and no-stakes disclosures visible in Rules & History; run package tests and the Chakra iOS Simulator build.
