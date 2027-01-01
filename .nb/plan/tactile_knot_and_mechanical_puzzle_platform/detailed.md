---
plan_id: tactile_knot_and_mechanical_puzzle_platform
name: Tactile Knot, Tower & Mechanical Puzzle Platform (Knotas)
version: 1.2.0
status: planned
owner: percipience-domain-apps
layer: 1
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
  - plan_id: master_digital_compliance_privacy_disclaimers_standard
  - plan_id: master_neutron_binary_look_and_feel_standard
  - plan_id: master_siri_ai_app_intents_foundation
  successors: []
  emits:
    capabilities: [ai_optimal_move_coach_and_10_hint_cap, capability_driven_privacy_and_disclaimers, comfyui_flux_radial_backdrop_asset_pipeline, five_mistake_or_par_loss_evaluator, gf2_lights_out_and_coupled_gear_solvers, guaranteed_solvable_seeded_scrambler, knot_and_planar_intersection_engine, neutron_binary_3d_glass_look_and_feel, recursive_hanoi_and_gray_code_engine, siri_and_gemini_voice_move_hints, sliding_block_and_tube_sort_validators, storekit2_and_play_billing_auto_activation, tactile_20_game_taxonomy_catalog, wcag_2_2_aaa_accessible_legal_and_game_ui]
    specs: []
---

# Tactile Knot, Tower & Mechanical Puzzle Platform (Knotas) — Detailed Plan

## 1. Architecture & Foundation Inheritance
- **Brand**: **Knotas** by **Neutron Binary** (subtle `caption2` attribution).
- **Platforms**: Native iOS 26/27 (Swift 6 + SwiftUI + SpriteKit/Canvas) and Android (Kotlin + Jetpack Compose Material 3).
- **Inherited Master Foundations**:
  - `master_neutron_binary_look_and_feel_standard`: Obsidian/Sapphire/Gold palette, 3D frosted-glass buttons (`DokusGlassSurface`), 3D beveled boards/tiles, striped 3D list/rules/legal cards, `1.5s` splash, `54pt/dp` tab banners.
  - `master_siri_ai_app_intents_foundation` & `master_android_assistant_app_actions_foundation`: Voice-first discovery, move hints, StoreKit 2 / Play Billing v7 automatic activation on verified payment.
  - `master_cross_platform_voice_ui_design_system`: WCAG AA (`>= 4.5:1`) & AAA (`>= 7.0:1`), `44pt/48dp` tap targets, silent headset mode.

## 2. Complete 20-Game Specification, Rules & AI Solvers

### Category A: Knot, Rope & Planar Untangling
| # | ID | Game Name | Core Mechanic & Win Condition | Difficulty Scaling (B / I / E) | AI Coach / Solver |
| :--- | :--- | :--- | :--- | :--- | :--- |
| 1 | `untangle_planarity` | **Untangle (Planarity)** | Drag graph vertices in 2D until segment crossings == `0`. | 6 / 10 / 16 vertices | Planar embedding relaxation + crossing-reducing vertex nudge |
| 2 | `knot_rope_unlink` | **Knot & Rope Loop Unlink** | Flip over/under crossings (Reidemeister I/II/III) to separate loops into unlinked components. | 4 / 7 / 11 crossings | Alexander/bracket invariant + next Reidemeister reduction |
| 3 | `chinese_rings` | **Chinese Rings (Baguenaudier)** | Toggle rings on/off shuttle bar; ring `k` flips iff `k-1` is ON and `0..k-2` are OFF. | 4 / 6 / 9 rings | Exact Gray-code binary recursion (`O(1)` next-ring move) |
| 4 | `wire_loop_maze` | **Wire-Loop Maze** | Slide ring along twisted 2D/3D track from start to goal without touching forbidden gates. | 1 / 2 / 3 gate switches | Graph shortest-path with gate-state BFS |
| 5 | `cats_cradle_weave` | **Cat's Cradle String Re-Weave** | Transfer pinned loop segments between pegs to match target string topology. | 3 / 5 / 8 moves | BFS over canonical loop-peg incidence states |

