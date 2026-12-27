---
plan_id: indian_circular_card_games_platform
name: Indian Circular Card Games Platform (Chakra)
version: 1.1.0
maturity:
  stage: IMPLEMENTATION_READY
  implementation_status: production_runtime
  test_coverage: 100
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
  layer: 1
  predecessors:
  - plan_id: master_android_assistant_app_actions_foundation
  - plan_id: master_cross_platform_voice_ui_design_system
  - plan_id: master_neutron_binary_look_and_feel_standard
  - plan_id: master_siri_ai_app_intents_foundation
  successors: []
  emits:
    capabilities: [comfy_cloud_circular_card_and_suit_assets, dashabatar_10_suit_avatar_tas_engine, day_night_and_time_of_day_lead_resolver, dual_pip_ranking_ekka_daheli_validator, hukm_commanding_card_ai_opponent, indian_circular_card_catalog_and_variants, mughal_8_suit_ganjifa_trick_engine, odishan_ganjapa_12_to_24_suit_engine]
    specs: []
---

# Chakra — Indian Circular Card Games Platform (Detailed Plan)

## 1. Vision & Heritage Catalog (16 Card Games & Variants)

**Chakra** (by Neutron Binary) preserves India's hand-painted circular trick-taking card heritage across four canonical families:

### A. Mughal & Imperial Ganjifa (96 Cards — 8 Suits × 12 Cards)
1. **`mughal_ganjifa_day_night`** — Classical 8-suit Mughal Ganjifa with Day/Night Mir opening lead (`Surkh` by day, `Safed` by night).
2. **`chaukas_ganjifa`** — 4-player partnership Ganjifa (2v2 across opposite seats) with shared trick-stacking and *Hukm* signaling.
3. **`teen_pani_ganjifa`** — 3-player 96-card fast deal (32 cards each) with aggressive *Mir* + low-card 2-card opening lead.
4. **`sawantwadi_ganjifa`** — Konkan/Maharashtra circular lacquer deck variant with traditional Sawantwadi court iconography.

### B. Dashabatar Cards (Bishnupur, West Bengal — 120 Cards — 10 Suits × 12 Cards)
5. **`dashabatar_avatar_tas`** — Classic 5-player Bishnupur *Avatar Tas* (24 cards each) across the 10 incarnations of Vishnu.
6. **`dashabatar_duel_1v1`** — 2-player tactical variant dealing 36-card subsets with open trick-history *Hukm* tracking.
7. **`dashabatar_time_lead`** — Dynamic time-of-day / weather lead variant (*Rama* at noon, *Narasimha* at evening, *Matsya* at night, *Kurma* in rain).
8. **`navaratna_9_suit`** — 9-suit regional Bengal court variant (108 cards, 3 players × 36 cards).

### C. Odishan Ganjapa (Raghurajpur Pattachitra — 8 to 24 Suits)
9. **`atharangi_ganjapa`** — 8-suit Odishan *Atharangi* Ganjapa (96 cards) in bold Pattachitra mineral-color style.
10. **`dasarangi_ganjapa`** — 10-suit Odishan *Dasarangi* Dashavatara Ganjapa (120 cards).
11. **`bararangi_ganjapa`** — 12-suit *Bararangi* Ganjapa (144 cards) adding *Ganesha* & *Kartikeya* suits.
12. **`solahrangi_navagraha`** — 16-suit *Solahrangi* / *Navagraha* Ganjapa (192 cards) with planetary suits.

### D. Regional Court & Specialty Variants
13. **`mysore_chad_ganjifa`** — Wodeyar Mysore court Ganjifa (*Chamundeshwari* & royal *Chad* condensed 12-suit playable ruleset).
14. **`ramayana_ganjapa`** — Narrative 10-suit *Ramayana* Ganjapa (*Rama, Lakshmana, Hanuman, Ravana* court duels).
15. **`krishnalila_ganjapa`** — 12-suit *Krishnalila* circular trick-taker featuring Vrindavan motifs.
16. **`naksha_ganjifa`** — 4-suit fast 48-card quick-play Ganjifa (10–15 minute mobile sessions).

