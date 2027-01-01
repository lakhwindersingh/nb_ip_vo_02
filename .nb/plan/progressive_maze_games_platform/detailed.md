---
plan_id: progressive_maze_games_platform
name: Progressive Twist Maze Games Platform (MazeShift)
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
    capabilities: [boundary_condition_and_anti_softlock_invariants, capability_driven_privacy_and_disclaimers, comfy_cloud_3d_maze_tokens_and_tiles, comfyui_flux_radial_backdrop_asset_pipeline, fluid_swarm_tilt_and_tactical_card_maze_engine, glitch_free_touch_and_tilt_input_system, haptic_spatial_audio_and_voice_intents, neutron_binary_3d_glass_look_and_feel, path_building_td_tile_paint_and_arena_brawl_engine, progressive_campaign_and_seed_level_generator, sensory_stealth_and_acoustic_navigation_engine, shifting_geometry_and_non_euclidean_maze_engine, wcag_2_2_aaa_accessible_legal_and_game_ui]
    specs: []
---

# MazeShift — Progressive Twist Maze Games Platform (Detailed Plan)

## 1. Vision & Copyright-Safe Clean-Room Policy
**MazeShift** (by **Neutron Binary**) delivers **20 progressive-level maze games** that deliberately break away from static dot-collecting loops. Every title is implemented clean-room in Swift (`MazeGamesKit` + `MazeGamesUI` for iOS/iPadOS) and Kotlin (for Android), using original Neutron Binary names, procedural/seeded level packs, and bespoke Comfy Cloud 3D transparent assets—avoiding third-party trademarks, proprietary levels, or GPL code contamination.

## 2. Shared Platform Architecture (`workplace/modules/progressive_maze_games_platform/`)
- **Core Engine (`MazeGamesKit`)**:
  - `MazeGameCatalog`: Metadata, category pillar, progression curve, difficulty tiers, and how-to-play/strategy coach for all 20 games.
  - `MazeSeedRNG` (`SplitMix64`): Deterministic seeded level generation for reproducible campaigns, daily challenges, and unit tests.
  - Four specialized simulation sub-engines matching the four pillars:
    1. `GeometryTwistEngine` (Hyperbolic Poincaré projection, camera-coupled tile state, sliding/rotating room chunks, multi-floor rule coupling, phase-wall clocks).
    2. `SensoryStealthEngine` (Noise-propagation BFS/Dijkstra, stereo echo & haptic distance cues, flash-reveal countdowns, contact-reveal fog, vision-cone raycasting).
    3. `PhysicsFluidEngine` (Gradient-field particle swarm solver, roguelike deck/hand state machine, timing-bar step allocator, 2D rigid-body tilt integration, ice-slide & block-crush grid).
    4. `BuilderBrawlEngine` (A* enemy pathing around user-drawn TD walls, Hamiltonian/full-coverage tile-flipping solver, security-trace graph traversal, multi-actor spell brawl loop).
- **UI & Chrome (`MazeGamesUI`)**:
  - Follows `master_neutron_binary_look_and_feel_standard`: high-contrast light & dark mode support, responsive iPhone + 13-inch iPad board scaling, persistent HUD (`Level`, `Moves/Timer`, `New`, `Undo`, `Hint`, `Reset`), and dedicated `Rules & Strategy` sheets.
  - **Sensory Feedback**: `CoreHaptics` proximity pulses (for `Blind Echo` and `Acoustic Stalker`) and subtle synthesized audio cues with mute toggle.

## 3. Detailed 20-Game Specification

