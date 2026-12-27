---
plan_id: crossword_and_word_hunt_platform
name: Copyright-Safe Crossword & Word-Hunt Platform (LexiconForge)
version: 1.0.0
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
  - plan_id: master_neutron_binary_look_and_feel_standard
  - plan_id: master_siri_ai_app_intents_foundation
  successors: []
  emits:
    capabilities: [clean_room_public_domain_lexicon_and_clue_engine, comfy_cloud_3d_editorial_boards_and_tiles, glitch_free_touch_path_tracing_wheel_and_grid_input, haptics_accessibility_and_voice_intents, progressive_seed_generator_and_boundary_invariants, ten_crossword_grid_variants_engine, ten_word_hunt_and_letter_path_engine]
    specs: []
---

# LexiconForge — Copyright-Safe Crossword & Word-Hunt Platform (Detailed Plan)

## 1. Copyright-Safe IP & Clean-Room Lexicon Policy
- **Unprotected Mechanics Only**: Grids, crossword numbering conventions, cipher substitution, word ladders, adjacent grid searches, and positional letter-feedback deduction are long-standing public-domain mechanics.
- **Zero Trademark / Third-Party Content**: No use of *Scrabble*, *Boggle*, *Wordle*, *Strands*, *NYT*, or published puzzle archives. All 20 titles use original Neutron Binary names, in-house clue copy, public-domain literary quotes (for `Quote Acrostic`), and clean-room offline lexicons (`LexiconStore`).

## 2. Shared Module Architecture (`workplace/modules/crossword_and_word_hunt_platform/`)
- **`LexiconKit`** (Pure Swift Engine):
  - `WordGameCatalog`: All 20 entries grouped into `CrosswordGrids` (10) and `WordHunts` (10), with stage counts, touch guides, boundary rules, and solve strategies.
  - `CleanRoomLexicon`: Deterministic bundled dictionary (3-to-9 letter English words, categorized clue records, cryptic wordplay templates, public-domain quotes, ladder graphs, and passage generators).
  - `CrosswordGridEngine`: Unified solver & validator supporting symmetrical grids, lattice grids, acrostic quote mapping, in-cell arrowword clues, fill-in length matching, 1–26 cipher bijections, diagramless black-cell toggles, unnumbered skeleton assignment, and spiral indexing.
  - `WordHuntEngine`: 8-way word-search placement & vector-snap matcher, 100%-coverage twisting theme-path generator, DFS adjacent-word solver for timed letter rush, mandatory-center wheel validator, BFS shortest-path word ladder generator, anagram pangram solver, end-link Shiritori validator, boundary-spanning hidden-passage indexer, 4-side perimeter hop validator, and Jotto/EchoWord 5-letter logic scorer.
- **`LexiconUI`** (SwiftUI Multi-Device Views):
  - Shared `EditorialDesignTokens` + `LexiconBoardTheme` (*Editorial Newsprint Ivory*, *Midnight Ink Obsidian*, *Espresso Linen*, *Sage Library*) with ≥ 4.5:1 text/tile contrast in both Light and Dark modes.
  - Responsive iPhone & 13-inch iPad layout (`LexiconResponsiveFrame`): side-by-side `Grid + Clue List` on iPad regular width, compact `Grid + Pinned Active Clue Ribbon + Custom A–Z Keyboard` on iPhone.

## 3. Detailed 20-Game Specification

### Pillar A — Crossword-Style Grid Games (10)
| # | ID & Original Title | Mechanic & Touch/Logic Invariant |
|---|---|---|
| 1 | `american_crossword` (**American Symmetrical Crossword**) | 180° rotational black-square symmetry; 100% checked cells; auto-advance cursor skips already-filled cells & flips Across/Down cleanly. |
| 2 | `cryptic_crossword` (**Cryptic Wordplay Crossword**) | Straight definition + wordplay indicator (`ANAG`, `HIDDEN`, `REV`); optional Wordplay Breakdown Hint highlights indicator vs. definition. |
| 3 | `lattice_crossword` (**British-Style Lattice Crossword**) | High-contrast lattice grid (~50% checked intersections); distinct shaded unchecked cells so players anticipate solitary letters. |
| 4 | `acrostic_quote` (**Quote Acrostic Grid**) | Clue answers transfer automatically by cell index to reveal an attributed public-domain quote; bi-directional tap-sync highlights source clue ↔ quote slot. |
| 5 | `arrowword_scandi` (**Scandinavian Arrowword**) | Compact grid storing crisp short clues + vector arrows (`→`, `↓`, `↳`) inside shaded clue cells. |
| 6 | `criss_cross_fill_in` (**Fill-In Criss-Cross**) | Categorized word list grouped by length; tap word chip + tap target slot (or drag) to fit without overlapping mismatched crossings. |
| 7 | `cipher_codeword` (**Cipher Codeword 1–26**) | Clueless grid numbered `1–26`; typing a letter updates *every* cell with that cipher ID simultaneously + blocks duplicate A–Z assignments cleanly. |
| 8 | `diagramless_grid` (**Diagramless Mystery Grid**) | Given grid size & unpositioned Across/Down clues; dedicated `Block / Letter` mode toggle lets players stamp/clear black squares freely. |
| 9 | `skeleton_crossword` (**Skeleton Numberless Grid**) | Blank wall/white grid + unnumbered clue deck; players match word lengths and intersections to assign clue slots. |
| 10 | `spiral_crossword` (**Spiral & Cross Lattice**) | Continuous numbered spiral cells spiraling inward while intersecting horizontal/vertical cross words; clear directional breadcrumb ribbon. |