---

## 2. Historical Literature & Derived Card Details

### 2.1 Physical & Artistic Anatomy (Per Historical Sources)
Drawn from *Ain-i-Akbari*, *Humayun-nama*, Bishnupur Malla court *Dashabatar Taash* craft records (Fouzdar family), Raghurajpur *Pattachitra* palm-leaf/cloth treatises, H.J.R. Murray (*A History of Board-Games Other Than Chess*), and Rudolf von Leyden (*Ganjifa: The Playing Cards of India*):
- **Geometry**: Circular discs (`50–75mm` in Bishnupur/Odisha, `40–60mm` in Mughal/Sawantwadi), crafted from layered cloth stiffened with tamarind-seed paste and sealed in glossy tree-resin lacquer.
- **Border Rings**: Double concentric outer rim (`gold` + `crimson/sapphire` dotted border) framing a flat, solid mineral-pigment field (`#0B0E14` obsidian, `#8B1E24` vermilion, `#0F4C81` indigo-sapphire, `#B45309` ochre-gold, `#065F46` emerald).
- **Court Card Composition**:
  - **Mir / Raja (Rank 12)**: Enthroned sovereign beneath a royal *chhatra* (parasol) canopy with two attendants.
  - **Wazir / Pradhan / Mantri (Rank 11)**: Minister/commander mounted on a horse, chariot, or elephant carrying the suit emblem.
  - **Numeral Pips (`1–10`)**: Symmetric radial arrangement of `1` to `10` miniature suit emblems around a central medallion.

### 2.2 Complete Suit & Polarity Derivation Table

| Tradition | Suit Name | Emblem Motif | Polarity | Pip Order (High → Low) |
| :--- | :--- | :--- | :--- | :--- |
| Mughal | **Taj** | Royal golden crown | Strong (`▲`) | `Mir > Wazir > 10 > 9 > ... > 1` |
| Mughal | **Safed** | Silver moon / white coin | Strong (`▲`) | `Mir > Wazir > 10 > 9 > ... > 1` |
| Mughal | **Shamsher** | Curved scimitar blade | Strong (`▲`) | `Mir > Wazir > 10 > 9 > ... > 1` |
| Mughal | **Ghulam** | Court attendant | Strong (`▲`) | `Mir > Wazir > 10 > 9 > ... > 1` |
| Mughal | **Surkh** | Solar crimson-gold coin | Weak (`▼`) | `Mir > Wazir > 1 > 2 > ... > 10` |
| Mughal | **Chang** | Arched golden harp | Weak (`▼`) | `Mir > Wazir > 1 > 2 > ... > 10` |
| Mughal | **Barat** | Imperial bill / scroll | Weak (`▼`) | `Mir > Wazir > 1 > 2 > ... > 10` |
| Mughal | **Qomash** | Folded silk brocade | Weak (`▼`) | `Mir > Wazir > 1 > 2 > ... > 10` |
| Dashabatar | **Matsya** | Sacred golden fish | Ekka (`▼`) | `Raja > Pradhan > 1 > 2 > ... > 10` |
| Dashabatar | **Kurma** | Cosmic tortoise | Ekka (`▼`) | `Raja > Pradhan > 1 > 2 > ... > 10` |
| Dashabatar | **Varaha** | Boar & conch shell | Ekka (`▼`) | `Raja > Pradhan > 1 > 2 > ... > 10` |
| Dashabatar | **Narasimha** | Lion-man & chakra | Ekka (`▼`) | `Raja > Pradhan > 1 > 2 > ... > 10` |
| Dashabatar | **Vamana** | Sacred water-pot (*kamandalu*) | Ekka (`▼`) | `Raja > Pradhan > 1 > 2 > ... > 10` |
| Dashabatar | **Parashurama** | Battle-axe (*parashu*) | Daheli (`▲`) | `Raja > Pradhan > 10 > 9 > ... > 1` |
| Dashabatar | **Rama** | Bow & golden arrow | Daheli (`▲`) | `Raja > Pradhan > 10 > 9 > ... > 1` |
| Dashabatar | **Balarama / Krishna** | Plow / flute & lotus | Daheli (`▲`) | `Raja > Pradhan > 10 > 9 > ... > 1` |
| Dashabatar | **Jagannath / Buddha** | Sacred lotus / twin eyes | Daheli (`▲`) | `Raja > Pradhan > 10 > 9 > ... > 1` |
| Dashabatar | **Kalki** | White steed & sword | Daheli (`▲`) | `Raja > Pradhan > 10 > 9 > ... > 1` |
| Ganjapa | **Ganesha / Kartikeya / Navagraha** | *Ankusha*, Peacock, Solar Disc | Alternating (`▲`/`▼`) | Explicit on-card polarity indicator |