### Category B: Recursive Towers, Pegs & Sliding Blocks
| # | ID | Game Name | Core Mechanic & Win Condition | Difficulty Scaling (B / I / E) | AI Coach / Solver |
| :--- | :--- | :--- | :--- | :--- | :--- |
| 6 | `tower_of_hanoi` | **Tower of Hanoi** | Transfer `N` discs from peg A to C; never place larger disc atop smaller (`2^N - 1` par). | 3 / 5 / 7 discs | Exact recursive `hanoi(n, src, dst, aux)` next move |
| 7 | `reves_puzzle_4peg` | **Reve's Puzzle (4-Peg Hanoi)** | Transfer `N` discs across 4 pegs without larger-on-smaller violations. | 4 / 6 / 8 discs | Frame-Stewart optimal split DP (`k*`) |
| 8 | `peg_solitaire` | **Peg Solitaire** | Jump peg orthogonally over adjacent peg into empty hole, removing jumped peg, until 1 remains. | Cross-15 / Triangle-15 / English-33 | Bidirectional BFS / pagoda-function pruning |
| 9 | `klotski_sliding_block` | **Klotski (Huarong Dao)** | Slide `1×1`, `1×2`, `2×1`, and `2×2` hero block to exit the `2×2` block at bottom center. | 12 / 24 / 45-move layouts | IDA* / BFS state-space solver |
| 10 | `rush_hour_blocks` | **Rush Hour (Traffic Jam)** | Slide lane-locked vehicles horizontally/vertically until red car exits right gate. | 6 / 14 / 26-move boards | A* with blocking-vehicle heuristic |

### Category C: Sorting, Pouring & State-Transfer Mechanics
| # | ID | Game Name | Core Mechanic & Win Condition | Difficulty Scaling (B / I / E) | AI Coach / Solver |
| :--- | :--- | :--- | :--- | :--- | :--- |
| 11 | `water_sort_tubes` | **Water Sort (Tube Pour)** | Pour top-color segments into matching color or empty tube until all tubes are monochromatic. | 4+2 / 7+2 / 10+2 tubes | Best-first search prioritizing completed tubes |
| 12 | `fifteen_puzzle` | **15-Puzzle (Sliding Tiles)** | Slide tiles into blank space on `3×3` / `4×4` tray into ascending order (even permutation parity). | `3×3` (8) / `4×4` (15, 25 moves) / `4×4` (50 moves) | IDA* with Manhattan Distance + Linear Conflict |
| 13 | `lights_out_matrix` | **Lights Out (Toggle Matrix)** | Tap cells to toggle cell + 4 orthogonal neighbors until all lights are OFF. | `3×3` / `4×4` / `5×5` | Exact GF(2) Gaussian elimination over `F_2` |
| 14 | `river_crossing_logic` | **River Crossing** | Ferry passengers with boat capacity `C` without leaving incompatible pairs unsupervised. | 3-item / 4-pair / 5-pair | State-space BFS over `(leftMask, boatSide)` |
| 15 | `frog_leap_swap` | **Frog Leap Swap** | Swap left/right frog teams on `2N+1` pads via 1-step slide or 1-frog jump without reversing. | 2v2 / 3v3 / 4v4 frogs | Canonical alternating-team parity heuristic |

### Category D: Gears, Mirrors, Polyominoes & Mechanical Locks
| # | ID | Game Name | Core Mechanic & Win Condition | Difficulty Scaling (B / I / E) | AI Coach / Solver |
| :--- | :--- | :--- | :--- | :--- | :--- |
| 16 | `gear_train_lock` | **Gear Train Ratio Lock** | Place/mesh gears on pegs so output gear matches target RPM ratio & spin direction without jam. | 3 / 5 / 7 pegs | Graph parity + tooth-ratio product solver |
| 17 | `laser_mirror_grid` | **Laser & Mirror Deflection** | Rotate `45°` mirrors & splitters so beam hits all target sensors and avoids absorbers. | `5×5` / `6×6` / `8×8` | Ray-trace forward propagation + constraint search |
| 18 | `pentomino_packing` | **Tangram / Pentomino Packing** | Rotate/flip polyominoes to cover target silhouette with 0 overlap and 0 gaps. | 4 / 7 / 12 pieces | Algorithm X (Dancing Links) exact cover |
| 19 | `knights_tour_board` | **Knight's Tour** | Move chess knight to visit every valid board cell exactly once. | `5×5` / `6×6` / `8×8` | Warnsdorff's rule (`min onward degree`) |
| 20 | `cryptex_dial_lock` | **Cryptex Coupled-Dial Lock** | Rotate coupled rings (turning ring `i` shifts coupled `j`) until all rings align on target glyphs. | 3 / 4 / 5 rings | Modular linear system solver (`Z_m`) |

