---
plan_id: spatial_packing_and_dissection_puzzle_platform
name: Spatial Packing & Geometric Dissection Puzzle Platform
version: 1.0.0
status: planned
owner: percipience-domain-apps
layer: 1
maturity:
  stage: IMPLEMENTATION_READY
  implementation_status: planned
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
  - plan_id: master_neutron_binary_look_and_feel_standard
  - plan_id: master_siri_ai_app_intents_foundation
  successors: []
  emits:
    capabilities: [ai_optimal_placement_coach_and_hint_system, historical_polygon_dissection_and_hinge_engine, knuth_algorithm_x_dlx_polyomino_solver, macmahon_edge_color_matching_validator, neutron_binary_3d_glass_look_and_feel, parametric_3d_stl_fabrication_exporter, polycube_3d_voxel_orientation_engine, printable_svg_pdf_cutout_template_generator, progressive_100_level_packing_campaign, public_domain_20_puzzle_and_tool_catalog, siri_and_gemini_voice_placement_hints]
    specs: []
---

# Spatial Packing & Geometric Dissection Puzzle Platform — Concise Plan

## 1. Vision & Copyright-Free Guarantee
Pure combinatorial geometry, polyomino/polycube packings, and century-old geometric dissections are **unencumbered by copyright**, allowing unrestricted digital play, custom frame generation, laser/cardboard cutting, and 3D printing. This platform unifies **20 copyright-free spatial puzzles and open fabrication/digital tracks** into a single modular engine with exact mathematical solvers and printable/3D-printable outputs.

## 2. 20-Item Catalog (3 Tracks)
1. **Public Domain Polyomino & Polycube Packings (11 Puzzles)**:
   - Standard 12 Pentominoes (`6×10`, `5×12`, `4×15`, `3×20`), `8×8` Checkerboard Pentominoes (Dudeney Problem), One-Sided Pentominoes (18 pieces into `9×10` / `6×15`), Order 1–5 Complete Polyomino Set (21 pieces, 89 squares in `9×10` with 1 hole), 35 Free Hexominoes (210 squares into symmetrical polygons/crosses/Aztec diamonds), 3D Pentacube Box Packing (`6×5×2` & `5×4×3`), 29 Pentacubes (`5×5×5` with 20-cube hollow core or `29×5×1` slab), Conway's Cube Puzzle (perpendicular orientation staggering), Slothouber–Graatsma Puzzle (`3×3×3` unique solution), Hoffman's Packing Puzzle (27 identical `A×B×C` cuboids into `(A+B+C)^3`), and MacMahon Squares (24 4-triangle color-matched tiles with solid border).
2. **Historical Public Domain Dissection Puzzles (6 Puzzles)**:
   - Tangram (7 pieces), Stomachion / Archimedes' Square (14 pieces, 536 solutions), Dudeney's Haberdasher's Problem (1902, 4-piece hinged/loose triangle ↔ square), Sam Loyd's 5-Piece Square Dissection (1901 → cross/rectangle/right triangle), The Four T's Puzzle (45° cut T-shapes → square), and Greek Cross to Square (4-piece rotational dissection).
3. **Open-Source Digital, Printable & Fabrication Tracks (3 Tracks)**:
   - **Exact-Cover & Solver Engine**: Knuth's Algorithm X (Dancing Links / DLX) for 2D/3D polyominoes, inspired by open-source catalogs (*Polyominoes: Puzzles & Solutions*).
   - **Printable Cutout & 3D STL Exporter**: Parametric SVG/PDF templates (wood/cardboard) and watertight STL meshes (home 3D printing with tolerance kerf/clearance).
   - **Progressive Interactive Campaign**: 100-level `8×8` & multi-frame progressive packing mode with rotation, flip, and hint controls (inspired by *PuzzlePave*).

## 3. Core Engineering & Look-and-Feel Standards
- **Exact Solvers & Symmetry Deduplication**: DLX exact-cover matrix construction with dihedral (`D4`) / octahedral (`O_h`) symmetry canonicalization and Burnside/mirror filtering for one-sided vs. free sets.
- **Physical Fabrication Accuracy**: Parametric unit size (`mm`), laser kerf compensation, and 3D-print tolerance (`0.15–0.30 mm` clearance) across all SVG/PDF/STL exports.
- **Standardized 3D Look & Feel**: Inherits `master_neutron_binary_look_and_feel_standard` — Obsidian/Sapphire/Gold palette, 3D frosted-glass controls, beveled wooden/anodized tiles, and ComfyUI/procedural fallback iconography.

## Accessibility, Responsive Layout & Appearance Gate
- Keep controls at least `44pt` on iOS and `48dp` on Android; provide VoiceOver/TalkBack-operable rotate, flip, and grid-coordinate placement alternatives for drag-only interactions.
- Give every polyomino, polycube, dissection polygon, and MacMahon edge meaningful labels, coordinates, and non-color pattern/symbol encodings (never rely on color alone).
- Support Dynamic Type / larger text, compact/regular devices, and high-contrast light/dark modes without clipping action rows or board aspect ratios.