---

## 3. Rules, Win/Loss Scenarios & 5-Mistake Guard

### 3.1 Turn Structure & Follow-Suit Rules
1. **The Deal**: Cards are dealt evenly counter-clockwise (e.g., `24` cards each in 5P Dashabatar, `32` each in 3P Mughal, `24` each in 4P Chaukas).
2. **Opening Lead**:
   - *Mughal*: Daytime opens with **Surkh Mir** + 1 low card; Nighttime opens with **Safed Mir** + 1 low card.
   - *Dashabatar*: Lead suit is selected by time/condition (*Rama* noon, *Narasimha* evening, *Matsya* night, *Kurma* rain).
   - *Ganjapa / Quick Play*: Holder of the designated *Raja* leads first.
3. **Trick Play (Counter-Clockwise)**:
   - Every subsequent player **must follow the led suit** if they hold at least one card of that suit.
   - If void in the led suit, the player may slough any card from another suit (cannot win the trick).
   - Highest rank in the **led suit** (respecting `▲` vs `▼` polarity) wins the trick and leads the next trick.

### 3.2 Win Scenarios
- **Trick Majority Victory**: Capture strictly more than half of all tricks in the deal (`tricksWon > totalTricks / 2`, or highest trick count in 3P/5P multi-seat games).
- **Hukm Sweep (Auto-Concede)**: When a player holds **only guaranteed commanding *Hukm* cards** for all remaining tricks in the round (`remainingHukms == hand.count`), the engine offers an instant **Hukm Sweep Win**.
- **Partnership Victory (`chaukas_ganjifa`)**: Combined tricks of opposite seats (`P1 + P3 > P2 + P4`).

### 3.3 Loss Scenarios
- **Opponent Trick Majority**: An AI seat (or opposing partnership) finishes the round with more tricks than the player.
- **5-Mistake Rule Violation (`5/5 Mistakes`)**: Attempting 5 illegal revokes (playing an off-suit card while still holding the led suit) or illegal opening plays ends the round as a **Loss**.

---

## 4. AI Opponents & Compute Assistance Scenarios

### 4.1 AI Trick-Taking Engine (`HukmCommandEngine`)
- **Card-Memory Bitmask**: Tracks every card played in the round to compute exact remaining `Hukm` (highest unplayed cards per suit) and infer seat voids whenever an opponent sloughs off-suit.
- **AI Lead Heuristic**:
  1. Lead an active *Hukm* (`Mir` or highest surviving card) to cash guaranteed tricks.
  2. Lead from a longest suit holding `Mir + Pradhan` to force out rivals' middle pips.
- **AI Follow Heuristic**:
  1. If holding the led suit and able to win: play the **lowest card that beats the current trick winner** (economical win).
  2. If unable to win the trick: play the **lowest-ranked card** in the led suit.
  3. If void in the led suit: slough the lowest-ranked card from a **Weak (`▼`)** suit where AI is unlikely to win future tricks.

### 4.2 Compute / Player Assistance Scenarios (10-Hint Coach)
- **Legal-Play Dimming**: Visually dims off-suit cards when the player holds the led suit, preventing accidental revokes (optional "Strict Coach" toggle).
- **Hukm Crown Badge**: Highlights any card in the player's hand that is currently the undisputed *Hukm* (highest remaining card of its suit).
- **Polarity Signifier (`▲` / `▼`)**: Displays ascending/descending rank direction on the active trick banner so players immediately see whether `10` beats `1` or `1` beats `10`.
- **10-Hint Coach**: Computes and highlights the highest-EV play (e.g., *"Lead Surkh Mir (Hukm) to secure trick"* or *"Play Matsya 1 — Ekka polarity beats 10"*).

