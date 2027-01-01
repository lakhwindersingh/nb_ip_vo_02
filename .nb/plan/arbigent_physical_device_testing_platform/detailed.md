---
plan_id: arbigent_physical_device_testing_platform
name: Arbigent Physical iOS Device AI Testing Platform
version: 1.1.0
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
  layer: 2
  predecessors:
  - plan_id: boardless_p2p_tabletop_platform
  - plan_id: indian_heritage_board_and_war_games_platform
  - plan_id: master_digital_compliance_privacy_disclaimers_standard
  - plan_id: master_neutron_binary_look_and_feel_standard
  successors: []
  emits:
    capabilities: [arbigent_cli_and_maestro_wda_orchestrator, automated_video_and_annotated_screen_evidence_capture, capability_driven_privacy_and_disclaimers, comfyui_flux_radial_backdrop_asset_pipeline, ipad_split_view_and_tablet_scaling_test_suite, iphone_handheld_ergonomics_test_suite, multipeer_connectivity_dual_device_p2p_testing, neutron_binary_3d_glass_look_and_feel, storekit_paywall_and_quota_gate_verification, vision_llm_screenshot_reasoning_loop, wcag_2_2_aaa_accessible_legal_and_game_ui, wcag_aaa_contrast_and_dynamic_type_audit]
    specs: []
---

# Arbigent Physical iOS Device AI Testing Platform (Detailed Plan)

**Author**: Neutron Binary Context Engineering  
**Target Hardware**: Physical Apple iPhone & Apple iPad running iOS 18+ / iPadOS 18+  
**Testing Framework**: **Arbigent** (`takahirom/arbigent`) + **Maestro** iOS Driver / `idb` / WebDriverAgent  
**AI Reasoning Backends**: Gemini 2.0 Flash / Pro (`ARBIGENT_AI_PROVIDER=gemini`) or OpenAI GPT-4o  

---

## 1. Executive Summary & Test Architecture
Arbigent executes automated, resilient black-box UI testing by treating the screen as a human tester does:
1. **Vision-Driven Loop**: Captures screenshots of the physical iPhone/iPad over USB or local network.
2. **Multimodal LLM Reasoning**: Passes the screenshot and natural language goal to a vision model (Gemini 2.0 Flash / GPT-4o) to determine UI elements, visual layout state, and next actions.
3. **Driver Execution**: Issues native taps, drags, scrolls, and key entries via Maestro / iOS WebDriverAgent / idb.
4. **Self-Healing Exploration & Assertions**: Unlike brittle coordinate-based or element-ID-based UI tests, Arbigent dynamically adjusts to responsive layout changes between iPhone and iPad, dynamic type size adjustments, and animation timings.

```mermaid
flowchart TD
    subgraph Host["macOS Test Workstation"]
        CLI["Arbigent CLI Orchestrator"]
        LLM["Vision Model (Gemini / OpenAI)"]
        Maestro["Maestro iOS Driver / WDA"]
        Runner["Dual-Device P2P Test Runner"]
    end

    subgraph Hardware["Physical Test Devices"]
        iPhone["Physical iPhone (P2P Client / Handheld UX)"]
        iPad["Physical iPad (P2P Host / Split-View Tablet UX)"]
    end

    CLI --> LLM
    CLI --> Maestro
    Runner --> iPhone
    Runner --> iPad
    Maestro -.->|USB / devicectl| iPhone
    Maestro -.->|USB / devicectl| iPad
    iPhone <-->|MultipeerConnectivity (Bluetooth/Wi-Fi)| iPad
```

---

## 2. Toolchain Prerequisites & Physical Device Provisioning

### 2.1 macOS Workstation Setup
```bash
# 1. Verify Xcode Command Line Tools and connected device discovery
xcode-select --install
xcrun devicectl list devices

# 2. Install Maestro CLI
curl -fsSL "https://get.maestro.mobile.dev" | bash
export PATH="$PATH:$HOME/.maestro/bin"

# 3. Install Facebook IDB (iOS Development Bridge)
brew tap facebook/fb
brew install idb-companion

# 4. Install Arbigent CLI
git clone https://github.com/takahirom/arbigent.git /tmp/arbigent
cd /tmp/arbigent && ./gradlew :cli:installDist
export PATH="$PATH:/tmp/arbigent/cli/build/install/cli/bin"
```

### 2.2 Physical Device Provisioning
1. **Enable Developer Mode**: On both iPhone and iPad: Settings $\to$ Privacy & Security $\to$ Developer Mode $\to$ Turn ON $\to$ Restart device $\to$ Trust Computer.
2. **Obtain Device UDIDs**:
   ```bash
   xcrun devicectl list devices
   # Export values:
   export IPHONE_UDID="<YOUR_IPHONE_UDID>"
   export IPAD_UDID="<YOUR_IPAD_UDID>"
   ```
3. **Model API Configuration**:
   ```bash
   export ARBIGENT_AI_PROVIDER="gemini"
   export GEMINI_API_KEY="<YOUR_GEMINI_API_KEY>"
   export ARBIGENT_MODEL="gemini-2.0-flash"
   ```

---

## 3. Test Tiers Across the 6 Production Apps

### 3.1 Suite 1: Cold Launch & Smoke Verification
- Verify cold launch, permission dialogs (Local Network, Bluetooth, Notifications), and home catalog rendering within 3.0 seconds.

