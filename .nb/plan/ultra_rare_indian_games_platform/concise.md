---
plan_id: ultra_rare_indian_games_platform
name: Ultra-Rare Indian Heritage Board Games Platform (PasaCowrie Expansion)
version: 1.1.0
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
  layer: 2
  predecessors:
  - plan_id: boardless_p2p_tabletop_platform
  - plan_id: indian_heritage_board_and_war_games_platform
  - plan_id: master_digital_compliance_privacy_disclaimers_standard
  - plan_id: master_neutron_binary_look_and_feel_standard
  successors: []
  emits:
    capabilities: [capability_driven_privacy_and_disclaimers, classical_ashtapada_twin_stacking_engine, comfyui_flux_radial_backdrop_asset_pipeline, dadu_bohra_team_race_and_king_reset_engine, ellora_cave_nard_backgammon_engine, four_row_mahabalipuram_pallanguzhi_engine, kattam_vilayattu_dynamic_shift_alignment_engine, nakshatra_vilayattu_pentagram_star_engine, neutron_binary_3d_glass_look_and_feel, pancha_keliya_bent_track_race_engine, panchi_vimana_stepped_pyramid_engine, procedural_stone_basalt_granite_metal_shaders, sectarian_gyan_chaupar_cosmic_overshoot_engine, solah_seedhi_37_node_war_game_engine, tablan_boustrophedon_race_engine, wcag_2_2_aaa_accessible_legal_and_game_ui]
    specs: []
---

# Ultra-Rare Indian Heritage Board Games Platform (Concise Plan)

## 1. Executive Summary
This domain plan extends **PasaCowrie** (`indian_games_platform`) and **RoomBoard** (`boardless_p2p_tabletop_platform`) with **13 ultra-rare, temple-carved, archaeological, and regional Indian board games** reverse-engineered from temple floor etchings, rock petroglyphs, and community manuscripts.

## 2. 13-Game Catalog Across 3 Volumes

### Volume I: Temple-Carved & Archaeological Games
1. **Tablan (Taabla)** — $4 \times 12$ grid (48 squares), 12v12 pegs, binary stick dice (*Taabla Kocchu*), Duga opening rule, split moves (`1+1`, `4+4`, `6+6`), and sequential finish zone filling.
2. **Pancha Keliya** — 31-space serpent track with 5 corner Castles (`X`), 3 pieces/player, 6 cowrie shells, exact-overshoot exit.
3. **Nakshatra Vilayattu / Panch Kone** — 5-pointed star (10 nodes), Mode A: Solitaire (9 counters), Mode B: Competitive Duel (4v4 drop and shift/capture).
4. **Classical Ashtapada & Dashapada** — Buddhist-era $8 \times 8$ uncheckered grid with 16 Castle sanctuaries (`X`), Keep at `d4, e4, d5, e5`, Twin-stacking (*Jodi*) immunity, spiral race, Keep bear-off on 1.
5. **Four-Row Pallanguzhi** — Mahabalipuram Shore Temple 4-tier 28-pit mancala, 112 tamarind seeds, boustrophedon relay sowing, opposite-row captures, 4-seed *Pasu* claims.

### Volume II: Regional & Community Tabletop Rarities
6. **Dadu** — Gujarati Dawoodi Bohra 42-square continuous serpentine track (7 segments of 6), 8 Pawns + 1 King per team (4–16 players in 2 teams), 5 cowries, bodyguard stacking, King-kill board wipes, Blood-Gate entry.
7. **Solah Seedhi (Sixteen Sepoys)** — Kolhapur Mahalakshmi Temple 37-node tactical graph ($5 \times 5$ Alquerque grid + 2 triangular wings), 16v16 pieces, straight-line jumps, mandatory multi-jump chains, 30-ply anti-stall.
8. **Kattam Vilayattu (Siru Kattam / Periya Kattam)** — Ancient Tamil Nadu $3 \times 3$ or $4 \times 4$ webbed grid, Drop Phase followed by dynamic Shift Phase (zero draws).
9. **Panchi (Vimana)** — 5-tier stepped pyramid mimicking temple spire (*Vimana*), 5 chariot tokens, 6 cowries, tier portal locks, summiting *Kalasha*.
10. **Early Indian Backgammon / Nard** — Ellora Cave 21 Shiva-Parvati reliefs, 2 rows of 12 points (24 points), 15 counters per player, 2 cubical dice, hitting lone *blotts* to bar, bearing off.

### Volume III: Sectarian Cosmic Boards of Gyan Chaupar
11. **Vaishnava Gyan Chaupar** — $8 \times 9$ grid (72 squares), 10 virtue ladders, 10 vice snakes, Vaikuntha at Sq 68, Cosmic Overshoot into ego-traps (`Sq 70, 71, 72`).
12. **Jain Gyan Chaupar** — 84 cells mapped into cosmic person silhouette (*Lokapurusha*), traversing 14 *Gunasthanas* to *Siddhashila*.
13. **Sufi Gyan Chaupar (*Shatranj al-Arifin*)** — 360-station celestial chart ($18 \times 20$ or mandala), journey across *Nasut*, *Malakut*, and *Jabarut* to divine union (*Fana/Baqa*).

