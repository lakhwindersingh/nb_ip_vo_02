# PatraChakra — App Store Metadata

## Subtitle (28 / 30 chars)
16 Indian Ganjifa Card Games

## Promotional Text (166 / 170 chars)
Discover 16 authentic Indian circular Ganjifa & Ganjapa card games—from Mughal & Dashabatar to Mysore Chad, Sawantwadi & Solahrangi. Solo AI & pass-and-play, offline.

---

## Description (2,498 / 4,000 chars)
PatraChakra brings India's centuries-old tradition of hand-painted circular playing cards—Ganjifa and Ganjapa—to iPhone and iPad with 16 authentic playable variants, rich cultural notes, and royal sapphire-and-gold artistry.

From 4-suit quick-play decks to intricate 16-suit Solahrangi Navagraha sets, PatraChakra preserves traditional trick-taking, trump hierarchy, and day-and-night suit rules in a refined, distraction-free app by Neutron Binary.

16 AUTHENTIC GANJIFA & GANJAPA VARIANTS
• Mughal & Court Traditions: Mughal Ganjifa (Day & Night), Chaukas 4-Player Ganjifa, Teen Pani Ganjifa, and Sawantwadi Ganjifa.
• Dashabatar & Mythological Decks: Dashabatar Avatar Tas (10-Suit), Dashabatar 1v1 Duel, Dashabatar Time & Weather Lead, Ramayana Ganjapa, and Krishnalila Ganjapa.
• Regional & Multi-Suit Classics: Navaratna 9-Suit Bengal, Atharangi Ganjapa (8-Suit), Dasarangi Ganjapa (10-Suit), Bararangi Ganjapa (12-Suit), Solahrangi Navagraha (16-Suit), Mysore Chad Ganjifa, and Naksha Quick-Play (4-Suit).

DESIGNED FOR HERITAGE & STRATEGY
• Authentic Rulebooks & History: Every variant includes clear rules, suit symbolism, and historical context.
• Smart AI & Difficulty Levels: Play against Beginner, Intermediate, or Expert on-device AI opponents.
• Crisp Circular Card Art: Detailed, high-contrast circular cards engineered for effortless reading in both Light and Dark mode.
• 100% Offline & Private: Zero ads, zero tracking, and zero real-money wagering. Pure strategy and cultural heritage.

FREE & PATRACHAKRA PRO
• Play core Ganjifa variants free each day.
• Unlock PatraChakra Pro via native Apple StoreKit 2 for unlimited daily matches and all 16 circular card games.

---

## Keywords (98 / 100 chars)
ganjifa,ganjapa,indian cards,trick taking,card game,mughal,dashabatar,traditional,strategy,offline

---

## App Encryption Documentation (1 of 3)
**Short Description of App's Functionality and Purpose:**
PatraChakra is an offline iOS and iPadOS cultural strategy card game collection featuring 16 traditional Indian circular Ganjifa and Ganjapa trick-taking variants (such as Mughal Ganjifa, Dashabatar, and Mysore Chad). All card dealing, rule engines, on-device AI opponents, and local match history run strictly on-device with no external servers, user accounts, or custom encryption. Standard Apple OS frameworks (including StoreKit 2 for optional Pro in-app purchase verification) are used; `ITSAppUsesNonExemptEncryption` is set to `false`.

---

## Organization Review (Neutron Binary)

Neutron Binary aspires to bring ancient card and board games to the masses by reverse-engineering their gameplay rules, assets, and boards from historical literature. This application revives 16 ancient Indian circular Ganjifa and Ganjapa card games, complete with computer opponents wherever possible. Each game includes curated, step-by-step instructions derived from ancient texts and historical court records to guide players through the gameplay.

Neutron Binary is also committed to providing a clean, cognitively challenging experience. Designed to stimulate the mind, these reconstructed games are entirely self-contained on your device, focusing on thoughtful, offline play rather than real-money wagering or global multiplayer competition.

---

## App Store Connect Review Response (App Review Notes)

**App Name:** PatraChakra  
**Bundle Identifier:** `com.neutronbinary.patrachakra`<br>
**Platform:** iOS / iPadOS  
**Publisher:** Neutron Binary  

