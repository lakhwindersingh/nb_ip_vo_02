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

# LexiconForge — Copyright-Safe Crossword & Word-Hunt Platform (Detailed Plan)

## 1. Copyright-Safe IP & Clean-Room Lexicon Policy
- **Unprotected Mechanics Only**: Grids, crossword numbering conventions, cipher substitution, word ladders, adjacent grid searches, and positional letter-feedback deduction are long-standing public-domain mechanics.
- **Zero Trademark / Third-Party Content**: No use of *Scrabble*, *Boggle*, *Wordle*, *Strands*, *NYT*, or published puzzle archives. All 30 titles use original Neutron Binary names, in-house clue copy, public-domain literary quotes (for `Quote Acrostic`), and clean-room offline lexicons (`LexiconStore`).

## 2. Shared Module Architecture (`workplace/modules/crossword_and_word_hunt_platform/`)
- **`LexiconKit`** (Pure Swift Engine):
  - `WordGameCatalog`: All 30 entries grouped into `CrosswordGrids` (15), `WordHunts` (10), and `FamilyWorkshop` (5), with stage counts, touch guides, boundary rules, and solve strategies.
  - `CleanRoomLexicon`: Deterministic bundled dictionary (3-to-9 letter English words, categorized clue records, cryptic wordplay templates, public-domain quotes, ladder graphs, and passage generators).
  - `CrosswordGridEngine`: Existing unified solver & validator for the original 10 crossword modes; keep its single-character cell contract stable.
  - `CognitiveCrosswordEngine`: Deterministic, bounds-checked challenge models and validators for rebus-token crossings, extraction metas, linked twin grids, word squares, and transformation chains; every generated seed must have a verified solution.
  - `WordHuntEngine`: 8-way word-search placement & vector-snap matcher, 100%-coverage twisting theme-path generator, DFS adjacent-word solver for timed letter rush, mandatory-center wheel validator, BFS shortest-path word ladder generator, anagram pangram solver, end-link Shiritori validator, boundary-spanning hidden-passage indexer, 4-side perimeter hop validator, and Jotto/EchoWord 5-letter logic scorer.
- **`LexiconUI`** (SwiftUI Multi-Device Views):
  - Shared `EditorialDesignTokens` + `LexiconBoardTheme` (*Editorial Newsprint Ivory*, *Midnight Ink Obsidian*, *Espresso Linen*, *Sage Library*) with ≥ 4.5:1 text/tile contrast in both Light and Dark modes.
  - Responsive iPhone & 13-inch iPad layout (`LexiconResponsiveFrame`): side-by-side `Grid + Clue List` on iPad regular width, compact `Grid + Pinned Active Clue Ribbon + Custom A–Z Keyboard` on iPhone.

## 3. Detailed 30-Game Specification

### Pillar A — Crossword-Style Grid Games (15)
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
| 11 | `rebus_relay_crossword` (**Rebus Relay Crossword**) | A marked board cell stores one explicit 2–3 letter token; across and down answers concatenate that token at the shared coordinate. Ordinary cells accept one A–Z character; rebus entry accepts only a bounded alphabetic token. A puzzle wins only when all cells and both crossing entries validate. |
| 12 | `meta_key_crossword` (**Meta-Key Crossword**) | Four uniquely clued theme entries are solved first. Each clue gives a 1-based extraction position; extracted letters form a deterministic key for a final meta clue. Reject out-of-range extraction indices and do not accept the meta answer before all source entries are correct. |
| 13 | `twin_grid_interlock` (**Twin-Grid Interlock**) | Two independently editable mini-crossword boards each contain two marked bridge entries. Bridge answers are identical strings and share the same coordinates within each board; completing a crossing in either grid immediately narrows the other grid, while state remains independently undoable. |
| 14 | `word_square_cross` (**Word-Square Cross**) | An N×N letter grid has N clued row words and N clued column words; the column strings must exactly equal the row-word set in order. Use bundled, solver-verified word-square seeds with a unique accepted solution, deterministic stage selection, and no fabricated dictionary answers. |
| 15 | `chain_link_crossword` (**Chain-Link Crossword**) | Three clued theme entries cross ordinary crossword entries and appear in a displayed order. Every neighboring pair must obey its stated single-letter insertion, deletion, or substitution operation; validate operation and clue answer independently, and ensure the authored answer chain is unique. |

