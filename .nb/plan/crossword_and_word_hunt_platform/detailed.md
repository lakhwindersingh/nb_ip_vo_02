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
    capabilities: [ada_wcag_22_aa_senior_friendly_assets_and_assistive_controls, clean_room_public_domain_lexicon_and_clue_engine, comfy_cloud_minimalist_editorial_boards_and_tiles, device_adaptive_ipad_iphone_layouts_and_widgets, free_and_pro_storekit_tier_entitlements, haptics_accessibility_and_voice_intents, memory_mapped_trie_performance_and_boundary_invariants, on_device_apple_ai_nl_and_foundation_models_coaching, spring_and_canvas_animated_interactions, ten_crossword_grid_variants_engine, ten_word_hunt_and_letter_path_engine]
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

## 4. Minimalist Comfy Cloud Boards, ADA Asset Standards & Animated Interactions
### 4.1 ADA / Senior-Tuned Comfy Cloud Assets (`flux1-dev-fp8.safetensors`)
- **Zero-Clutter Matte Centers**: `BoardTex_EditorialIvory`, `BoardTex_MidnightInk`, `BoardTex_EspressoLinen`, `BoardTex_SageLibrary` and tile plaques (`LexTile_Ivory`, `LexTile_Obsidian`, `LexTile_GoldExact`, `LexTile_SapphirePresent`, `LexTile_EmeraldSolved`, `LexTile_ConflictCrimson`) are prompted with **flat matte solid centers** and subtle outer bevels—eliminating interior marbling/noise behind letters or crossword cell numbers so seniors with low vision or cataracts enjoy **`≥ 7:1` (AAA preferred, `≥ 4.5:1` minimum)** text contrast in Light & Dark modes.
- **Colorblind-Safe Dual Encoding (WCAG 1.4.1)**: Every Comfy Cloud status tile embeds a distinct silhouette/corner mark alongside color: Exact Match (**Gold + Checkmark / Double Rim `✓`**), Present (**Sapphire + Dashed Rim `≈`**), Solved (**Emerald + Seal**), Conflict/Locked (**Crimson + Diagonal Slash `✕`**).
- **Sculpted Specialty Boards**: Minimalist high-contrast circular/frame boards (`LexBoard_WheelRing`, `LexBoard_SpiralDisc`, `LexBoard_PerimeterFrame`) with wide letter separation (`≥ 10 pt` spacing).

### 4.2 ADA & Senior-Friendly Ergonomics (WCAG 2.2 AA)
- **Touch & Motor Accessibility**: All buttons, letter-wheel spokes, keyboard caps, and clue rows enforce **`≥ 48 × 48 pt`** hit areas. Every drag/trace puzzle (*Word Search*, *Theme Path Weave*, *Adjacent Rush*, *Target Wheel*) also supports **Tap-Start → Tap-End** or **Tap-Each-Tile + Submit** so users with hand tremors never have to hold continuous drags.
- **Large Print, Zoom & Untimed Comfort**: Full `DynamicTypeSize` scaling (`xSmall` through `accessibility3` via `@ScaledMetric`), a 1-tap **Large Print / Zoom Active Word** mode for dense crosswords, **text-labeled action buttons** (`New`, `Undo`, `Check`, `Hint`, `Clear`), and an **Untimed / Zen Mode** default toggle on timed games (*Adjacent Letter Rush*).
- **Assistive Technology & Sensory Options**: Every cell exposes full VoiceOver labels (`"Row 2, Column 3, Across 4: letter E"` or `"blank"`), VoiceOver Rotor actions (`Next Clue`, `Next Empty Cell`), full **Switch Control / Keyboard Navigation**, and **High-Contrast Mode** override.

### 4.3 Animated Interactions (`@Environment(\.accessibilityReduceMotion)`)
- **Tile & Key Micro-Physics**: Gentle `.spring(response: 0.22, dampingFraction: 0.75)` pop on entry and staggered 3D card-flip reveal in *EchoWord*; when `accessibilityReduceMotion` is enabled, automatically replaces 3D flips, shakes, and radial shuffles with calm crossfades (`0.18s`).
- **Smooth Trace Ribbons & Focus Continuity**: High-FPS `Canvas` capsule trails on path games and `matchedGeometryEffect` active-clue rings.