### 3.2 Suite 2: Core Gameplay & Rule Validation
- **Udokus**: Dotted cage sums, candidate pencil marks, duplicate conflict alerts, undo rollback.
- **Ganjifa**: 10-suit Dashavatara Ganjifa deal, Raja/Pradhan trick lead, Day/Night suit rank evaluation.
- **Knotas**: Vertex dragging physics, planar graph untangling, red-to-gold intersection resolution.
- **LexiconForge**: American Crossword clue selection, letter entry, active word highlight, StoreKit 2 paywall links.
- **PasaCowrie**: Cowrie shell physics roll, Chaupar/Pachisi pawn advancement, safe sanctuary immunity.
- **RoomBoard**: MultipeerConnectivity local discovery, pairing, and real-time turn handover sync.

### 3.3 Suite 3: Accessibility & UI Ergonomics (WCAG AAA)
- Contrast verification $\ge 7:1$ against board background; dynamic type scaling without button label clipping.

---

## 4. Dual-Device MultipeerConnectivity P2P Architecture
In `RoomBoard`, matches run peer-to-peer without central servers:
1. **iPad (Host)**: Creates match, broadcasts service type over `MultipeerConnectivity` via Bonjour & Bluetooth Low Energy.
2. **iPhone (Client)**: Browses local network, discovers iPad's broadcast, and requests connection.
3. **Handshake**: Host accepts invitation, initializes game state, and sends binary game board snapshot.
4. **Turn Alternation**: Active device executes move, serializes delta packet, and awaits peer confirmation.

---

## 5. Execution Runbook & Evidence Reporting
```bash
# Single-device execution
arbigent run \
  --scenario user/plans/arbigent_scenarios/udokus_gameplay_and_notes.yaml \
  --output user/plans/arbigent_reports/udokus_iphone/

# Dual-device execution
arbigent run-dual \
  --scenario user/plans/arbigent_scenarios/roomboard_p2p_dual_device.yaml \
  --output user/plans/arbigent_reports/roomboard_p2p/
```

### Automated Evidence Outputs:
- `run.log`: Timestamped LLM decision and driver action log.
- `annotated_screenshots/`: Step-by-step visual frames with action bounding boxes.
- `reproduction_video.mp4`: Continuous high-definition gameplay recording for App Review verification.
- `audit_summary.json`: Step latencies, assertion results, and WCAG contrast metrics.

## Look & Feel v2.0.0, ComfyUI Normalization & Gameplay Enhancements
- **Color Mode Parity**: Light (`#F7F5F0` / `#FFFFFF` / `#0F4C81` / `#D97706`), Dark (`#0B0E14` / `#151A24` / `#38BDF8` / `#FBBF24`), and High-Contrast AAA (`#FFFFFF` / `#000000`, `>= 7.0:1`, Material You dynamic color disabled in AAA).
- **ComfyUI Asset Grammar & Backdrop Normalization**: Generates Light/Dark banners, adaptive icons, and per-game/in-game sprites via Comfy Cloud (`flux1-dev.safetensors`) or local ComfyUI (`sd_xl_base_1.0.safetensors`) with deterministic Pillow/CoreGraphics fallback, locked `45°` isometric `62%` framing, and `#0B0E14` radial backdrop normalization.
- **3D Surfaces & Gameplay Guards**: `36pt/dp` Primary, `32pt/dp` Secondary/Toggle, and `36–38pt/dp` Keypad 3D frosted-glass buttons (`3.5pt/dp` lip, `2.5pt/dp` spring press); `Dokus3DBoardModifier` / `Dokus3DTileModifier`; `DokusStripedCardChrome` across all list, rules, and legal views; `10`-hint per-game cap; `5`-mistake / illegal-move loss guard; `TimelineView`-isolated timers; level/difficulty-switch re-randomization; and automatic StoreKit 2 / Play Billing v7 Pro activation.

## Privacy, Legal Disclaimers & Regulatory Compliance
- **Capability-Driven Deduction (`master_digital_compliance_privacy_disclaimers_standard`)**: Translates registered hardware, network, monetization, and gameplay capabilities into offline-first native Privacy Policy, Disclaimers & Terms (EULA), App Store / Google Play Nutrition Labels (`Data Not Collected`), System Permission manifests, and Accessibility Statements rendered in `DokusStripedCardChrome`.
- **Domain Compliance Scope**: Ephemeral RAM-only device-camera/screen-capture vision assertions (zero cloud frame upload), on-device AI verification advisory notices, and clean-room test harness isolation.
- **CI Legal Invariant Gate**: Automated unit tests verify 100% capability-to-legal coverage, clean-room public-domain compliance, and zero forbidden trademark or ungrounded telemetry claims.

## Accessibility, Responsive Layout & Appearance Gate
- Keep controls at least `44pt` on iOS and `48dp` on Android; provide VoiceOver/TalkBack-operable alternatives for drag-only or dense-cell interactions.
- Give interactive puzzle pieces, cells, cards, tokens, dials, and game-state changes meaningful names, values, and hints; do not rely on color alone for game state.
- Support Dynamic Type / larger text, compact/regular devices, and Light, Dark, and High-Contrast AAA (`>= 7.0:1`) appearances without clipping action rows or instructions.
- Size boards to available space while preserving aspect ratios and artwork; verify representative game families across Light, Dark, and increased-contrast modes.
- Reuse existing artwork when it remains clear across themes; generate new assets only for a documented accessibility or contrast deficiency.
