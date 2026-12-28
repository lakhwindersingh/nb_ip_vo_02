# PasaCowrie — App Store Metadata

## Subtitle (30 / 30 chars)
20 Indian Heritage Board Games

## Promotional Text (166 / 170 chars)
Play 20 authentic Indian heritage board & war games—Chaturanga, Pachisi, Chaupar, Carrom, Pallanguzhi & Aadu Puli Aattam. Rich rules, smart AI, and 100% offline play.

---

## Description (2,535 / 4,000 chars)
PasaCowrie is a curated treasury of 20 traditional Indian board, hunt, alignment, and war games—crafted by Neutron Binary with royal sapphire, brushed gold, and sandalwood artistry, complete historical notes, and responsive on-device AI.

From ancient Chaturanga (the precursor to modern chess) and royal Pachisi to beloved regional classics like Carrom, Pallanguzhi, Dayakattai, and Aadu Puli Aattam, PasaCowrie preserves living cultural strategy in a refined, ad-free app.

20 HERITAGE INDIAN BOARD & WAR GAMES
• Hunt & Asymmetric Strategy: Aadu Puli Aattam (Goats & Tigers), Bagh-Bandhi (Tiger Trap), and Kaooa (Vulture & Crows).
• War & Race Classics: Chaturanga, Ashtapada, Daśapada, Pachisi, Chaupar / Chopat, Dayakattai, and Chomal Ishto.
• Bead & Alignment Games: Lau Kata Kati, Dash-guti, Egara-guti, Pretwa, Gol-skuish, Terhüchü, and Tant Fant.
• Seed, Spiral & Strike: Pallanguzhi, Gyan Chauper (Moksha Patam), and Carrom.

CRAFTED FOR STRATEGY & HERITAGE
• Top-Down & Classic Views: Crisp top-down board pegs and classic 2D lay-flat Chaturanga pieces engineered for clarity in both Light and Dark mode.
• Three AI Skill Levels: Challenge Beginner, Intermediate, or Expert on-device opponents, or play local pass-and-play.
• Rules & Cultural History: Every game includes clear playable rules and historical background.
• Tactile Board Surfaces: Customize your board with Sandalwood, Marble, or Jade themes.
• 100% Offline & Private: Zero ads, zero tracking, and zero real-money wagering.

FREE & PASACOWRIE PRO
• Play core heritage games free each day.
• Unlock PasaCowrie Pro via native Apple StoreKit 2 for unlimited daily matches and full access to all 20 games.

---

## Keywords (98 / 100 chars)
chaturanga,pachisi,carrom,pallanguzhi,chaupar,indian games,board games,strategy,heritage,offline

---

## App Encryption Documentation (1 of 3)
**Short Description of App's Functionality and Purpose:**
PasaCowrie is an offline iOS and iPadOS heritage board and war game collection featuring 20 traditional Indian strategy games (such as Chaturanga, Pachisi, Chaupar, Carrom, and Pallanguzhi) with solo AI and local pass-and-play modes. All game engines, rule validators, and local match statistics run strictly on-device with no external servers, user accounts, or custom encryption. Standard Apple OS frameworks (including StoreKit 2 for optional Pro in-app purchase verification) are used; `ITSAppUsesNonExemptEncryption` is set to `false`.

---

## Organization Review (Neutron Binary)

Neutron Binary aspires to bring ancient card and board games to the masses by reverse-engineering their gameplay rules, assets, and boards from historical literature. This application revives 20 ancient Indian games, complete with computer opponents wherever possible. Each game includes curated, step-by-step instructions derived from ancient texts to guide players through the gameplay.

Neutron Binary is also committed to providing a clean, cognitively challenging experience. Designed to stimulate the mind, these reconstructed games are entirely self-contained on your device, focusing on solo, offline play rather than global multiplayer competition.

---

## App Store Connect Review Response (App Review Notes)

**App Name:** PasaCowrie  
**Bundle Identifier:** `com.neutronbinary.pasacowrie`  
**Platform:** iOS / iPadOS  
**Publisher:** Neutron Binary  

### Overview
This response addresses Apple App Review's request for additional information for **PasaCowrie**. Each response is directly aligned with the specific features, user interface architecture, and game mechanics implemented in the app build.

