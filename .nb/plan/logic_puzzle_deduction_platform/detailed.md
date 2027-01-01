---
plan_id: "logic_puzzle_deduction_platform"
name: "No-Guessing Logic Puzzle Discovery, Rules & AI-Guided Gameplay Platform"
version: 1.3.0
plan_type: "layered_domain_plan"
capability_rating: "Domain"
maturity:
  stage: PLANNED
  implementation_status: specification_ready
  test_coverage: 0
  production_ready: false
semantic_parity:
  composite_score: 0.96
  gate_status: PASSED
  vectors:
    ast_parity: 0.96
    contract_parity: 0.96
    behavior_parity: 0.96
    handover_parity: 0.96
    doc_parity: 0.96
    supply_chain_parity: 0.96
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
    capabilities: [ai_guided_tutorial_and_gameplay_coach, android_gemini_appfunctions_puzzle_substrate, capability_driven_privacy_and_disclaimers, comfyui_flux_radial_backdrop_asset_pipeline, cross_app_daily_routine_chaining, cross_platform_voice_ui_design_tokens, daily_routine_and_indie_tracker, game_rules_and_instructions_documentation, high_contrast_accessible_grid_ui, multi_turn_voice_preference_disambiguation, neutron_binary_3d_glass_look_and_feel, number_grid_deduction_validators, online_portal_directory_adapter, onscreen_ocr_puzzle_grid_ingestion, preference_narrowing_engine, privacy_first_on_device_redaction_and_entitlements, puzzle_taxonomy_catalog, silent_headset_voice_hint_synthesizer, siri_appintent_puzzle_substrate, sudoku_variant_constraint_engine, visual_loop_logic_validators, wcag_2_2_aaa_accessible_legal_and_game_ui]
    specs: []
---

# No-Guessing Logic Puzzle Discovery, Rules & AI-Guided Gameplay Platform — Detailed Implementation Plan

## 1. Executive Summary

This plan defines the architecture, data contracts, **per-game rule specifications**, **AI-guided tutorial & gameplay coaching**, deduction validators, AI assistant integrations, and cross-platform voice-first UI for a **No-Guessing Logic Puzzle Discovery & Deduction Platform** built within the Percipience Quad-Space (`workplace/`). It unifies the deterministic logic-puzzle domain with AI capabilities adapted from:
- `master_siri_ai_app_intents_foundation` (iOS 26/27 Siri AI, App Intents, Vision OCR, StoreKit 2)
- `master_android_assistant_app_actions_foundation` (Android App Actions, Gemini App Functions, ML Kit OCR v2, Room + SQLCipher, Play Billing v7)
- `master_cross_platform_voice_ui_design_system` (Canonical SwiftUI + Compose Material 3 tokens, voice-first choreography, WCAG AA/AAA high-contrast modes)

## 2. Quad-Space Placement

- **Domain, Rules & AI Contracts**:
  - `workplace/config/puzzle_catalog_schema.json`
  - `workplace/config/game_rules_catalog.yaml`
  - `workplace/config/preference_filter_contract.yaml`
  - `workplace/config/voice_ai_puzzle_intents_contract.yaml`
  - `workplace/config/puzzle_design_tokens.yaml`
- **Application Modules**: `workplace/modules/puzzle_platform/`
- **Living Documentation & Player Instructions**:
  - `workplace/docs/game_rules_and_tutorials.md`
  - `workplace/docs/puzzle_platform_architecture.md`
- **Automated Tests**: `workplace/tests/test_puzzle_platform.py`

## 3. Per-Game Rules, Win Conditions & No-Guessing Deduction Techniques

All rules below are formalized in `workplace/config/game_rules_catalog.yaml` (machine-readable for validators & AI hints) and `workplace/docs/game_rules_and_tutorials.md` (human-readable instructions & tutorials).

### 3.1 Closest Number & Grid Cousins

1. **Killer Sudoku**:
   - **Grid & Setup**: `9×9` grid divided into `3×3` boxes and dashed-line cages with a corner target sum.
   - **Rules & Invariants**: Every row, column, and `3×3` box contains digits `1–9` exactly once; digits inside a cage must sum to its target with **no repeated digits inside a cage**.
   - **No-Guessing Deduction Techniques**: Rule of 45 (each house sums to `45`), innies/outies difference calculation, unique cage partitions (e.g., 2-cell `3` = `{1,2}`, 2-cell `17` = `{8,9}`).

2. **Kakuro**:
   - **Grid & Setup**: Crossword-like grid of black clue cells (split diagonally into down-clue / across-clue) and white entry cells.
   - **Rules & Invariants**: Fill white cells with digits `1–9` so each contiguous horizontal or vertical run sums to its clue total with **no repeated digits within a single run**.
   - **No-Guessing Deduction Techniques**: Unique run partitions (2-cell `4` = `{1,3}`, 3-cell `6` = `{1,2,3}`), cross-run intersection elimination.