### Overview
This response addresses Apple App Review's request for additional information for **PatraChakra**. Each response is directly aligned with the specific features, user interface architecture, and game mechanics implemented in the app build.

### 1. Screen Recording Demonstration (Aligned with App Features)
- **Account Registration, Login, and Account Deletion:**  
  **Not Applicable.** PatraChakra has **no user accounts, no registration screens, and no cloud logins**. All player settings, trick-taking records, win/loss tallies, and campaign progression are saved strictly on-device in local storage via `PlayerStatsStore`. Because no remote user profile or account is ever created, an account deletion mechanism is not applicable.
- **User-Generated Content (UGC):**  
  **Not Applicable.** PatraChakra is a strictly local single-player (vs on-device AI) and local pass-and-play cultural card game experience. There are no social feeds, public chat boards, card trading lobbies, or user-submitted card design tools. As such, content reporting and user blocking features are not applicable.
- **Accessing Paid Content & Features (PatraChakra Pro):**  
  The screen recording clearly demonstrates how paid features and the StoreKit 2 paywall are accessed in the app:
  1. *Quota & Pro Badging:* Core free variants display a badge indicating remaining daily matches, while advanced regional decks (such as *Mysore Chad Ganjifa*, *Solahrangi Navagraha 16-Suit*, or *Krishnalila Ganjapa*) are marked with a distinct `PRO` badge.
  2. *Triggering the Paywall Sheet (`TierPaywallSheet`):* Tapping on any Pro-tier Ganjifa variant, or exhausting the daily free match limit, presents the native **PatraChakra Pro** StoreKit 2 sheet.
  3. *Paywall Actions:* The sheet displays the subscription and lifetime purchase options, details the Pro benefits (all 16 circular card games unlocked, unlimited daily matches, expert AI tier), and provides a working **Restore Purchases** button (`StoreKit2EntitlementService.restorePurchases()`).

### 2. App Purpose, Target Audience, and Value Proposition
- **App Purpose:**  
  PatraChakra is an authentic digital preservation and playable sanctuary of 16 traditional Indian circular Ganjifa and Ganjapa card games across 3 major traditions:
  1. *Mughal & Court Traditions:* Mughal Ganjifa (96 cards, 8 suits with Day & Night Mir/Wazir hierarchy), Chaukas 4-Player Ganjifa, Teen Pani Ganjifa, and Sawantwadi Ganjifa.
  2. *Dashabatar & Mythological Decks:* Dashabatar Avatar Tas (120 cards, 10 Vishnu avatars), Dashabatar 1v1 Duel, Dashabatar Time & Weather Lead, Ramayana Ganjapa, and Krishnalila Ganjapa.
  3. *Regional & Multi-Suit Classics:* Navaratna 9-Suit Bengal, Atharangi Ganjapa (8-Suit), Dasarangi Ganjapa (10-Suit), Bararangi Ganjapa (12-Suit), Solahrangi Navagraha (16-Suit, 192 cards), Mysore Chad Ganjifa, and Naksha Quick-Play (4-Suit).
- **Target Audience:**  
  Card game strategists, historians, cultural heritage enthusiasts, students, and families looking for rich, historical trick-taking games on iPhone and iPad without real-money gambling, ads, or online toxicity.
- **Problem It Solves:**  
  Traditional hand-painted circular Ganjifa cards are rare museum artifacts seldom played today due to complex suit orders, day/night trump inversion rules, and scarcity of physical decks. PatraChakra preserves these living traditions with:
  - Accessible on-device AI partners and opponents across 3 difficulty tiers (Beginner, Intermediate, Expert).
  - Clear visual indicators of trump hierarchy, trick leads, and suit day/night inverted rank orders (where night suits invert numeral card values).
  - Zero gambling, zero microtransactions, zero ads, and zero telemetry.
- **Value Provided:**  
  - *Cultural Encyclopedia & Rulebooks:* Detailed background histories, avatar iconography, suit symbolism, and historical provenance for all 16 games.
  - *Tactile Circular Rendering:* High-resolution vector circular cards with dynamic rotation, trick capture animations, and card sorting by suit.
  - *Accessibility & Comfort:* High-contrast card face mode, senior-friendly touch targets, VoiceOver accessibility labels, and Sandalwood/Vellum board themes.