## 3. Uniform Gameplay, Safety & Monetization Rules
- **Guaranteed Solvability & Re-Randomization**:
  - Reverse-scramble generators (15-Puzzle, Lights Out, Water Sort, Cryptex, Chinese Rings) or verified canonical generators re-seed on **New** and **Difficulty Switch** (`Beginner`, `Intermediate`, `Expert`).
- **10-Hint Cap & 5-Mistake Loss Rule**:
  - Every game enforces `maxHints = 10` (with remaining count on the button) and `maxMistakes = 5` (`Mistakes: X / 5` pill). Illegal moves (e.g., larger disc on smaller in Hanoi, wrong ring in Chinese Rings, invalid pour in Water Sort, colliding gear/wire, non-knight jump) increment `mistakes`; at `5/5`, Game Over triggers, reveals the optimal path/solution, freezes the `TimelineView` timer, and records a loss in `PlayerStatsStore`.
- **Freemium & Automatic Payment Activation**:
  - 9 Free games (capped at 3 plays/game/day) + 11 Pro games; StoreKit 2 (`Transaction.updates` + `Transaction.currentEntitlements`) and Play Billing v7 automatically activate Pro upon verified payment.

## 4. ComfyUI Visual Asset Pipeline & Tactile Aesthetic

To give **Knotas** a cohesive, tactile, physical-workshop aesthetic matching its 20 games, visual assets are generated via **ComfyUI** (`http://127.0.0.1:8188` using `sd_xl_base_1.0.safetensors`, or `comfy_cloud`) with deterministic seeds, `CFG 7.0`, `30` steps (`dpmpp_2m` / `karras`), and negative prompt `"text, letters, numbers, watermark, signature, blurry, low contrast, cluttered"`:

| Asset ID | Dimensions | Appearance | ComfyUI Prompt Direction (Obsidian / Sapphire / Gold) |
| :--- | :--- | :--- | :--- |
| `KnotasAppIcon` | `1024×1024` | Universal / Adaptive | Minimalist 3D interlocked Prussian Sapphire (`#0F4C81`) and brushed Solar Gold (`#D97706`) trefoil knot emblem with soft glass bevel centered on Deep Obsidian (`#0B0E14`). |
| `KnotasHeroBanner` | `1344×768` | Light + Dark | Editorial isometric composition of braided sapphire/gold cord loops, graduated Tower of Hanoi discs, and precision brass/sapphire gears on Alabaster Vellum (`#F7F5F0`) / Deep Obsidian (`#0B0E14`). |
| `CategoryKnotsRopes` | `512×512` | Light + Dark | Clean studio icon illustration of intertwined sapphire and gold braided rope loops with glowing planar nodes. |
| `CategoryTowersBlocks` | `512×512` | Light + Dark | Tactile stacked Hanoi rings and precision-machined sliding Klotski blocks in sapphire anodized aluminum and warm gold brass. |
| `CategorySortingState` | `512×512` | Light + Dark | Luminous layered glass sorting tubes, crisp lit/unlit matrix tiles, and numbered sliding ivory blocks. |
| `CategoryGearsLocks` | `512×512` | Light + Dark | Interlocking clockwork gears, optical laser prism reflections, and a concentric cryptex ring dial. |
| `BoardTrayTexture` | `512×512` | Light + Dark | Subtle low-contrast tileable vellum/slate grain (`<= 6%` luminance delta) used beneath 3D board frames for physical depth without obscuring puzzle clues. |

