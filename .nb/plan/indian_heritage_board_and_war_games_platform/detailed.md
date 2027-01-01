---
plan_id: indian_heritage_board_and_war_games_platform
name: Indian Heritage Board & War Games Platform (Varga)
version: 1.1.0
status: planned
owner: percipience-domain-apps
maturity:
  stage: SPECIFICATION
  implementation_status: planned
  test_coverage: 0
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
  - plan_id: master_digital_compliance_privacy_disclaimers_standard
  - plan_id: master_neutron_binary_look_and_feel_standard
  - plan_id: master_siri_ai_app_intents_foundation
  successors: [arbigent_physical_device_testing_platform, ultra_rare_indian_games_platform]
  emits:
    capabilities: [asymmetric_tiger_goat_crow_hunt_engine, capability_driven_privacy_and_disclaimers, chaturanga_and_ashtapada_strategy_engine, comfy_cloud_indian_heritage_3d_assets, comfyui_flux_radial_backdrop_asset_pipeline, cowrie_race_mancala_and_karma_engine, historical_evidence_and_rule_reconstruction_ledger, indian_board_and_war_games_catalog, indian_war_games_leap_capture_engine, minimax_alpha_beta_ai_opponent_and_10_hint_coach, neutron_binary_3d_glass_look_and_feel, wcag_2_2_aaa_accessible_legal_and_game_ui]
    specs: []
---

# Indian Heritage Board & War Games Platform (Varga) — Detailed Plan

## 1. Historical Rule-Deduction Methodology
Many traditional Indian folk and ancient games lack a single codified rulebook. For every game, **Varga** documents:
- **Historical Evidence**: Primary geometry and opening setup recorded in ethnographic/historical sources.
- **Ambiguity / Missing Rules**: Where sources omit edge cases (e.g., whether a captured piece ends the turn or chains, whether circular arcs allow jumps, or how *Ashtapada* castles function).
- **Deduced Playable Rule**: Common-sense, balanced, deadlock-free rules verified via automated self-play simulations (`0` infinite loops, `> 95%` decisive termination).

---

## 2. Category 1: Indian War Games (Alquerque & Concentric-Circle Leap-Capture)
*Shared Historical Evidence*: All 6 games fill every board intersection at start **except the single center vertex**, forcing Player 1's opening move into the center and triggering an immediate capture by Player 2.

| # | ID | Game & Origin | Historical Board & Setup | Historical Ambiguities | Deduced Playable Rules |
| :--- | :--- | :--- | :--- | :--- | :--- |
| 1 | `lau_kata_kati` | **Lau Kata Kati** (Lower Bengal) | Two joined triangles meeting at a central apex (`9` pieces/side, `19` points). | Whether multiple consecutive jumps are allowed in one turn. | Step 1 along any line to empty neighbor, or jump over 1 adjacent enemy along a straight line into empty point; **chained multi-jumps allowed & optional**; win by capturing all enemy pieces or stalemating opponent. |
| 2 | `dash_guti` | **Dash-guti** (Central Provinces) | Modified triangular/bow-tie grid (`10` pieces/side, `21` points). | Exact diagonal edge connectivity on outer wings. | Full symmetric edge graph connecting apexes and base chords; single-step or straight-line leap capture; chained leaps allowed. |
| 3 | `egara_guti` | **Egara-guti** (Central Provinces) | Connected dual-triangle lattice with internal cross-lines (`11` pieces/side, `23` points). | Tie-breaking when both players drop to 1 piece. | If both players drop to `1` piece with no capture in `20` plies, declare draw (preventing endless chase); otherwise capture-all or stalemate wins. |
| 4 | `pretwa` | **Pretwa** (Bihar) | `3` concentric circles divided by `3` diameters (`6` spokes, `19` points: `18` pieces + center). | Whether leaps may curve along a circular ring or only travel straight along diameters. | **Common-sense consensus**: single steps allowed along both circular arcs and radial diameters; **captures occur along straight radial diameters AND contiguous 3-point arcs** (toggled via Historical Variant setting). |
| 5 | `gol_skuish` | **Gol-skuish** (Central Provinces) | Large concentric-circle board (`4`–`7` rings, `6` or `8` spokes; `42+` points). | Ring-to-ring capture rules at outer perimeter. | Generalized `Pretwa` engine with `4` concentric rings × `6` spokes (`24` pieces/side + center); radial + arc steps, chained leap captures, `30`-ply non-capture draw guard. |
| 6 | `terhuchu` | **Terhüchü** (Nagaland) | `5×5` Alquerque grid with `4` triangular wings (`18` pieces/side). | Wing-entry restrictions. | Standard Alquerque orthogonal + diagonal lines across `5×5` core and attached triangles; orthogonal/diagonal leap captures with optional multi-jump chaining. |