### 1. Screen Recording Demonstration (Aligned with App Features)
- **Account Registration, Login, and Account Deletion:**  
  **Not Applicable.** PasaCowrie has **no user accounts, no registration screens, and no cloud logins**. All player game history, campaign progress, AI match outcomes, and board theme choices are saved strictly on-device in local storage via `PlayerStatsStore`. Because no remote user profile or account is ever created, an account deletion mechanism is not applicable.
- **User-Generated Content (UGC):**  
  **Not Applicable.** PasaCowrie is a strictly local single-player (vs on-device AI) and local pass-and-play heritage board game experience. There are no social networks, public game lobbies, user chat rooms, or custom board editors. As such, content reporting and user blocking mechanisms are not applicable.
- **Accessing Paid Content & Features (PasaCowrie Pro):**  
  The screen recording clearly demonstrates how paid features and the StoreKit 2 paywall are accessed in the app:
  1. *Quota & Pro Badging:* Core free heritage games display a badge indicating remaining daily matches, while advanced strategic war games (such as *Chaturanga*, *Chaupar / Chopat*, *Carrom*, and *Aadu Puli Aattam*) are marked with a distinct `PRO` badge.
  2. *Triggering the Paywall Sheet (`TierPaywallSheet`):* Tapping on any Pro-tier heritage board game, or exhausting the daily free match limit, presents the native **PasaCowrie Pro** StoreKit 2 sheet.
  3. *Paywall Actions:* The sheet displays monthly, annual, and lifetime options, lists the Pro benefits (all 20 heritage games unlocked, unlimited daily matches, expert AI tier), and provides a functioning **Restore Purchases** button (`StoreKit2EntitlementService.restorePurchases()`).

### 2. App Purpose, Target Audience, and Value Proposition
- **App Purpose:**  
  PasaCowrie is a curated treasury and digital preservation of 20 authentic traditional Indian board, hunt, race, and war games across 4 historical categories:
  1. *Hunt & Asymmetric Strategy:* Aadu Puli Aattam (Goats & Tigers 3v15 tactical hunt), Bagh-Bandhi (Tiger Trap), and Kaooa (Vulture & Crows).
  2. *War & Race Classics:* Chaturanga (the 4-division precursor to modern chess featuring Raja, Mantri, Gaja, Ashva, Ratha, and Padati), Ashtapada (8x8 uncheckered race), Daśapada (10x10 track), Pachisi (royal cross-and-circle with cowrie dice), Chaupar / Chopat (strategic partnership race), Dayakattai (Tamil brass-cylinder race), and Chomal Ishto.
  3. *Bead & Alignment Games:* Lau Kata Kati, Dash-guti (10-piece alignment), Egara-guti (11-piece), Pretwa, Gol-skuish, Terhüchü, and Tant Fant (3-in-a-row alignment).
  4. *Seed, Spiral & Strike:* Pallanguzhi (traditional 14-pit Mancala sowing game), Gyan Chauper (Moksha Patam 72-square spiritual ladder path), and Carrom (strike-and-pocket board game).
- **Target Audience:**  
  Board game enthusiasts, historians, educators, families, and seniors seeking authentic cultural strategy games on iPhone and iPad without ads, gambling, or real-money wagering.
- **Problem It Solves:**  
  Many ancient heritage games (such as authentic Chaturanga with 2-square elephant jumps, Chaupar, and regional guti games) have faded from commercial production, and digital adaptations are often riddled with casino popups, ads, or inaccurate modern rules. PasaCowrie solves this by providing:
  - Clean-room historical rule validation adhering to authenticated epigraphical and literary records.
  - Authentic cowrie shell dice casting (simulating 4, 6, or 7 cowries with authentic score mapping).
  - Zero gambling, zero wagering, zero ads, and zero remote tracking.
- **Value Provided:**  
  - *Cultural Provenance & Strategy Guides:* Historical origins, Vedic/medieval references, board layouts, and winning tactical tips for each of the 20 games.
  - *Versatile Board Views:* Dual visualization modes (tactile 3D-effect top-down pegs and classic 2D lay-flat traditional iconography).
  - *Universal Accessibility:* Senior-friendly high-contrast board themes (Sandalwood, Polished Marble, Imperial Jade), tactile haptic feedback, and VoiceOver accessibility labels.