3. **KenKen / CalcuDoku**:
   - **Grid & Setup**: `N×N` grid (`4×4` to `9×9`) partitioned into heavy-bordered cages labeled with a target integer and operator (`+`, `-`, `×`, `÷`, or single-cell given).
   - **Rules & Invariants**: Latin-square uniqueness (`1..N` once per row and column); cage values must combine via the operator to equal the target (subtraction/division are order-independent: `|a-b| = target`, `max/min = target`). **Digits may repeat inside a cage** if they do not share a row or column.
   - **No-Guessing Deduction Techniques**: Single-cell freebies, prime-factorization filtering on `×` cages, parity/difference bounds on `-` and `÷` cages.

4. **Futoshiki**:
   - **Grid & Setup**: Compact `N×N` grid (`4×4` to `7×7`) with optional given digits and `>` / `<` inequality signs between adjacent cells.
   - **Rules & Invariants**: Latin-square uniqueness (`1..N` once per row and column) and all `>` / `<` neighbor inequalities must hold.
   - **No-Guessing Deduction Techniques**: Inequality chain propagation (`A > B > C` on `4×4` restricts `A ∈ {3,4}`, `C ∈ {1,2}`), boundary elimination (`1` cannot be on the `>` side; `N` cannot be on the `<` side).

5. **Skyscrapers**:
   - **Grid & Setup**: `N×N` grid (`4×4` to `7×7`) with numeric visibility clues around the outer edges.
   - **Rules & Invariants**: Latin-square uniqueness (`1..N`); each digit represents building height, and an edge clue equals the count of buildings visible from that side (a building is visible iff strictly taller than all buildings before it).
   - **No-Guessing Deduction Techniques**: Clue `1` forces `N` in the nearest cell; clue `N` forces `1, 2, ..., N` in ascending order; clue `2` with `N` at distance `k` constrains the first cell.

### 3.2 Visual & Loop Logic Grids

6. **Nonograms (Picross)**:
   - **Grid & Setup**: `R×C` grid with ordered run-length clue sequences on each row and column.
   - **Rules & Invariants**: Shade cells so each row/column matches its exact sequence of contiguous shaded block lengths, separated by at least one unshaded (`×`) cell.
   - **No-Guessing Deduction Techniques**: Overlap ("mercury") rule when block length `k > N/2`, edge anchoring from boundary clues, cross-marking (`×`) impossible gaps.

7. **Slitherlink**:
   - **Grid & Setup**: Dot lattice around an `R×C` cell grid; select cells contain clues `0, 1, 2, 3`.
   - **Rules & Invariants**: Connect adjacent dots with horizontal/vertical segments to form **one single, continuous, non-crossing, non-branching closed loop** (every visited dot has degree `2`). Each numbered cell must have exactly that many loop edges on its 4 sides.
   - **No-Guessing Deduction Techniques**: `0` eliminates all 4 edges; corner `3` forces its two outer edges; adjacent `3`s force parallel/S-bend segments; degree-2 parity and premature-loop-closure avoidance.

8. **Nurikabe**:
   - **Grid & Setup**: `R×C` grid with numbered cells representing island sizes.
   - **Rules & Invariants**: Partition into unshaded "islands" (each containing **exactly one number `k`** and `k` orthogonally connected unshaded cells) and a shaded "sea" (all shaded cells form **one orthogonally connected component** with **no `2×2` shaded blocks**).
   - **No-Guessing Deduction Techniques**: `1`s are immediately surrounded by sea; two islands separated by 1 orthogonal cell force sea between them; `2×2` sea avoidance forces unshaded island extensions; unreachable-cell shading.

9. **Hashi (Bridges)**:
   - **Grid & Setup**: Grid of numbered island circles (`1–8`).
   - **Rules & Invariants**: Connect islands with orthogonal horizontal/vertical bridges (`1` or `2` parallel bridges per pair); bridges cannot cross other bridges or islands; each island's total incident bridges equals its number; all islands must form **one connected graph**.
   - **No-Guessing Deduction Techniques**: Corner/edge capacity saturation (`4` in corner, `6` on edge, `8` in interior), isolated-pair avoidance (forbidding closed 2-island subgraphs when more islands exist).

### 3.3 Sudoku Variants & Modern Twists

10. **Sudoku X**: Standard `9×9` Sudoku plus uniqueness on both main diagonals.
11. **Jigsaw Sudoku**: `9×9` row/column uniqueness with 9 irregular orthogonally connected 9-cell polyomino regions (Law of Leftovers deduction).
12. **Samurai Sudoku**: Five overlapping `9×9` Sudoku grids sharing four corner `3×3` boxes (cross-grid box propagation).
13. **Daily Web Routines**:
    - *NYT Pips* (domino/pip placement satisfying region sum, equality, and inequality constraints) and *Clues by Sam* (grid-based deductive clue elimination without guessing), alongside daily *Wordle* and *Connections*.