---

## 3. Category 2: Asymmetric Hunt Games (Tiger, Goat & Crow)

| # | ID | Game & Origin | Historical Evidence & Setup | Ambiguities & Deduced Rules |
| :--- | :--- | :--- | :--- | :--- |
| 7 | `aadu_puli_aattam` | **Aadu Puli Aattam / Sher-bakar** (Tamil Nadu / Pan-India) | `3` Tigers vs `15` Goats on a `23`-point triangular-apex board. | **Phase 1**: Goats drop 1/turn while Tigers move 1 step or leap-capture 1 Goat along a straight line. **Phase 2**: Once all `15` Goats are placed, Goats slide 1 step. Goats cannot jump. Tigers win by capturing `5` Goats (impossible for remaining 10 to trap 3 Tigers); Goats win by immobilizing all `3` Tigers. |
| 8 | `bagh_bandhi` | **Bagh-Bandhi** (Bengal) | `2` Tigers vs `20` Goats on `5×5` Alquerque grid (Goats stacked in groups of `5` at 4 points). | Stacked Goats move only the top piece from a stack (`>0`); Tigers may leap-capture a **single** Goat or top Goat of a stack; Tigers win by capturing all `20` (or `16` in fast mode); Goats win by blocking both Tigers. |
| 9 | `kaooa` | **Kaooa** (India) | `1` Vulture vs `7` Crows on a 5-pointed pentagram star (`10` intersections). | Vulture starts on any point; Crows drop 1/turn then slide; Vulture steps 1 or leaps over 1 Crow along star lines. Vulture wins by capturing `4` Crows; Crows win by trapping Vulture. |

---

## 4. Category 3: Chaturanga & Alignment Strategy

| # | ID | Game & Origin | Historical Evidence & Ambiguities | Deduced Playable Rules |
| :--- | :--- | :--- | :--- | :--- |
| 10 | `chaturanga` | **Chaturanga** (Gupta Empire, ~6th c. CE) | `8×8` Ashtapada grid; Ratha (Rook), Ashva (Knight), Gaja (Elephant: 2-square diagonal leap OR 1 orthogonal + 4 diagonal), Mantri (1 diagonal), Raja (1 any), Padati (1 forward, no double-step, no en passant). | **Deduced Classical Rules**: Gaja leaps **2 squares diagonally** (jumping over intervening piece, historically *al-Fil*); Padati promotes to Mantri on 8th rank; **stalemate or bare king** (capturing all non-Raja pieces) wins in addition to checkmate! |
| 11 | `ashtapada` | **Ashtapada** (Vedic / Pre-Chaturanga) | `8×8` board with marked cross-cut "castle" squares; pre-dates Chaturanga; exact rules lost in antiquity. | **Reconstructed Race-Capture Rules** (per Murray/Bell): `4` pieces/player enter on opposite sides and race clockwise around outer track then inward spiral to center `(3,3)/(4,4)` using `4` cowrie-shell throws (`0–4`); marked **Castle squares** grant safe haven from capture; exact throw required to enter center. |
| 12 | `tant_fant` | **Tant Fant** (India) | `3×3` grid with diagonals (`3` pieces/player on opposite back rows). | Slide 1 piece along any line to empty neighbor; **win by forming 3-in-a-row outside your own starting row** (prevents instant turn-0 win). |

