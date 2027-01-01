---
plan_id: crossword_and_word_hunt_platform
name: Copyright-Safe Crossword & Word-Hunt Platform (LexiconForge)
version: 1.2.0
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
  successors: []
  emits:
    capabilities: [ada_wcag_22_aa_senior_friendly_assets_and_assistive_controls, advanced_constraint_crossword_variants_engine, capability_driven_privacy_and_disclaimers, clean_room_public_domain_lexicon_and_clue_engine, comfy_cloud_minimalist_editorial_boards_and_tiles, comfyui_flux_radial_backdrop_asset_pipeline, device_adaptive_ipad_iphone_layouts_and_widgets, fifteen_crossword_grid_variants_engine, free_and_pro_storekit_tier_entitlements, haptics_accessibility_and_voice_intents, memory_mapped_trie_performance_and_boundary_invariants, neutron_binary_3d_glass_look_and_feel, on_device_apple_ai_nl_and_foundation_models_coaching, spring_and_canvas_animated_interactions, ten_word_hunt_and_letter_path_engine, wcag_2_2_aaa_accessible_legal_and_game_ui]
    specs: []
---

# LexiconForge — Copyright-Safe Crossword & Word-Hunt Platform (Concise Plan)

## Objective
Deliver **LexiconForge** (by **Neutron Binary**), a 30-game crossword, word-hunt, and family-workshop platform for iOS and Android strictly grounded in **public-domain word mechanics**, **original in-house clue sets**, and **non-trademarked titles** (never referencing *Scrabble*, *Boggle*, *Wordle*, or *Strands*).

## 30-Game Catalog

### 1. Crossword-Style Grid Games (15 Games)
1. **American Symmetrical Crossword** (`american_crossword`) — 180° rotational symmetry; every cell checked both Across & Down.
2. **Cryptic Wordplay Crossword** (`cryptic_crossword`) — Original clues pairing straight definition + clean wordplay indicator (anagram, hidden word, reversal).
3. **British-Style Lattice Crossword** (`lattice_crossword`) — Classic lattice geometry with fewer intersections (~50% checked letters) + rich clue solving.
4. **Quote Acrostic Grid** (`acrostic_quote`) — Solved clue answers map by cell number into a public-domain quotation grid.
5. **Scandinavian Arrowword** (`arrowword_scandi`) — Compact grid embedding short clues + directional arrows directly inside divider cells.
6. **Fill-In Criss-Cross** (`criss_cross_fill_in`) — Blank interlocking grid paired with a length-sorted word bank and zero clues.
7. **Cipher Codeword 1–26** (`cipher_codeword`) — Clueless grid mapping numbers `1–26` uniquely to A–Z with starter seed letters.
8. **Diagramless Mystery Grid** (`diagramless_grid`) — Fixed grid bounds where players toggle black block squares themselves as answers emerge.
9. **Skeleton Numberless Grid** (`skeleton_crossword`) — Given black/white grid + unnumbered clues; deduce starting coordinates and numbering.
10. **Spiral & Cross Lattice** (`spiral_crossword`) — Continuous inward-winding spiral path intersecting standard Across/Down words.
11. **Rebus Relay Crossword** (`rebus_relay_crossword`) — One explicitly marked square stores a multi-letter token shared by crossing answers; token entry is separate from ordinary single-letter input.
12. **Meta-Key Crossword** (`meta_key_crossword`) — Solve four clued theme answers, extract stated 1-based positions in order, then answer a final meta clue with the resulting key.
13. **Twin-Grid Interlock** (`twin_grid_interlock`) — Solve two compact crosswords whose two named bridge answers are shared verbatim; either grid constrains the other through checked crossings.
14. **Word-Square Cross** (`word_square_cross`) — Fill a square so every row and column is a clued dictionary word; stage puzzles use solver-verified, deterministic word squares.
15. **Chain-Link Crossword** (`chain_link_crossword`) — Solve three linked theme entries crossing ordinary clues; each adjacent pair obeys its explicitly stated single-letter insertion, deletion, or substitution rule.

