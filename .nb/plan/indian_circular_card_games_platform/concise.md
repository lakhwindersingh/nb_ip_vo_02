---
plan_id: indian_circular_card_games_platform
name: Indian Circular Card Games Platform (Chakra)
version: 1.1.0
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
  - plan_id: master_android_assistant_app_actions_foundation
  - plan_id: master_cross_platform_voice_ui_design_system
  - plan_id: master_neutron_binary_look_and_feel_standard
  - plan_id: master_siri_ai_app_intents_foundation
  successors: []
  emits:
    capabilities: [comfy_cloud_circular_card_and_suit_assets, dashabatar_10_suit_avatar_tas_engine, day_night_and_time_of_day_lead_resolver, dual_pip_ranking_ekka_daheli_validator, hukm_commanding_card_ai_opponent, indian_circular_card_catalog_and_variants, mughal_8_suit_ganjifa_trick_engine, odishan_ganjapa_12_to_24_suit_engine]
    specs: []
---

# Chakra — Indian Circular Card Games Platform (Concise Plan)

## 1. Scope & Historical Sources
**Chakra** (by Neutron Binary) implements **16 traditional Indian circular card games and regional variants** derived from:
- [Dashabatar Cards](https://en.wikipedia.org/wiki/Dashabatar_Cards) (Bishnupur, West Bengal — 120-card 10-avatar *Dashabatar Taash* / *Avatar Tas*)
- [Ganjapa](https://en.wikipedia.org/wiki/Ganjapa) (Odisha / Raghurajpur Pattachitra — 8, 10, 12, 16, and 24-suit variants)
- [Ganjifa](https://en.wikipedia.org/wiki/Ganjifa) (Mughal 96-card 8-suit court decks, Sawantwadi, Mysore *Chad*, and regional variants)

## 2. Derived Card Anatomy, Rules & Win/Loss
- **12 Cards per Suit**: **Mir / Raja** (King, 12), **Wazir / Pradhan** (Minister, 11), and **10 numeral pips (`1–10`)**.
- **Dual Pip Polarity (`▲` vs `▼`)**: Strong / *Daheli* suits rank `10 > ... > 1` while Weak / *Ekka* suits rank `1 > ... > 10`, with explicit `▲`/`▼` polarity markers on every card.
- **Opening Leads**: Mughal Day (*Surkh Mir*) vs Night (*Safed Mir*); Dashabatar time/weather leads (*Rama*, *Narasimha*, *Matsya*, *Kurma*).
- **Win Scenarios**: Trick majority (`> 50%` tricks), partnership trick majority (`chaukas_ganjifa`), or **Hukm Sweep** (holding all remaining commanding cards).
- **Loss Scenarios**: Opponent trick majority or **5-Mistake Rule Guard (`5/5`)** from illegal revokes.

## 3. AI Opponents & Compute Assistance
- **AI (`HukmCommandEngine`)**: Tracks all played cards via bitmask, infers opponent suit voids, leads *Hukms*, wins tricks economically, and sloughs from Weak suits.
- **Compute Assistance**: Legal-play dimming, *Hukm* crown badges, `▲`/`▼` polarity reminders, and a **10-Hint Coach**.

## 4. Strict Comfy Cloud Prompting & Standardized Look & Feel
- Locked Flux prompt grammar (`CARD_THUMB_ENV`, `SUIT_EMBLEM_ENV`, `CIRCULAR_CARD_FRAME_ENV`) + strict negative prompt + `#FFFFFF` flood-fill `RGBA` transparent PNG post-processing.
- Aligns with `master/neutron-binary-app-look-and-feel-standard` (white/grey striped list cards, Marble/Sandalwood/Jade themes, structured Rules & History, liability-hardened Privacy & Disclaimers, Neutron Binary icon & horizontal logo).

## Accessibility, Responsive Layout & Appearance Gate
- Keep controls at least `44pt` on iOS and `48dp` on Android; preserve a usable card selection target in compact hand layouts.
- Give cards, turns, seats, and actions meaningful VoiceOver/TalkBack names and values, including suit, rank, polarity, legality, and selected state; do not rely on suit color alone.
- Support larger text, compact/regular devices, and high-contrast appearances; wrap or scroll seats and actions instead of shrinking labels or clipping controls.
- Fit circular table and hand layouts to available space without distorting card artwork; verify representative games in light, dark, and increased-contrast modes.
- Reuse existing card and board artwork when it remains legible; generate replacements only for a documented contrast or clarity deficiency.