### 3. Step-by-Step Instructions for Setting Up and Accessing Features
- **Login Credentials or Sample Files:**  
  **None Required.** PasaCowrie is immediately playable upon installation without logins, passwords, or sample files.
- **Navigation Structure & Key Feature Walkthrough:**
  1. *Tab 1 — Treasury / Catalog (`PasaCowrieCatalogView`):* Browse the 20 heritage games categorized by game mechanics (Hunt, Race, Alignment, Sowing). Tap any game to enter match setup.
  2. *Tab 2 — Play / Board Stage (`PasaCowrieGameHostView`):*
     - Select AI difficulty (**Beginner**, **Intermediate**, **Expert**) or local Pass-and-Play.
     - Tap **Roll Cowries / Dice** to cast shells; view the resulting score and legal moves highlighted on the board.
     - Tap a piece and tap a highlighted legal destination to execute the move.
     - In *Pallanguzhi*: Tap any pit on your side to sow seeds in a clockwise circular rhythm.
     - In *Carrom*: Aim the striker with the direction slider and tap **Strike**.
  3. *Tab 3 — Rules & Provenance (`PasaCowrieRulesView`):* Select any of the 20 games to read complete playable rules, piece movement constraints, and cultural heritage histories.
  4. *Tab 4 — Privacy & Heritage Disclaimers:* Review on-device storage policies and cultural preservation notices.
  5. *Testing PasaCowrie Pro & In-App Purchases:* Tap any game marked with `PRO` (e.g., *Chaturanga*, *Chaupar*, *Carrom*, or *Aadu Puli Aattam*) to trigger `TierPaywallSheet`. In Sandbox / TestFlight, tap purchase options to verify StoreKit 2 transactions or tap **Restore Purchases**.

### 4. External Services, Tools, and Platforms
- **Zero External Third-Party Services or SDKs:**  
  PasaCowrie incorporates **no third-party servers, no remote databases, no tracking beacons, no analytics SDKs, no advertising networks, and no external cloud AI services**. All board logic, AI minimax/heuristic decision engines, cowrie randomizers, and local statistics run 100% on-device.
- **Native Apple OS Frameworks Used:**  
  - **Apple StoreKit 2:** In-App Purchase transactions, subscriptions, and local cryptographic entitlement verification.
  - **SwiftUI & Combine:** Declarative UI layout, fluid board rendering, and dark/light mode adaptability.
  - **CoreHaptics & AVFoundation:** Tactile wooden board taps, shell clatters, and victory chimes.
  - **CoreSpotlight & App Intents:** Indexes heritage games in local Spotlight for rapid search.

### 5. Regional Differences
- **Consistent Worldwide Functionality:**  
  PasaCowrie functions with **100% uniformity across all geographic regions and App Store storefronts**. All 20 heritage games, rules, and AI opponents operate identically on-device regardless of customer location.

### 6. Regulated Industry and Third-Party Material
- **Not in a Regulated Industry:**  
  PasaCowrie is a recreational cultural board game. It is not a real-money gambling application, banking service, or clinical medical tool. It contains **no real-money wagering, no simulated casino gambling mechanics, and no cash prizes**.
- **Public-Domain Historical Games:**  
  All 20 games (Chaturanga, Pachisi, Chaupar, Aadu Puli Aattam, Pallanguzhi, Carrom, etc.) are ancient, traditional public-domain Indian board games dating back centuries and millennia. All board graphics, piece artwork, and rule engines were developed cleanly from first principles by Neutron Binary.
- **No Protected Third-Party Material:**  
  Contains no copyrighted commercial game assets or third-party intellectual property.

### 7. In-App Purchase Details (PasaCowrie Pro)
PasaCowrie offers an optional **PasaCowrie Pro** upgrade using Apple StoreKit 2:

| Product Identifier | Product Name | Type | In-App Feature Unlocked |
| :--- | :--- | :--- | :--- |
| `com.neutronbinary.varga.pro.monthly` | **PasaCowrie Pro — Monthly** | Auto-Renewable Subscription | Unlocks all 20 heritage board games and removes daily match limits. |
| `com.neutronbinary.varga.pro.annual` | **PasaCowrie Pro — Annual** | Auto-Renewable Subscription | Unlocks all 20 heritage board games with annual subscription pricing. |
| `com.neutronbinary.varga.pro.lifetime` | **PasaCowrie Pro — Lifetime** | Non-Consumable Purchase | One-time permanent unlock for all 20 heritage games and future additions. |