### 2. Word Hunt & Letter-Connection Games (10 Games)
16. **Classic 8-Way Word Search** (`classic_word_search`) — Horizontal, vertical, diagonal, forward/reverse word search with crisp snap-line tracing.
17. **Theme Path Weave** (`theme_path_weave`) — Twisting non-overlapping theme paths consuming 100% of grid letters plus a spanning anchor word.
18. **Adjacent Letter Rush** (`boggle_adjacent_rush`) — 4×4 / 5×5 timed adjacent-letter trace rush with word-length scoring tiers.
19. **Target Letter Wheel** (`target_letter_wheel`) — Circular letter wheel requiring 1 mandatory center letter in every word + pangram bonus.
20. **One-Step Word Ladder** (`word_ladder`) — Transform Start word to Target word changing 1 letter per valid intermediate rung.
21. **Anagram Twist Hunt** (`anagram_pangram_hunt`) — 6–8 scrambled letter tiles; uncover 3+ letter sub-words and the full-length pangram.
22. **End-Link Word Chain** (`shiritori_word_chain`) — Sequential chain where each entry starts with the previous word's final letter(s).
23. **Hidden Passage Scan** (`hidden_passage_hunt`) — Clean micro-prose paragraph concealing target words spanning word boundaries.
24. **Perimeter Side-Hop** (`perimeter_chain_box`) — Four-sided letter square chaining consecutive letters across *different* sides to exhaust all perimeter letters.
25. **EchoWord Deduction Grid** (`logic_word_deduction`) — Classic 5-letter logic deduction with exact-position (Gold) vs. present-misplaced (Sapphire) peg feedback.

### 3. Family & Intergenerational Workshop (5 Games)
26. **Story Loom** (`story_loom_blanks`) — Fill story blanks from a clean-room word bank and listen to the completed passage.
27. **Syllable Bloom** (`syllable_bloom_builder`) — Assemble themed words from syllable tiles.
28. **Rhyme & Sound Twins** (`sound_twin_echo`) — Match unambiguous phonetic rhyme pairs.
29. **Compass Word Trail** (`compass_word_maze`) — Navigate a letter-gem maze with direct neighbor taps or directional controls.
30. **Picture Clue Rebus** (`picture_rebus_forge`) — Combine two pictographs into a compound word using a letter rack.

## Core Platform Pillars
- **Copyright-Safe IP & Original Content**: Public-domain grids/rules only; curated offline word list + original Neutron Binary clue authoring + historical public-domain quotes.
- **Minimalist Comfy Cloud Boards (ADA / Senior-Tuned)**: Matte, low-noise paper/stone surfaces (`BoardTex_EditorialIvory`, `BoardTex_MidnightInk`, `BoardTex_EspressoLinen`, `BoardTex_SageLibrary`) with zero texture clutter behind letters, AAA (`≥ 7:1`) letter-tile contrast, distinct embossed colorblind-safe tile shapes (`✓` Gold, `≈` Sapphire, `✕` Crimson), and large legible clue numbers.
- **ADA & Senior Citizen Ergonomics (WCAG 2.2 AA)**: **`≥ 48 × 48 pt`** tap targets, **Dynamic Type (up to AX3)** + dedicated **Large Print Mode**, **Tap-or-Drag** fallback (no mandatory finger-dragging for tremors), **Untimed Comfort Mode** toggle on timed hunts, labeled buttons (never icon-only), full **VoiceOver + Rotor** cell announcements, and `@Environment(\.accessibilityReduceMotion)` calm transitions.
- **Animated Interactions (`ReduceMotion`-Aware)**: Spring tile pops, row-by-row 3D card-flip reveals (`EchoWord`), smooth `Canvas` trace ribbons, shuffle rearrangements, and gentle invalid-word shakes.
- **Free & Pro Tiering (StoreKit 2)**: Preserve the original **17 free + 8 Pro** access; the five new specialist crosswords are Pro, yielding **17 free + 13 Pro** across 30 entries. Preserve existing per-game daily-play and entitlement behavior; Pro unlocks its specialist games, higher tiers, and entitled tools.
- **Device-Adaptive Boards & Widgets**: iPhone vertical grid + sticky clue ribbon + custom zero-autocorrect keyboard; 13-inch iPad balanced 2-column `Grid + Clue Drawer`; `WidgetKit` (`LexiconDailyWidget`) in Small/Medium/Large families.
- **Memory, Performance & Boundary Invariants**: Memory-mapped `.mappedIfSafe` lexicon (`< 4 MB` trie, `< 55 MB` RSS), O(1) prefix-pruned DFS, duplicate-letter multiset bag validation in `EchoWord`, 1–26 cipher bijection enforcement, diagramless Undo/island guards, and bounded deterministic solvers for the five added crossword constraints.
- **Implicit On-Device Apple AI**: `NaturalLanguage` (`NLLagger` / `NLEmbedding`) semantic theme grouping & non-spoiler synonym nudges, `#if canImport(FoundationModels)` on-device cryptic hint phrasing (with deterministic offline fallback), and `AppIntents` + `CoreSpotlight` deep-linking.

