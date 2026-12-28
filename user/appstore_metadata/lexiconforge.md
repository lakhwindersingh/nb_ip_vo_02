# LexiconForge — App Store Metadata

## Subtitle (27 / 30 chars)
25 Word & Crossword Puzzles

## Promotional Text (164 / 170 chars)
Forge your vocabulary with 25 classic & modern word games—from American & Cryptic Crosswords, Boggle & Anagrams to Word Search, Cryptograms & Rebus. 100% offline.

---

## Description (2,410 / 4,000 chars)
LexiconForge is a premier, distraction-free sanctuary of 25 handcrafted word, crossword, hunt, and cipher games—crafted by Neutron Binary for lifelong vocabulary lovers, puzzle enthusiasts, and offline mental clarity.

From standard symmetric American crosswords and challenging British cryptic grids to fast-paced Boggle word rushes, letter substitution cryptograms, and visual picture rebuses, LexiconForge unites the richest word puzzle traditions in one elegant, tactile iOS and iPadOS app.

25 HANDCRAFTED WORD & CIPHER GAMES
• Crosswords & Acrostics: American Crossword, British Cryptic Crossword, Quick Crossword, Mini Crossword, Diagramless Crossword, and Anacrostic.
• Word Hunts & Grids: Classic Word Search, Boggle (Adjacent Rush), Word Wheel (Target 9), Kriss-Kross (Word Fit), and Snake Word.
• Ciphers & Deduction: Cryptogram (Letter Substitution), Drop Quote, Syllacrostic, Jotto / Wordle Duel, and Classic Hangman.
• Anagrams & Vocabulary: Anagram Scramble, Word Ladder, Pangram Builder, Spelling Bee Challenge, and Crossword Clue Quiz.
• Visual & Sound Wordplay: Picture Rebus, Story Loom, Compass Trail, and Sound Twin.

CRAFTED FOR VOCABULARY & FOCUS
• Multiple Difficulty Tiers: Thoughtfully balanced clues and presets spanning Beginner, Intermediate, and Master levels.
• Offline Clue Encyclopedia: Over 5,000 carefully curated definitions, etymologies, and topical clues across arts, sciences, geography, and literature.
• Clear Clue & Grid Navigation: Jump effortlessly between Across and Down clues, inspect intersecting letters, and reveal hints without spoiling the solve.
• Elegant Royal Themes: Crisp Light and Dark modes with royal sapphire, brushed gold, and warm paper textures engineered for comfortable reading.
• 100% Offline & Private: All word engines and dictionaries run strictly on your device. Zero ads, zero third-party tracking, and zero account creation.

FREE & LEXICONFORGE PRO
• Enjoy daily featured crosswords and word games free.
• Upgrade to LexiconForge Pro via a single native Apple StoreKit 2 unlock for unlimited daily plays and full access to all 25 word puzzle games.

---

## Keywords (97 / 100 chars)
crossword,word search,boggle,cryptogram,anagram,wordle,rebus,spelling bee,vocabulary,word,offline

---

## App Encryption Documentation (1 of 3)
**Short Description of App's Functionality and Purpose:**
LexiconForge is an offline, single-player iOS and iPadOS word and crossword puzzle collection featuring 25 classic and modern vocabulary games (such as American Crossword, Cryptic Crossword, Word Search, Boggle, and Cryptograms). All word generation, clue dictionaries, rule validation, and local player progress run strictly on-device with no external servers, user accounts, or custom encryption. Standard Apple OS frameworks (including StoreKit 2 for optional Pro in-app purchase verification) are used; `ITSAppUsesNonExemptEncryption` is set to `false`.

---

## Organization Review (Neutron Binary)

Neutron Binary aspires to bring classic and modern word, crossword, and cipher games to the masses by reverse-engineering their linguistic mechanics, clue conventions, and grid structures from historical puzzle literature and encyclopedic knowledge bases. This application revives 25 word and crossword puzzle formats, complete with an offline clue encyclopedia of over 5,000 definitions. Each game includes curated, step-by-step instructions and solving strategies derived from cruciverbalist traditions to guide players through the gameplay.

Neutron Binary is also committed to providing a clean, cognitively challenging experience. Designed to stimulate the mind, these reconstructed word games are entirely self-contained on your device, focusing on solo, offline vocabulary enrichment rather than global multiplayer competition or ad-driven interruptions.

---

## App Store Connect Review Response (App Review Notes)

