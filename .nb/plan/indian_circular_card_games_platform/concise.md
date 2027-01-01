---
plan_id: indian_circular_card_games_platform
name: Indian Card Games Platform (Chakra)
version: 1.3.0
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
  - plan_id: master_digital_compliance_privacy_disclaimers_standard
  - plan_id: master_neutron_binary_look_and_feel_standard
  - plan_id: master_siri_ai_app_intents_foundation
  successors: []
  emits:
    capabilities: [capability_driven_privacy_and_disclaimers, comfyui_flux_radial_backdrop_asset_pipeline, court_piece_mendikot_trick_engines, dashabatar_10_suit_avatar_tas_engine, day_night_and_time_of_day_lead_resolver, dual_pip_ranking_ekka_daheli_validator, hukm_commanding_card_ai_opponent, indian_circular_card_catalog_and_variants, modern_indian_card_game_variants, mughal_8_suit_ganjifa_trick_engine, neutron_binary_3d_glass_look_and_feel, odishan_ganjapa_12_to_24_suit_engine, paplu_rummy_meld_validator, standard_deck_shared_card_visuals, teen_patti_hand_rank_engine, wcag_2_2_aaa_accessible_legal_and_game_ui]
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

## Look & Feel v2.0.0 & Newer Game Enhancements
- **Cross-Platform Design & ComfyUI v2.0**: Inherits `master_neutron_binary_look_and_feel_standard` (`v2.0.0`) — Light (`#F7F5F0`), Dark (`#0B0E14`), and High-Contrast AAA (`>= 7.0:1`, Material You disabled in AAA); ComfyUI `flux1-dev.safetensors` / `sd_xl_base_1.0.safetensors` (with deterministic Pillow/CoreGraphics fallback) using Uniform Asset Grammar (`45°` isometric, `62%` framing) and `#0B0E14` radial backdrop normalization.
- **3D Frosted Glass & Gameplay UX**: `1.5s` splash, `54pt/dp` `TabBanner`, `36pt/dp` & `32pt/dp` 3D frosted-glass buttons (`3.5pt/dp` extruded lip, `2.5pt/dp` spring press), `DokusStripedCardChrome` across Discover, Play, Rules & Coach, Privacy Policy, and Disclaimers & Terms, `10`-hint cap, `5`-mistake/rule-check guard, `TimelineView`-isolated timers, difficulty-switch board re-randomization, and automatic StoreKit 2 / Play Billing v7 Pro activation.

## Privacy, Disclaimers & Regulatory Compliance
- Inherits `master_digital_compliance_privacy_disclaimers_standard` (`v1.0.0`): capability-driven legal deduction, on-device sandbox & zero telemetry (`Data Not Collected`), offline-first `DokusStripedCardChrome` legal cards, StoreKit 2 / Play Billing v7 Family Sharing terms, and automated CI legal invariant tests.
- **Domain-Specific Warranties**: App Store Guideline 5.3 simulated card play (zero real-money gambling, wagers, or cashouts; virtual chips have zero cash value), clean-room cultural heritage attribution (Ganjifa/traditional decks), and on-device AI coaching advisory.

## Accessibility, Responsive Layout & Appearance Gate
- Keep controls at least `44pt` on iOS and `48dp` on Android; provide VoiceOver/TalkBack-operable alternatives for drag-only or dense-cell interactions.
- Give interactive puzzle pieces, cells, cards, tokens, dials, and game-state changes meaningful names, values, and hints; do not rely on color alone for game state.
- Support Dynamic Type / larger text, compact/regular devices, and Light, Dark, and High-Contrast AAA (`>= 7.0:1`) appearances without clipping action rows or instructions.
- Size boards to available space while preserving aspect ratios and artwork; verify representative game families across Light, Dark, and increased-contrast modes.
- Reuse existing artwork when it remains clear across themes; generate new assets only for a documented accessibility or contrast deficiency.
