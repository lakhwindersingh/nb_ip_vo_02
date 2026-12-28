# Arbigent Physical Device Testing Plan: 6 Heritage & Logic iOS Applications

**Author**: Neutron Binary Context Engineering  
**Target Applications**:
1. **Udokus** (`com.neutronbinary.udokus`) — 21 Logic Grid Puzzles
2. **ChakraPatra** (`com.neutronbinary.chakrapatra`) — 16 Classical Ganjifa Card Games
3. **Knotas** (`com.neutronbinary.knotas`) — 20 Tactile & Mechanical Puzzles
4. **LexiconForge** (`com.neutronbinary.lexiconforge`) — 25 Word & Crossword Construction Games
5. **PasaCowrie** (`com.neutronbinary.pasacowrie`) — 20 Indian Heritage Board Games
6. **RoomBoard** (`com.neutronbinary.roomboard`) — 12 Tabletop Games with Near-Field P2P Multiplayer

**Physical Test Hardware**:
- **Device 1 (iPhone)**: Primary handheld testbed (compact portrait UI, Dynamic Island / notch clearances, single-hand touch zones, P2P Client).
- **Device 2 (iPad)**: Large-screen tablet testbed (multi-column split-view layouts, high-resolution board scaling, P2P Host / Master Room).

**Testing Framework**: **Arbigent** (`takahirom/arbigent`) — AI agent UI testing framework combining multimodal vision models (Gemini / OpenAI), goal-directed autonomous exploration, and deterministic scenario assertions over iOS device drivers (Maestro / WebDriverAgent).

---

## 1. Executive Summary & Test Architecture

Arbigent executes automated, resilient black-box UI testing by treating the screen as a human tester does:
1. **Vision-Driven Loop**: Captures screenshots of the physical iPhone/iPad over USB or local network.
2. **Multimodal LLM Reasoning**: Passes the screenshot and natural language goal to a vision model (e.g., Gemini 2.0 Flash / Pro or GPT-4o) to determine UI elements, visual layout state, and next actions.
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

## 2. Hardware Setup & Device Assignment Matrix

### 2.1 Device Role Matrix

| Application | iPhone Focus Area | iPad Focus Area | Dual-Device Synergy |
| :--- | :--- | :--- | :--- |
| **Udokus** | 9x9 grid thumb ergonomics, number pad reachability, Dynamic Island clearance. | 21x21 Samurai Sudoku layout, candidate notes split panel, landscape orientation. | Individual solo testing. |
| **ChakraPatra** | Circular 12-card hand fanning, trick discard pile visibility, single-tap play. | Multi-hand trick table, historical text sidebar, 8/10/12 suit Ganjifa decks. | Individual solo testing vs AI opponent. |
| **Knotas** | Node dragging precision on 4.7"–6.7" screens, haptic feedback triggers. | Complex mechanical graph puzzles (30+ vertices), dual-hand pinch-to-zoom. | Individual solo testing. |
| **LexiconForge** | Keyboard avoidance, on-screen clue scrolling, quick anagram tapping. | Side-by-side Crossword grid & clue lists, Anagram wheel split layout. | Individual solo testing. |
| **PasaCowrie** | Cowrie shell throw tap target, board track auto-scrolling, pawn selection. | Full 2D/3D board rendering (Pachisi, Chaupar, Ashta Chamma), multi-token piles. | Pass-and-play validation on tablet. |
| **RoomBoard** | Client room discovery, peer joining, move submission over local mesh. | Host room creation, table broadcast, referee state broadcast, master spectator view. | **Core Dual-Device Scenario**: MultipeerConnectivity local P2P sync. |

---

## 3. Toolchain & Environment Prerequisites

### 3.1 macOS Host Dependencies
Run the following setup on the Mac workstation connected to both devices:

```bash
# 1. Install Xcode Command Line Tools & verify device discovery
xcode-select --install
xcrun devicectl list devices

# 2. Install Maestro CLI (underlying driver for iOS physical automation)
curl -fsSL "https://get.maestro.mobile.dev" | bash
export PATH="$PATH:$HOME/.maestro/bin"

# 3. Install Facebook IDB (iOS Development Bridge)
brew tap facebook/fb
brew install idb-companion

# 4. Install Arbigent CLI (via GitHub release or build from source)
# Download latest binary from https://github.com/takahirom/arbigent/releases
# or clone and build via Gradle:
git clone https://github.com/takahirom/arbigent.git /tmp/arbigent
cd /tmp/arbigent && ./gradlew :cli:installDist
export PATH="$PATH:/tmp/arbigent/cli/build/install/cli/bin"
```

### 3.2 Physical Device Provisioning
1. **Enable Developer Mode**:
   - On both iPhone and iPad: Settings -> Privacy & Security -> Developer Mode -> Turn ON -> Restart device -> Trust Computer.