### Pillar A — Shifting Geometry & Perspective Twists
| # | Game ID & Title | Inspiration | Core Mechanic & Progression |
|---|---|---|---|
| 1 | `hyperbolic_maze` (**Hyperbolic Maze**) | *HyperRogue* | Order-7 triangular/heptagonal hyperbolic tiling projected onto a Poincaré disk; collecting treasures unlocks deeper lands with faster/smarter monsters. |
| 2 | `camera_shift` (**Camera Shift**) | *Nymphiad* | Maze-platformer where panning or nudging the camera physically translates/toggles linked wall & bridge segments; multi-stage puzzle progression. |
| 3 | `sliding_rooms` (**Sliding Rooms**) | *Maze of the Mini-taur* | 3×3 to 5×5 modular labyrinth room tiles you can slide and rotate 90° while inside, aligning corridors to reach the exit gate. |
| 4 | `multi_floor_citadel` (**Multi-Floor Citadel**) | *DraculaR* | 2–4 stacked gothic floors; flipping levers or rotating chambers on Floor N mutates wall polarity/teleporters on Floors N±1. |
| 5 | `morphing_labyrinth` (**Morphing Labyrinth**) | *Living Labyrinth* | Corridors morph on a step/beat cadence—some walls open as others seal—requiring rhythmic route planning across escalating stages. |

### Pillar B — Stealth, Darkness & Sensory Navigation
| # | Game ID & Title | Inspiration | Core Mechanic & Progression |
|---|---|---|---|
| 6 | `acoustic_stalker` (**Acoustic Stalker**) | *NOX* | Brutalist maze where a blind stalker hunts strictly by sound; sprint emits loud rings, crouch/pause silences footsteps; escalating stalker speed. |
| 7 | `blind_echo` (**Blind Echo**) | *Mind Its Steps* | Player avatar is hidden; tap/swipe to step and deduce your coordinates from directional wall-thud audio, haptic echo distance, and step counter. |
| 8 | `flash_memory` (**Flash Memory**) | *LHOIP* | Flashes the full maze, exit, and spike traps for 1.5–3s before plunging into pitch darkness; navigate from short-term spatial memory before the timer expires. |
| 9 | `whiteout_hidden_path` (**WhiteOut: Hidden Path**) | *WhiteOut* | Blank white/obsidian canvas where walls and safe tiles remain invisible until bumped or pinged with limited sonar charges; scales grid size per level. |
| 10 | `torch_radius` (**Torch Radius**) | *Hollow Ground* | Tight circular torchlight radius in near-total darkness; collect oil embers to sustain sightlines across deepening multi-room stages. |
| 11 | `guard_cones` (**Guard Cones**) | *StealthMaze* | Procedural mazes patrolled by guards with raycast vision cones; hide in alcoves and time dashes between patrol sweeps. |

### Pillar C — Physics, Fluids & Turn-Based Strategy
| # | Game ID & Title | Inspiration | Core Mechanic & Progression |
|---|---|---|---|
| 12 | `swarm_tide` (**Swarm Tide**) | *Liquid War* | Place a target beacon to guide 120–300 fluid particles via gradient flow through maze bottlenecks to engulf and convert rival AI swarms. |
| 13 | `card_labyrinth` (**Card Labyrinth**) | *Through The Dalia* | Turn-based roguelike maze where a 4-card hand (`Step 2`, `Phase Wall`, `Shield`, `Lure`) dictates movement and survival across escalating floors. |
| 14 | `timing_steps_3d` (**Timing Steps 3D**) | *Maze 3D* | 10-level isometric/3D-styled campaign; stop a skill timing-bar in the sweet spot to earn 1–4 movement steps to bypass always-on rhythmic traps. |
| 15 | `tilt_ball_maze` (**Tilt Ball Maze**) | *Rolling Maze* | Tilt the entire board via CoreMotion accelerometer or virtual joystick/drag to roll a metallic sphere past pitfall holes into the goal socket. |
| 16 | `ice_block_push` (**Ice Block Push**) | *Penguin PUSH* | Low-friction ice grid where player slides until hitting walls, and can shove ice blocks down corridors to crush patrolling enemies. |