---

## 5. Strict Comfy Cloud Asset Prompt Specification

All assets MUST be generated via Comfy Cloud (`02_flux_scene_keyframe.json`, `flux1-dev.safetensors`) using locked prompt grammar so every card, suit emblem, and thumbnail shares one cohesive studio aesthetic:

### 5.1 Locked Environment & Material Constants
- **`CARD_THUMB_ENV`** (for `Game_<id>`, `512×512` RGB normalized to `#0B0E14` obsidian vignette):
  > `"overhead flat-lay luxury Indian circular Ganjifa lacquer card composition over deep obsidian #0B0E14 studio background, brushed solar gold concentric rim, royal sapphire and vermilion mineral-pigment highlights, dramatic studio rim lighting, clean minimalist Apple Design Award aesthetic, centered, no text, no letters, no numbers, no watermark"`
- **`SUIT_EMBLEM_ENV`** (for `InGame_Suit_<name>`, `512×512` transparent `RGBA` PNG via `#FFFFFF` edge flood-fill + circular crop):
  > `"single isolated 3D sculpted Indian heritage medallion emblem ONLY, centered inside circular frame, brushed solar gold and royal sapphire mineral enamel finish, no pedestal, no floor, no cast shadow, pure flat solid #FFFFFF white studio background, sharp clean silhouette edges, uniform soft studio lighting, consistent Chakra Ganjifa deck aesthetic, no text, no letters, no numbers, no watermark"`
- **`CIRCULAR_CARD_FRAME_ENV`** (for `InGame_CardFrame_Gold` & `InGame_CardFrame_Sapphire`, `512×512` transparent `RGBA` PNG):
  > `"single isolated circular Indian Ganjifa playing card frame ONLY, flat front-on overhead orthographic view, concentric brushed solar gold double rim with subtle lotus filigree border around clean dark obsidian center, no pedestal, no floor, no cast shadow, pure flat solid #FFFFFF white studio background, sharp circular silhouette, no text, no letters, no numbers"`

### 5.2 Negative Prompt (Mandatory on All Jobs)
> `"text, letters, numbers, typography, watermark, signature, rectangular card, playing card corners, pedestal, table, floor, cast shadow, blurry, noisy, low quality, cropped edge"`

### 5.3 Mandatory Post-Processing Pipeline
1. **`Game_<id>` Thumbnails**: Autocontrast (`cutoff=1`) + smoothstep radial vignette fading outer `68%–96%` radius to `#0B0E14`.
2. **`InGame_Suit_*` & `InGame_CardFrame_*` Assets**: Edge flood-fill removal of `#FFFFFF` studio background (`dist <= 26` or `sat < 18 & lum > 165`), enclosed white-hole removal, tight bounding crop + `12%` transparent padding, resized to `512×512` `RGBA` PNG.


---

## 6. In-App Documentation Specification (Aligned with Varga, Knotas & Dokus)

Every game in **Chakra** implements the standardized **Rules, History & Strategy** 4-card UI (`ChakraRulesHistoryView`) with zero `"Deduced"` wording, followed by liability-hardened **Privacy Policy** & **Disclaimers** and the plain `NeutronBinaryLogoHorizontal` brand footer:
1. **How to Play (Step-by-Step)**: 4 numbered circular badges (`1. Deal & Setup`, `2. Opening Lead`, `3. Trick Play & Polarity`, `4. Scoring & Victory`).
2. **Historical Evidence & Origin**: Era, royal court / craft lineage, and primary literary citations.
3. **Playable Rules & Conventions**: Deck size, follow-suit mandate, *Hukm* & 5-Mistake guard rules.
4. **Winning Strategies**: 3 lightbulb-badged tactical principles per game.

### 6.1 Per-Game Step-by-Step, History & Strategy Ledger (All 16 Games)

