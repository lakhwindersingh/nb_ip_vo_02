# App Store Connect Review Response — Udokus

**App Name:** Udokus  
**Bundle Identifier:** `com.neutronbinary.udokus`  
**Platform:** iOS / iPadOS  
**Publisher:** Neutron Binary  

---

## Organization Review (Neutron Binary)

Neutron Binary aspires to bring classic and traditional logic and grid games to the masses by reverse-engineering and refining their deductive rules, assets, and grid systems from historical puzzle literature and mathematical first principles. This application curates and revives 21 classic and modern logic puzzles, complete with on-device heuristic guidance wherever possible. Each puzzle includes curated, step-by-step instructions and deduction strategies derived from logic literature to guide players through the gameplay.

Neutron Binary is also committed to providing a clean, cognitively challenging experience. Designed to stimulate the mind, these reconstructed puzzles are entirely self-contained on your device, focusing on solo, offline play rather than global multiplayer competition, aggressive microtransactions, or digital noise.

---

## Overview

This response addresses Apple App Review's request for additional information for **Udokus**. Each response is directly aligned with the specific features, user interface architecture, and game mechanics implemented in the app build. 

You can copy and paste this text directly into the **App Review Information / Notes** or the **Resolution Center** reply in App Store Connect.

---

### 1. Screen Recording Demonstration (Aligned with App Features)

A screen recording captured on a physical Apple device running the latest iOS release is provided with this submission. The demonstration illustrates the typical user journey across the app's three primary tabs: **Discover**, **Play**, and **Rules & Coach**.

In accordance with Apple’s specific review requirements:

- **Account Registration, Login, and Account Deletion:**  
  **Not Applicable.** Udokus has **no user accounts, no registration screens, and no cloud logins**. All player settings, difficulty selections, and match records (win/loss counts, best solve times) are saved strictly on-device in local storage via `PlayerStatsStore`. Because no remote user profile or account is ever created, an account deletion mechanism is not applicable.

- **User-Generated Content (UGC):**  
  **Not Applicable.** Udokus is a strictly local, single-player logic puzzle experience. There are no social feeds, public chat boards, shared galleries, or user-submitted puzzle creation tools. As such, content reporting and user blocking features are not applicable.

- **Accessing Paid Content & Features (Udokus Pro):**  
  The screen recording clearly demonstrates how paid features and the StoreKit 2 paywall are accessed in the app:
  1. **Quota & Pro Badging:** Free games display a badge indicating remaining daily plays (e.g., `3/3 left`), while Pro games are marked with a distinct `PRO` badge.
  2. **Triggering the Paywall Sheet (`TierPaywallSheet`):** Tapping on any Pro-tier game (such as *Skyscrapers*, *Nurikabe*, *Hashi*, or the 21x21 *Samurai Sudoku*), or exceeding the daily free quota (3 games per day for free puzzles), presents the native **Udokus Pro** StoreKit 2 sheet.
  3. **Paywall Actions:** The sheet displays the subscription/lifetime options, lists the Pro entitlements (all 21 games unlocked, unlimited daily plays, beginner/intermediate/expert difficulties), and provides a functioning **Restore Purchases** button (`StoreKit2EntitlementService.restorePurchases()`).

---

### 2. App Purpose, Target Audience, and Value Proposition

- **App Purpose:**  
  Udokus is a serene, distraction-free collection of 21 classic and modern logic, number, and loop puzzles. The app features 5 curated categories:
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
  - **Deduction Engine & Step-by-Step Hints:** On-device solver hints that explain deductive heuristics (such as the *Rule of 45*, *Naked/Hidden Singles*, *Mercury Overlap*, and *Knight Ring Elimination*) without spoiling the entire solution.
  - **Assistive Controls:** Dedicated pencil mode for candidate notes, live conflict indicators, step-by-step undo/redo, erase, and board reset.
  - **High Accessibility & Comfort:** One-tap **AAA High-Contrast Mode** (>= 7.0:1 contrast ratio), senior-friendly touch targets (44x44 pt+), customizable tactile themes (Alabaster Vellum, Deep Obsidian, Sandalwood, Jade, Marble), and WCAG AA/AAA compliance.

