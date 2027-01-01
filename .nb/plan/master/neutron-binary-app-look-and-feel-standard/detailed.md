---
plan_id: master_neutron_binary_look_and_feel_standard
name: Neutron Binary Cross-Platform Look & Feel Standard (iOS + Android + ComfyUI)
version: 2.0.0
status: active
owner: percipience-design-systems
layer: master
maturity:
  stage: IMPLEMENTATION_READY
  implementation_status: production_proven
  test_coverage: 100
  production_ready: true
semantic_parity:
  composite_score: 0.99
  gate_status: PASSED
  vectors:
    ast_parity: 0.99
    contract_parity: 1.0
    behavior_parity: 0.99
    handover_parity: 0.99
    doc_parity: 0.99
    supply_chain_parity: 1.0
autonomous_execution:
  orchestrator_agent: agent_sequential_plan_orchestrator
  execution_engine: dynamic_dag
  worktree_isolation: true
  max_healing_loops: 3
  handoff_protocol: hmac_sha256_attested
  anti_drift_gate: true
plan_dag:
  layer: 0
  predecessors: []
  successors: [arbigent_physical_device_testing_platform, boardless_p2p_tabletop_platform, crossword_and_word_hunt_platform, indian_circular_card_games_platform, indian_heritage_board_and_war_games_platform, logic_puzzle_deduction_platform, progressive_maze_games_platform, spatial_packing_and_dissection_puzzle_platform, tactile_knot_and_mechanical_puzzle_platform, ultra_rare_indian_games_platform]
  emits:
    capabilities: [1_5s_startup_splash_screen_with_hero_banner_subtle_attribution, banner_integrated_root_tab_headers, comfyui_automated_asset_pipeline, human_readable_filter_capsule_dropdowns, light_dark_high_contrast_aaa_color_mode_parity, normalized_compact_button_single_row_keypad_styles, obsidian_prussian_sapphire_solar_gold_palette_tokens, sectioned_spatial_grids_32pt_32dp_edge_hit_targets, uniform_1_based_rule_check_messaging_win]
    specs: [.nb/context/contracts/cross_platform_design_tokens_contract.yaml, workplace/config/puzzle_design_tokens.yaml]
---

# Neutron Binary Cross-Platform Look & Feel Standard — Detailed Specification (iOS + Android + ComfyUI)

## 1. Cross-Platform Color Modes & Token Parity (`obsidian_sapphire_gold_palette_tokens`, `light_dark_aaa_color_mode_parity`)

All Neutron Binary apps share one canonical token source (`puzzle_design_tokens.yaml`) generating `DesignTokens.swift` (iOS SwiftUI) and `Color.kt` / `Theme.kt` / `Type.kt` (Android Jetpack Compose Material 3). Dynamic Color (Material You) is disabled by default (`dynamicColor = false`) so brand surfaces and contrast ratios remain identical across all iOS and Android devices.

| Token | Light Mode | Dark Mode | High-Contrast AAA |
| :--- | :--- | :--- | :--- |
| `surface_primary` | `#F7F5F0` (Alabaster Vellum) | `#0B0E14` (Deep Obsidian) | `#FFFFFF` / `#000000` |
| `surface_elevated` | `#FFFFFF` (Pure Ivory) | `#151A24` (Graphite Slate) | `#FFFFFF` / `#000000` |
| `text_primary` | `#0F172A` | `#F8FAFC` | `#000000` / `#FFFFFF` |
| `accent_brand` | `#0F4C81` (Prussian Sapphire) | `#38BDF8` (Sky Sapphire) | `#0F4C81` / `#38BDF8` |
| `accent_secondary` | `#D97706` (Solar Gold) | `#FBBF24` (Bright Gold) | `#B45309` / `#FBBF24` |
| `voice_pulse` | `#4F46E5` (Electric Indigo) | `#818CF8` | `#4F46E5` / `#818CF8` |

- **Typography**: `SF Pro` + `SF Mono` (`tnum`) on iOS; `Google Sans / Roboto` + `Roboto Mono` (`fontFeatureSettings = "tnum"`) on Android.

## 2. ComfyUI Dual-Mode Asset Pipeline (`comfyui_cross_platform_asset_pipeline`)