1. **`mughal_ganjifa_day_night` (Mughal Ganjifa — Day & Night)**
   - *History*: Brought to India in the 16th century under Babur and Akbar (*Ain-i-Akbari*, *Humayun-nama*), using 96 circular cards in 8 Persian court suits (*Taj, Safed, Shamsher, Ghulam* Strong; *Surkh, Chang, Barat, Qomash* Weak).
   - *Steps*: (1) Deal 96 cards evenly across 3–4 seats. (2) Daytime opens with **Surkh Mir** + low card; Nighttime opens with **Safed Mir** + low card. (3) Follow led suit counter-clockwise (`▲` Strong vs `▼` Weak pips). (4) Highest card in led suit takes the trick; majority tricks wins.
   - *Strategies*: (a) Track played *Mirs* and *Wazirs* to identify surviving *Hukms*. (b) Slough Weak-suit low pips when void. (c) Save your *Wazir* to trap an opponent's unguarded *10* or *1*.

2. **`chaukas_ganjifa` (Chaukas 4-Player Partnership)**
   - *History*: Classical 4-seat court partnership variant played across Deccan and North Indian royal assemblies on floor *chandni* cloths.
   - *Steps*: (1) Deal 24 cards each to 4 seats (opposite seats partner). (2) Opening *Mir* leads 2 cards. (3) Follow suit counter-clockwise; partner's winning trick counts toward shared total. (4) First partnership to 25+ tricks wins.
   - *Strategies*: (a) Signal strength in a Strong suit by leading its *Pradhan*. (b) Slough your void Weak suit to feed your partner's *Hukm*. (c) Never overtake your partner's already-winning *Hukm*.

3. **`teen_pani_ganjifa` (Teen Pani 3-Player Ganjifa)**
   - *History*: Popular 3-player 96-card court variant (*Teen Pani*) allowing clean 32-card hands and rapid *Hukm* counting.
   - *Steps*: (1) Deal 32 cards to each of 3 seats. (2) Day/Night *Mir* + companion card opens. (3) Follow led suit counter-clockwise. (4) Highest trick total after 32 tricks wins.
   - *Strategies*: (a) Count the 12 cards per suit—with 32 cards each, voids appear by trick 10. (b) Lead short suits early to create sloughing opportunities. (c) Hold *Hukms* for late-round sweeps.

4. **`sawantwadi_ganjifa` (Sawantwadi Ganjifa)**
   - *History*: Crafted for centuries by Chitari artisans in Sawantwadi (Konkan, Maharashtra) under royal Bhonsle patronage in glossy lacquered cloth.
   - *Steps*: (1) Deal 96 cards across 3–4 seats. (2) Open with the designated court *Raja*. (3) Follow led suit (`▲` Strong vs `▼` Weak). (4) Highest trick count wins.
   - *Strategies*: (a) Guard mid-ranks (`5–7`) in Strong suits until *Mirs* clear. (b) Drain rival *Wazirs* before cashing pip *Hukms*. (c) Use Weak-suit *1*s as safe exit cards.

5. **`dashabatar_avatar_tas` (Dashabatar Avatar Tas — 5P)**
   - *History*: Created at the Malla court of Bishnupur (West Bengal, late 16th–17th century) and painted by the Fouzdar family; 120 cards across the 10 avatars of Vishnu.
   - *Steps*: (1) Deal 24 cards each to 5 seats. (2) Lead suit follows time/condition (*Rama* noon, *Narasimha* dusk, *Matsya* night, *Kurma* rain). (3) Follow led suit counter-clockwise respecting *Ekka* (`▼`) vs *Daheli* (`▲`) polarity. (4) Highest trick total wins.
   - *Strategies*: (a) Memorize the 5 *Ekka* suits (*Matsya–Vamana*, `1` beats `10`) vs 5 *Daheli* suits (*Parashurama–Kalki*, `10` beats `1`). (b) Cash *Raja* leads early before 5-player voids develop. (c) Slough losing *Daheli* `1`s and *Ekka* `10`s when void.

