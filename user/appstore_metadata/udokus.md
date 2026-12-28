# Udokus — App Store Metadata

## Subtitle (29 / 30 chars)
21 Offline Logic Grid Puzzles

## Promotional Text (166 / 170 chars)
Master 21 handcrafted logic & number puzzles—from Classic, Killer & Samurai Sudoku to Kakuro, Nonograms, Slitherlink & Nurikabe. Offline, ad-free, and built for focus.

---

## Description (2,469 / 4,000 chars)
Udokus is a serene, distraction-free collection of 21 classic and modern logic, number, and loop puzzles—crafted by Neutron Binary for deep focus, daily mental clarity, and offline play.

Whether you want a five-minute morning brain warm-up or an expert multi-grid marathon, Udokus brings together the world's finest pen-and-paper logic puzzles in one cohesive, tactile iOS & iPadOS experience.

21 HANDCRAFTED PUZZLE MODES
• Closest Number Grid Cousins: Classic Sudoku, Killer Sudoku, Kakuro, KenKen / CalcuDoku, Futoshiki, and Skyscrapers.
• Visual & Loop Logic Grids: Nonograms (Picross), Slitherlink, Nurikabe, and Hashi (Bridges).
• Sudoku Variants: Sudoku X, Windoku (Hyper Sudoku), Anti-Knight Sudoku, Even-Odd Sudoku, Jigsaw Sudoku, and Samurai Sudoku.
• Daily & Modern Logic: NYT Pips, Clues by Sam, Colorku, Tiwanaku, and Rondoku.

BUILT FOR PURE FOCUS
• Three Skill Tiers: Beginner, Intermediate, and Expert puzzles with deterministic, verifiable solutions.
• Smart Pencil Marks & Notes: Effortless candidate toggling, digit highlighting, and conflict indicators.
• Mistake Counter & Hints: Optional mistake tracking and non-spoiling step-by-step guidance when you get stuck.
• Customizable Themes: Clean Light and Dark modes with warm paper, sapphire, and gold accents.
• 100% Offline & Private: Every puzzle generator and rule validator runs on-device. Zero tracking, zero ads, and zero account sign-up required.

FREE & UDOKUS PRO
• Play core daily puzzles free (with generous daily plays).
• Upgrade to Udokus Pro via a single native Apple StoreKit 2 unlock for unlimited daily plays and full access to all 21 puzzle modes.

---

## Keywords (99 / 100 chars)
sudoku,killer,kakuro,kenken,nonogram,picross,slitherlink,nurikabe,hashi,logic,puzzle,brain,offline

---

## App Encryption Documentation (1 of 3)
**Short Description of App's Functionality and Purpose:**
Udokus is an offline, single-player iOS and iPadOS logic puzzle collection featuring 21 classic and modern number, grid, and loop puzzles (such as Sudoku, Killer Sudoku, Kakuro, Nonograms, and Slitherlink). All puzzle generation, rule validation, and local match history run strictly on-device with no external network servers, user accounts, or custom encryption. Standard Apple OS frameworks (including StoreKit 2 for optional Pro in-app purchase verification) are used; `ITSAppUsesNonExemptEncryption` is set to `false`.

---

## Organization Review (Neutron Binary)

Neutron Binary aspires to bring classic and traditional logic and grid games to the masses by reverse-engineering and refining their deductive rules, assets, and grid systems from historical puzzle literature and mathematical first principles. This application curates and revives 21 classic and modern logic puzzles, complete with on-device heuristic guidance wherever possible. Each puzzle includes curated, step-by-step instructions and deduction strategies derived from logic literature to guide players through the gameplay.

Neutron Binary is also committed to providing a clean, cognitively challenging experience. Designed to stimulate the mind, these reconstructed puzzles are entirely self-contained on your device, focusing on solo, offline play rather than global multiplayer competition, aggressive microtransactions, or digital noise.

---

## App Store Connect Review Response (App Review Notes)

**App Name:** Udokus  
**Bundle Identifier:** `com.neutronbinary.udokus`  
**Platform:** iOS / iPadOS  
**Publisher:** Neutron Binary  

### Overview
This response addresses Apple App Review's request for additional information for **Udokus**. Each response is directly aligned with the specific features, user interface architecture, and game mechanics implemented in the app build.

