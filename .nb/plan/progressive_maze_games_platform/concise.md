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

# MazeShift — Progressive Twist Maze Games Platform (Concise Plan)

## Objective
Deliver **MazeShift** (by **Neutron Binary**), a copyright-safe, progressive-level 20-game maze platform for iOS and Android that replaces standard dot-collecting formulas with shifting architecture, non-Euclidean geometry, acoustic/blind stealth, fluid swarms, physics tilting, card-roguelike traversal, tower-defense maze forging, tile painting, cyber-intrusion, and competitive arena brawls.

## 20-Game Roster by Mechanical Pillar

### 1. Shifting Geometry & Perspective Twists (5 Games)
1. **Hyperbolic Maze** (*HyperRogue*-inspired) — Non-Euclidean Poincaré-disk hyperbolic tiling; collect treasure & evade monsters as deeper lands unlock.
2. **Camera Shift** (*Nymphiad*-inspired) — Maze-platformer where every camera pan/shift physically alters wall & platform geometry.
3. **Sliding Rooms** (*Maze of the Mini-taur*-inspired) — Slide, rotate, and rearrange modular labyrinth rooms in real time to connect a path to the exit.
4. **Multi-Floor Citadel** (*DraculaR*-inspired) — Multi-floor castle where altering rooms on one floor dynamically mutates maze rules across other floors.
5. **Morphing Labyrinth** (*Living Labyrinth*-inspired) — Continuously morphing corridors where walls phase open and seal on rhythmic/step cycles.

### 2. Stealth, Darkness & Sensory Navigation (6 Games)
6. **Acoustic Stalker** (*NOX*-inspired) — Brutalist maze where a pursuing hunter tracks noise; manage sprint vs. crouch/tiptoe decibel radius.
7. **Blind Echo** (*Mind Its Steps*-inspired) — Hidden avatar position; deduce exact cell via stereo audio/haptic wall echoes and step counts.
8. **Flash Memory** (*LHOIP*-inspired) — Brief exit & trap flash before pitch darkness; race the timer from short-term spatial memory.
9. **WhiteOut: Hidden Path** (*WhiteOut*-inspired) — Invisible labyrinth where walls and safe tiles reveal only upon probe/contact.
10. **Torch Radius** (*Hollow Ground*-inspired) — Near-total darkness with a tight visibility cone and escalating hazards across deeper levels.
11. **Guard Cones** (*StealthMaze*-inspired) — Procedural line-of-sight stealth; time dashes around rotating/patrolling guard vision cones.

### 3. Physics, Fluids & Turn-Based Strategy (5 Games)
12. **Swarm Tide** (*Liquid War*-inspired) — Cursor-guided fluid particle swarm flowing through corridors to engulf and convert rival AI swarms.
13. **Card Labyrinth** (*Through The Dalia*-inspired) — Tactical card-driven roguelike where your hand of movement, shield, and warp cards governs survival.
14. **Timing Steps 3D** (*Maze 3D*-inspired) — 10-level turn-based campaign using a precision timing-bar skill check to earn movement steps past always-on traps.
15. **Tilt Ball Maze** (*Rolling Maze*-inspired) — Accelerometer / touch-tilt board physics rolling a sphere past pitfalls toward the goal.
16. **Ice Block Push** (*Penguin PUSH*-inspired) — Frictionless ice sliding + block-shoving combat to crush patrolling foes across progressive ice stages.

### 4. Path-Building, Hacking & Competitive Brawls (4 Games)
17. **Maze Forge TD** (*Maze Forge TD*-inspired) — Draw and forge maze walls yourself to route enemy waves past defensive towers, plus endless mode.
18. **Tile Painter** (*Tilez*-inspired) — 15 progressively tighter levels where every step flips floor tiles; paint 100% of the maze without trapping yourself.
19. **Node Intrusion** (*MAX HACKR V4.0*-inspired) — Cyber-intrusion graph maze navigating hostile network nodes before security trace reaches 100%.
20. **Arena Spell Brawl** (*Beer Gnomes & Gold*-inspired) — 2–3P competitive maze arena racing for gold while casting sabotage spells (AI bots + Pass & Play).