14. **Tabletop & Newer Indies**:
    - *Colorku* (physical 9-color Sudoku—9 distinct colors instead of `1–9`), *Tiwanaku* (physical terrain & number-grid deduction board game), *Rondoku* (concentric ring-based number placement).

### 3.4 Curated Online Play Portals (`online_portal_directory_adapter`)
- **Conceptis Puzzles** (`https://www.conceptispuzzles.com/`): Nonograms, Sudoku, Hashi, Slitherlink, Kakuro, Nurikabe.
- **PuzzleMix** (`https://www.puzzlemix.com/`): Futoshiki, Calcudoku, Sudoku-X (with pencilmarks & undo).
- **Mind Games** (`https://www.mindgames.com/`): Daily Sudoku, Killer Sudoku, Sudoku X, Nonograms.

## 4. Game Rules Documentation & AI-Guided Tutorial Engine

### 4.1 Machine-Readable Rules & Living Player Documentation (`game_rules_and_instructions_documentation`)
- [ ] Author `workplace/config/game_rules_catalog.yaml` storing structured rule invariants, setup parameters, win conditions, forbidden states, and named deduction heuristics for all 14+ puzzle families.
- [ ] Author `workplace/docs/game_rules_and_tutorials.md` providing clear, player-facing instructions, ASCII/Mermaid grid diagrams, worked examples, and quick-reference cheat sheets for every game.

### 4.2 AI-Guided Tutorial & Gameplay Coach (`ai_guided_tutorial_and_gameplay_coach`)
- [ ] Implement `workplace/modules/puzzle_platform/tutorial_coach.py` featuring:
  - **Socratic No-Guessing Hinting**: Inspects current board state, runs deterministic constraint propagation, and returns the *next forced deduction* with a rule explanation (never spoiling blindly).
  - **Interactive Guided Walkthroughs**: 3–5 step starter puzzles (`4×4` KenKen, `4×4` Futoshiki, `5×5` Nonogram, `5×5` Slitherlink, `4×4` Skyscrapers) with step-by-step narrated feedback.
  - **Guess & Mistake Prevention Guard**: Detects rule violations or unforced guesses and explains which active clue/invariant is violated or overlooked.
  - **Voice-First Tutorial Commands**: Supports *"Explain Killer Sudoku rules"*, *"Give me a no-guessing hint"*, and *"Why can't 4 go here?"* across Siri AI and Gemini App Functions.

## 5. Multi-Axis Preference Narrowing Engine (`preference_narrowing_engine`)

Define `workplace/config/preference_filter_contract.yaml` and a deterministic scoring/filtering engine over:
- **Vibe**: `pure_math_sums` | `visual_shading` | `loop_drawing` | `tabletop` | `spatial_variants`
- **Grid Size & Pace**: `quick_5min_daily` | `medium_15min` | `deep_multi_step`
- **Format**: `browser` | `mobile_app` | `physical`

### Implementation Tasks
- [ ] Define `workplace/config/puzzle_catalog_schema.json` and `workplace/config/preference_filter_contract.yaml`.
- [ ] Implement `workplace/modules/puzzle_platform/catalog.py` and `workplace/modules/puzzle_platform/recommender.py`.

## 6. Deterministic Deduction Validators

- [ ] Implement `workplace/modules/puzzle_platform/validators/number_grids.py` (`number_grid_deduction_validators`: Latin-square, Killer Sudoku, Kakuro, KenKen, Futoshiki, Skyscrapers).
- [ ] Implement `workplace/modules/puzzle_platform/validators/visual_loops.py` (`visual_loop_logic_validators`: Nonograms, Slitherlink, Nurikabe, Hashi).
- [ ] Implement `workplace/modules/puzzle_platform/validators/sudoku_variants.py` (`sudoku_variant_constraint_engine`: Sudoku X, Jigsaw, Samurai).

## 7. AI Assistant, Voice, OCR & Cross-Platform UI

