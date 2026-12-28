# Knotas — App Store Metadata

## Subtitle (25 / 30 chars)
20 Tactile & Rope Puzzles

## Promotional Text (164 / 170 chars)
Untangle 20 tactile mechanical & spatial puzzles—from Planarity, Chinese Rings & Tower of Hanoi to Klotski, Rush Hour, Tangrams & Cryptex Locks. 100% offline, ad-free.

---

## Description (2,458 / 4,000 chars)
Knotas is a tactile workshop of 20 classic mechanical, topological, and spatial-reasoning puzzles—crafted by Neutron Binary with crisp physics-inspired feedback, clean geometry, and zero distractions.

Inspired by timeless wooden, brass, and wire puzzles, Knotas lets you twist, slide, weave, untangle, and unlock your way through twenty distinct challenges—all playable offline with zero ads.

20 TACTILE & MECHANICAL PUZZLES
• Topological & Rope Puzzles: Untangle (Planarity), Knot & Rope Unlink, Chinese Rings (Baguenaudier), Wire-Loop Maze, and Cat's Cradle Weave.
• Classic Sequential & Tower Puzzles: Tower of Hanoi, Reve's Puzzle (4-Peg Hanoi), Peg Solitaire, River Crossing, and Frog Leap Swap.
• Sliding & Sorting Challenges: Klotski (Huarong Dao), Rush Hour, Water Sort, 15-Puzzle, and Lights Out.
• Mechanical & Spatial Locks: Gear Train Lock, Laser & Mirror, Tangram / Pentomino, Knight's Tour, and Cryptex Dial Lock.

CRAFTED FOR TACTILE PRECISION
• Three Difficulty Tiers: Beginner, Intermediate, and Expert configurations for every puzzle.
• Responsive Controls: Smooth drag, tap, and rotation mechanics tuned for both iPhone and iPad.
• Move Counter, Timer & Undo: Track your optimal move counts, reset cleanly, and review your best solves.
• Light & Dark Mode Ready: High-contrast royal sapphire and brushed gold aesthetic designed for any lighting.
• 100% Offline & Private: All puzzle engines run strictly on your device. No tracking, no ads, and no accounts.

FREE & KNOTAS PRO
• Try core mechanical puzzles free every day.
• Unlock Knotas Pro via native Apple StoreKit 2 for unlimited daily plays across all 20 tactile puzzles.

---

## Keywords (100 / 100 chars)
untangle,klotski,hanoi,tangram,pentomino,rush hour,water sort,peg solitaire,mechanical,tactile,logic

---

## App Encryption Documentation (1 of 3)
**Short Description of App's Functionality and Purpose:**
Knotas is an offline, single-player iOS and iPadOS tactile and mechanical puzzle app featuring 20 spatial, topological, and sequential puzzles (such as Planarity, Tower of Hanoi, Klotski, Tangrams, and Peg Solitaire). All puzzle logic, move tracking, and local statistics run strictly on-device with no external servers, user accounts, or custom encryption. Standard Apple OS frameworks (including StoreKit 2 for optional Pro in-app purchase verification) are used; `ITSAppUsesNonExemptEncryption` is set to `false`.

---

## Organization Review (Neutron Binary)

Neutron Binary aspires to bring classic tactile, topological, and mechanical puzzles to the masses by reverse-engineering their physical mechanics, geometry, and rules from historical puzzle literature and mathematical graph theory. This application revives 20 tactile and mechanical puzzles, complete with mathematical validation and optimal move benchmarks wherever possible. Each puzzle includes curated, step-by-step instructions derived from classical mechanical puzzle literature to guide players through the gameplay.

Neutron Binary is also committed to providing a clean, cognitively challenging experience. Designed to stimulate the mind, these reconstructed puzzles are entirely self-contained on your device, focusing on tactile, offline play rather than global multiplayer competition, intrusive timers, or digital noise.

---

## App Store Connect Review Response (App Review Notes)

**App Name:** Knotas  
**Bundle Identifier:** `com.neutronbinary.knotas`  
**Platform:** iOS / iPadOS  
**Publisher:** Neutron Binary  

### Overview
This response addresses Apple App Review's request for additional information for **Knotas**. Each response is directly aligned with the specific features, user interface architecture, and game mechanics implemented in the app build.