## Core Platform Pillars
- **Clean-Room Copyright-Safe Design**: Original Neutron Binary titles, codebases, and procedural/seeded level packs.
- **Comfy Cloud Asset & Visual Standards**: Transparent RGBA sprites (`white_bg_to_clean_rgba`, zero cast shadow) with strict **Actor (Gold/Ivory) vs. Opponent (Lapis Sapphire / Emerald / Ruby) vs. Hazard (Amber-Crimson) vs. Reward (Luminous Gem)** color separation, consistent cell-relative proportions (`0.85–0.90` Hero/Goal, `0.74–0.80` Actors/Guards, `0.42–0.52` Collectibles/Traps), and adaptive light/dark board themes.
- **Rules, Boundary Conditions & Anti-Softlock**: Explicit per-game rules/coach, A*/BFS path-connectivity guards (`Sliding Rooms`, `Maze Forge TD`), physics sub-stepping (`Tilt Ball Maze`), coordinate clamping (`Hyperbolic Maze`), and `Undo`/`Hint`/`Reset`/`New` recovery.
- **Glitch-Free Touch & Tilt Ergonomics (iPhone & 13-inch iPad)**: ≥ 44 pt tap targets + dead-zoned swipes, persistent swarm beacon, separated Draw/Erase/Tower modes, calibrated `CoreMotion` + virtual gimbal fallback (`Tilt Ball Maze`), and `CADisplayLink`-synced timing bar (`Timing Steps 3D`).
- **Sensory & Voice Integration**: `CoreHaptics` + spatial audio cues for blind/acoustic modes, plus Siri App Intents & Android App Actions.

## Accessibility, Responsive Layout & Appearance Gate
- Keep controls at least `44pt` on iOS and `48dp` on Android; where dense maze cells cannot meet that size, provide equivalent accessible move controls.
- Give interactive cells, actions, and game-state changes meaningful VoiceOver/TalkBack names, values, and hints; do not communicate hazards, goals, selection, or teams by color alone.
- Support larger text, compact/regular devices, and high-contrast appearances; wrap or scroll action groups instead of shrinking labels or clipping controls.
- Fit boards to available dimensions while preserving square/aspect-locked geometry and asset proportions; verify representative games in light, dark, and increased-contrast modes.
- Reuse existing theme assets when they meet the contrast and clarity needs; generate replacements only for a documented deficiency.

## Look & Feel v2.0.0 & Newer Game Enhancements
- **Cross-Platform Design & ComfyUI v2.0**: Inherits `master_neutron_binary_look_and_feel_standard` (`v2.0.0`) — Light (`#F7F5F0`), Dark (`#0B0E14`), and High-Contrast AAA (`>= 7.0:1`, Material You disabled in AAA); ComfyUI `flux1-dev.safetensors` / `sd_xl_base_1.0.safetensors` (with deterministic Pillow/CoreGraphics fallback) using Uniform Asset Grammar (`45°` isometric, `62%` framing) and `#0B0E14` radial backdrop normalization.
- **3D Frosted Glass & Gameplay UX**: `1.5s` splash, `54pt/dp` `TabBanner`, `36pt/dp` & `32pt/dp` 3D frosted-glass buttons (`3.5pt/dp` extruded lip, `2.5pt/dp` spring press), `DokusStripedCardChrome` across Discover, Play, Rules & Coach, Privacy Policy, and Disclaimers & Terms, `10`-hint cap, `5`-mistake/rule-check guard, `TimelineView`-isolated timers, difficulty-switch board re-randomization, and automatic StoreKit 2 / Play Billing v7 Pro activation.

## Privacy, Disclaimers & Regulatory Compliance
- Inherits `master_digital_compliance_privacy_disclaimers_standard` (`v1.0.0`): capability-driven legal deduction, on-device sandbox & zero telemetry (`Data Not Collected`), offline-first `DokusStripedCardChrome` legal cards, StoreKit 2 / Play Billing v7 Family Sharing terms, and automated CI legal invariant tests.
- **Domain-Specific Warranties**: Mathematical solvability & BFS/A* path warranty, vestibular & motion comfort advisory (`UIAccessibility.isReduceMotionEnabled` static-camera fallback for rotating/3D mazes), haptic intensity controls, and on-device AI path coach advisory.