### Pillar D — Path-Building, Hacking & Competitive Brawls
| # | Game ID & Title | Inspiration | Core Mechanic & Progression |
|---|---|---|---|
| 17 | `maze_forge_td` (**Maze Forge TD**) | *Maze Forge TD* | Draw/toggle maze walls (with anti-blockade A* validation) to lengthen enemy paths past placed towers; includes progressive waves + endless mode. |
| 18 | `tile_painter` (**Tile Painter**) | *Tilez* | 15 progressively tighter levels; every step flips floor tiles to active color—paint 100% of walkable tiles without trapping yourself in a dead end. |
| 19 | `node_intrusion` (**Node Intrusion**) | *MAX HACKR V4.0* | Cyber-network maze of nodes and ICE firewalls; breach target servers and reach the exfil node before the security trace meter hits 100%. |
| 20 | `arena_spell_brawl` (**Arena Spell Brawl**) | *Beer Gnomes & Gold* | 2–3 player competitive maze arena (Player vs. AI bots or Pass & Play) racing for gold chests while casting `Wall Drop`, `Swap`, and `Slow` spells. |

## 4. Comfy Cloud 3D Assets, Proportions, Color Coding & Sprite Consistency
All visual assets are generated via **Comfy Cloud (`flux1-dev-fp8.safetensors`)** and processed with `white_bg_to_clean_rgba` (connected-component shadow-skirt removal, 512×512 clean transparent RGBA) so every sprite renders cleanly over both light and dark surfaces.

### 4.1 Strict Color & Silhouette Coding (Actor vs. Opponents vs. Rewards vs. Hazards)
| Role | Palette & Material | Silhouette Rule | Examples |
|---|---|---|---|
| **Player / Actor** | Warm Antique Gold & Saffron/Ivory (`#D4AF37`, `#F5E6C4`), **zero blue** | Crowned/faceted medallion or lantern-bearing explorer | All 20 games' primary hero/avatar |
| **Primary Opponent / Guard / Hunter** | Deep Royal Lapis Sapphire (`#1A3B8B`) with silver/cyan rim | Angular shield, horned beast, or visor silhouette | `Acoustic Stalker`, `Guard Cones`, `Swarm Tide` AI-1, `Arena Spell Brawl` AI-1 |
| **Multi-Rival Opponents** | Emerald Jade (`#1E8C5A`) & Crimson Ruby (`#B82535`) | Distinct inner emblem per seat | `Swarm Tide` & `Arena Spell Brawl` AI-2 / AI-3 |
| **Rewards / Treasures / Exits / Embers** | Luminous Jade-Gold or Cyan-Gold Crystal/Beacon | Star, gem, key, or glowing portal ring | `Hyperbolic Maze` treasures, `Torch Radius` oil embers, `Arena` gold chests |
| **Hazards / Traps / Firewalls** | High-contrast Hazard Amber-Crimson (`#E03C31`, `#FF6B00`) | Spikes, sawtooth, or pulsing laser node | `Flash Memory` traps, `Timing Steps 3D` traps, `Node Intrusion` ICE |

### 4.2 Proportional Scaling & Viewpoint Consistency
- **Viewpoint Lock**: Top-down orthographic flat-lay for 2D/top-down mazes; 3/4 isometric silhouette *only* in `Timing Steps 3D` and `Multi-Floor Citadel`—never mixed on the same board.
- **Cell-Relative Proportions**:
  - **Exit Gate / Boss / Hero**: `0.85–0.90 × cellSize`
  - **Standard Actor / Guard / Stalker / Ice Block**: `0.74–0.80 × cellSize`
  - **Collectibles / Traps / Treasures / Embers**: `0.42–0.52 × cellSize` (keeps floor geometry visible underneath)
  - **Fluid Swarm Particles (`Swarm Tide`)**: `0.22–0.28 × cellSize`
  - **Modular Wall / Room Tiles**: `1.00 × cellSize` edge-to-edge seamless join.