2. **Obtain Device UDIDs**:
   ```bash
   xcrun devicectl list devices
   # Note down:
   # IPHONE_UDID="00008110-001234567890ABCD"
   # IPAD_UDID="00008120-001234567890CDEF"
   ```
3. **Verify App Installation**:
   Ensure all 6 `.ipa` or development builds are signed and installed on both devices:
   ```bash
   xcrun devicectl device install app --device <IPHONE_UDID> /path/to/Udokus.ipa
   xcrun devicectl device install app --device <IPAD_UDID> /path/to/Udokus.ipa
   ```

### 3.3 AI Model Configuration
Set your vision model credentials in your environment or local `.env`:
```bash
export ARBIGENT_AI_PROVIDER="gemini"
export GEMINI_API_KEY="<YOUR_GEMINI_API_KEY>"
export ARBIGENT_MODEL="gemini-2.0-flash"
```

---

## 4. Test Suites & Strategy Across the 6 Apps

### 4.1 Suite 1: Launch & Smoke Verification (All Apps)
- **Goal**: Verify cold launch, permission prompts (Local Network, Notifications), and main menu rendering within 3 seconds.
- **Assertion**: No crash, navigation bar visible, all game modes selectable.

### 4.2 Suite 2: Core Gameplay & Rule Enforcement
- **Udokus**: Select Classic / Killer / Samurai Sudoku -> Enter candidate numbers -> Test conflict highlight (red duplicate numbers) -> Tap "Undo" -> Verify state reverted.
- **ChakraPatra**: Start Dashavatara Ganjifa match -> Verify 10 suits deal -> Verify lead card follows Day (Surya/Raja) or Night (Chandra/Pradhan) rank inversion -> Play trick -> Verify trick won by highest card.
- **Knotas**: Select Planar Untangle puzzle -> Verify overlapping red edges -> Drag vertex until edges untangle -> Verify edges turn gold -> Tap "Reset".
- **LexiconForge**: Start American Crossword -> Tap clue "1 Across" -> Verify grid highlights active word -> Type letters -> Tap intersecting "2 Down" -> Verify shared letter remains consistent.
- **PasaCowrie**: Start Chaupar/Pachisi match -> Tap cowrie shell cup -> Verify roll result (1–6 or 25) -> Select pawn on Charkoni -> Verify legal movement along outer track.
- **RoomBoard (Dual Device)**:
  1. iPad launches RoomBoard -> Selects "Carrom" -> Taps "Host Local P2P Room" -> Room code displayed.
  2. iPhone launches RoomBoard -> Taps "Join Nearby Match" -> Discovers iPad broadcast over MultipeerConnectivity -> Connects.
  3. iPad accepts connection -> Both devices transition to table view.
  4. iPhone takes striker shot -> iPad screen updates striker trajectory within 150ms.

### 4.3 Suite 3: Accessibility & UI Ergonomics (WCAG AAA)
- **High-Contrast Mode**: Toggle app settings high-contrast switch -> Verify contrast ratio >= 7:1 against background.
- **Dynamic Type**: Test extra-large accessibility text sizes -> Verify text does not clip or overflow action buttons.

### 4.4 Suite 4: StoreKit 2 Paywall & Quota Boundaries
- Test free-tier gameplay quota -> Trigger Pro upgrade paywall -> Assert "Restore Purchases", "Terms of Use", and "Privacy Policy" links are rendered and clickable.

---

## 5. Concrete Arbigent YAML Scenario Templates

All test scenarios are structured as human-readable Arbigent YAML specifications stored in `user/plans/arbigent_scenarios/`.

### 5.1 Scenario 1: `udokus_gameplay_and_notes.yaml`
```yaml
config:
  ai:
    model: "gemini-2.0-flash"
    maxSteps: 15
  device:
    platform: "ios"
    deviceId: "${TARGET_DEVICE_UDID}" # iPhone or iPad
    appId: "com.neutronbinary.udokus"

scenario:
  name: "Udokus - Killer Sudoku Candidate Notes & Solve Verification"
  description: "Navigates to Killer Sudoku, enters candidate notes, inputs a number, and tests undo."
  initialGoal: >
    Launch the Udokus app. On the main game catalog screen, find and tap on
    'Killer Sudoku'. Start a new 'Medium' difficulty game.
  
  steps:
    - goal: "Tap on 'Killer Sudoku' card and press 'New Game' with 'Medium' difficulty."
      assertions:
        - "A 9x9 grid with colored dotted cages and cage sums is displayed."
        - "Number pad (1 through 9) and 'Pencil/Notes' toggle are visible at the bottom."

    - goal: "Tap cell at Row 1, Column 1. Tap the 'Pencil' button to enter notes mode, then tap numbers '1' and '3'."
      assertions:
        - "Cell (1,1) shows small candidate pencil marks '1' and '3'."

    - goal: "Tap the 'Pencil' button again to return to normal entry mode. Tap number '5'."
      assertions:
        - "Cell (1,1) now displays a large prominent number '5'."

    - goal: "Tap the 'Undo' button in the toolbar."
      assertions:
        - "Cell (1,1) reverts back to showing small candidate notes '1' and '3'."
```