### Pillar B — Word Hunt & Letter-Connection Games (10)
| # | ID & Original Title | Mechanic & Touch/Logic Invariant |
|---|---|---|
| 16 | `classic_word_search` (**Classic 8-Way Word Search**) | Rect grids (8×8 to 12×12) with 8-direction words; magnetic angle-snapping drag snaps strictly to 45°/90° vectors so shaky fingers never veer off diagonal. |
| 17 | `theme_path_weave` (**Theme Path Weave**) | 100% board-filling twisting theme words + 1 Gold Anchor Span word; backtracking finger drag smoothly pops the last letter if traced backward. |
| 18 | `boggle_adjacent_rush` (**Adjacent Letter Rush**) | 4×4 / 5×5 letter dice grid + countdown timer; 8-way adjacent drag-chain with duplicate-cell lock & live word score badge. |
| 19 | `target_letter_wheel` (**Target Letter Wheel**) | 7–9 letter ring + mandatory Gold Center Letter; generous circular touch pads (`≥ 48 pt`) with both tap-to-append and swipe-connect across spokes. |
| 20 | `word_ladder` (**One-Step Word Ladder**) | Guaranteed BFS-solvable start → end word chains (4–7 steps); highlights the 1 changed letter per rung and rejects invalid edits cleanly. |
| 21 | `anagram_pangram_hunt` (**Anagram Twist Hunt**) | 6–8 letter tile rack with Shuffle + Twist animations; discover sub-words sorted by length while chasing the full pangram. |
| 22 | `shiritori_word_chain` (**End-Link Word Chain**) | Sequential word-building against target chain length; highlights required starting letter(s) and prevents already-used words. |
| 23 | `hidden_passage_hunt` (**Hidden Passage Scan**) | Short story paragraph where target words hide *across* adjacent word boundaries (case/punctuation stripped); drag-select or tap character spans smoothly. |
| 24 | `perimeter_chain_box` (**Perimeter Side-Hop**) | 12 letters across 4 box sides; disallows same-side consecutive hops (locked visually in red); next word begins with previous word's final letter; clear all 12 letters in ≤ Par words. |
| 25 | `logic_word_deduction` (**EchoWord Deduction Grid**) | 6-row × 5-letter logic grid with custom on-screen keyboard dynamically tinted Gold (exact), Sapphire (present), or Charcoal (absent). |

### Pillar C — Family & Intergenerational Workshop (5)
26. `story_loom_blanks` (**Story Loom**) — Fill story blanks from a clean-room word bank and optionally narrate the completed passage.
27. `syllable_bloom_builder` (**Syllable Bloom**) — Assemble themed words from syllable tiles.
28. `sound_twin_echo` (**Rhyme & Sound Twins**) — Match curated words with unambiguous shared ending sounds.
29. `compass_word_maze` (**Compass Word Trail**) — Navigate a letter-gem maze with accessible direct taps and directional controls.
30. `picture_rebus_forge` (**Picture Clue Rebus**) — Combine two pictographs into a compound answer using the visible letter rack.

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
| **Free Tier** | Preserve the shipped **17 free games** and their existing per-game daily-play limit. | No existing access or quota changes. |
| **Pro Tier (`LexiconForge Pro`)** | Preserve the shipped **8 Pro games** and add all five new advanced crossword IDs, for **17 free + 13 Pro** across the 30-entry catalog. | Existing entitlements and tools remain unchanged; new specialist entries use the current Pro gate. |