- **Adaptive Backgrounds**: Transparent sprites sit over `MazeBoardTheme` surfaces (`Obsidian Slate`, `Warm Parchment`, `Cyber Grid`, `Frosted Ice`) enforcing ≥ 4.5:1 contrast in both Light and Dark modes.

## 5. Gameplay Rules, Boundary Conditions & Anti-Softlock Invariants
Every game ships with an in-app **Rules & Strategy Coach** (`Setup`, `Turn/Move Rules`, `Win/Loss`, `Boundary Rules`, `Tips`) and enforces strict invariants:
- **Path-Connectivity Guards (`Sliding Rooms`, `Maze Forge TD`)**: Real-time A* / BFS check runs *before* committing any wall placement or room slide; moves that seal all paths to the exit are rejected with a gentle shake + toast (`"Cannot block all paths"`).
- **Camera & Multi-Floor Safety (`Camera Shift`, `Multi-Floor Citadel`)**: Minimum 1-tile safe corridor invariant after camera shifts; shifting a wall onto the player safely nudges or blocks the shift rather than crushing/softlocking.
- **Hyperbolic Coordinate Clamping (`Hyperbolic Maze`)**: Poincaré-disk coordinates are re-normalized (`|z| < 0.98`) and snapped to canonical tile IDs after each move to prevent floating-point drift.
- **Physics Sub-Stepping & Edge Forgiveness (`Tilt Ball Maze`, `Ice Block Push`)**: `Tilt Ball Maze` runs 4× physics sub-steps per frame to prevent wall tunneling at high tilt angles, with `0.65 × ballRadius` center-over-pit threshold so grazing a pit rim doesn't unfairly kill the player. `Ice Block Push` crushes enemies only when pinned against a solid wall/boundary and validates block spawn positions.
- **Dead-End & Meter Recovery (`Tile Painter`, `Node Intrusion`, `Stealth` games)**: `Tile Painter` includes single-step `Undo` + dead-end highlight; `Node Intrusion` clamps trace `[0, 100]`; vision cones in `Guard Cones` use wall-occluded raycasting.

## 6. Glitch-Free Touch Screen Controls (iPhone & 13-inch iPad)
Because many classic maze concepts originated on keyboards, mice, or physical tilt boards, MazeShift implements touch-native, glitch-free input layers:
- **Hybrid Tap + Dead-Zoned Swipe (Grid Games)**: Players can either **tap an adjacent cell** (≥ 44×44 pt hit target) or **swipe** with an `18 pt` dead-zone and `120 ms` direction latch so resting a palm/thumb on iPad never triggers erratic double-moves.
- **Calibrated Tilt + Virtual Gimbal (`Tilt Ball Maze`)**: `CoreMotion` accelerometer includes a one-tap **Calibrate Neutral Angle** button (playable flat on a desk or reclined at 45°) plus a zero-drift **On-Screen Virtual Gimbal Pad** fallback (also enabling full Simulator testing).
- **Persistent Beacon Drag (`Swarm Tide`)**: Touching or dragging places a persistent target beacon; lifting your finger leaves the beacon active so the swarm keeps flowing smoothly.
- **Mode-Locked Wall Forging (`Maze Forge TD`)**: Explicit `Draw Wall` / `Erase` / `Place Tower` segmented toggle prevents accidental wall edits when panning/zooming with two fingers.
- **Unambiguous Room Manipulation (`Sliding Rooms`)**: Direct single-finger drag snaps rooms to grid slots magnetically; a dedicated corner **Rotate 90°** tap badge prevents drag-vs-rotate confusion.
- **Separated Camera Control (`Camera Shift`)**: Dedicated 2-finger pan or thumb-friendly **Camera Shift Pad** kept separate from hero movement.
- **Zero-Lag Timing Check (`Timing Steps 3D`)**: Full-width `≥ 56 pt` bottom **STOP** button synced to `CADisplayLink` for deterministic frame-accurate stops.
- **Responsive iPad Scaling**: `MazeResponsiveBoardModifier` caps board width cleanly on 13-inch iPad while keeping `New`, `Undo`, `Hint`, `Reset`, and touch pads within comfortable thumb reach.