- [ ] Define `workplace/config/voice_ai_puzzle_intents_contract.yaml` (`FindPuzzleByPreferencesIntent`, `StartDailyRoutineIntent`, `ExplainGameRulesIntent`, `RequestGuidedHintIntent`, `ScanPuzzleGridIntent`, `ValidateCellOrHintIntent`, `LogDailyCompletionIntent`).
- [ ] Specify **iOS 26/27 Siri AI (`siri_appintent_puzzle_substrate`)** and **Android Gemini App Functions (`android_gemini_appfunctions_puzzle_substrate`)**.
- [ ] Implement `multi_turn_voice_preference_disambiguation` (`workplace/modules/puzzle_platform/voice_dialog.py`) and `silent_headset_voice_hint_synthesizer` (AirPods / Bluetooth silent vs. spoken hint policy).
- [ ] Specify `onscreen_ocr_puzzle_grid_ingestion` (Apple Vision OCR / `Transferable` + Android ML Kit Text Recognition v2 / Share Sheet) for tabletop (*Colorku*, *Tiwanaku*) and browser puzzles.
- [ ] Implement `cross_app_daily_routine_chaining` (`portals.py`, `routine_tracker.py`) for EventKit/Reminders/Google Calendar and Live Activities/Glance Widgets, plus `privacy_first_on_device_redaction_and_entitlements` (on-device PII redaction, Room + SQLCipher, StoreKit 2 / Play Billing v7).
- [ ] Define `workplace/config/puzzle_design_tokens.yaml` (`cross_platform_voice_ui_design_tokens`, `high_contrast_accessible_grid_ui`) with `48pt/48dp` tap targets, WCAG AA/AAA modes, voice choreography, OCR Diff Review Sheet, and Interactive Tutorial Overlay Cards.

## 8. Verification & Acceptance Criteria

- [ ] Add comprehensive unit and property-based tests in `workplace/tests/test_puzzle_platform.py` covering all game rule validators, AI tutorial hint generation, preference narrowing, voice disambiguation, OCR parsing, and portal lookup.
- [ ] Run `pytest workplace/tests/` with 100% pass rate.
- [ ] Run `percipience validate --layered`, `percipience gate`, and `percipience rulesync check` with zero drift.

## Look & Feel v2.0.0, ComfyUI Normalization & Gameplay Enhancements
- **Color Mode Parity**: Light (`#F7F5F0` / `#FFFFFF` / `#0F4C81` / `#D97706`), Dark (`#0B0E14` / `#151A24` / `#38BDF8` / `#FBBF24`), and High-Contrast AAA (`#FFFFFF` / `#000000`, `>= 7.0:1`, Material You dynamic color disabled in AAA).
- **ComfyUI Asset Grammar & Backdrop Normalization**: Generates Light/Dark banners, adaptive icons, and per-game/in-game sprites via Comfy Cloud (`flux1-dev.safetensors`) or local ComfyUI (`sd_xl_base_1.0.safetensors`) with deterministic Pillow/CoreGraphics fallback, locked `45°` isometric `62%` framing, and `#0B0E14` radial backdrop normalization.
- **3D Surfaces & Gameplay Guards**: `36pt/dp` Primary, `32pt/dp` Secondary/Toggle, and `36–38pt/dp` Keypad 3D frosted-glass buttons (`3.5pt/dp` lip, `2.5pt/dp` spring press); `Dokus3DBoardModifier` / `Dokus3DTileModifier`; `DokusStripedCardChrome` across all list, rules, and legal views; `10`-hint per-game cap; `5`-mistake / illegal-move loss guard; `TimelineView`-isolated timers; level/difficulty-switch re-randomization; and automatic StoreKit 2 / Play Billing v7 Pro activation.

## Privacy, Legal Disclaimers & Regulatory Compliance
- **Capability-Driven Deduction (`master_digital_compliance_privacy_disclaimers_standard`)**: Translates registered hardware, network, monetization, and gameplay capabilities into offline-first native Privacy Policy, Disclaimers & Terms (EULA), App Store / Google Play Nutrition Labels (`Data Not Collected`), System Permission manifests, and Accessibility Statements rendered in `DokusStripedCardChrome`.
- **Domain Compliance Scope**: Mathematical solvability & no-guessing anti-softlock warranty, clean-room public-domain grid variants, ephemeral on-device OCR ingestion (zero image retention), and on-device AI coaching advisory.
- **CI Legal Invariant Gate**: Automated unit tests verify 100% capability-to-legal coverage, clean-room public-domain compliance, and zero forbidden trademark or ungrounded telemetry claims.

## Accessibility, Responsive Layout & Appearance Gate
- Keep controls at least `44pt` on iOS and `48dp` on Android; provide VoiceOver/TalkBack-operable alternatives for drag-only or dense-cell interactions.
- Give interactive puzzle pieces, cells, cards, tokens, dials, and game-state changes meaningful names, values, and hints; do not rely on color alone for game state.
- Support Dynamic Type / larger text, compact/regular devices, and Light, Dark, and High-Contrast AAA (`>= 7.0:1`) appearances without clipping action rows or instructions.
- Size boards to available space while preserving aspect ratios and artwork; verify representative game families across Light, Dark, and increased-contrast modes.
- Reuse existing artwork when it remains clear across themes; generate new assets only for a documented accessibility or contrast deficiency.
