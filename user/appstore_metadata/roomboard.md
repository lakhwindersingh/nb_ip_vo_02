# RoomBoard — App Store Metadata

## Subtitle (26 / 30 chars)
Near-Field P2P Board Games

## Promotional Text (169 / 170 chars)
Turn nearby iPhones & iPads into a shared tabletop—no board or Wi-Fi needed! Play 12 classics like Backgammon, Ludo, Mancala, Reversi & Checkers via near-field P2P.

---

## Description (2,462 / 4,000 chars)
RoomBoard transforms nearby iPhones and iPads into a boardless, near-field peer-to-peer tabletop—crafted by Neutron Binary for instant face-to-face play without physical boards, dice, or internet.

Sit together in a living room, café, or train, connect devices directly over local peer-to-peer networking (MultipeerConnectivity), or play solo against AI and pass-and-play. Every board features crisp royal sapphire, brushed gold, and warm walnut craftsmanship.

12 CLASSIC TABLETOP GAMES INCLUDED
• Race & Dice Classics: Backgammon, Ludo, Snakes & Ladders, and Chinese Checkers.
• Abstract Strategy & Capture: Checkers (Draughts), Reversi (Othello), Nine Men's Morris, Halma, and Fox & Geese.
• Grid & Pit Classics: Mancala (Kalah), Four-in-a-Row, and Dots & Boxes.

BOARDLESS NEAR-FIELD P2P PLAY
• Instant Local Room Discovery: Connect nearby devices in seconds over Bluetooth/Wi-Fi Direct—no router or internet required.
• Multi-Device & Pass-and-Play: Host a shared room across multiple screens or hand a single device around the table.
• Solo AI Practice: Sharpen your skills anytime against built-in on-device AI.
• Tactile Board Themes: Switch between Sandalwood, Marble, and Jade board surfaces in Light or Dark mode.
• 100% Private & Ad-Free: Zero accounts, zero cloud servers, zero tracking, and zero ads.

FREE & ROOMBOARD PRO
• Enjoy core tabletop games free every day.
• Unlock RoomBoard Pro via native Apple StoreKit 2 for unlimited daily sessions across all 12 tabletop classics.

---

## Keywords (99 / 100 chars)
backgammon,ludo,mancala,reversi,checkers,board games,multiplayer,local,p2p,tabletop,offline,family

---

## App Encryption Documentation (1 of 3)
**Short Description of App's Functionality and Purpose:**
RoomBoard is an iOS and iPadOS tabletop gaming app featuring 12 classic board games (such as Backgammon, Ludo, Mancala, Reversi, and Checkers) playable solo against on-device AI, in local pass-and-play, or across nearby devices using Apple's MultipeerConnectivity framework for near-field peer-to-peer room discovery and turn-state synchronization without internet servers. No custom or non-exempt encryption is implemented; only standard Apple OS frameworks (MultipeerConnectivity and StoreKit 2 for optional Pro in-app purchase verification) are used, and `ITSAppUsesNonExemptEncryption` is set to `false`.

---

## Organization Review (Neutron Binary)

Neutron Binary aspires to bring timeless tabletop, board, and race games to the masses by reverse-engineering their gameplay rules, physical boards, and tactile assets from historical literature and tabletop traditions. This application revives 12 classic tabletop games, complete with computer opponents and near-field peer-to-peer connectivity wherever possible. Each game includes curated, step-by-step instructions derived from traditional rulebooks to guide players through the gameplay.

Neutron Binary is also committed to providing a clean, cognitively challenging experience. Designed to stimulate the mind, these reconstructed games are entirely self-contained on your device, focusing on spontaneous face-to-face local play and offline solo practice rather than cloud servers, accounts, or global multiplayer matchmaking.

---

## App Store Connect Review Response (App Review Notes)

**App Name:** RoomBoard  
**Bundle Identifier:** `com.neutronbinary.roomboard`  
**Platform:** iOS / iPadOS  
**Publisher:** Neutron Binary  

### Overview
This response addresses Apple App Review's request for additional information for **RoomBoard**. Each response is directly aligned with the specific features, user interface architecture, and game mechanics implemented in the app build.