### 1. Screen Recording Demonstration (Aligned with App Features)
- **Account Registration, Login, and Account Deletion:**  
  **Not Applicable.** Knotas has **no user accounts, no registration screens, and no cloud logins**. All player move logs, optimal solution records, puzzle difficulty selections, and win counters are stored strictly on-device in local storage via `PlayerStatsStore`. Because no remote user profile or account is ever created, an account deletion mechanism is not applicable.
- **User-Generated Content (UGC):**  
  **Not Applicable.** Knotas is a strictly local, single-player tactile mechanical puzzle workshop. There are no social networks, public puzzle sharing hubs, user discussion boards, or level editors with online sharing. As such, content reporting and user blocking mechanisms are not applicable.
- **Accessing Paid Content & Features (Knotas Pro):**  
  The screen recording clearly demonstrates how paid features and the StoreKit 2 paywall are accessed in the app:
  1. *Quota & Pro Badging:* Core tactile puzzles display a badge indicating remaining daily solves, while advanced spatial and mechanical locks (such as *Cryptex Dial Lock*, *Gear Train Lock*, *Chinese Rings*, and *Rush Hour*) are marked with a distinct `PRO` badge.
  2. *Triggering the Paywall Sheet (`TierPaywallSheet`):* Tapping on any Pro-tier puzzle, or exceeding the daily free quota, presents the native **Knotas Pro** StoreKit 2 sheet.
  3. *Paywall Actions:* The sheet displays monthly, annual, and lifetime options, lists the Pro benefits (all 20 mechanical puzzles unlocked, unlimited daily plays, all 3 difficulty tiers), and provides a working **Restore Purchases** button (`StoreKit2EntitlementService.restorePurchases()`).

### 2. App Purpose, Target Audience, and Value Proposition
- **App Purpose:**  
  Knotas is a tactile digital workshop of 20 classic mechanical, topological, and spatial-reasoning puzzles across 4 curated categories:
  1. *Topological & Rope Puzzles:* Untangle (Planarity graph uncrossing), Knot & Rope Unlink, Chinese Rings (Baguenaudier gray-code sequential rings), Wire-Loop Maze, and Cat's Cradle Weave.
  2. *Classic Sequential & Tower Puzzles:* Tower of Hanoi, Reve's Puzzle (4-peg Frame-Stewart algorithm), Peg Solitaire (English/European cross boards), River Crossing (classic fox/goose/grain logic), and Frog Leap Swap.
  3. *Sliding & Sorting Challenges:* Klotski (Huarong Dao block sliding), Rush Hour (vehicle traffic extraction), Water Sort (tactile color tube pouring), 15-Puzzle (sliding tile matrix), and Lights Out (toggle grid parity).
  4. *Mechanical & Spatial Locks:* Gear Train Lock (pitch ratio meshing), Laser & Mirror (optical angle redirection), Tangram & Pentomino (geometric silhouette assembly), Knight's Tour (closed Hamiltonian board cycles), and Cryptex Dial Lock (concentric alphabet cipher rings).
- **Target Audience:**  
  Mechanical puzzle collectors, engineers, geometry and math students, seniors, and anyone who appreciates tactile, physical-feeling puzzle solving on iPhone and iPad without ads, timers, or digital clutter.
- **Problem It Solves:**  
  Physical brass, wood, and wire puzzles are cumbersome to carry, easily lose pieces, and digital adaptations are often ruined by aggressive full-screen video ads, microtransactions, or clunky controls. Knotas solves this by providing:
  - Physics-inspired, responsive touch controls (fluid multi-finger drags, smooth rotations, snapping feedback).
  - Clean mathematical state validation with optimal target move benchmarks for each puzzle.
  - Zero advertisements, zero third-party telemetry, and zero account sign-up.
- **Value Provided:**  
  - *Heuristic Feedback & Solvers:* Step-by-step undo/redo, move count efficiency ratings, and on-device reset without losing best historical scores.
  - *Tactile Precision:* Audio-haptic feedback calibrated to physical materials (wood clicks, metal ring clicks, water pour sounds).
  - *Universal Accessibility:* Senior-friendly generous touch targets, WCAG AA/AAA high-contrast modes, and VoiceOver labels on all nodes, pegs, and tiles.