## 5. Free vs. Pro Tier Model (Feature-Deduced)
| Tier | Included Games & Limits | Features & Tools |
|---|---|---|
| **Free Tier** | **14 Core Games** (*American Crossword, British Lattice, Arrowword, Fill-In Criss-Cross, Cipher Codeword, Classic Word Search, Adjacent Rush, Target Wheel, Word Ladder, Anagram Twist, End-Link Chain, Hidden Passage, Perimeter Side-Hop, EchoWord*), **3 daily plays/game** | Beginner & Intermediate stages, basic `Check Letter` & `Reset`, `LexiconDailyWidget` preview, basic stats. |
| **Pro Tier (`LexiconForge Pro`)** | **All 20 Games** (unlocks **6 Specialist Games**: *Cryptic Wordplay, Quote Acrostic, Diagramless Grid, Skeleton Grid, Spiral & Cross, Theme Path Weave*) + **unlimited plays** | Master/Expert grid tiers, unlimited `Check Word`, `Reveal`, & `Cryptic Breakdown`, Apple Intelligence clue nudges, streak archives, and full `WidgetKit` suites. |

## 6. Device-Adaptive Layouts & WidgetKit (`iPhone`, `iPad Mini`, `13-inch iPad`)
- **Responsive Split Engine**:
  - **iPhone (Compact)**: Vertical stack (`Board` capped cleanly + **Sticky Active Clue Bar** + custom zero-autocorrect A–Z keyboard bar); grids `>= 11×11` auto-wrap in pinch/pan scroll frame keeping `cell >= 36 pt`.
  - **13-inch iPad (Regular)**: Balanced **2-column split canvas** — sculpted board centered left (`maxWidth: 620`), synchronized **Across/Down Clue Drawer + Word Bank + Hint Strip** pinned cleanly right without scrolling the board off-screen.
- **Glitch-Free Touch Mechanics**: Magnetic `0°/45°/90°` angle-snap on Word Search, backtrack-pop drag (`path[count - 2]`) on `Theme Path Weave` / `Adjacent Rush` / `Target Wheel`, and `≥ 48 pt` wheel buttons.
- **Widgets (`LexiconDailyWidget`)**: Adapts cleanly across `systemSmall` (Daily Riddle / Mini Progress), `systemMedium` (Daily Clue + 5-tile Preview), and `systemLarge` (Daily Target Wheel / EchoWord Status) with `AppIntent` tap-to-open deep links.

## 7. Memory, Performance & Boundary Conditions
- **Memory Budget (`< 55 MB` RSS)**: Clean-room dictionary compiled to a compact prefix trie (`< 4 MB`), loaded lazily with `Data(contentsOf:url, options: .mappedIfSafe)`. Weak caches evict on `UIApplication.didReceiveMemoryWarningNotification`.
- **Execution Speed**: Trie prefix pruning bounds `Adjacent Rush` and `Theme Path Weave` DFS to `< 2 ms`; `Word Ladder` runs bidirectional BFS capped at depth 8; `Canvas` renders drag trails without SwiftUI view hierarchy thrashing.
- **Boundary Invariants**:
  - `EchoWord`: Strict multiset remaining-frequency scoring (duplicate letters never double-count Gold/Sapphire).
  - `Cipher Codeword`: Enforces bijective `1–26 <-> A–Z` mapping with duplicate-assignment rejection.
  - `Diagramless` & `Fill-In`: Undo stack + orphan 1-cell check (`Diagramless`) and non-conflicting crossing validation (`Fill-In`).
  - Ragged-grid guards, empty-selection no-ops, and safe text truncation (`lineLimit` / `minimumScaleFactor`).

## 8. Implicit On-Device Apple AI Capabilities
- **`NaturalLanguage` (`NLLagger` + `NLEmbedding`)**: Automatic part-of-speech validation for clues and semantic cosine-similarity clustering for `Theme Path Weave` categories and non-spoiler **Semantic Nudge Hints** ("Consider a warm-climate 5-letter verb").
- **On-Device Generative Clue Coach (`#if canImport(FoundationModels)` + Deterministic Fallback)**: Generates plain-language cryptic wordplay explanations and beginner-friendly rewrites completely offline on Apple Intelligence devices, falling back cleanly on older hardware.
- **Implicit Difficulty & Typo Assist**: Tracks local latency and backspace cadence to tune stage progression and surface gentle near-miss typo warnings without network telemetry.
- **System Integration (`AppIntents` + `CoreSpotlight`)**: Indexes daily puzzles and game types for Spotlight search & Siri voice launch.

## 9. Verification & Gatekeeping Plan
- **Unit, Memory & Invariant Tests**: `swift test` verifying 20-game catalog completeness, multiset duplicate-letter `EchoWord` accuracy, `1–26` cipher bijection, bidirectional BFS `Word Ladder` bounds, `Perimeter Side-Hop` distinct-side constraint, trie prefix latency, and boundary/ragged-grid rejection.
- **UI & Simulator Verification**: Build and run on iPhone + 13-inch iPad simulators; verify Free/Pro tier gating, animations, responsive 2-column iPad split vs. iPhone compact layout, dark/light contrast, and widget timeline rendering.