## Look & Feel v2.0.0 & Newer Game Enhancements
- **Cross-Platform Design & ComfyUI v2.0**: Inherits `master_neutron_binary_look_and_feel_standard` (`v2.0.0`) — Light (`#F7F5F0`), Dark (`#0B0E14`), and High-Contrast AAA (`>= 7.0:1`, Material You disabled in AAA); ComfyUI `flux1-dev.safetensors` / `sd_xl_base_1.0.safetensors` (with deterministic Pillow/CoreGraphics fallback) using Uniform Asset Grammar (`45°` isometric, `62%` framing) and `#0B0E14` radial backdrop normalization.
- **3D Frosted Glass & Gameplay UX**: `1.5s` splash, `54pt/dp` `TabBanner`, `36pt/dp` & `32pt/dp` 3D frosted-glass buttons (`3.5pt/dp` extruded lip, `2.5pt/dp` spring press), `DokusStripedCardChrome` across Discover, Play, Rules & Coach, Privacy Policy, and Disclaimers & Terms, `10`-hint cap, `5`-mistake/rule-check guard, `TimelineView`-isolated timers, difficulty-switch board re-randomization, and automatic StoreKit 2 / Play Billing v7 Pro activation.

## Privacy, Disclaimers & Regulatory Compliance
- Inherits `master_digital_compliance_privacy_disclaimers_standard` (`v1.0.0`): capability-driven legal deduction, on-device sandbox & zero telemetry (`Data Not Collected`), offline-first `DokusStripedCardChrome` legal cards, StoreKit 2 / Play Billing v7 Family Sharing terms, and automated CI legal invariant tests.
- **Domain-Specific Warranties**: Clean-room public-domain/original wordlists (zero trademarked puzzle brand claims), mathematical solvability & anti-softlock warranty, on-device AI hint advisory, and sensory/haptic comfort toggles.

## Accessibility, Responsive Layout & Appearance Gate
- Keep controls at least `44pt` on iOS and `48dp` on Android; provide VoiceOver/TalkBack-operable alternatives for drag-only or dense-cell interactions.
- Give interactive puzzle pieces, cells, cards, tokens, dials, and game-state changes meaningful names, values, and hints; do not rely on color alone for game state.
- Support Dynamic Type / larger text, compact/regular devices, and Light, Dark, and High-Contrast AAA (`>= 7.0:1`) appearances without clipping action rows or instructions.
- Size boards to available space while preserving aspect ratios and artwork; verify representative game families across Light, Dark, and increased-contrast modes.
- Reuse existing artwork when it remains clear across themes; generate new assets only for a documented accessibility or contrast deficiency.