Visual assets (app icons, hero banners, unique per-game thumbnails `Game_<id>`, and in-game sprites `InGame_*`) are generated uniformly for both platforms:
- **Comfy Endpoint**: Connects to managed Comfy Cloud (`https://cloud.comfy.org`, `flux1-dev.safetensors`) or local ComfyUI (`http://127.0.0.1:8188`), conditioned with deterministic seeds and negative prompts (`text, watermark, letters, numbers, blurry, cluttered`).
- **2.1 Strict Asset Uniformity Guidelines ("One Studio World" Rule)**:
  1. **Locked Camera & Framing**: Every icon/game asset uses a fixed `45°` isometric studio macro angle with the hero object occupying `~62%` of the frame and `~19%` clean margin on all four edges.
  2. **Locked Material & Lighting Grammar**: All assets share the exact same prompt envelope: anodized Prussian Sapphire (`#0F4C81`), brushed Solar Gold (`#D97706`), and frosted crystal glass illuminated by a uniform top-left cool rim light and soft warm key light over a solid matte Deep Obsidian (`#0B0E14`) cyclorama.
  3. **Mandatory Post-Processing Backdrop Normalization & Transparent Sprites**: Every downloaded card/icon image is post-processed with a smooth radial edge-feather into exact `#0B0E14` along the outer `18%` border, while **all in-game pieces/tokens (`InGame_*`) are exported as `RGBA` PNGs with transparent backgrounds** (edge flood-fill / chroma-luminance alpha matte) so sprites float cleanly on any 3D board surface.
- **Dual-Mode Export**:
  - **iOS (`App/Assets.xcassets/`)**: `AppIcon.appiconset` (`1024×1024`), `HeroBanner.imageset` (`1344×768`), `Game_<id>.imageset` (`512×512`), and `InGame_*.imageset` (`512×512`).
  - **Android (`res/`)**: Adaptive icon (`mipmap-xxxhdpi/ic_launcher_foreground.png` + `#0B0E14` background), `drawable-nodpi/` & `drawable-night-nodpi/` banners and per-game cards.
- **Deterministic Fallback**: If Comfy Cloud or local ComfyUI is unavailable, a programmatic Pillow/CoreGraphics renderer produces exact vector-clean assets in the canonical palette so builds never block.

## 3. Startup Splash, Banner Headers & Subtle Attribution

| Pattern | iOS (SwiftUI) | Android (Jetpack Compose) |
| :--- | :--- | :--- |
| **1.5s Splash Screen** | `AppSplashView` over `#0B0E14`, `180pt` banner (`20pt` radius), `0.35s` `.easeOut` fade | `androidx.core.splashscreen` + `AnimatedVisibility` `1.5s` `#0B0E14` overlay (`180dp` banner) |
| **Root Tab Header** | `54pt` `TabBanner(title:subtitle:)` + `.toolbar(.hidden, for: .navigationBar)` | `54dp` `TabBanner(title, subtitle)` + omitted root `TopAppBar` |
| **Child Screen Header** | Standard `NavigationStack` bar with back button | Material 3 `TopAppBar` with `NavigateUp` icon |
| **Subtle Attribution** | Muted `caption2` `"by Neutron Binary"` on splash, banners, paywall footer, About | Muted `labelSmall` (`alpha = 0.70f`) `"by Neutron Binary"` |

## 4. Normalized Buttons, Dropdowns & Spatial Grids

- **Primary Button**: `36pt`/`36dp` min height, `9pt`/`9dp` radius, `.footnote.weight(.semibold)` / `labelMedium`, single-line (`maxLines = 1`).
- **Secondary / Toggle Button**: `32pt`/`32dp` min height, `8pt`/`8dp` radius, `.caption.weight(.semibold)` / `labelSmall`; `isActive` switches from `11%` tint fill to solid tint + white text.
- **Single-Row Keypad**: `HStack(spacing: 5)` / `Row(horizontalArrangement = Arrangement.spacedBy(5.dp))` with `36–38pt/dp` height and `tnum` digits.
- **Filter Capsules**: Human-readable `displayName` strings (zero `snake_case`), `chevron.down` / `Icons.Rounded.KeyboardArrowDown`, `11%` tinted capsule.
- **Sectioned Grids & Hit Targets**: `9×9` grids use `2pt/2dp` inner spacing and `6pt/6dp` box gaps (`3,3,3 × 3,3,3`); `4×4` quadrants use `5pt/5dp` gaps (`2,2 × 2,2`). Thin `3–6pt/dp` edge lines sit inside `32pt/32dp` hit targets (`.contentShape(Rectangle())` / `Modifier.sizeIn(minWidth = 32.dp, minHeight = 32.dp)`).