**App Name:** LexiconForge  
**Bundle Identifier:** `com.neutronbinary.lexiconforge`  
**Platform:** iOS / iPadOS  
**Publisher:** Neutron Binary  

### Overview
This response addresses Apple App Review's request for additional information for **LexiconForge**. Each response is directly aligned with the specific features, user interface architecture, and game mechanics implemented in the app build.

### 1. Screen Recording Demonstration (Aligned with App Features)
- **Account Registration, Login, and Account Deletion:**  
  **Not Applicable.** LexiconForge has **no user accounts, no registration screens, and no cloud logins**. All player vocabulary scores, solve streaks, completed crossword records, and clue preferences are stored strictly on-device in local storage via `PlayerStatsStore`. Because no remote user profile or account is ever created, an account deletion mechanism is not applicable.
- **User-Generated Content (UGC):**  
  **Not Applicable.** LexiconForge is a strictly local, single-player word and crossword puzzle experience. There are no social feeds, public word leaderboards, multiplayer chat rooms, or user-submitted crossword publishing tools. As such, content reporting and user blocking mechanisms are not applicable.
- **Accessing Paid Content & Features (LexiconForge Pro):**  
  The screen recording clearly demonstrates how paid features and the StoreKit 2 paywall are accessed in the app:
  1. *Quota & Pro Badging:* Core daily word games display a badge indicating remaining daily solves, while advanced crossword formats and cipher games (such as *British Cryptic Crossword*, *Diagramless Crossword*, *Syllacrostic*, *Story Loom*, and *Compass Trail*) are marked with a distinct `PRO` badge.
  2. *Triggering the Paywall Sheet (`TierPaywallSheet`):* Tapping on any Pro-tier word game, or exceeding the daily free quota, presents the native **LexiconForge Pro** StoreKit 2 sheet.
  3. *Paywall Actions:* The sheet displays monthly, annual, and lifetime options, lists the Pro benefits (all 25 word and crossword games unlocked, unlimited daily plays, access to master clue sets), and provides a working **Restore Purchases** button (`StoreKit2EntitlementService.restorePurchases()`).

### 2. App Purpose, Target Audience, and Value Proposition
- **App Purpose:**  
  LexiconForge is a premier, distraction-free sanctuary of 25 handcrafted word, crossword, hunt, and cipher games across 5 curated categories:
  1. *Crosswords & Acrostics:* American Crossword (15x15 rotational symmetry), British Cryptic Crossword (anagram/reversal/hidden-word clues), Quick Crossword, Mini Crossword (5x5 rapid coffee break), Diagramless Crossword (deduce your own black squares), and Anacrostic (source text quote decryption).
  2. *Word Hunts & Grids:* Classic Word Search, Boggle (4x4 adjacent letter rush), Word Wheel (Target 9 with mandatory center letter), Kriss-Kross (Word Fit fill-in), and Snake Word (serpentine word paths).
  3. *Ciphers & Deduction:* Cryptogram (aristocrat letter substitution), Drop Quote (vertical column gravity drop), Syllacrostic (syllable assembly), Jotto / Wordle Duel (5-letter green/yellow deduction), and Classic Hangman.
  4. *Anagrams & Vocabulary:* Anagram Scramble, Word Ladder (one-letter-at-a-time transformations), Pangram Builder (7-letter hive), Spelling Bee Challenge, and Crossword Clue Quiz.
  5. *Visual & Sound Wordplay:* Picture Rebus (pictographic phrase decoding), Story Loom (contextual sentence completion), Compass Trail (directional word maze), and Sound Twin (homophone / phonetic word pairing).
- **Target Audience:**  
  Cruciverbalists, word game enthusiasts, language students, writers, seniors, and lifelong learners on iPhone and iPad seeking stimulating vocabulary games without timer pressure, ads, or freemium gimmicks.
- **Problem It Solves:**  
  Most mobile word apps force video ads between clues, require continuous internet connections, harvest user contact data, or rely on aggressive microtransactions for hints. LexiconForge solves this by providing:
  - 100% offline, on-device clue encyclopedia with over 5,000 curated definitions, etymologies, and encyclopedic clues across arts, sciences, geography, and literature.
  - Dignified clue assistance: non-spoiling hints that check single letters, reveal vowels, or explain cryptic clue wordplay without giving away the full answer.
  - Zero ads, zero tracking beacons, and zero account sign-up.