---

## 5. Category 4: Cross-Circle Race, Mancala & Karma

| # | ID | Game & Origin | Historical Evidence & Ambiguities | Deduced Playable Rules |
| :--- | :--- | :--- | :--- | :--- |
| 13 | `pachisi` | **Pachisi** (National Game of India) | Cross-shaped `4`-arm board with `6` or `7` cowrie shells (`25` = grace + extra turn) and **Charkoni** safe castles. | Each player controls `4` beehive pawns; `6`, `10`, `25` grant bonus roll and capture-entry; hitting opponent outside safe castles sends them to start and grants bonus turn; exact throw enters central *Charkoni*. |
| 14 | `chaupar` | **Chaupar / Chopat** (Mughal / Classical) | Played with two `4`-sided stick dice (*pasa*) instead of cowries; allows **jodi (stacked double-pieces)**. | Stacked pair moves together as an invulnerable unit unless hit by an opponent's stacked pair; exact stick-dice values (`1,2,5,6`) split across pawns or combined. |
| 15 | `dayakattai` | **Dayakattai** (Tamil Nadu) | `4`-player cross board using brass/wood 4-sided long dice (`Daya` = `1` unlocks entry). | Throwing `1` (*Dayam*) or `5`/`6`/`12` grants bonus roll; safe *malai* (mountain) squares protect pieces; inner home lane requires exact count. |
| 16 | `pallanguzhi` | **Pallanguzhi** (Tamil Nadu) | `2×7` (`14`-pit) wooden mancala board with `6` or `12` cowrie/tamarind seeds per pit. | Sow counter-clockwise; when last seed lands in a pit, pick up next pit's contents and continue (*relay sowing*); if next pit is empty, capture seeds in the pit **beyond** it; pits reaching `4` seeds (*Pasu*) are claimed by pit owner. |
| 17 | `gyan_chauper` | **Gyan Chauper (Moksha Patamu)** | `72`/`84`/`100`-square moral karma board (ladders = virtues, snakes = vices) leading to *Vaikuntha/Moksha*. | Authentic labeled virtue ladders & vice snakes with cowrie-shell throw; exact throw to reach *Moksha* (overshoot bounces or holds). |
| 18 | `carrom_strike` | **Carrom** (South Asia) | `4`-pocket square wooden board, `9` white + `9` black carrom men + `1` red **Queen** + heavy striker. | Physics-based drag-aim-and-flick striker; potting Queen requires immediate **cover** (potting own piece on same or next shot), otherwise Queen returns to center; foul (potting striker) returns 1 potted piece. |

---

## 6. AI Opponents, 10-Hint Coach, 5-Mistake Guard & Comfy Assets
- **AI Opponents & 10-Hint Coach**: Minimax with Alpha-Beta pruning (`depth 4–6`) for Indian War Games, Hunt Games, Tant Fant, and Chaturanga; Expectiminimax for cowrie/dice race games (`Pachisi`, `Chaupar`, `Dayakattai`, `Ashtapada`). Players get **10 AI optimal-move hints per game**.
- **5-Mistake Rule-Violation Guard**: Illegal moves (e.g., skipping mandatory capture in variant mode, moving stacked Goat illegally, placing Chaturanga piece into check, potting Queen without cover awareness) count toward `Mistakes: X / 5`.
- **Comfy Cloud "One Studio World" Assets**: Uses `cloud.comfy.org` (`flux1-dev.safetensors`) with `#0B0E14` backdrop normalization for `VargaAppIcon`, `VargaHeroBanner`, and all `18` `Game_<id>` thumbnails, plus **`RGBA` transparent-background PNGs** for all `InGame_*` pieces (`InGame_Tiger`, `InGame_Goat`, `InGame_Crow`, `InGame_Vulture`, `InGame_WarriorGold`, `InGame_WarriorSapphire`, `InGame_Raja`, `InGame_Cowrie`, `InGame_CarromStriker`, `InGame_TamarindSeed`).
- **Monetization**: 9 Free games (3 plays/day) + 9 Pro games, with automatic **StoreKit 2 / Play Billing v7** activation upon verified payment.