### 3. Step-by-Step Instructions for Setting Up and Accessing Features
- **Login Credentials or Sample Files:**  
  **None Required.** Knotas is instantly accessible upon installation without logins, passwords, or sample files.
- **Navigation Structure & Key Feature Walkthrough:**
  1. *Tab 1 — Workshop / Catalog (`KnotasCatalogView`):* Browse the 20 mechanical puzzles organized by category (Topological, Tower, Sliding, Mechanical Locks). Tap any puzzle to open its workshop stage.
  2. *Tab 2 — Play / Stage (`TactilePuzzleHostView`):* Select difficulty (**Beginner**, **Intermediate**, **Expert**); review the target move count benchmark.
  3. *In-Game Tactile Controls:*
     - In *Untangle*: Drag graph vertices to untangle edge intersections (edges turn gold when planar/uncrossed).
     - In *Tower of Hanoi / Reve's*: Tap disks to pick up and tap destination pegs to drop.
     - In *Klotski / Rush Hour*: Drag blocks smoothly along designated axes to guide the target piece through the exit.
     - In *Cryptex / Gear Train*: Swipe dials to align symbols or rotate gears to engage the locking pin.
     - Use **Undo** to step backward or **Reset** to restore initial layout.
  4. *Tab 3 — Heritage & Mechanics (`KnotasTutorialView`):* Read background history, mathematical origins (e.g., Frame-Stewart algorithm, Gray codes, Hamiltonian paths), and optimal solving heuristics.
  5. *Testing Knotas Pro & In-App Purchases:* Tap any puzzle marked with `PRO` (e.g., *Cryptex Dial Lock* or *Rush Hour*) to present `TierPaywallSheet`. In Sandbox / TestFlight, tap purchase options to verify StoreKit 2 transactions or tap **Restore Purchases**.

### 4. External Services, Tools, and Platforms
- **Zero External Third-Party Services or SDKs:**  
  Knotas incorporates **no third-party servers, no remote databases, no tracking beacons, no analytics SDKs, no advertising networks, and no external cloud AI services**. All topological solvers, physics-feel haptics, and game state logic run 100% on-device.
- **Native Apple OS Frameworks Used:**  
  - **Apple StoreKit 2:** In-App Purchase transactions, subscriptions, and local cryptographic entitlement verification.
  - **SwiftUI & Combine:** Declarative UI layout, fluid gesture recognition, and responsive dark/light mode rendering.
  - **CoreHaptics & AVFoundation:** Tactile mechanical snaps, sliding clicks, and gear ratchets.
  - **CoreSpotlight & App Intents:** Indexes puzzles in local Spotlight for rapid search and Siri Shortcuts.

### 5. Regional Differences
- **Consistent Worldwide Functionality:**  
  Knotas functions with **100% uniformity across all geographic regions and App Store storefronts**. All 20 puzzles, difficulty settings, and tutorials operate identically on-device regardless of customer location.

### 6. Regulated Industry and Third-Party Material
- **Not in a Regulated Industry:**  
  Knotas is a recreational tactile logic puzzle app. It is not a medical device, neurological diagnostic tool, banking app, or gambling application.
- **Clean-Room Mathematical Logic:**  
  All 20 puzzle types (Planarity, Tower of Hanoi, Chinese Rings, Klotski, Peg Solitaire, Tangrams, etc.) are classic public-domain mathematical and mechanical challenges. All state engines, validation algorithms, and graphical components were developed cleanly from first principles by Neutron Binary.
- **No Protected Third-Party Material:**  
  Contains no copyrighted commercial game assets or third-party trademarks.

### 7. In-App Purchase Details (Knotas Pro)
Knotas offers an optional **Knotas Pro** upgrade using Apple StoreKit 2:

| Product Identifier | Product Name | Type | In-App Feature Unlocked |
| :--- | :--- | :--- | :--- |
| `com.neutronbinary.knotas.pro.monthly` | **Knotas Pro — Monthly** | Auto-Renewable Subscription | Unlocks all 20 tactile puzzles and removes the daily play quota. |
| `com.neutronbinary.knotas.pro.annual` | **Knotas Pro — Annual** | Auto-Renewable Subscription | Unlocks all 20 tactile puzzles with annual subscription pricing. |
| `com.neutronbinary.knotas.pro.lifetime` | **Knotas Pro — Lifetime** | Non-Consumable Purchase | One-time permanent unlock for all 20 mechanical puzzles and future stages. |