---

### 5.2 Scenario 2: `roomboard_p2p_dual_device.yaml`
```yaml
config:
  ai:
    model: "gemini-2.0-flash"
    maxSteps: 20
  orchestration: "dual_device"
  devices:
    host:
      platform: "ios"
      deviceId: "${IPAD_UDID}"
      appId: "com.neutronbinary.roomboard"
      role: "Host / Master"
    client:
      platform: "ios"
      deviceId: "${IPHONE_UDID}"
      appId: "com.neutronbinary.roomboard"
      role: "Client / Peer"

scenario:
  name: "RoomBoard - Near-Field MultipeerConnectivity Session"
  description: "iPad hosts a Chinese Checkers match; iPhone discovers, connects, and plays a turn."

  flow:
    - device: host
      goal: "Launch RoomBoard on iPad. Select 'Chinese Checkers'. Tap 'Host Local P2P Room'."
      assertions:
        - "iPad displays 'Hosting Match' with local room name or QR code."
        - "Waiting for peers indicator is active."

    - device: client
      goal: "Launch RoomBoard on iPhone. Tap 'Join Table'. Look for the nearby iPad room."
      assertions:
        - "iPhone lists the iPad's advertised room name."

    - device: client
      goal: "Tap the discovered room to connect."
      assertions:
        - "Connection status changes to 'Connected' or 'Ready'."

    - device: host
      goal: "Tap 'Start Game' on iPad."
      assertions:
        - "Both devices render the hexagonal Chinese Checkers star board."
        - "iPad indicates 'Player 1's Turn' and iPhone indicates 'Waiting for Player 1'."

    - device: host
      goal: "Select a Player 1 peg and move it forward to an adjacent legal hole."
      assertions:
        - "iPad confirms move."
        - "iPhone board updates in real-time, now showing 'Your Turn'."
```

---

### 5.3 Scenario 3: `chakrapatra_ganjifa_trick_play.yaml`
```yaml
config:
  ai:
    model: "gemini-2.0-flash"
    maxSteps: 12
  device:
    platform: "ios"
    deviceId: "${TARGET_DEVICE_UDID}"
    appId: "com.neutronbinary.chakrapatra"

scenario:
  name: "ChakraPatra - Dashavatara Ganjifa Trick Evaluation"
  description: "Tests dealing a 120-card Dashavatara Ganjifa game and leading with high card."
  initialGoal: >
    Launch ChakraPatra. Select 'Dashavatara Ganjifa (10 Suits)'.
    Tap 'Start Solo Match vs Computer'.

  steps:
    - goal: "Inspect player's hand of circular Ganjifa cards at the bottom of the screen."
      assertions:
        - "Player's hand displays circular cards showing avatar suits (Matsya, Kurma, Varaha, etc.)."
        - "Trick play arena in the center shows AI opponent seating."

    - goal: "Tap on the highest rank Raja or Pradhan card in the Matsya suit to lead the trick."
      assertions:
        - "The selected card flies to the center trick area."
        - "AI opponent responds by playing a following card."
        - "Trick winner is declared according to Day/Night suit ranking rules."
```

---

### 5.4 Scenario 4: `lexiconforge_crossword_and_paywall.yaml`
```yaml
config:
  ai:
    model: "gemini-2.0-flash"
    maxSteps: 15
  device:
    platform: "ios"
    deviceId: "${TARGET_DEVICE_UDID}"
    appId: "com.neutronbinary.lexiconforge"

scenario:
  name: "LexiconForge - American Crossword Navigation & Paywall Verification"
  description: "Navigates clues, checks letter intersections, and verifies Pro Upgrade sheet."
  initialGoal: >
    Launch LexiconForge. Select 'Classic Crossword'. Open puzzle 'Daily Heritage 1'.

  steps:
    - goal: "Tap on clue '1 Across' in the clue list."
      assertions:
        - "Corresponding row in the crossword grid is highlighted."
        - "Custom letter keyboard appears at bottom without obscuring the active row."

    - goal: "Type the solution letters using the keyboard."
      assertions:
        - "Letters appear in the grid cells."

    - goal: "Tap the 'Settings' or 'Pro Features' button, then tap 'Unlock Unlimited Daily Puzzles'."
      assertions:
        - "StoreKit 2 paywall sheet appears."
        - "'Restore Purchases' button is present."
        - "Terms of Use (EULA) and Privacy Policy links are visible."
```