### 1. Screen Recording Demonstration (Aligned with App Features)
- **Account Registration, Login, and Account Deletion:**  
  **Not Applicable.** Udokus has **no user accounts, no registration screens, and no cloud logins**. All player settings, difficulty selections, and match records (win/loss counts, best solve times) are saved strictly on-device in local storage via `PlayerStatsStore`. Because no remote user profile or account is ever created, an account deletion mechanism is not applicable.
- **User-Generated Content (UGC):**  
  **Not Applicable.** Udokus is a strictly local, single-player logic puzzle experience. There are no social feeds, public chat boards, shared galleries, or user-submitted puzzle creation tools. As such, content reporting and user blocking features are not applicable.
- **Accessing Paid Content & Features (Udokus Pro):**  
  The screen recording clearly demonstrates how paid features and the StoreKit 2 paywall are accessed in the app:
  1. *Quota & Pro Badging:* Free games display a badge indicating remaining daily plays (e.g., `3/3 left`), while Pro games are marked with a distinct `PRO` badge.
  2. *Triggering the Paywall Sheet (`TierPaywallSheet`):* Tapping on any Pro-tier game (such as *Skyscrapers*, *Nurikabe*, *Hashi*, or the 21x21 *Samurai Sudoku*), or exceeding the daily free quota (3 games per day for free puzzles), presents the native **Udokus Pro** StoreKit 2 sheet.
  3. *Paywall Actions:* The sheet displays the subscription/lifetime options, lists the Pro entitlements (all 21 games unlocked, unlimited daily plays, beginner/intermediate/expert difficulties), and provides a functioning **Restore Purchases** button (`StoreKit2EntitlementService.restorePurchases()`).

### 2. App Purpose, Target Audience, and Value Proposition
- **App Purpose:**  
  Udokus is a serene, distraction-free collection of 21 classic and modern logic, number, and loop puzzles across 5 curated categories:
  1. *Closest Number & Grid Cousins:* Classic Sudoku, Killer Sudoku (colored sum cages), Kakuro (number crosswords), KenKen / CalcuDoku (arithmetic cages), Futoshiki (inequality signs), and Skyscrapers (building visibility clues).
  2. *Visual & Loop Logic Grids:* Nonograms / Picross (run-length shading), Slitherlink (dot lattice loops), Nurikabe (islands & connected sea), and Hashi (orthogonal island bridges).
  3. *Sudoku Variants:* Sudoku X (diagonal constraints), Windoku / Hyper Sudoku (four 3x3 shaded windows), Anti-Knight Sudoku (chess knight move exclusion), Even-Odd Sudoku (parity-shaded cells), Jigsaw Sudoku (irregular polyomino regions), and Samurai Sudoku (five overlapping 9x9 grids spanning 21x21).
  4. *Daily Routines:* NYT Pips (pip/domino placement) and Clues by Sam (relational character deduction).
  5. *Tabletop & Indies:* Colorku (tactile 9-color marble Sudoku), Tiwanaku (terrain & crop deduction), and Rondoku (concentric ring logic).
- **Target Audience:**  
  Logic puzzle enthusiasts, students, educators, and seniors who want mindful, deductive brain exercises on iPhone and iPad without ads, countdown timers, or digital noise.
- **Problem It Solves:**  
  Most puzzle apps are cluttered with disruptive interstitial video ads, mandatory accounts, battery-draining telemetry, and puzzles that require blind guesswork. Udokus solves this by providing:
  - An entirely offline, private puzzle sanctuary.
  - Mathematically guaranteed unique solutions solvable purely through logical deduction (no guessing).
  - Zero advertisements, zero third-party analytics beacons, and zero account sign-ups.
- **Value Provided:**  
  - *Deduction Engine & Step-by-Step Hints:* On-device solver hints that explain deductive heuristics (such as the *Rule of 45*, *Naked/Hidden Singles*, *Mercury Overlap*, and *Knight Ring Elimination*) without spoiling the entire solution.
  - *Assistive Controls:* Dedicated pencil mode for candidate notes, live conflict indicators, step-by-step undo/redo, erase, and board reset.
  - *High Accessibility & Comfort:* One-tap **AAA High-Contrast Mode** (>= 7.0:1 contrast ratio), senior-friendly touch targets (44x44 pt+), customizable tactile themes (Alabaster Vellum, Deep Obsidian, Sandalwood, Jade, Marble), and WCAG AA/AAA compliance.