### 3. Step-by-Step Instructions for Setting Up and Accessing Features
- **Login Credentials or Sample Files:**  
  **None Required.** The app is completely accessible immediately upon installation without logins, passwords, or sample files.
- **Navigation Structure & Key Feature Walkthrough:**
  1. *Tab 1 — Discover / Library (`GanjifaCatalogView`):* Browse the 16 circular card variants organized by heritage (Mughal, Dashabatar, Regional Multi-Suit). Tap any card to launch immediately into the game setup.
  2. *Tab 2 — Play / Match Host (`GanjifaGameHostView`):* Select AI difficulty (**Beginner**, **Intermediate**, **Expert**) or local Pass-and-Play. Tap **Deal Cards** to start.
  3. *In-Game Trick-Taking Controls:* Tap circular cards from your hand carousel to inspect their rank, avatar/suit symbol, and lead legality. Tap **Play Card** to place it into the trick center. View the trick summary banner showing who took the trick and current captured trick counters.
  4. *Tab 3 — Heritage & Rules (`GanjifaRulesView`):* Select any variant to read complete step-by-step trick rules, Day/Night suit hierarchies, Pratham/Dvitia lead conventions, and historical notes.
  5. *Testing PatraChakra Pro & In-App Purchases:* Tap any game with a `PRO` badge (e.g., *Solahrangi Navagraha* or *Mysore Chad Ganjifa*) to trigger `TierPaywallSheet`. In Sandbox / TestFlight, tap purchase options to verify StoreKit 2 transactions or tap **Restore Purchases**.

### 4. External Services, Tools, and Platforms
- **Zero External Third-Party Services or SDKs:**  
  PatraChakra incorporates **no third-party servers, no remote databases, no tracking beacons, no analytics SDKs, no advertising networks, and no external cloud AI services**. All card shuffling, trick resolution engines, on-device AI heuristics, and player statistics run 100% on-device.
- **Native Apple OS Frameworks Used:**  
  - **Apple StoreKit 2:** In-App Purchase transactions, subscriptions, and local cryptographic entitlement verification.
  - **SwiftUI & Combine:** Declarative UI layout, fluid card rotation, and dark/light mode rendering.
  - **CoreHaptics & AVFoundation:** Tactile card-deal snaps and trick-collection sound feedback.
  - **CoreSpotlight & App Intents:** Indexes Ganjifa variants in local Spotlight for rapid Siri launch.

### 5. Regional Differences
- **Consistent Worldwide Functionality:**  
  PatraChakra functions with **100% uniformity across all geographic regions and App Store storefronts**. All 16 card games, rules, historical notes, and AI engines operate identically on-device worldwide.

### 6. Regulated Industry and Third-Party Material
- **Not in a Regulated Industry:**  
  PatraChakra is a recreational cultural card game. It is not a real-money gambling application, banking service, or clinical medical tool. It includes **no real-money wagering, no simulated casino gambling mechanics, and no cash prizes**.
- **Centuries-Old Cultural Heritage:**  
  All 16 Ganjifa and Ganjapa variants represent traditional, historical public-domain Indian card games dating from the 16th to 19th centuries. All card artwork, suit iconography, and trick-taking rule engines were original creations developed by Neutron Binary.
- **No Protected Third-Party Material:**  
  Contains no copyrighted syndication assets, commercial trademarks, or third-party licensed media.

### 7. In-App Purchase Details (PatraChakra Pro)
PatraChakra offers an optional **PatraChakra Pro** upgrade using Apple StoreKit 2:

| Product Identifier | Product Name | Type | In-App Feature Unlocked |
| :--- | :--- | :--- | :--- |
| `com.neutronbinary.patrachakra.pro.monthly` | **PatraChakra Pro — Monthly** | Auto-Renewable Subscription | Unlocks all 16 Ganjifa variants and removes the daily match limit. |
| `com.neutronbinary.patrachakra.pro.annual` | **PatraChakra Pro — Annual** | Auto-Renewable Subscription | Unlocks all 16 Ganjifa variants with annual subscription pricing. |
| `com.neutronbinary.patrachakra.pro.lifetime` | **PatraChakra Pro — Lifetime** | Non-Consumable Purchase | One-time permanent unlock for all 16 circular card games and future variants. |

