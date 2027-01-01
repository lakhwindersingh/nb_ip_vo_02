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

# Chakra — Indian Card Games Platform (Detailed Plan)

## 1. Goal and boundaries
Chakra has 20 playable catalog entries. The existing 16 Ganjifa-themed entries remain supported; this plan does not assert that they are 16 distinct, independently documented historical games. The expansion adds four distinct standard-deck rule families, with regional variation and source limitations made explicit in the in-app guides.

The four additions are local practice games against computer opponents. Teen Patti and Paplu expose no real-money wagering or cash-value prizes. Existing Ganjifa rules, round handling, P2P behavior, themes, and artwork remain unchanged.

## 2. Historical sources and playable conventions

### Teen Patti (Practice)
- Source: [Pagat — Teen Patti](https://www.pagat.com/vying/teen_patti.html).
- Deal three cards per seat from a 52-card pack. Evaluate Trail, straight run in one suit, normal run, Colour, Pair, then High Card; A-2-3 is the highest run and 2-A-K is invalid.
- Chakra simplifies the betting procedure to fixed simulated contributions, a maximum of three circuits, fold, and showdown. Equal hands share the simulated pot; traditional ties may use the player who did not pay for the show. No points have cash value.

### Indian Rummy / Paplu
- Source: [Pagat — Indian Rummy: Paplu](https://www.pagat.com/rummy/indian.html).
- Use two 52-card packs plus one printed joker per pack (106 cards). Deal 13 to each of four seats, show a wild-rank indicator, and begin a face-up discard pile. If the indicator is a printed joker, Chakra selects the cited variation that makes Aces wild.
- Draw one from stock or discard and discard one. A picked-up discard cannot be discarded immediately. A valid 13-card declaration partitions the hand into combinations with at least two runs and at least one straight/pure run; a set uses same-rank cards of different suits. If the stock ends by the end of the last-stock turn without a declaration, the hand is void.
- Chakra uses simulated local play only; it does not implement the source's money/points settlement or packing penalties.

### Court Piece / Rang
- Source: [Pagat — Court Piece / Rang](https://www.pagat.com/whist/rang.html).
- Four seats form two opposite-seat teams. Deal in batches of five, four, and four; the caller chooses trump from their first five cards. Players follow suit when able; the highest trump or otherwise the highest led-suit card wins. Seven of thirteen tricks wins the practice deal.
- This implementation records a single-deal result and does not implement consecutive-deal court scoring or revoke penalties.

### Mendikot
- Source: [Pagat — Mendikot](https://www.pagat.com/pointtrk/mendikot.html). The source describes regional alternatives and notes that its rules may be incomplete.
- Four seats form opposite-seat teams and receive batches of five, four, and four. Chakra shows a random card to set trump, returns that card to the pack, shuffles, and then deals. Players follow suit when able.
- A team taking three or four tens wins; if the tens split two-two, seven or more tricks decides. The app treats this as one practice deal.

## 3. Existing catalog and engine boundary
- Preserve the existing Ganjifa catalog IDs, catalog artwork, circular-card rendering, match settings, P2P protocol, and `HukmCommandEngine` behavior.
- The 16 existing IDs are catalog modes: `mughal_ganjifa_day_night`, `chaukas_ganjifa`, `teen_pani_ganjifa`, `sawantwadi_ganjifa`, `dashabatar_avatar_tas`, `dashabatar_duel_1v1`, `dashabatar_time_lead`, `navaratna_9_suit`, `atharangi_ganjapa`, `dasarangi_ganjapa`, `bararangi_ganjapa`, `solahrangi_navagraha`, `mysore_chad_ganjifa`, `ramayana_ganjapa`, `krishnalila_ganjapa`, and `naksha_ganjifa`.
- Route new game mechanics through `IndianCardGameEntry.mechanic`; standard-deck rules live in `ModernIndianCardEngines.swift`, independently of circular Ganjifa card identity.
- Standard deck IDs remain unique across packs and jokers. Seeded deals are deterministic. Trick scoring validates seat/card-count inputs; Paplu declaration requires 13 unique cards and a non-overlapping meld partition.

## 4. Shared UI, card artwork, and accessibility
- `ChakraGameHostView` dispatches the four mechanics to distinct SwiftUI game flows while the original Ganjifa flow remains unchanged.
- `ChakraStandardCardFaceView` supplies one scalable, appearance-aware face/back treatment to Teen Patti, Paplu, Court Piece, and Mendikot. `ChakraCatalogArtwork` uses a shared vector medallion language for their catalog entries; existing Ganjifa card and game art is preserved.
- Card faces keep rank and suit symbols visible in light/dark and increased-contrast settings. Interactive cards expose rank, suit, selection, legality, and seat state to VoiceOver; decorative art is hidden from the accessibility tree.
- Controls retain usable touch targets and scroll rather than clip in compact layouts. Use Comfy Cloud only if existing artwork or code-drawn assets cannot meet a documented need; this expansion requires no new generation job.
- Rules & History shows clickable sources and identifies Chakra-specific rule choices. Keep the no-real-money disclosure visible on Teen Patti and Paplu screens.

## 5. Verification
- `swift test --package-path workplace/modules/indian_card_games_platform` covers the 20-entry unique catalog, seeded deals, 52/106-card deck sizes, follow-suit/trump winners, Court Piece and Mendikot scoring, Teen Patti category/tie ordering, and Paplu valid/invalid declarations and discard exclusion.
- Build `ChakraApp` for iOS Simulator, launch representative new games, and inspect compact/regular layouts and light/dark appearance where the simulator is available.
- Validate all four source links are exposed by the catalog guides, asset references resolve, and `git diff --check` passes.

## Look & Feel v2.0.0, ComfyUI Normalization & Gameplay Enhancements
- **Color Mode Parity**: Light (`#F7F5F0` / `#FFFFFF` / `#0F4C81` / `#D97706`), Dark (`#0B0E14` / `#151A24` / `#38BDF8` / `#FBBF24`), and High-Contrast AAA (`#FFFFFF` / `#000000`, `>= 7.0:1`, Material You dynamic color disabled in AAA).
- **ComfyUI Asset Grammar & Backdrop Normalization**: Generates Light/Dark banners, adaptive icons, and per-game/in-game sprites via Comfy Cloud (`flux1-dev.safetensors`) or local ComfyUI (`sd_xl_base_1.0.safetensors`) with deterministic Pillow/CoreGraphics fallback, locked `45°` isometric `62%` framing, and `#0B0E14` radial backdrop normalization.
- **3D Surfaces & Gameplay Guards**: `36pt/dp` Primary, `32pt/dp` Secondary/Toggle, and `36–38pt/dp` Keypad 3D frosted-glass buttons (`3.5pt/dp` lip, `2.5pt/dp` spring press); `Dokus3DBoardModifier` / `Dokus3DTileModifier`; `DokusStripedCardChrome` across all list, rules, and legal views; `10`-hint per-game cap; `5`-mistake / illegal-move loss guard; `TimelineView`-isolated timers; level/difficulty-switch re-randomization; and automatic StoreKit 2 / Play Billing v7 Pro activation.

## Privacy, Legal Disclaimers & Regulatory Compliance
- **Capability-Driven Deduction (`master_digital_compliance_privacy_disclaimers_standard`)**: Translates registered hardware, network, monetization, and gameplay capabilities into offline-first native Privacy Policy, Disclaimers & Terms (EULA), App Store / Google Play Nutrition Labels (`Data Not Collected`), System Permission manifests, and Accessibility Statements rendered in `DokusStripedCardChrome`.
- **Domain Compliance Scope**: App Store Guideline 5.3 simulated card play (zero real-money gambling, wagers, or cashouts; virtual chips have zero cash value), clean-room cultural heritage attribution (Ganjifa/traditional decks), and on-device AI coaching advisory.
- **CI Legal Invariant Gate**: Automated unit tests verify 100% capability-to-legal coverage, clean-room public-domain compliance, and zero forbidden trademark or ungrounded telemetry claims.

## Accessibility, Responsive Layout & Appearance Gate
- Keep controls at least `44pt` on iOS and `48dp` on Android; provide VoiceOver/TalkBack-operable alternatives for drag-only or dense-cell interactions.
- Give interactive puzzle pieces, cells, cards, tokens, dials, and game-state changes meaningful names, values, and hints; do not rely on color alone for game state.
- Support Dynamic Type / larger text, compact/regular devices, and Light, Dark, and High-Contrast AAA (`>= 7.0:1`) appearances without clipping action rows or instructions.
- Size boards to available space while preserving aspect ratios and artwork; verify representative game families across Light, Dark, and increased-contrast modes.
- Reuse existing artwork when it remains clear across themes; generate new assets only for a documented accessibility or contrast deficiency.