## 5. 3D Glass Surfaces, Beveled Boards, Striped Lists & Legal Cards

### 5.1 3D Frosted-Glass Buttons (`DokusGlassSurface` / Compose Glass Surface)
- **Glass Base**: `.ultraThinMaterial` (iOS) / translucent frosted surface (Android) layered under a diagonal `tint` gradient and a top-to-bottom specular white highlight.
- **Dual Outlines & 3D Extruded Lip**: `1.5pt` top-lit inner specular `strokeBorder` + `1pt` outer `tint` stroke, anchored by a `3.5pt/3.5dp` extruded darker bottom lip (`1pt` when pressed) and `2.5pt/2.5dp` spring press depression (`scaleEffect(0.97)`).

### 5.2 3D Board Frames, Tactile Tiles & Glossy Marbles
- **3D Board Tablet (`Dokus3DBoardModifier`)**: Frosted `.ultraThinMaterial` container, `1.5pt` dual inner/outer outlines, `4pt` extruded bottom lip, and ambient shadow (`radius: 10, y: 5`).
- **Lightweight 3D Tiles (`Dokus3DTileModifier`)**: Top-to-bottom specular sheen, `1pt` inner top highlight, `1–2pt` bottom lip, and crisp outer stroke — **without** per-cell offscreen `.shadow(...)` passes on unselected tiles so 81-cell and `21×21` (441-cell) grids remain 60fps.
- **3D Glossy Marble Tokens**: 9-way maximally differentiable palette (Crimson `#DC2626`, Tangerine `#EA580C`, Canary `#FACC15`, Emerald `#16A34A`, Sky Cyan `#06B6D4`, Royal Cobalt `#1D4ED8`, Vivid Magenta `#EC4899`, Royal Violet `#7C3AED`, Charcoal `#374151`) rendered with off-center `RadialGradient` specular core, shaded lower-right rim, and neutral dark-slate keypad backing.

### 5.3 Striped 3D Cards Across Lists, Rules & Legal Pages (`DokusStripedCardChrome`)
- **Alternating Accent Stripes**: Even cards use Prussian Sapphire (`#0F4C81`), odd cards use Solar Gold (`#D97706`) with a `4.5pt/4.5dp` vertical left stripe, `11–12%` to `4%` diagonal tint wash over `.ultraThinMaterial`, `1.5pt` bottom lip, and `1pt` top-lit border.
- **3D Embossed Typography**: Section and card titles use `.system(.subheadline, design: .rounded).weight(.bold)` (iOS) / rounded bold `titleSmall` (Android) with a subtle `0.5pt` depth shadow (`y: 1`); list dividers are hidden (`.listStyle(.plain)` + `.listRowSeparator(.hidden)`).
- **Uniform Coverage**: Applied identically across **Discover**, **Play**, **Rules & Coach** (game selector, rules/setup, heuristics, walkthroughs, testing tier controls), **Privacy Policy**, and **Disclaimers & Terms of Use** (with `TabBanner` headers).

## 6. Uniform Messaging, Hints, StoreKit 2 & Performance Standards

- **Rule-Check Messaging**: `"[Display Name] — [Rule]: [1-based Row/Col Detail]."` and `"[Display Name] solved — all constraints verified."`.
- **10-Hint Per-Game Cap**: All playable boards enforce `maxHints = 10`, display remaining count (`"Hint (N)"`), disable when exhausted, and reset on **Reset**, **New**, or level change.
- **Automatic Payment Activation**: StoreKit 2 (`Transaction.updates` + `Transaction.currentEntitlements`) and Play Billing v7 automatically activate Pro and dismiss the paywall upon verified payment, renewal, or Ask-to-Buy approval, with a **Restore Purchases** action.
- **Win:Loss Tracking**: `XW : YL (Z%)` capsule in hub header opening `PlayerHistoryView` / `PlayerHistoryScreen`.
- **Runtime Performance**: Solve timers isolate 1-second ticks inside `TimelineView(.periodic(...))` so puzzle grids never re-render per second; undo stacks are capped at `50` snapshots; level switching always generates a fresh `seed` + level-salted board.

## 7. Verification Gates
- **iOS**: `SwiftUI SnapshotTests` across Light, Dark, and AAA High-Contrast modes + `swift test` across all 21 puzzles.
- **Android**: `Roborazzi` / Compose screenshot parity tests across Light, Dark, and AAA modes.
- **Contrast Gate**: Automated WCAG AA (`>= 4.5:1`) and AAA (`>= 7.0:1`) verification.