*Key Features Unlocked:* Full 16-game access (unlocking large-deck regional classics like *Solahrangi Navagraha 16-Suit*, *Mysore Chad*, *Krishnalila*, and *Sawantwadi Ganjifa*), unlimited daily matches, expert AI tier, and Apple Family Sharing support.

---

## Compact App Store Review Notes (Single-Paste Ready — Under 4,000 Chars)

**ORGANIZATION & PURPOSE**
Neutron Binary revives 16 traditional Indian circular Ganjifa and Ganjapa card games (Mughal Ganjifa, Dashabatar, Mysore Chad, Sawantwadi, Solahrangi Navagraha, etc.) reverse-engineered from historical literature and court records. Complete with on-device computer opponents, games run 100% self-contained on-device with zero ads, wagering, or tracking.

**1. SCREEN RECORDING & MANDATORY CHECKS**
• Accounts & Deletion: N/A. No user accounts, registration, or cloud logins exist. Game stats, trick records, and progression persist locally via PlayerStatsStore.
• User-Generated Content (UGC): N/A. Strictly local single-player (vs on-device AI) and local pass-and-play. No public chats, lobbies, or user card creation.
• Accessing Paid Features (PatraChakra Pro): Core variants are free daily; advanced regional decks display a "PRO" badge. Tapping any Pro variant (e.g., Mysore Chad, Solahrangi Navagraha) or exceeding daily limits presents the StoreKit 2 sheet (TierPaywallSheet) with Monthly, Annual, Lifetime options and a functioning "Restore Purchases" button.

**2. PURPOSE, AUDIENCE & VALUE**
• Audience: Card game strategists, historians, cultural heritage enthusiasts, students, and families.
• Problem Solved: Digitally preserves rare circular card traditions with complex Day/Night suit hierarchies and trick rules that are physically inaccessible today.
• Value: On-device AI across 3 tiers (Beginner, Intermediate, Expert), cultural encyclopedia with historical notes and suit symbolism, high-resolution circular cards, high-contrast mode, and zero gambling/wagering.

**3. SETUP & NAVIGATION**
• Credentials: None required. Fully accessible immediately upon launch.
• Discover / Library Tab: Browse 16 circular card variants by tradition (Mughal, Dashabatar, Regional Multi-Suit). Tap to start setup.
• Play / Match Host Tab: Select AI difficulty or Pass-and-Play. Tap Deal Cards to start.
• In-Game Controls: Tap cards from the circular carousel to inspect rank/avatar/suit legality, tap Play Card to lead or follow trick, view captured trick banner and counters.
• Heritage & Rules Tab: Detailed step-by-step trick rules, Day/Night inverted numeral rules, and avatar provenance.

**4. EXTERNAL SERVICES & SDKs**
• Zero Third-Party Services: No remote servers, analytics SDKs, tracking beacons, or cloud AI services.
• Native Frameworks: StoreKit 2 (in-app purchases), SwiftUI, CoreHaptics, AVFoundation, Spotlight/App Intents.

**5. REGIONAL UNIFORMITY**
100% consistent functionality across all geographic regions and storefronts. No geofencing or server dependencies.

**6. REGULATORY & IP STATUS**
• Non-Regulated: Recreational cultural card game; no real-money gambling, simulated casino mechanics, or cash prizes.
• Cultural Heritage: All 16 variants represent centuries-old public-domain Indian card games. Card art and trick engines were original creations by Neutron Binary.

**7. IN-APP PURCHASES (PATRACHAKRA PRO)**
• com.neutronbinary.patrachakra.pro.monthly (Auto-Renewable Subscription)
• com.neutronbinary.patrachakra.pro.annual (Auto-Renewable Subscription)
• com.neutronbinary.patrachakra.pro.lifetime (Non-Consumable Unlock)
Unlocks all 16 circular card games (including large-deck sets like 16-suit Solahrangi and Mysore Chad), unlimited daily matches, expert AI tier, and Family Sharing.