---

### 3. Step-by-Step Instructions for Setting Up and Accessing Features

- **Login Credentials or Sample Files:**  
  **None Required.** The app is fully accessible immediately upon installation without logins, passwords, or sample files.

- **Navigation Structure & Key Feature Walkthrough:**

  1. **Tab 1 — Discover (`DiscoverPuzzlesView`):**
     - Browse personalized game recommendations generated on-device based on desired pace (5-minute daily, 15-minute logic, deep multi-step) and puzzle style (pure math sums, visual shading, loop drawing, spatial variants).
     - Tap any card to launch into the game immediately.

  2. **Tab 2 — Play (`PlayHubView`):**
     - **Difficulty Selector:** Use the top segmented picker to select **Beginner**, **Intermediate**, or **Expert** difficulty.
     - **Player Statistics:** Tap the top-right record pill (e.g., `0W : 0L`) to open the **Player History View** (`PlayerHistoryView`), showing total games played, win rate percentage by game, and recent match durations.
     - **Categorized Game Library:** Tap any free game (e.g., *Classic Sudoku*, *Killer Sudoku*, *Nonograms*, or *Slitherlink*) to open the interactive board (`PlayableGameHostView`).

  3. **Interactive In-Game Controls (`NumberGridGameView` & Specialized Grid Views):**
     - **Cell Selection & Keypad:** Tap any cell and enter numbers using the ergonomic single-row keypad (or marble color beads for *Colorku*, or Innocent/Guilty badges for *Clues by Sam*).
     - **Notes / Pencil Mode:** Tap **Notes** to toggle candidate note-taking mode.
     - **High-Contrast Mode:** Tap the **AAA** button to instantly switch into high-contrast mode.
     - **Undo & Erase:** Tap **Undo** to backtrack moves, or **Erase** to clear the selected cell.
     - **On-Device Hints:** Tap **AI Hint** to receive an on-device heuristic explanation with cell highlight (up to 5 hints per game).
     - **Check Solution & Give Up:** Tap **Check Solution** to validate the board, or **Give Up** to forfeit and reveal the full solution.
     - **Visual & Loop Modes:** In *Nonograms*, tap cells to fill or mark with X. In *Slitherlink*, tap edges to draw loop segments or place X markers. In *Hashi*, tap between islands to draw single or double bridges.

  4. **Tab 3 — Rules & Coach (`RulesAndTutorialsView`):**
     - **Game Rules & Heritage:** Select any of the 21 games from the picker to view background heritage, step-by-step how-to-play rules, and winning deduction strategies.
     - **Board Appearance:** Tap the **Board Appearance** card (`DokusThemePicker`) to switch between board aesthetics.
     - **Guided Walkthrough:** Review interactive coach tutorial cards for complex mechanics.
     - **Privacy & Legal Notices:** Tap **Privacy & Legal Disclaimers** to review the in-app privacy documentation, mathematical disclaimers, and accessibility standards.

  5. **Testing Udokus Pro & In-App Purchases:**
     - Tap any game marked with the `PRO` badge (e.g., *Skyscrapers*, *Nurikabe*, *Hashi*, *Sudoku X*, *Anti-Knight Sudoku*, *Jigsaw Sudoku*, *Samurai Sudoku*, *Colorku*, *Tiwanaku*, or *Rondoku*).
     - The **Udokus Pro** sheet (`TierPaywallSheet`) will appear with StoreKit 2 upgrade options (`monthly`, `annual`, `lifetime`).
     - In Sandbox / TestFlight mode, tap any purchase button to verify purchase completion, or tap **Restore Purchases** to test entitlement restoration via Apple's StoreKit 2 APIs.

---

### 4. External Services, Tools, and Platforms