### 3. Step-by-Step Instructions for Setting Up and Accessing Features
- **Login Credentials or Sample Files:**  
  **None Required.** The app is fully accessible immediately upon installation without logins, passwords, or sample files.
- **Navigation Structure & Key Feature Walkthrough:**
  1. *Tab 1 — Discover (`DiscoverPuzzlesView`):* Browse personalized recommendations based on desired pace (5-minute daily, 15-minute logic, deep multi-step) and puzzle style. Tap any card to launch immediately.
  2. *Tab 2 — Play (`PlayHubView`):* Select difficulty (**Beginner**, **Intermediate**, **Expert**); tap the top-right record pill (`0W : 0L`) to view the **Player History View**; tap any free game to open the interactive board (`PlayableGameHostView`).
  3. *In-Game Controls:* Tap cells and enter numbers with the ergonomic keypad (or marble beads for *Colorku*). Toggle **Notes** for candidate pencil marks. Tap **AAA** for high contrast. Tap **AI Hint** for on-device heuristic guidance. In *Nonograms*, tap to fill/mark X; in *Slitherlink*, tap edges to draw loops; in *Hashi*, tap between islands to draw bridges.
  4. *Tab 3 — Rules & Coach (`RulesAndTutorialsView`):* Select any of the 21 games to view rules, heritage, and winning strategies. Use `DokusThemePicker` to switch aesthetics. Tap **Privacy & Legal Disclaimers** to review legal terms.
  5. *Testing Udokus Pro & In-App Purchases:* Tap any game with a `PRO` badge or exceed the daily free quota to trigger `TierPaywallSheet`. In Sandbox / TestFlight, test purchase options or tap **Restore Purchases**.

### 4. External Services, Tools, and Platforms
- **Zero External Third-Party Services or SDKs:**  
  Udokus incorporates **no third-party servers, no remote databases, no tracking beacons, no analytics SDKs, no advertising networks, and no external cloud AI services**. All constraint solvers, grid generators, and local statistics run 100% on-device.
- **Native Apple OS Frameworks Used:**  
  - **Apple StoreKit 2:** Handles In-App Purchase transactions, renewals, Ask-to-Buy flows, and local cryptographic receipt verification via `Transaction.currentEntitlements`.
  - **SwiftUI & Combine:** Responsive user interface and dynamic theme rendering.
  - **CoreHaptics & AVFoundation:** Tactile clicks and audio feedback for cell selection and puzzle completion.
  - **CoreSpotlight & App Intents (SiriKit):** Indexes puzzle modes in on-device Spotlight and provides Siri Shortcuts without sending data off-device.

### 5. Regional Differences
- **Consistent Worldwide Functionality:**  
  Udokus functions with **100% uniformity across all geographic regions and App Store storefronts**. All 21 puzzle modes, tutorials, themes, and generators operate identically on-device regardless of customer location.

### 6. Regulated Industry and Third-Party Material
- **Not in a Regulated Industry:**  
  Udokus is a recreational logic and number puzzle game. It is not a medical device, neurological therapy software, clinical diagnostic instrument, banking app, or gambling application.
- **Clean-Room Mathematical Logic:**  
  All 21 puzzle formats represent traditional, public-domain mathematical logic and graph-theory puzzles. All constraint solvers and deduction heuristics were developed cleanly from first principles by Neutron Binary.
- **No Protected Third-Party Material:**  
  Contains no copyrighted syndication puzzle feeds, licensed characters, or proprietary commercial assets. A formal non-affiliation disclaimer is embedded in the app.

### 7. In-App Purchase Details (Udokus Pro)
Udokus offers an optional **Udokus Pro** upgrade using Apple StoreKit 2:

| Product Identifier | Product Name | Type | In-App Feature Unlocked |
| :--- | :--- | :--- | :--- |
| `com.neutronbinary.udokus.pro.monthly` | **Udokus Pro — Monthly** | Auto-Renewable Subscription | Unlocks all 21 logic games and removes the daily 3-game play limit. |
| `com.neutronbinary.udokus.pro.annual` | **Udokus Pro — Annual** | Auto-Renewable Subscription | Unlocks all 21 logic games with annual subscription pricing. |
| `com.neutronbinary.udokus.pro.lifetime` | **Udokus Pro — Lifetime** | Non-Consumable Purchase | One-time permanent unlock for all current and future puzzle modes. |