---

### 5.5 Scenario 5: `knotas_mechanical_untangle.yaml`
```yaml
config:
  ai:
    model: "gemini-2.0-flash"
    maxSteps: 12
  device:
    platform: "ios"
    deviceId: "${TARGET_DEVICE_UDID}"
    appId: "com.neutronbinary.knotas"

scenario:
  name: "Knotas - Planar Graph Untangling & Touch Physics"
  description: "Tests vertex dragging and edge intersection detection."
  initialGoal: >
    Launch Knotas. Choose 'Planar Untangle' from the puzzle list. Start Level 1.

  steps:
    - goal: "Examine the puzzle on screen."
      assertions:
        - "Multiple circular nodes connected by intersecting red lines are visible."
        - "Level counter and move counter are displayed."

    - goal: "Drag an outer node across the screen to separate intersecting lines."
      assertions:
        - "Node tracks smoothly with finger drag gesture."
        - "Lines that no longer cross any other lines turn from red to gold/green."
```

---

### 5.6 Scenario 6: `pasacowrie_board_mechanics.yaml`
```yaml
config:
  ai:
    model: "gemini-2.0-flash"
    maxSteps: 12
  device:
    platform: "ios"
    deviceId: "${TARGET_DEVICE_UDID}"
    appId: "com.neutronbinary.pasacowrie"

scenario:
  name: "PasaCowrie - Chaupar Cowrie Throw and Token Movement"
  description: "Throws cowrie shells and advances pawn along cruciform board."
  initialGoal: >
    Launch PasaCowrie. Select 'Chaupar / Pachisi'. Choose 'Play vs Bot'.

  steps:
    - goal: "Tap the cowrie shell casting cup to roll the shells."
      assertions:
        - "Cowrie shells animate and land showing either mouth-up or mouth-down."
        - "Score banner displays total roll value (e.g., 'Roll: 6 - Move or Enter Token')."

    - goal: "Tap a player token in the Charkoni center."
      assertions:
        - "Legal target destination square on the board is highlighted."

    - goal: "Tap the highlighted destination square."
      assertions:
        - "Token moves to target square."
        - "Turn indicator switches to the computer opponent."
```

---

## 6. Execution Runbook & Command Workflows

### 6.1 Running Single-Device Scenarios
```bash
# Set device UDID (e.g. iPhone)
export TARGET_DEVICE_UDID="<YOUR_IPHONE_UDID>"

# Run Udokus scenario
arbigent run \
  --scenario user/plans/arbigent_scenarios/udokus_gameplay_and_notes.yaml \
  --output user/plans/arbigent_reports/udokus_iphone/

# Run on iPad
export TARGET_DEVICE_UDID="<YOUR_IPAD_UDID>"
arbigent run \
  --scenario user/plans/arbigent_scenarios/udokus_gameplay_and_notes.yaml \
  --output user/plans/arbigent_reports/udokus_ipad/
```

### 6.2 Running Dual-Device Near-Field P2P (RoomBoard)
```bash
export IPHONE_UDID="<YOUR_IPHONE_UDID>"
export IPAD_UDID="<YOUR_IPAD_UDID>"

arbigent run-dual \
  --scenario user/plans/arbigent_scenarios/roomboard_p2p_dual_device.yaml \
  --output user/plans/arbigent_reports/roomboard_p2p/
```

### 6.3 Automated Evidence Collection for App Review
When Arbigent finishes a scenario run, it generates:
1. `run.log`: Full timestamped action and decision transcript.
2. `annotated_screenshots/`: Every step captured with visual bounding boxes indicating what the agent detected and tapped.
3. `reproduction_video.mp4`: Complete screen recording showing smooth gameplay.
4. `audit_summary.json`: Pass/fail metrics, step latencies, and WCAG contrast audit scores.

These artifacts serve as empirical proof for App Store review disputes or QA validation.

---

## 7. Implementation Roadmap

| Phase | Milestone | Deliverables | Status |
| :--- | :--- | :--- | :--- |
| **Phase 1** | Host Toolchain Setup | Maestro, IDB, and Arbigent CLI verified on Mac; physical devices trusted. | Ready for Execution |
| **Phase 2** | Scenario Definition | Create YAML files in `user/plans/arbigent_scenarios/` for all 6 apps. | Documented & Ready |
| **Phase 3** | Single-Device Solo Runs | Execute Udokus, ChakraPatra, Knotas, LexiconForge, PasaCowrie on iPhone & iPad. | Scheduled |
| **Phase 4** | Dual-Device P2P Run | Execute RoomBoard multipeer session across iPhone (Client) and iPad (Host). | Scheduled |
| **Phase 5** | Artifact Audit & Review | Compile run videos and screenshots for App Store Connect review archives. | Final Step |