- **Zero External Third-Party Services or SDKs:**  
  Udokus incorporates **no third-party servers, no remote databases, no tracking beacons, no analytics SDKs, no advertising networks, and no external cloud AI services**. 
  
  All constraint-satisfaction solvers, Sudoku generators, Nonogram compilers, and local player statistics run 100% on-device using native iOS code.

- **Native Apple OS Frameworks Used:**
  - **Apple StoreKit 2:** Handles In-App Purchase transactions, renewals, Ask-to-Buy flows, and local cryptographic receipt verification via `Transaction.currentEntitlements` and `Transaction.updates`.
  - **SwiftUI & Combine:** Powers the responsive user interface and dark/light mode rendering.
  - **CoreHaptics & AVFoundation:** Delivers local tactile clicks and audio feedback for cell selection and puzzle completion.
  - **CoreSpotlight & App Intents (SiriKit):** Indexes puzzle modes in on-device Spotlight and provides Siri Shortcuts without sending data off-device.

---

### 5. Regional Differences

- **Consistent Worldwide Functionality:**  
  Udokus functions with **100% uniformity across all geographic regions and App Store storefronts**.
  - All 21 puzzle modes, tutorials, themes, and game generators operate identically on-device regardless of customer location.
  - There are no geofenced puzzles, no regional feature locks, and no server-dependent content variations.

---

### 6. Regulated Industry and Third-Party Material

- **Not in a Regulated Industry:**  
  Udokus is a recreational logic and number puzzle game. It is not a medical device, neurological therapy software, clinical diagnostic instrument, banking app, or gambling application. It makes no medical, clinical, or therapeutic claims.
- **Clean-Room Mathematical Logic:**  
  All 21 puzzle formats (Sudoku, Killer Sudoku, Kakuro, KenKen, Nonograms, Slitherlink, Hashi, Nurikabe, etc.) represent traditional, public-domain mathematical logic and graph-theory puzzles. All constraint solvers, grid generators, and deduction heuristics were written cleanly from first principles by Neutron Binary.
- **No Protected Third-Party Material:**  
  The app contains no copyrighted syndication puzzle feeds, licensed cartoon characters, or proprietary commercial assets. A formal non-affiliation disclaimer is embedded in the app's *Legal & Logic Solvers* settings view.

---

### 7. In-App Purchase Details (Udokus Pro)

Udokus offers an optional **Udokus Pro** upgrade using Apple StoreKit 2:

| Product Identifier | Product Name | Type | In-App Feature Unlocked |
| :--- | :--- | :--- | :--- |
| `com.neutronbinary.udokus.pro.monthly` | **Udokus Pro — Monthly** | Auto-Renewable Subscription | Unlocks all 21 logic games and removes the daily 3-game play limit. |
| `com.neutronbinary.udokus.pro.annual` | **Udokus Pro — Annual** | Auto-Renewable Subscription | Unlocks all 21 logic games with annual subscription pricing. |
| `com.neutronbinary.udokus.pro.lifetime` | **Udokus Pro — Lifetime** | Non-Consumable Purchase | One-time permanent unlock for all current and future puzzle modes. |

#### Specific Features Unlocked by Udokus Pro:
1. **Full 21-Game Access:** Unlocks the 10 Pro-tier puzzle modes: *Skyscrapers*, *Nurikabe*, *Hashi (Bridges)*, *Sudoku X*, *Anti-Knight Sudoku*, *Jigsaw Sudoku*, *Samurai Sudoku (21x21)*, *Colorku*, *Tiwanaku*, and *Rondoku*.
2. **Unlimited Daily Plays:** Removes the free-tier quota (3 plays per day per free puzzle game) across the entire library.
3. **Multi-Grid Marathons:** Full access to complex multi-grid formats like the five-grid 21x21 Samurai Sudoku.
4. **Unlimited Heuristic Solver Hints:** Unlimited access to step-by-step logic hints and board analysis.
5. **Apple Family Sharing:** Subscriptions and non-consumable lifetime purchases support Family Sharing where enabled on the customer's Apple Account.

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