- **Dual-Platform Export**: Outputs directly to iOS `App/Assets.xcassets/` (`Any, Dark` appearances) and Android `res/drawable-nodpi/`, `res/drawable-night-nodpi/`, and `res/mipmap-xxxhdpi/`.
- **Deterministic Offline Fallback**: When the ComfyUI server or cloud GPU is unavailable, a deterministic Pillow / CoreGraphics procedural renderer produces crisp vector-clean icons, banners, and category illustrations in the exact Neutron Binary palette.

## 5. Verification Gates
- **State-Machine & Solver Tests**: `swift test` / Kotlin unit tests verifying that all 20 games generate solvable states across all 3 difficulty levels, enforce illegal-move detection, and reach valid win states under their AI solvers.
- **Asset & Contrast Gate**: Automated verification that all Light/Dark ComfyUI-generated (or fallback) assets exist in `Assets.xcassets` and `res/drawable-*` and preserve WCAG AA (`>= 4.5:1`) / AAA (`>= 7.0:1`) foreground legibility.
- **60fps Interaction Gate**: Dragging vertices (`Untangle`), sliding blocks (`Klotski`/`Rush Hour`), and pouring (`Water Sort`) maintain `<16ms` frame times with `TimelineView`-isolated timers.

## 6. Accessibility, Responsive Layout & Appearance Gate
- Keep controls at least `44pt` on iOS and `48dp` on Android; provide VoiceOver/TalkBack-operable alternatives for drag-only or dense-cell interactions.
- Give interactive puzzle pieces, cells, tubes, dials, and game-state changes meaningful names, values, and hints; do not rely on color alone for puzzle state.
- Support larger text, compact/regular devices, and high-contrast appearances; prevent action rows and instructions from shrinking or clipping.
- Size boards to available space while preserving aspect ratios and artwork; verify representative puzzle families in light, dark, and increased-contrast modes.
- Reuse existing artwork when it remains clear across themes; generate new assets only for a documented accessibility or contrast deficiency.

## Look & Feel v2.0.0, ComfyUI Normalization & Gameplay Enhancements
- **Color Mode Parity**: Light (`#F7F5F0` / `#FFFFFF` / `#0F4C81` / `#D97706`), Dark (`#0B0E14` / `#151A24` / `#38BDF8` / `#FBBF24`), and High-Contrast AAA (`#FFFFFF` / `#000000`, `>= 7.0:1`, Material You dynamic color disabled in AAA).
- **ComfyUI Asset Grammar & Backdrop Normalization**: Generates Light/Dark banners, adaptive icons, and per-game/in-game sprites via Comfy Cloud (`flux1-dev.safetensors`) or local ComfyUI (`sd_xl_base_1.0.safetensors`) with deterministic Pillow/CoreGraphics fallback, locked `45°` isometric `62%` framing, and `#0B0E14` radial backdrop normalization.
- **3D Surfaces & Gameplay Guards**: `36pt/dp` Primary, `32pt/dp` Secondary/Toggle, and `36–38pt/dp` Keypad 3D frosted-glass buttons (`3.5pt/dp` lip, `2.5pt/dp` spring press); `Dokus3DBoardModifier` / `Dokus3DTileModifier`; `DokusStripedCardChrome` across all list, rules, and legal views; `10`-hint per-game cap; `5`-mistake / illegal-move loss guard; `TimelineView`-isolated timers; level/difficulty-switch re-randomization; and automatic StoreKit 2 / Play Billing v7 Pro activation.

## Privacy, Legal Disclaimers & Regulatory Compliance
- **Capability-Driven Deduction (`master_digital_compliance_privacy_disclaimers_standard`)**: Translates registered hardware, network, monetization, and gameplay capabilities into offline-first native Privacy Policy, Disclaimers & Terms (EULA), App Store / Google Play Nutrition Labels (`Data Not Collected`), System Permission manifests, and Accessibility Statements rendered in `DokusStripedCardChrome`.
- **Domain Compliance Scope**: Mathematical solvability & reverse-scramble warranty, CoreHaptics sensory/ergonomic comfort toggle, clean-room traditional mechanical puzzle attribution, and on-device AI optimal-move coach advisory.
- **CI Legal Invariant Gate**: Automated unit tests verify 100% capability-to-legal coverage, clean-room public-domain compliance, and zero forbidden trademark or ungrounded telemetry claims.