### 1. Screen Recording Demonstration (Aligned with App Features)
- **Account Registration, Login, and Account Deletion:**  
  **Not Applicable.** RoomBoard has **no user accounts, no registration screens, and no cloud logins**. All player game history, turn logs, theme preferences, and local match records are saved strictly on-device in local storage. Peer-to-peer multiplayer sessions connect directly between nearby Apple devices without cloud logins or server accounts. Because no remote user profile or account is ever created, an account deletion mechanism is not applicable.
- **User-Generated Content (UGC):**  
  **Not Applicable.** RoomBoard is a local near-field multiplayer and single-player board game platform. Players interact solely through structured game moves (e.g., placing a checker, rolling dice, dropping a disk). There are no text chat rooms, no voice channels, no profile pictures, no shared drawing boards, and no public user-generated content feeds. As such, content reporting and user blocking mechanisms are not applicable.
- **Accessing Paid Content & Features (RoomBoard Pro):**  
  The screen recording clearly demonstrates how paid features and the StoreKit 2 paywall are accessed in the app:
  1. *Quota & Pro Badging:* Core free games display a badge indicating remaining daily sessions, while advanced tabletop classics (such as *Backgammon*, *Fox & Geese*, *Nine Men's Morris*, and *Halma*) are marked with a distinct `PRO` badge.
  2. *Triggering the Paywall Sheet (`TierPaywallSheet`):* Tapping on any Pro-tier tabletop game, or exceeding the daily free session limit, presents the native **RoomBoard Pro** StoreKit 2 sheet.
  3. *Paywall Actions:* The sheet displays monthly, annual, and lifetime options, lists the Pro benefits (all 12 tabletop games unlocked, unlimited daily P2P and solo sessions, all board themes), and provides a functioning **Restore Purchases** button (`StoreKit2EntitlementService.restorePurchases()`).

### 2. App Purpose, Target Audience, and Value Proposition
- **App Purpose:**  
  RoomBoard transforms nearby iPhones and iPads into a boardless, near-field peer-to-peer tabletop across 12 timeless tabletop games in 3 classic categories:
  1. *Race & Dice Classics:* Backgammon (24-point bar, bearing off, pip counts), Ludo (4-player token racing with safe squares and home runs), Snakes & Ladders (100-tile climbing race), and Chinese Checkers (hexagram star chain-hopping).
  2. *Abstract Strategy & Capture:* Checkers / Draughts (diagonal jumps and king promotions), Reversi / Othello (dynamic disk flips with felt board surfaces), Nine Men's Morris (mill formation and piece removal), Halma (10x10 diagonal camp sprint), and Fox & Geese (33-point asymmetric hunt).
  3. *Grid & Pit Classics:* Mancala / Kalah (tactile 12-pit seed sowing and capture wells), Four-in-a-Row (vertical gravity stand drop logic), and Dots & Boxes (5x5 dot lattice grid claiming).
- **Target Audience:**  
  Families, travelers, commuters, tabletop enthusiasts, and students on iPhone and iPad who want spontaneous face-to-face tabletop gaming without needing physical boxes, loose board pieces, or internet access.
- **Problem It Solves:**  
  Physical board games are bulky to carry, pieces get lost, and most digital multiplayer games require mandatory online accounts, third-party game lobbies, cloud matchmaking servers, and continuous Wi-Fi/cellular internet. RoomBoard solves this by providing:
  - Instant local device-to-device room discovery via Apple's native **MultipeerConnectivity** framework (Bluetooth and local peer-to-peer Wi-Fi Direct)—zero internet or router required.
  - Full solo on-device AI play and single-device pass-and-play when playing alone or with one device.
  - Zero ads, zero tracking beacons, and zero account sign-up.
- **Value Provided:**  
  - *Boardless Near-Field P2P Freedom:* Host a game on one iPhone/iPad and invite nearby devices in seconds with low-latency turn-state synchronization.
  - *Luxury Tactile Craftsmanship:* Turned brass peg sockets, jewel-gradient minimalist pieces, concave carved Mancala pits, and 3 rich tactile board themes (Beechwood, Slate Marble, Midnight Felt).
  - *High Accessibility & Comfort:* Full high-contrast mode, senior-friendly touch targets, VoiceOver accessibility labels, and assistive move hints.

### 3. Step-by-Step Instructions for Setting Up and Accessing Features
- **Login Credentials or Sample Files:**  
  **None Required.** RoomBoard is completely accessible immediately upon installation without logins, passwords, or sample files.
- **Navigation Structure & Key Feature Walkthrough:**
  1. *Tab 1 — Play (`RoomBoardRootView` Play Tab):*
     - View the currently selected game board (e.g., *Chinese Checkers*, *Reversi*, or *Backgammon*).
     - Tap **Room P2P** to open the **P2P Lobby Sheet** (`RoomBoardP2PLobbySheet`) to host or join nearby devices via Bluetooth/Wi-Fi Direct.
     - Tap the mode pill to toggle between **Vs AI** (solo play) and **Pass & Play** (shared screen).
     - Tap board spaces/pegs to select and execute legal moves.
  2. *Tab 2 — Games (`RoomBoardRootView` Games Tab):* Browse the catalog of 12 classic tabletop games with player count indicators (2P, 4P, 6P) and game descriptions. Tap any game to switch the active board immediately.
  3. *Tab 3 — Rules & Coach (`RoomBoardRulesView`):* Read comprehensive step-by-step game rules, setup diagrams, piece movement rules, and strategic tips. Switch the board surface aesthetic between **Beechwood**, **Slate Marble**, and **Midnight Felt**.
  4. *Tab 4 — Privacy (`RoomBoardPrivacyView`):* Review on-device privacy commitments, zero-telemetry architecture, and MultipeerConnectivity local networking notices.
  5. *Testing RoomBoard Pro & In-App Purchases:* Tap any game marked with `PRO` (e.g., *Backgammon*, *Fox & Geese*, *Nine Men's Morris*) to trigger `TierPaywallSheet`. In Sandbox / TestFlight, tap purchase options to verify StoreKit 2 transactions or tap **Restore Purchases**.

### 4. External Services, Tools, and Platforms
- **Zero External Third-Party Services or SDKs:**  
  RoomBoard incorporates **no third-party servers, no remote databases, no tracking beacons, no analytics SDKs, no advertising networks, and no external cloud AI services**. All game state validation, AI decision heuristics, and local statistics run 100% on-device.
- **Native Apple OS Frameworks Used:**  
  - **Apple MultipeerConnectivity:** Enables seamless peer-to-peer device discovery, session pairing, and state packet synchronization over Bluetooth and local Wi-Fi without internet or external servers.
  - **Apple StoreKit 2:** Handles In-App Purchase transactions, subscriptions, and local cryptographic entitlement verification.
  - **SwiftUI & Combine:** Declarative UI layout, fluid board transitions, and theme rendering.
  - **CoreHaptics & AVFoundation:** Tactile piece placement clicks, dice clatters, and victory chimes.
  - **CoreSpotlight & App Intents:** Indexes tabletop games in local Spotlight for rapid search and Siri launch.

### 5. Regional Differences
- **Consistent Worldwide Functionality:**  
  RoomBoard functions with **100% uniformity across all geographic regions and App Store storefronts**. All 12 tabletop games, P2P networking protocols, and AI engines operate identically on-device regardless of customer location.

### 6. Regulated Industry and Third-Party Material
- **Not in a Regulated Industry:**  
  RoomBoard is a recreational tabletop board game. It is not a real-money gambling application, banking service, or clinical medical tool. It contains **no real-money wagering, no simulated casino gambling mechanics, and no cash prizes**.
- **Public-Domain Tabletop Classics:**  
  All 12 games (Backgammon, Checkers, Reversi, Ludo, Mancala, Nine Men's Morris, Halma, Four-in-a-Row, Dots & Boxes, Snakes & Ladders, Fox & Geese, Chinese Checkers) are traditional, public-domain board games. All graphics, piece shaders, and rule engines were developed cleanly from first principles by Neutron Binary.
- **No Protected Third-Party Material:**  
  Contains no copyrighted commercial game assets or third-party trademarks.

### 7. In-App Purchase Details (RoomBoard Pro)
RoomBoard offers an optional **RoomBoard Pro** upgrade using Apple StoreKit 2:

| Product Identifier | Product Name | Type | In-App Feature Unlocked |
| :--- | :--- | :--- | :--- |
| `com.neutronbinary.roomboard.pro.monthly` | **RoomBoard Pro — Monthly** | Auto-Renewable Subscription | Unlocks all 12 tabletop games and removes daily session limits. |
| `com.neutronbinary.roomboard.pro.annual` | **RoomBoard Pro — Annual** | Auto-Renewable Subscription | Unlocks all 12 tabletop games with annual subscription pricing. |
| `com.neutronbinary.roomboard.pro.lifetime` | **RoomBoard Pro — Lifetime** | Non-Consumable Purchase | One-time permanent unlock for all 12 tabletop games and future additions. |

*Key Features Unlocked:* Full 12-game access (unlocking Pro-tier classics like *Backgammon*, *Fox & Geese*, *Nine Men's Morris*, and *Halma*), unlimited daily near-field P2P and solo sessions, all 3 luxury board themes, and Apple Family Sharing support.

---

## Compact App Store Review Notes (Single-Paste Ready — Under 4,000 Chars)

**ORGANIZATION & PURPOSE**
Neutron Binary revives 12 classic tabletop games (Backgammon, Ludo, Mancala, Reversi, Checkers, Chinese Checkers, Nine Men's Morris, Four-in-a-Row, Fox & Geese, etc.) reverse-engineered from traditional tabletop literature. Designed for spontaneous local face-to-face play via Apple MultipeerConnectivity and solo on-device AI, games run 100% on-device with zero ads or tracking.

**1. SCREEN RECORDING & MANDATORY CHECKS**
• Accounts & Deletion: N/A. No user accounts, registration, or cloud logins exist. Game history and settings persist locally. Peer-to-peer multiplayer connects directly between nearby Apple devices without cloud servers.
• User-Generated Content (UGC): N/A. Local multiplayer and single-player board game. Interactions are strictly game moves (checkers, dice rolls, disk drops). No text chat, voice channels, or UGC feeds.
• Accessing Paid Features (RoomBoard Pro): Core tabletop games allow free daily sessions; advanced games display a "PRO" badge. Tapping any Pro game (e.g., Backgammon, Fox & Geese, Nine Men's Morris) or exceeding daily limits presents the StoreKit 2 sheet (TierPaywallSheet) with Monthly, Annual, Lifetime options and a functioning "Restore Purchases" button.

**2. PURPOSE, AUDIENCE & VALUE**
• Audience: Families, travelers, commuters, tabletop enthusiasts, and students.
• Problem Solved: Eliminates bulky physical boards and pieces while avoiding cloud matchmaking servers or mandatory accounts.
• Value: Near-field P2P tabletop over Bluetooth and Wi-Fi Direct without internet, solo on-device AI, pass-and-play, turned brass peg sockets, luxury tokens, and 3 board themes (Beechwood, Slate Marble, Midnight Felt).

**3. SETUP & NAVIGATION**
• Credentials: None required. Fully accessible immediately upon launch.
• Play Tab: View current board; tap Room P2P to host/join nearby devices via Bluetooth/Wi-Fi Direct; toggle Vs AI / Pass & Play; tap pegs/spaces to move.
• Games Tab: Browse all 12 classic tabletop games with player count indicators (2P, 4P, 6P). Tap to switch active board.
• Rules & Coach Tab: Comprehensive step-by-step game rules, diagrams, and board theme switcher.
• Privacy Tab: On-device privacy architecture and local networking notices.

**4. EXTERNAL SERVICES & SDKs**
• Zero Third-Party Services: No external servers, analytics SDKs, tracking beacons, or cloud AI services.
• Native Frameworks: MultipeerConnectivity (device-to-device discovery & turn sync without internet), StoreKit 2 (in-app purchases), SwiftUI, CoreHaptics, AVFoundation, Spotlight/App Intents.

**5. REGIONAL UNIFORMITY**
100% consistent functionality across all geographic regions and storefronts. No geofencing or server dependencies.

**6. REGULATORY & IP STATUS**
• Non-Regulated: Recreational tabletop board game; no gambling, wagering, or cash prizes.
• Intellectual Property: All 12 games are classic public-domain tabletop games. Visual assets and rule engines were developed cleanly by Neutron Binary.

**7. IN-APP PURCHASES (ROOMBOARD PRO)**
• com.neutronbinary.roomboard.pro.monthly (Auto-Renewable Subscription)
• com.neutronbinary.roomboard.pro.annual (Auto-Renewable Subscription)
• com.neutronbinary.roomboard.pro.lifetime (Non-Consumable Unlock)
Unlocks all 12 tabletop games (including Backgammon, Fox & Geese, Nine Men's Morris), unlimited daily near-field P2P and solo sessions, all board themes, and Family Sharing.