Pro gating is enforced by the existing entitlement service and must be tested for each new ID. Do not silently change existing catalog access or daily limits as part of this extension.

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
- **Unit, Memory & Invariant Tests**: `swift test` verifies the 30-entry catalog and current entitlement counts; for each new crossword test deterministic seed/stage output, valid clues, solvable/unique authored solutions, bounds-safe input, rejection of wrong submissions, and exactly-once completion. Specifically test shared rebus token crossings, extraction bounds/final meta answer, bridge equality and isolated twin undo, word-square row/column equality, and each chain transformation including invalid neighbors.
- **UI & Simulator Verification**: Build and run on iPhone + 13-inch iPad simulators; verify five new game routes, stage/topic/difficulty regeneration, accessible cell/token and clue labels, ≥48 pt controls, compact and split layouts, light/dark contrast, Pro gating, and completion result callbacks. Rebuild and reload LexiconForge after implementation.

## Look & Feel v2.0.0, ComfyUI Normalization & Gameplay Enhancements
- **Color Mode Parity**: Light (`#F7F5F0` / `#FFFFFF` / `#0F4C81` / `#D97706`), Dark (`#0B0E14` / `#151A24` / `#38BDF8` / `#FBBF24`), and High-Contrast AAA (`#FFFFFF` / `#000000`, `>= 7.0:1`, Material You dynamic color disabled in AAA).
- **ComfyUI Asset Grammar & Backdrop Normalization**: Generates Light/Dark banners, adaptive icons, and per-game/in-game sprites via Comfy Cloud (`flux1-dev.safetensors`) or local ComfyUI (`sd_xl_base_1.0.safetensors`) with deterministic Pillow/CoreGraphics fallback, locked `45°` isometric `62%` framing, and `#0B0E14` radial backdrop normalization.
- **3D Surfaces & Gameplay Guards**: `36pt/dp` Primary, `32pt/dp` Secondary/Toggle, and `36–38pt/dp` Keypad 3D frosted-glass buttons (`3.5pt/dp` lip, `2.5pt/dp` spring press); `Dokus3DBoardModifier` / `Dokus3DTileModifier`; `DokusStripedCardChrome` across all list, rules, and legal views; `10`-hint per-game cap; `5`-mistake / illegal-move loss guard; `TimelineView`-isolated timers; level/difficulty-switch re-randomization; and automatic StoreKit 2 / Play Billing v7 Pro activation.

## Privacy, Legal Disclaimers & Regulatory Compliance
- **Capability-Driven Deduction (`master_digital_compliance_privacy_disclaimers_standard`)**: Translates registered hardware, network, monetization, and gameplay capabilities into offline-first native Privacy Policy, Disclaimers & Terms (EULA), App Store / Google Play Nutrition Labels (`Data Not Collected`), System Permission manifests, and Accessibility Statements rendered in `DokusStripedCardChrome`.
- **Domain Compliance Scope**: Clean-room public-domain/original wordlists (zero trademarked puzzle brand claims), mathematical solvability & anti-softlock warranty, on-device AI hint advisory, and sensory/haptic comfort toggles.
- **CI Legal Invariant Gate**: Automated unit tests verify 100% capability-to-legal coverage, clean-room public-domain compliance, and zero forbidden trademark or ungrounded telemetry claims.

## Accessibility, Responsive Layout & Appearance Gate
- Keep controls at least `44pt` on iOS and `48dp` on Android; provide VoiceOver/TalkBack-operable alternatives for drag-only or dense-cell interactions.
- Give interactive puzzle pieces, cells, cards, tokens, dials, and game-state changes meaningful names, values, and hints; do not rely on color alone for game state.
- Support Dynamic Type / larger text, compact/regular devices, and Light, Dark, and High-Contrast AAA (`>= 7.0:1`) appearances without clipping action rows or instructions.
- Size boards to available space while preserving aspect ratios and artwork; verify representative game families across Light, Dark, and increased-contrast modes.
- Reuse existing artwork when it remains clear across themes; generate new assets only for a documented accessibility or contrast deficiency.