## 3. Master Comparison & Asset Matrix

| Game | Players | Board Topology | Pieces | Randomizer | Primary Skill / Mechanic |
| :--- | :---: | :--- | :---: | :---: | :--- |
| **Tablan (Taabla)** | 2 | $4 \times 12$ grid (48 squares) | 12 vs. 12 | 4 Stick Dice (*Taabla Kocchu*) | Boustrophedon race, Duga opening, split rolls, running fight. |
| **Solah Seedhi** | 2 | $5 \times 5$ grid + 2 triangles (37 nodes) | 16 vs. 16 | None (Deterministic) | Network line movement, mandatory chain-jump captures, 30-ply anti-stall. |
| **Ashtapada** | 2–4 | $8 \times 8$ grid + 16 `X` Castles | 4 per player | 4 Cowrie shells | Twin-piece (*Jodi*) stacking & immunity, spiral track, Keep bear-off. |
| **Pancha Keliya** | 2 | 31-space bent track + 5 `X` corners | 3 vs. 3 | 6 Cowrie shells | Exact-overshoot exit, corner sanctuaries, bonus-roll entries. |
| **Dadu** | 4–16 (2 teams) | 42-space serpentine (7 $\times$ 6 segments) | 8 Pawns + 1 King / team | 5 Cowrie shells | Team alliance resource sharing, bodyguard stacking, King-kill board wipes. |
| **Nakshatra Vilayattu** | 1 or 2 | 5-pointed star (10 nodes) | 9 (Solo) / 4v4 (Duel) | None (Deterministic) | Straight-line peg jumping, drop-then-shift competitive duel. |
| **Kattam Vilayattu** | 2 | $3 \times 3$ or $4 \times 4$ webbed grid | 3v3 or 4v4 | None (Deterministic) | Drop Phase followed by dynamic Shift Phase (zero draws). |
| **Gyan Chaupar (72)** | 2–6 | $8 \times 9$ grid (72 squares) | 1 per player | 4-sided *Pasha* or D6 | Push-your-luck karmic overshoot around Sq 68 (*Vaikuntha*). |

## Look & Feel v2.0.0 & Newer Game Enhancements
- **Cross-Platform Design & ComfyUI v2.0**: Inherits `master_neutron_binary_look_and_feel_standard` (`v2.0.0`) — Light (`#F7F5F0`), Dark (`#0B0E14`), and High-Contrast AAA (`>= 7.0:1`, Material You disabled in AAA); ComfyUI `flux1-dev.safetensors` / `sd_xl_base_1.0.safetensors` (with deterministic Pillow/CoreGraphics fallback) using Uniform Asset Grammar (`45°` isometric, `62%` framing) and `#0B0E14` radial backdrop normalization.
- **3D Frosted Glass & Gameplay UX**: `1.5s` splash, `54pt/dp` `TabBanner`, `36pt/dp` & `32pt/dp` 3D frosted-glass buttons (`3.5pt/dp` extruded lip, `2.5pt/dp` spring press), `DokusStripedCardChrome` across Discover, Play, Rules & Coach, Privacy Policy, and Disclaimers & Terms, `10`-hint cap, `5`-mistake/rule-check guard, `TimelineView`-isolated timers, difficulty-switch board re-randomization, and automatic StoreKit 2 / Play Billing v7 Pro activation.

## Privacy, Disclaimers & Regulatory Compliance
- Inherits `master_digital_compliance_privacy_disclaimers_standard` (`v1.0.0`): capability-driven legal deduction, on-device sandbox & zero telemetry (`Data Not Collected`), offline-first `DokusStripedCardChrome` legal cards, StoreKit 2 / Play Billing v7 Family Sharing terms, and automated CI legal invariant tests.
- **Domain-Specific Warranties**: App Store Guideline 5.3 simulated heritage play (zero real-money wagering), clean-room historical & regional Indian game attribution, local P2P LAN isolation, and on-device AI coach advisory.

## Accessibility, Responsive Layout & Appearance Gate
- Keep controls at least `44pt` on iOS and `48dp` on Android; provide VoiceOver/TalkBack-operable alternatives for drag-only or dense-cell interactions.
- Give interactive puzzle pieces, cells, cards, tokens, dials, and game-state changes meaningful names, values, and hints; do not rely on color alone for game state.
- Support Dynamic Type / larger text, compact/regular devices, and Light, Dark, and High-Contrast AAA (`>= 7.0:1`) appearances without clipping action rows or instructions.
- Size boards to available space while preserving aspect ratios and artwork; verify representative game families across Light, Dark, and increased-contrast modes.
- Reuse existing artwork when it remains clear across themes; generate new assets only for a documented accessibility or contrast deficiency.