*Key Features Unlocked:* Full 20-game access (unlocking Pro-tier classics like *Chaturanga*, *Chaupar / Chopat*, *Carrom*, *Aadu Puli Aattam*, and *Gyan Chauper*), unlimited daily matches, expert AI tier, and Apple Family Sharing support.

---

## Compact App Store Review Notes (Single-Paste Ready — Under 4,000 Chars)

**ORGANIZATION & PURPOSE**
Neutron Binary revives 20 ancient Indian board, hunt, race, and war games (Chaturanga, Pachisi, Chaupar, Aadu Puli Aattam, Pallanguzhi, Carrom, etc.) reverse-engineered from historical literature and ancient texts. Complete with on-device computer opponents, games run 100% self-contained on-device with zero ads, wagering, or tracking.

**1. SCREEN RECORDING & MANDATORY CHECKS**
• Accounts & Deletion: N/A. No user accounts, registration, or cloud logins exist. Match history, AI match records, and progression persist locally via PlayerStatsStore.
• User-Generated Content (UGC): N/A. Strictly local single-player (vs on-device AI) and local pass-and-play. No public lobbies, user chats, or custom board editors.
• Accessing Paid Features (PasaCowrie Pro): Core heritage games allow free daily matches; strategic war games display a "PRO" badge. Tapping any Pro game (e.g., Chaturanga, Chaupar, Carrom, Aadu Puli Aattam) or exceeding free matches presents the StoreKit 2 sheet (TierPaywallSheet) with Monthly, Annual, Lifetime options and a functioning "Restore Purchases" button.

**2. PURPOSE, AUDIENCE & VALUE**
• Audience: Board game enthusiasts, historians, educators, families, and seniors.
• Problem Solved: Authentically preserves ancient games (like Chaturanga precursor to chess and regional guti games) with verified historical rules, free from casino ads or gambling.
• Value: On-device AI across 3 tiers (Beginner, Intermediate, Expert), authentic cowrie shell dice casting (simulating 4, 6, or 7 cowries), dual board views (tactile 3D pegs & classic 2D lay-flat), and 3 tactile themes (Sandalwood, Marble, Jade).

**3. SETUP & NAVIGATION**
• Credentials: None required. Fully accessible immediately upon launch.
• Treasury / Catalog Tab: Browse 20 heritage games across 4 categories (Hunt, Race, Alignment, Sowing). Tap to enter setup.
• Play / Board Stage: Select AI difficulty or Pass-and-Play. Tap Roll Cowries / Dice, tap piece, and tap highlighted legal destination. In Pallanguzhi, tap pits to sow seeds clockwise; in Carrom, aim slider and tap Strike.
• Rules & Provenance Tab: Step-by-step movement rules, historical literature origins, and winning tactics.

**4. EXTERNAL SERVICES & SDKs**
• Zero Third-Party Services: No remote servers, analytics SDKs, tracking beacons, or cloud AI services.
• Native Frameworks: StoreKit 2 (in-app purchases), SwiftUI, CoreHaptics, AVFoundation, Spotlight/App Intents.

**5. REGIONAL UNIFORMITY**
100% consistent functionality across all geographic regions and storefronts. No geofencing or server dependencies.

**6. REGULATORY & IP STATUS**
• Non-Regulated: Recreational heritage board game; no real-money gambling, simulated casino mechanics, or cash prizes.
• Cultural Heritage: All 20 games are ancient public-domain Indian board games. Boards, pieces, and rule engines were developed cleanly by Neutron Binary.

**7. IN-APP PURCHASES (PASACOWRIE PRO)**
• com.neutronbinary.varga.pro.monthly (Auto-Renewable Subscription)
• com.neutronbinary.varga.pro.annual (Auto-Renewable Subscription)
• com.neutronbinary.varga.pro.lifetime (Non-Consumable Unlock)
Unlocks all 20 heritage games (including Chaturanga, Chaupar, Carrom, Aadu Puli Aattam), unlimited daily matches, expert AI tier, and Family Sharing.