### Pillar B — Word Hunt & Letter-Connection Games (10)
| # | ID & Original Title | Mechanic & Touch/Logic Invariant |
|---|---|---|
| 11 | `classic_word_search` (**Classic 8-Way Word Search**) | Rect grids (8×8 to 12×12) with 8-direction words; magnetic angle-snapping drag snaps strictly to 45°/90° vectors so shaky fingers never veer off diagonal. |
| 12 | `theme_path_weave` (**Theme Path Weave**) | 100% board-filling twisting theme words + 1 Gold Anchor Span word; backtracking finger drag smoothly pops the last letter if traced backward. |
| 13 | `boggle_adjacent_rush` (**Adjacent Letter Rush**) | 4×4 / 5×5 letter dice grid + countdown timer; 8-way adjacent drag-chain with duplicate-cell lock & live word score badge. |
| 14 | `target_letter_wheel` (**Target Letter Wheel**) | 7–9 letter ring + mandatory Gold Center Letter; generous circular touch pads (`≥ 48 pt`) with both tap-to-append and swipe-connect across spokes. |
| 15 | `word_ladder` (**One-Step Word Ladder**) | Guaranteed BFS-solvable start → end word chains (4–7 steps); highlights the 1 changed letter per rung and rejects invalid edits cleanly. |
| 16 | `anagram_pangram_hunt` (**Anagram Twist Hunt**) | 6–8 letter tile rack with Shuffle + Twist animations; discover sub-words sorted by length while chasing the full pangram. |
| 17 | `shiritori_word_chain` (**End-Link Word Chain**) | Sequential word-building against target chain length; highlights required starting letter(s) and prevents already-used words. |
| 18 | `hidden_passage_hunt` (**Hidden Passage Scan**) | Short story paragraph where target words hide *across* adjacent word boundaries (case/punctuation stripped); drag-select or tap character spans smoothly. |
| 19 | `perimeter_chain_box` (**Perimeter Side-Hop**) | 12 letters across 4 box sides; disallows same-side consecutive hops (locked visually in red); next word begins with previous word's final letter; clear all 12 letters in ≤ Par words. |
| 20 | `logic_word_deduction` (**EchoWord Deduction Grid**) | 6-row × 5-letter logic grid with custom on-screen keyboard dynamically tinted Gold (exact), Sapphire (present), or Charcoal (absent). |

## 4. Comfy Cloud 3D Editorial Assets, Colors & Proportions
- **Assets**: `AppIcon`, `LexiconForgeHeroBanner`, 20 `Tile_<id>` miniature 3D editorial icons (transparent RGBA via `white_bg_to_clean_rgba`), 4 seamless board textures (`BoardTex_EditorialIvory`, `BoardTex_MidnightInk`, `BoardTex_EspressoLinen`, `BoardTex_SageLibrary`), plus tactile letter-tile & status badges (`LexTile_Ivory`, `LexTile_GoldExact`, `LexTile_SapphirePresent`, `LexTile_EmeraldSolved`, `LexTile_BlockObsidian`).
- **Color & Contrast Invariants**:
  - Active Selection / Exact Match: **Warm Antique Gold** (`#D97706` / `#FBBF24`)
  - Present / Crossing Clue / Secondary Highlight: **Royal Lapis Sapphire** (`#1A4B8C` / `#38BDF8`)
  - Solved / Verified Word / Valid Chain: **Emerald Jade** (`#1E8C5A`)
  - Conflict / Duplicate / Impossible Hop: **Hazard Crimson** (`#E03C31`)
  - Text on Tiles: High-contrast crisp serif/rounded typography maintaining `≥ 4.5:1` contrast in both Light and Dark modes.
- **Proportions**: Grid cells keep `1:1` aspect ratio up to `54 pt` on iPad (`40 pt` minimum tap target on compact grids via pinch/pan or clean sizing); circular letter wheel buttons `≥ 48 pt` with clear spoke gap.

## 5. Glitch-Free Touch Input & Verification Plan
- **Custom Editorial Keyboard Bar**: Zero system autocorrect flicker; large key caps with `Back`, `Shuffle`, `Clear`, `Enter`, and `Across/Down` toggle right beneath the active puzzle.
- **Magnetic Angle-Snap & Backtrack Drag**: `Classic Word Search` locks drag angles to `0°/45°/90°` increments; `Adjacent Rush`, `Theme Path Weave`, and `Target Letter Wheel` pop back one cell when dragging onto the penultimate selected letter (`path[count - 2]`) so slip-overs undo effortlessly without restarting the drag.
- **Unit Tests & UI Verification**: `swift test` verifying dictionary validity, grid symmetry, 1–26 cipher bijection, A*/BFS Word Ladder solvability, 8-way magnetic ray matching, Perimeter Side-Hop distinct-side invariant, and EchoWord Gold/Sapphire scoring accuracy, plus iPhone & 13-inch iPad simulator verification.