*Key Features Unlocked:* Full 20-puzzle access (unlocking Pro-tier puzzles like *Cryptex*, *Gear Train*, *Rush Hour*, *Chinese Rings*, *Reve's 4-Peg*, and *Tangrams*), unlimited daily plays, all 3 difficulty tiers, and Apple Family Sharing support.

---

## Compact App Store Review Notes (Single-Paste Ready — Under 4,000 Chars)

**ORGANIZATION & PURPOSE**
Neutron Binary revives 20 classic mechanical, topological, and spatial puzzles (Untangle Planarity, Tower of Hanoi, Reve's 4-Peg, Chinese Rings, Klotski, Rush Hour, Tangrams, Cryptex, etc.) reverse-engineered from classical puzzle literature and mathematical graph theory. Designed for tactile focus, all engines run 100% on-device with zero ads or tracking.

**1. SCREEN RECORDING & MANDATORY CHECKS**
• Accounts & Deletion: N/A. No user accounts, registration, or cloud logins. Move logs and best solve times persist strictly locally via PlayerStatsStore.
• User-Generated Content (UGC): N/A. Strictly local single-player tactile puzzle workshop. No social feeds, shared lobbies, or user level creators.
• Accessing Paid Features (Knotas Pro): Core puzzles allow free daily plays; advanced spatial locks display a "PRO" badge. Tapping any Pro puzzle (e.g., Cryptex, Gear Train, Rush Hour) or exceeding free plays triggers the native StoreKit 2 sheet (TierPaywallSheet) with Monthly, Annual, Lifetime options and a functioning "Restore Purchases" button.

**2. PURPOSE, AUDIENCE & VALUE**
• Audience: Mechanical puzzle collectors, engineers, math students, seniors, and tactile puzzle lovers.
• Problem Solved: Replaces ad-cluttered mobile puzzles with physics-calibrated tactile feedback, true mathematical validation, and optimal move benchmarks.
• Value: Multi-finger dragging, step-by-step undo/reset, 3 difficulty tiers (Beginner, Intermediate, Expert), material-specific haptics/audio, and WCAG AAA high-contrast modes.

**3. SETUP & NAVIGATION**
• Credentials: None required. Fully accessible immediately upon launch.
• Workshop / Catalog Tab: Browse 20 mechanical puzzles across 4 categories (Topological, Tower, Sliding, Mechanical Locks). Tap to open workshop stage.
• Play / Stage Tab: Select difficulty, view target move count benchmark.
• In-Game Controls: Drag graph vertices in Untangle (edges glow gold when uncrossed); tap disks/pegs in Hanoi; slide blocks in Klotski/Rush Hour; swipe cipher dials in Cryptex; tap Undo or Reset anytime.
• Heritage & Mechanics Tab: Learn historical origins, mathematical algorithms (Frame-Stewart, Gray codes), and optimal heuristics.

**4. EXTERNAL SERVICES & SDKs**
• Zero Third-Party Services: No external servers, analytics SDKs, tracking beacons, or cloud AI services.
• Native Frameworks: StoreKit 2 (in-app purchases), SwiftUI, CoreHaptics, AVFoundation, Spotlight/App Intents.

**5. REGIONAL UNIFORMITY**
100% consistent functionality across all geographic regions and storefronts. No geofencing or server dependencies.

**6. REGULATORY & IP STATUS**
• Non-Regulated: Recreational tactile logic game; makes no medical or cognitive therapy claims.
• Intellectual Property: All 20 puzzles are classic public-domain mathematical/mechanical challenges. Validation engines and graphics were built cleanly from first principles by Neutron Binary.

**7. IN-APP PURCHASES (KNOTAS PRO)**
• com.neutronbinary.knotas.pro.monthly (Auto-Renewable Subscription)
• com.neutronbinary.knotas.pro.annual (Auto-Renewable Subscription)
• com.neutronbinary.knotas.pro.lifetime (Non-Consumable Unlock)
Unlocks all 20 tactile puzzles (including Cryptex, Gear Train, Rush Hour, Reve's 4-Peg), unlimited daily plays, all difficulty tiers, and Family Sharing.