6. **`dashabatar_duel_1v1` (Dashabatar 1v1 Duel)**
   - *History*: Condensed 2-player head-to-head Bishnupur variant designed for focused *Hukm* deduction and zero-luck endgame counting.
   - *Steps*: (1) Deal 18 cards each from a 36-card 3-suit or 6-suit subset. (2) Designated *Raja* opens. (3) Follow suit strictly; off-suit sloughs forfeit the trick. (4) Reach 10+ tricks (or *Hukm* Sweep) to win.
   - *Strategies*: (a) Count exact remaining cards per suit—1v1 gives perfect information on opponent holdings. (b) Force the opponent to lead into your *Raja-Pradhan* tenace. (c) Trigger *Hukm* Sweep as soon as your remaining cards are all top-ranked.

7. **`dashabatar_time_lead` (Dashabatar Time & Weather Lead)**
   - *History*: Honors traditional Bengali almanac etiquette where opening leads shift dynamically with solar hour and monsoon weather.
   - *Steps*: (1) App selects the active time/weather suit (*Rama, Narasimha, Matsya, Kurma*). (2) Holder of that suit's *Raja* leads. (3) Follow suit counter-clockwise with *Ekka/Daheli* polarity. (4) Most tricks wins.
   - *Strategies*: (a) Adapt your opening defense to the active time-lead suit's polarity. (b) Protect your *Pradhan* in the time-lead suit until the *Raja* falls. (c) Lead long *Ekka* suits after establishing void control.

8. **`navaratna_9_suit` (Navaratna 9-Suit Bengal)**
   - *History*: 108-card Bengal variant honoring the nine court gems (*Navaratna*), dealt cleanly to 3 players (36 cards each).
   - *Steps*: (1) Deal 36 cards each to 3 players. (2) *Raja* of the lead suit opens. (3) Follow led suit counter-clockwise. (4) Highest trick count wins.
   - *Strategies*: (a) Track which of the 9 suits are short in your hand to plan early sloughs. (b) Pair *Raja* leads with low-pip companion exits. (c) Keep one high card in each long suit to regain the lead late.

9. **`atharangi_ganjapa` (Atharangi 8-Suit Odishan Ganjapa)**
   - *History*: Painted by Raghurajpur *chitrakaras* (Odisha) in traditional *Pattachitra* mineral pigments on stiffened cloth discs (96 cards, 8 suits).
   - *Steps*: (1) Deal 96 cards across 3–4 players. (2) Opening *Raja* leads. (3) Follow led suit counter-clockwise (`▲`/`▼`). (4) Majority tricks wins.
   - *Strategies*: (a) Read the card's `▲`/`▼` badge before committing mid-value pips. (b) Establish a 4+ card suit by leading from the top down. (c) Avoid breaking guarded *Pradhan* holdings prematurely.

10. **`dasarangi_ganjapa` (Dasarangi 10-Suit Ganjapa)**
    - *History*: Odishan 120-card Dashavatara *Pattachitra* deck distinguished by stylized wide-eyed deities and crimson-ochre borders.
    - *Steps*: (1) Deal 120 cards across 4–5 players. (2) Designated *Raja* opens. (3) Follow led suit counter-clockwise. (4) Most tricks wins.
    - *Strategies*: (a) In 5P deals, singletons and doubletons become void quickly—slough losers early. (b) Use *Raja* leads to strip opponent *Pradhans*. (c) Reserve one *Hukm* to control the final 3 tricks.

11. **`bararangi_ganjapa` (Bararangi 12-Suit Ganjapa)**
    - *History*: Expanded 144-card Odishan deck adding *Ganesha* and *Kartikeya* suits alongside the 10 avatars, documented in IGNCA craft surveys.
    - *Steps*: (1) Deal 144 cards across 4 players (36 cards each). (2) *Ganesha Raja* opens the round. (3) Follow suit counter-clockwise. (4) Highest trick total wins.
    - *Strategies*: (a) With 12 suits, long 5-card suits are rare and powerful—protect them. (b) Lead *Ganesha* early while opponents still hold cards. (c) Slough from 2-card Weak suits to create fast voids.