*Key Features Unlocked:* Full 21-game access (unlocking the 10 Pro-tier modes: *Skyscrapers*, *Nurikabe*, *Hashi*, *Sudoku X*, *Anti-Knight*, *Jigsaw*, *Samurai Sudoku (21x21)*, *Colorku*, *Tiwanaku*, *Rondoku*), unlimited daily plays, multi-grid marathons, unlimited heuristic solver hints, and Apple Family Sharing support.

---

## Compact App Store Review Notes (Single-Paste Ready — Under 4,000 Chars)

**ORGANIZATION & PURPOSE**
Neutron Binary curates 21 classic and modern logic grid puzzles (Classic/Killer/Samurai Sudoku, Kakuro, Nonograms, Slitherlink, Nurikabe, Hashi, etc.) reverse-engineered from mathematical first principles. Designed for mental stimulation and offline focus, all solvers and generators run 100% on-device with zero ads, tracking, or accounts.

**1. SCREEN RECORDING & MANDATORY CHECKS**
• Accounts & Deletion: N/A. No user accounts, registration, or cloud profiles exist. Player records (win rates, best solve times) are saved strictly locally via PlayerStatsStore.
• User-Generated Content (UGC): N/A. Strictly local, single-player puzzles. No social feeds, public chats, or user puzzle uploads.
• Accessing Paid Features (Udokus Pro): Free puzzles allow 3 plays/day; Pro puzzles display a "PRO" badge. Tapping any Pro puzzle (e.g., Skyscrapers, 21x21 Samurai Sudoku) or exceeding free quota triggers the native StoreKit 2 sheet (TierPaywallSheet), presenting Monthly, Annual, Lifetime options and a functioning "Restore Purchases" button.

**2. PURPOSE, AUDIENCE & VALUE**
• Audience: Logic puzzle enthusiasts, students, and seniors seeking distraction-free mental clarity.
• Problem Solved: Replaces ad-riddled, guessing-heavy apps with mathematically verified unique solutions solvable purely by deduction.
• Value: On-device step-by-step heuristic hints (Rule of 45, Naked/Hidden Singles), candidate pencil marks, conflict indicators, 3 difficulty tiers (Beginner, Intermediate, Expert), WCAG AAA high-contrast mode, and 5 tactile themes.

**3. SETUP & NAVIGATION**
• Credentials: None required. Fully accessible immediately upon launch.
• Discover Tab: Tailored recommendations by pace (5-min, 15-min, deep multi-grid) and puzzle style.
• Play Tab: Select difficulty, view player stats pill, and tap any puzzle to open the interactive board.
• In-Game Controls: Keypad for numbers/marbles, Notes toggle for candidate pencil marks, AAA button for high contrast, Undo/Erase, AI Hint (up to 5/game), and Check Solution.
• Rules & Coach Tab: Step-by-step tutorials, theme customizer, and legal notices.

**4. EXTERNAL SERVICES & SDKs**
• Zero Third-Party Services: No external servers, analytics SDKs, tracking beacons, or cloud AI services.
• Native Frameworks: StoreKit 2 (in-app purchases), SwiftUI, CoreHaptics, AVFoundation, Spotlight/App Intents.

**5. REGIONAL UNIFORMITY**
100% consistent functionality across all geographic regions and storefronts. No geofencing or server dependencies.

**6. REGULATORY & IP STATUS**
• Non-Regulated: Recreational logic game; makes no medical or cognitive therapy claims.
• Intellectual Property: All 21 formats are traditional public-domain mathematical logic. Solvers and heuristics are original clean-room code by Neutron Binary with no copyrighted syndication material.

**7. IN-APP PURCHASES (UDOKUS PRO)**
• com.neutronbinary.udokus.pro.monthly (Auto-Renewable Subscription)
• com.neutronbinary.udokus.pro.annual (Auto-Renewable Subscription)
• com.neutronbinary.udokus.pro.lifetime (Non-Consumable Unlock)
Unlocks all 21 puzzle modes (including the 10 Pro puzzles like Skyscrapers, Hashi, Samurai Sudoku), unlimited daily plays, all difficulty tiers, unlimited hints, and Family Sharing.