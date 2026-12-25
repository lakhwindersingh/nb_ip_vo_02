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
  composite_score: 0.990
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
  successors: []
  emits:
    capabilities: [obsidian_sapphire_gold_palette_tokens, light_dark_aaa_color_mode_parity, comfyui_cross_platform_asset_pipeline, startup_splash_banner_choreography, banner_integrated_root_tab_headers, normalized_compact_button_and_keypad_styles, human_readable_filter_capsule_dropdowns, subtle_publisher_attribution_standard, sectioned_spatial_grid_and_32pt_edge_hit_targets, uniform_rule_validation_messaging_and_legal_pages]
    specs: [workplace/config/puzzle_design_tokens.yaml, .nb/context/contracts/cross_platform_design_tokens_contract.yaml]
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

Visual assets (app icons, hero banners, category illustrations) are generated uniformly for both platforms:
- **ComfyUI Endpoint**: Connects to local ComfyUI (`http://127.0.0.1:8188`, `sd_xl_base_1.0.safetensors`) or `comfy_cloud`, conditioned with deterministic seeds, brand hex color descriptors, and negative prompts (`text, watermark, letters, numbers, blurry`).
- **Dual-Mode Export**:
  - **iOS (`App/Assets.xcassets/`)**: `AppIcon.appiconset` (`1024×1024`), `HeroBanner.imageset` (`1344×768`), and category `.imageset`s with Light + Dark appearance variants (`Any, Dark`).
  - **Android (`res/`)**: Adaptive icon (`mipmap-xxxhdpi/ic_launcher_foreground.png` + `#0B0E14` background), `drawable-nodpi/` & `drawable-night-nodpi/` banners and category cards.
- **Deterministic Fallback**: If the local ComfyUI daemon or cloud GPU is unavailable, a programmatic Pillow/CoreGraphics renderer produces exact vector-clean assets in the canonical palette so builds never block.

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

## 5. Uniform Messaging, Stats & Legal Pages

- **Rule-Check Messaging**: `"[Display Name] — [Rule]: [1-based Row/Col Detail]."` and `"[Display Name] solved — all constraints verified."`.
- **Win:Loss Tracking**: `XW : YL (Z%)` capsule in hub header opening `PlayerHistoryView` / `PlayerHistoryScreen`.
- **In-App Legal**: Dedicated **Privacy Policy**, **Disclaimers & Terms of Use**, and **Compliance & Accessibility** screens.

## 6. Verification Gates
- **iOS**: `SwiftUI SnapshotTests` across Light, Dark, and AAA High-Contrast modes.
- **Android**: `Roborazzi` / Compose screenshot parity tests across Light, Dark, and AAA modes.
- **Contrast Gate**: Automated WCAG AA (`>= 4.5:1`) and AAA (`>= 7.0:1`) verification.