12. **`solahrangi_navagraha` (Solahrangi 16-Suit / Navagraha Ganjapa)**
    - *History*: Grand 192-card Odishan ceremonial deck incorporating the *Navagraha* (nine planetary deities) alongside Dashavatara suits.
    - *Steps*: (1) Deal 192 cards across 4 players (48 cards each). (2) *Surya Raja* opens. (3) Follow suit counter-clockwise. (4) Highest trick total wins.
    - *Strategies*: (a) Focus on the 4 longest suits in your 48-card hand. (b) Use planetary *Hukms* to regain the lead after clearing voids. (c) Track *Raja* and *Pradhan* appearances in the trick log.

13. **`mysore_chad_ganjifa` (Mysore Chad Ganjifa)**
    - *History*: Patronized by Krishnaraja Wodeyar III of Mysore (19th century), famed for intricate *Chad* cosmological iconographies.
    - *Steps*: (1) Deal 12-suit condensed Mysore deck across 3–4 seats. (2) Royal *Raja* opens. (3) Follow led suit counter-clockwise. (4) Majority tricks wins.
    - *Strategies*: (a) Prioritize cashing *Raja* and *Pradhan* pairs before suit voids multiply. (b) Slough unguarded low pips from Weak suits. (c) Hold at least one stop card in your longest suit.

14. **`ramayana_ganjapa` (Ramayana Narrative Ganjapa)**
    - *History*: Odishan *Ramayana* Ganjapa pairs epic characters (*Rama, Lakshmana, Hanuman, Ravana*) across 10 narrative suits.
    - *Steps*: (1) Deal 120 cards across 4–5 seats. (2) *Rama Raja* leads first. (3) Follow led suit counter-clockwise. (4) Most tricks wins.
    - *Strategies*: (a) Lead *Rama* early to force out rival *Pradhans*. (b) Track *Ekka* vs *Daheli* polarity on each narrative suit. (c) Preserve *Hanuman* and *Lakshmana* top cards for midgame control.

15. **`krishnalila_ganjapa` (Krishnalila 12-Suit Ganjapa)**
    - *History*: Celebrates Vrindavan and *Bhagavata Purana* motifs in 144 hand-painted circular *Pattachitra* cards.
    - *Steps*: (1) Deal 144 cards across 4 seats (36 each). (2) *Krishna Raja* opens. (3) Follow suit counter-clockwise. (4) Highest trick count wins.
    - *Strategies*: (a) Clear short Weak suits on early off-suit sloughs. (b) Lead *Krishna* *Hukms* consecutively to lock down tricks. (c) Save mid-rank Strong cards for late-round cleanups.

16. **`naksha_ganjifa` (Naksha Quick-Play 4-Suit)**
    - *History*: Streamlined 48-card 4-suit Ganjifa (*Taj, Surkh, Shamsher, Chang*) designed for brisk 10-minute tabletop and mobile sessions.
    - *Steps*: (1) Deal 48 cards across 3–4 seats (12–16 cards each). (2) *Taj Mir* opens. (3) Follow led suit counter-clockwise (`Taj/Shamsher` `▲`, `Surkh/Chang` `▼`). (4) Most tricks wins.
    - *Strategies*: (a) With only 4 suits, every card is easy to count—track all 4 *Mirs* and *Wazirs*. (b) Force out opponents' *Taj* cards before running *Shamsher*. (c) Use *Surkh* `1` and *Chang* `1` as surprise *Ekka* trick winners!

## 7. Accessibility, Responsive Layout & Appearance Gate
- Keep controls at least `44pt` on iOS and `48dp` on Android; preserve a usable card selection target in compact hand layouts.
- Give cards, turns, seats, and actions meaningful VoiceOver/TalkBack names and values, including suit, rank, polarity, legality, and selected state; do not rely on suit color alone.
- Support larger text, compact/regular devices, and high-contrast appearances; wrap or scroll seats and actions instead of shrinking labels or clipping controls.
- Fit circular table and hand layouts to available space without distorting card artwork; verify representative games in light, dark, and increased-contrast modes.
- Reuse existing card and board artwork when it remains legible; generate replacements only for a documented contrast or clarity deficiency.