- **Value Provided:**  
  - *Ergonomic Word Navigation:* Intuitive Across/Down clue switching, intersecting letter validation, and smart keypad that highlights candidate letters.
  - *Linguistic Precision:* Curated lexicon filtering out offensive terms and obscure non-dictionary acronyms.
  - *Accessibility & Comfort:* High-contrast crossword grid mode, scalable text, dark/light paper themes (Vellum, Sandalwood, Slate, Obsidian), and full VoiceOver accessibility.

### 3. Step-by-Step Instructions for Setting Up and Accessing Features
- **Login Credentials or Sample Files:**  
  **None Required.** LexiconForge is completely accessible immediately upon installation without logins, passwords, or sample files.
- **Navigation Structure & Key Feature Walkthrough:**
  1. *Tab 1 — Library / Discover (`LexiconCatalogView`):* Browse the 25 word games organized across the 5 categories. Tap any game to start playing immediately.
  2. *Tab 2 — Play / Crossword Stage (`CrosswordHostView` & Specialized Grid Views):*
     - In *American / Cryptic Crossword*: Tap any grid square to toggle between Across and Down clues. Enter letters via the custom on-screen keypad.
     - In *Boggle*: Drag your finger across adjacent letters to form words.
     - In *Word Search*: Drag across letter lines horizontally, vertically, or diagonally.
     - In *Cryptogram*: Tap cipher letters to type plain substitution letters across the quotation.
     - Tap **Check** to highlight any incorrect letters or **Reveal** for letter/word hints.
  3. *Tab 3 — Dictionary & Clue Coach (`LexiconCoachView`):* Browse clue categories (Science, History, Literature, Arts), study cryptic crossword solving conventions (anagram indicators, container words, reversals), and review vocabulary progress.
  4. *Tab 4 — Privacy & Terms:* View on-device privacy commitments and content notices.
  5. *Testing LexiconForge Pro & In-App Purchases:* Tap any game marked with `PRO` (e.g., *British Cryptic Crossword*, *Diagramless Crossword*, *Syllacrostic*, or *Picture Rebus*) to open `TierPaywallSheet`. In Sandbox / TestFlight, tap purchase options to verify StoreKit 2 transactions or tap **Restore Purchases**.

### 4. External Services, Tools, and Platforms
- **Zero External Third-Party Services or SDKs:**  
  LexiconForge incorporates **no third-party servers, no remote databases, no tracking beacons, no analytics SDKs, no advertising networks, and no external cloud AI services**. All crossword generation, word search algorithms, clue dictionaries, and local statistics run 100% on-device.
- **Native Apple OS Frameworks Used:**  
  - **Apple StoreKit 2:** In-App Purchase transactions, subscriptions, and local cryptographic entitlement verification.
  - **SwiftUI & Combine:** Declarative UI layout, fluid grid animations, and dark/light mode rendering.
  - **CoreHaptics & AVFoundation:** Tactile letter keystroke clicks and puzzle completion fanfare.
  - **CoreSpotlight & App Intents:** Indexes word games and daily crosswords in local Spotlight for rapid search.

### 5. Regional Differences
- **Consistent Worldwide Functionality:**  
  LexiconForge functions with **100% uniformity across all geographic regions and App Store storefronts**. All 25 word games, clue dictionaries, and solvers operate identically on-device regardless of customer location.

### 6. Regulated Industry and Third-Party Material
- **Not in a Regulated Industry:**  
  LexiconForge is a recreational vocabulary and crossword game. It is not a clinical medical software, banking service, or gambling application.
- **Original Curated Lexicon & Clean-Room Algorithms:**  
  All 25 word game engines (crossword grid generator, anagram solvers, syllacrostic assemblers) and the 5,000+ clue encyclopedic database were authored and curated cleanly by Neutron Binary.
- **No Protected Third-Party Material:**  
  Contains no syndicated newspaper puzzles (such as NYT or Guardian syndications), copyrighted character names, or third-party proprietary media. A formal non-affiliation disclaimer is embedded in the app.

### 7. In-App Purchase Details (LexiconForge Pro)
LexiconForge offers an optional **LexiconForge Pro** upgrade using Apple StoreKit 2:

| Product Identifier | Product Name | Type | In-App Feature Unlocked |
| :--- | :--- | :--- | :--- |
| `com.neutronbinary.lexiconforge.pro.monthly` | **LexiconForge Pro — Monthly** | Auto-Renewable Subscription | Unlocks all 25 word and crossword games and removes daily play limits. |
| `com.neutronbinary.lexiconforge.pro.annual` | **LexiconForge Pro — Annual** | Auto-Renewable Subscription | Unlocks all 25 word and crossword games with annual subscription pricing. |
| `com.neutronbinary.lexiconforge.pro.unlock` | **LexiconForge Pro — Lifetime** | Non-Consumable Purchase | One-time permanent unlock for all current and future word puzzle formats. |

*Key Features Unlocked:* Full 25-game access (unlocking Pro-tier puzzles like *British Cryptic Crossword*, *Diagramless Crossword*, *Syllacrostic*, *Story Loom*, *Compass Trail*, *Sound Twin*, and *Picture Rebus*), unlimited daily plays, all difficulty tiers, and Apple Family Sharing support.

---

## Compact App Store Review Notes (Single-Paste Ready — Under 4,000 Chars)

**ORGANIZATION & PURPOSE**
Neutron Binary revives 25 classic and modern word, crossword, hunt, and cipher games (American Crosswords, British Cryptic Crosswords, Word Search, Boggle, Cryptograms, Syllacrostic, Rebus, etc.) reverse-engineered from cruciverbalist traditions and encyclopedic knowledge. Designed for vocabulary enrichment and focus, all engines run 100% on-device with zero ads or tracking.

**1. SCREEN RECORDING & MANDATORY CHECKS**
• Accounts & Deletion: N/A. No user accounts, registration, or cloud profiles. Scores, solve streaks, and crossword progress persist locally via PlayerStatsStore.
• User-Generated Content (UGC): N/A. Strictly local single-player word puzzles. No public leaderboards, multiplayer chat rooms, or user crossword publishing.
• Accessing Paid Features (LexiconForge Pro): Daily featured games are free; advanced crossword and cipher games display a "PRO" badge. Tapping any Pro game (e.g., British Cryptic Crossword, Diagramless, Syllacrostic) or exceeding free limits presents the StoreKit 2 sheet (TierPaywallSheet) with Monthly, Annual, Lifetime options and a functioning "Restore Purchases" button.

**2. PURPOSE, AUDIENCE & VALUE**
• Audience: Cruciverbalists, word game lovers, language students, writers, and seniors.
• Problem Solved: Replaces ad-riddled word apps with an offline clue encyclopedia of 5,000+ curated definitions across science, arts, history, and literature.
• Value: Dignified non-spoiling hints (letter check, reveal vowel), intuitive Across/Down clue navigation, smart keypad candidate highlighting, and dark/light paper themes.

**3. SETUP & NAVIGATION**
• Credentials: None required. Fully accessible immediately upon launch.
• Discover / Library Tab: Browse 25 word games across 5 categories (Crosswords, Word Hunts, Ciphers, Anagrams, Visual/Sound Wordplay).
• Play / Crossword Stage: Tap squares to toggle Across/Down clues; enter letters via custom keypad; drag across letters in Word Search / Boggle; tap cipher letters in Cryptogram; tap Check to validate or Reveal for hints.
• Dictionary & Coach Tab: Browse clue topics, study cryptic crossword solving conventions, and track vocabulary mastery.

**4. EXTERNAL SERVICES & SDKs**
• Zero Third-Party Services: No external servers, analytics SDKs, tracking beacons, or cloud AI services.
• Native Frameworks: StoreKit 2 (in-app purchases), SwiftUI, CoreHaptics, AVFoundation, Spotlight/App Intents.

**5. REGIONAL UNIFORMITY**
100% consistent functionality across all geographic regions and storefronts. No geofencing or server dependencies.

**6. REGULATORY & IP STATUS**
• Non-Regulated: Recreational vocabulary puzzle app; no clinical or diagnostic claims.
• Intellectual Property: Clean-room word game algorithms and original 5,000+ clue encyclopedic database authored by Neutron Binary with no syndicated newspaper material.

**7. IN-APP PURCHASES (LEXICONFORGE PRO)**
• com.neutronbinary.lexiconforge.pro.monthly (Auto-Renewable Subscription)
• com.neutronbinary.lexiconforge.pro.annual (Auto-Renewable Subscription)
• com.neutronbinary.lexiconforge.pro.unlock (Non-Consumable Unlock)
Unlocks all 25 word puzzle games (including British Cryptic, Diagramless, Syllacrostic, Picture Rebus), unlimited daily plays, all clue tiers, and Family Sharing.