## 7. Verification Gates
- **Rule Self-Play Gate**: Automated `100`-game randomized self-play per engine verifying zero deadlocks, valid capture resolution, and decisive win/draw termination.
- **UI & Asset Gate**: `swift test` / Compose Roborazzi tests + `#0B0E14` backdrop uniformity check across all 18 games.

## Look & Feel v2.0.0, ComfyUI Normalization & Gameplay Enhancements
- **Color Mode Parity**: Light (`#F7F5F0` / `#FFFFFF` / `#0F4C81` / `#D97706`), Dark (`#0B0E14` / `#151A24` / `#38BDF8` / `#FBBF24`), and High-Contrast AAA (`#FFFFFF` / `#000000`, `>= 7.0:1`, Material You dynamic color disabled in AAA).
- **ComfyUI Asset Grammar & Backdrop Normalization**: Generates Light/Dark banners, adaptive icons, and per-game/in-game sprites via Comfy Cloud (`flux1-dev.safetensors`) or local ComfyUI (`sd_xl_base_1.0.safetensors`) with deterministic Pillow/CoreGraphics fallback, locked `45°` isometric `62%` framing, and `#0B0E14` radial backdrop normalization.
- **3D Surfaces & Gameplay Guards**: `36pt/dp` Primary, `32pt/dp` Secondary/Toggle, and `36–38pt/dp` Keypad 3D frosted-glass buttons (`3.5pt/dp` lip, `2.5pt/dp` spring press); `Dokus3DBoardModifier` / `Dokus3DTileModifier`; `DokusStripedCardChrome` across all list, rules, and legal views; `10`-hint per-game cap; `5`-mistake / illegal-move loss guard; `TimelineView`-isolated timers; level/difficulty-switch re-randomization; and automatic StoreKit 2 / Play Billing v7 Pro activation.

## Privacy, Legal Disclaimers & Regulatory Compliance
- **Capability-Driven Deduction (`master_digital_compliance_privacy_disclaimers_standard`)**: Translates registered hardware, network, monetization, and gameplay capabilities into offline-first native Privacy Policy, Disclaimers & Terms (EULA), App Store / Google Play Nutrition Labels (`Data Not Collected`), System Permission manifests, and Accessibility Statements rendered in `DokusStripedCardChrome`.
- **Domain Compliance Scope**: App Store Guideline 5.3 simulated board/dice play (zero real-money wagering), clean-room cultural heritage & public-domain attribution (Pachisi, Chaupar, Moksha Patam, Ashtapada, Bagha-Chal), and on-device AI opponent/coach advisory.
- **CI Legal Invariant Gate**: Automated unit tests verify 100% capability-to-legal coverage, clean-room public-domain compliance, and zero forbidden trademark or ungrounded telemetry claims.

## Accessibility, Responsive Layout & Appearance Gate
- Keep controls at least `44pt` on iOS and `48dp` on Android; provide VoiceOver/TalkBack-operable alternatives for drag-only or dense-cell interactions.
- Give interactive puzzle pieces, cells, cards, tokens, dials, and game-state changes meaningful names, values, and hints; do not rely on color alone for game state.
- Support Dynamic Type / larger text, compact/regular devices, and Light, Dark, and High-Contrast AAA (`>= 7.0:1`) appearances without clipping action rows or instructions.
- Size boards to available space while preserving aspect ratios and artwork; verify representative game families across Light, Dark, and increased-contrast modes.
- Reuse existing artwork when it remains clear across themes; generate new assets only for a documented accessibility or contrast deficiency.