## 7. Accessibility, Responsive Layout & Appearance Gate
- Keep controls at least `44pt` on iOS and `48dp` on Android; where dense maze cells cannot meet that size, provide equivalent accessible move controls.
- Give interactive cells, actions, and game-state changes meaningful VoiceOver/TalkBack names, values, and hints; do not communicate hazards, goals, selection, or teams by color alone.
- Support larger text, compact/regular devices, and high-contrast appearances; wrap or scroll action groups instead of shrinking labels or clipping controls.
- Fit boards to available dimensions while preserving square/aspect-locked geometry and asset proportions; verify representative games in light, dark, and increased-contrast modes.
- Reuse existing theme assets when they meet the contrast and clarity needs; generate replacements only for a documented deficiency.

## 8. Verification & Gatekeeping Plan
- **Unit & Invariant Tests**: `swift test` covering all 20 engines (deterministic seed reproducibility, anti-softlock A*/BFS validation, physics sub-stepping, hyperbolic coordinate normalization, vision-cone wall occlusion, and fluid swarm particle conservation).
- **UI & Simulator Verification**: Build and run on iPhone + 13-inch iPad simulators; verify `New`, `Undo`, `Hint`, `Reset`, touch/gimbal controls, dark/light contrast, and progression unlocks across all 20 games.

## Look & Feel v2.0.0, ComfyUI Normalization & Gameplay Enhancements
- **Color Mode Parity**: Light (`#F7F5F0` / `#FFFFFF` / `#0F4C81` / `#D97706`), Dark (`#0B0E14` / `#151A24` / `#38BDF8` / `#FBBF24`), and High-Contrast AAA (`#FFFFFF` / `#000000`, `>= 7.0:1`, Material You dynamic color disabled in AAA).
- **ComfyUI Asset Grammar & Backdrop Normalization**: Generates Light/Dark banners, adaptive icons, and per-game/in-game sprites via Comfy Cloud (`flux1-dev.safetensors`) or local ComfyUI (`sd_xl_base_1.0.safetensors`) with deterministic Pillow/CoreGraphics fallback, locked `45°` isometric `62%` framing, and `#0B0E14` radial backdrop normalization.
- **3D Surfaces & Gameplay Guards**: `36pt/dp` Primary, `32pt/dp` Secondary/Toggle, and `36–38pt/dp` Keypad 3D frosted-glass buttons (`3.5pt/dp` lip, `2.5pt/dp` spring press); `Dokus3DBoardModifier` / `Dokus3DTileModifier`; `DokusStripedCardChrome` across all list, rules, and legal views; `10`-hint per-game cap; `5`-mistake / illegal-move loss guard; `TimelineView`-isolated timers; level/difficulty-switch re-randomization; and automatic StoreKit 2 / Play Billing v7 Pro activation.

## Privacy, Legal Disclaimers & Regulatory Compliance
- **Capability-Driven Deduction (`master_digital_compliance_privacy_disclaimers_standard`)**: Translates registered hardware, network, monetization, and gameplay capabilities into offline-first native Privacy Policy, Disclaimers & Terms (EULA), App Store / Google Play Nutrition Labels (`Data Not Collected`), System Permission manifests, and Accessibility Statements rendered in `DokusStripedCardChrome`.
- **Domain Compliance Scope**: Mathematical solvability & BFS/A* path warranty, vestibular & motion comfort advisory (`UIAccessibility.isReduceMotionEnabled` static-camera fallback for rotating/3D mazes), haptic intensity controls, and on-device AI path coach advisory.
- **CI Legal Invariant Gate**: Automated unit tests verify 100% capability-to-legal coverage, clean-room public-domain compliance, and zero forbidden trademark or ungrounded telemetry claims.
