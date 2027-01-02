---
sessionId: session-261226-001522-ngml
---

# Requirements

### Overview & Goals
Unify the visual presentation of Varga’s playable board games so players see consistent game headers, score/status panels, action controls, spacing, and board framing across all catalog entries.

### Scope
- **In scope:** The five game families routed by `VargaGameHostView`: `GraphWarBoardView`, `ChaturangaBoardView`, `CowrieRaceBoardView`, `MancalaCarromBoardView`, and `AshtapadaSpiralBoardView`; standardize their surrounding gameplay chrome using the established Varga look.
- **Preserve:** Game-specific board geometry, piece identity and move affordances, theme selection (`Marble`, `Sandalwood`, `Jade`), rules, and state transitions; scale boards and grids to their available space without changing their logical layouts.
- **Out of scope:** Changes to game rules, catalogs, or networking. The user-requested extension also audits and improves the Progressive Maze, Tactile Puzzle, Indian Card Games, and Boardless Tabletop packages for accessible controls, device-adaptive presentation, consistent interaction availability, and light/dark board surfaces.
- **Additional scope:** A per-game, per-difficulty ten-stage Indian-games campaign and responsive sizing refinement, implemented without changing the historical board rules or coordinate systems.
- **Variant extension:** Add historically distinct, well-specified named Indian-game variants to PasaCowrie as separate catalog entries with independent rules and guides. Include a reusable four-arm 3-by-8 board layout meeting at a central ghar/charkoni for variants whose rules call for it; do not silently replace existing game rules or invent unspecified mechanics.
- **Spatial puzzle extension:** Implement the iOS deliverables from `.nb/plan/spatial_packing_and_dissection_puzzle_platform/detailed.md`, including the user-selected full five-master predecessor closure for App Intents, Android assistant actions, cross-platform voice UI, privacy/disclaimers, and visual design. Keep non-iOS spatial-app deliverables and physical fabrication out of scope; resolve contradictory or underspecified puzzle geometry before exposing it as playable content.

### Acceptance Criteria
- Every playable board game uses a consistent hierarchy for title/timer, score or turn context, board surface, actions, and status/outcome feedback.
- Shared controls and panels reuse Varga’s existing visual language, including `VargaPrimaryButtonStyle`, `VargaSecondaryButtonStyle`, and themed board treatment.
- Existing per-game actions, enabled/disabled states, dynamic stats, accessibility labels, and light/dark theme behavior remain intact.
- Refine board materials, textures, and piece colors using the visual language of `crossword_and_word_hunt_platform`, without sacrificing legibility in light/dark appearance or increased contrast settings.
- Keep interactive controls and board cells accessible with usable touch targets, clear VoiceOver descriptions, and layouts that adapt to compact and regular devices and larger text.
- Peg-like pieces are rendered from a consistent top-down perspective rather than angled 3D imagery.
- Boards and grids adapt their rendered dimensions to available compact and regular layouts while remaining legible and playable.
- The Indian games host supports a persistent ten-stage campaign per game and difficulty, advancing after wins and increasing challenge without changing each game's core rules.
- The four extended game packages preserve their distinct rules while addressing verified accessibility, responsiveness, interaction, and contrast gaps; artwork is regenerated only when existing assets cannot satisfy those needs.
- Chaturanga uses matched piece silhouettes for both sides, with color as the only player/opponent difference and legible light/dark appearance variants.
- Chaturanga's pieces use polished, top-down coin-style artwork generated with Comfy Cloud, with exactly matched forms across player colors and light/dark variants.
- Extend the polished coin-style artwork standard to other suitable PasaCowrie game pieces while preserving each game's distinct piece identity and non-piece artwork.
- Add named variants only when their board setup, turn sequence, capture, and victory rules are sufficiently specified; preserve existing entries and document variants as distinct rulesets.
- Provide the four-arm 3-by-8 ghar/charkoni board for applicable named variants, with responsive sizing and accessible interactive regions.
- Scale the named multiplayer variants' AI opponent strength using the selected difficulty and campaign stage; keep solo puzzles single-player and preserve each variant's legal rules.
- Give Charkoni-family pawns a coherent, theme-aware visual identity and decorate the cross board while retaining legible playable cells.
- Give every named PasaCowrie variant a distinct, correctly mapped catalog/list icon consistent with existing game artwork.

### LexiconForge Challenge-Parity Extension
- Bring all 30 LexiconForge games onto a shared stage challenge curve: difficulty increases monotonically within each game, and games at the same stage and selected difficulty fall within a calibrated, comparable challenge band.
- Preserve each game’s distinct rules, content, topic selection, deterministic generation, and accessibility; do not make challenge parity depend on player telemetry.

### Spatial Puzzles iOS Extension
- Deliver the iOS spatial-packing/dissection experience with validated puzzle geometry and legal moves, responsive/accessible gameplay, an appearance-aware shared visual system, and accurate privacy/disclaimer content.
- Complete all five transitive foundation plans before the target plan; do not infer non-iOS spatial-app or fabrication completion from prerequisite work.
- Do not claim a 29-pentacube 5×5×5 packing: 145 unit cubes cannot fit in 125 cells. Any revised frame must have exact volume and a solver-verified packing certificate before it is playable.

# Technical Design

### Current Implementation
`VargaGameHostView` in `IndianGameViews.swift` dispatches catalog entries to five independent SwiftUI board views. These views already use `LiveSolveTimerCard`, but their surrounding layouts diverge: `GraphWarBoardView` presents plain-text counters, `ChaturangaBoardView` and `MancalaCarromBoardView` use `varga3DBoard()` panels, and `CowrieRaceBoardView` uses a material panel; reset and status controls also differ in placement. `DesignTokens.swift` already owns `VargaDesignTokens`, glass button styles, `Varga3DBoardModifier`, the board theme, and `LiveSolveTimerCard`. Neighboring puzzle gameplay provides a useful compact-control-bar precedent in `ios_puzzle_platform/Sources/PuzzlePlatformUI/PlayableGameViews.swift`.

### Proposed Changes
Add focused reusable gameplay-chrome components in `IndianGamesUI/VargaGameChrome.swift`, styled exclusively through the existing Varga tokens and modifiers. Update `VargaGameHostView` and the five board views in `IndianGameViews.swift` to compose a common vertical hierarchy and consistent stat/action/status panels; retain each view’s domain-specific content and board drawing. Render peg-like pieces as flat top-down tokens and size board geometry from available container dimensions, preserving logical game coordinates and interactions. The shared component should accept content (such as score, turn, or roll details) rather than encode game rules.

```mermaid
graph TD
    Host[VargaGameHostView] --> Family[Five board view families]
    Family --> Chrome[VargaGameChrome]
    Chrome --> Tokens[VargaDesignTokens and existing styles]
    Family --> Board[Game-specific board rendering and controls]
```

### LexiconForge Stage-Challenge Design
`WordGameCatalog.swift` describes 30 games across four engine families. Puzzle creation is distributed across `CrosswordGridEngine.swift`, `CognitiveCrosswordEngine.swift`, `WordHuntEngine.swift`, and `FamilyWorkshopEngine.swift`, with stage/difficulty routed by `CrosswordViews.swift`, `CognitiveCrosswordViews.swift`, `WordHuntViews.swift`, and `FamilyWorkshopViews.swift`. Stage currently rotates templates/content in multiple games, while other games add targets or constraints; several Word Hunt makers (including `TargetWheelState`, `WordLadderState`, `AnagramTwistState`, and `EndLinkChainState`) do not accept difficulty. `LexiconTests.swift` checks selected invariants and seeded variety but does not check stage monotonicity or parity across the full catalog.

Use a shared, deterministic challenge profile per stage and selected difficulty, with a normalized feature signature and per-game adapters. Score observable challenge dimensions—reasoning/dependency depth, branching or search space, constraint/intersection density, memory or sequence load, and scaffolding (prefills/hints)—then let each engine translate its target band into mechanics-appropriate settings and report its realized signature. Preserve mechanics and content validity; do not force a common grid size or target count across unrelated games.

Add `Sources/LexiconKit/LexiconChallengeCalibration.swift` for the shared profile, feature vector, and calibration registry. Update the four engine-family implementations and their existing UI state factories so every game receives the same stage/difficulty contract; do not add a separate player-model or telemetry pipeline.

```mermaid
graph LR
    Stage[Stage and difficulty] --> Profile[Shared challenge band]
    Profile --> Adapters[Per-game calibration adapters]
    Adapters --> Engines[Four engine families]
    Engines --> Signature[Normalized feature signature]
    Signature --> Check[Band and monotonic checks]
    Check --> Puzzle[Playable game state]
```

### Risks
Avoid over-generalizing unlike game controls into one API; keep shared chrome presentation-only and let each board view determine its own legal actions and state. For LexiconForge, normalized complexity is an estimate rather than a guarantee of equal human effort; calibrate explicit feature weights and tolerance bands, validate solver/content constraints, and treat empirical player studies as a later product validation rather than silently collecting telemetry.

# Testing

### Validation Approach
- Run `swift test --package-path workplace/modules/indian_games_platform` to ensure the UI target and existing game behavior still compile and pass.
- Build and visually inspect representative games from all five families in light and dark appearances and at compact and regular device sizes.
- Check that themed board surfaces, score/status legibility, control availability, and VoiceOver labels remain correct after the layout changes.
- Check that top-down pieces remain distinguishable and board cells remain tappable at compact and regular widths.

### Test Changes
Existing `IndianGamesTests` primarily cover kit behavior; add focused view/component coverage only where it can validate stable behavior without coupling tests to fragile layout implementation details.

For LexiconForge, add table-driven `LexiconTests` that generate each of the 30 game states across the configured stage range, all three difficulty levels, and representative fixed seeds. Assert monotonic within-game challenge, same-stage/difficulty cross-game band tolerance, deterministic generation, and existing per-game legality/solvability invariants; run the package tests and a LexiconForge iOS Simulator build.

# Delivery Steps

### ✓ Step 1: Introduce shared Varga gameplay chrome
The Varga game host and reusable presentation components provide a consistent gameplay frame and styling baseline.

- Add `IndianGamesUI/VargaGameChrome.swift` with reusable title/timer, stat-panel, action-row, and status-panel presentation primitives.
- Use existing `VargaDesignTokens`, `LiveSolveTimerCard`, button styles, and themed-board modifiers rather than creating a parallel palette or style system.
- Update `VargaGameHostView` in `IndianGameViews.swift` to place the shared `New` action beside per-game actions at the lower-right edge of the board, without changing how it resets the selected game.

### ✓ Step 2: Align graph and grid board families
Graph War, Chaturanga, and spiral-race games use the shared chrome while retaining their distinct boards and legal controls.

- Migrate `GraphWarBoardView`, `ChaturangaBoardView`, and `AshtapadaSpiralBoardView` in `IndianGameViews.swift` to the common timer, context/stat, action, and status hierarchy.
- Preserve board drawing, game-specific score and reserve details, hints, reset behavior, disabled states, and theme-sensitive rendering.
- Build the Indian games package and correct any compile or interaction regressions introduced by the shared composition.

### ✓ Step 3: Align race and mancala board families
Cowrie race and Mancala/Carrom games match the same gameplay presentation and pass package-level validation.

- Migrate `CowrieRaceBoardView` and `MancalaCarromBoardView` in `IndianGameViews.swift` to the shared panel, action, and status treatments.
- Preserve roll/sowing/shooting controls, per-game statistics, asynchronous turn behavior, and win/loss feedback.
- Run `swift test --package-path workplace/modules/indian_games_platform` and visually check one representative game per family in light/dark mode and compact/regular layouts.

### ✓ Step 4: Render top-down pegs and adapt board dimensions
Varga peg-like pieces use a clear top-down appearance and each board/grid scales to its available playable area.

- Replace angled peg-like imagery with reusable top-down tokens while retaining theme colors and player distinction.
- Derive rendered cell, node, and piece sizes from available geometry for compact and regular layouts without changing game rules or logical coordinates.
- Build and test the Indian games package; inspect board layouts at compact and regular sizes in light and dark appearances.

### ✓ Step 5: Move New beside board actions
The `New` action appears at the lower-right of every Varga game’s board, on the same action row as `Hint` and `Reset` where those controls are available.

- Remove the host-level top placement and compose `New` with each game’s existing board actions without changing reset behavior.
- Keep action ordering, spacing, and enabled states consistent across all five game families.
- Build and test the Indian games package and verify all game families expose the relocated action.

### ✓ Step 6: Add persistent Indian game campaign stages
Each Indian game tracks its current stage independently for Beginner, Intermediate, and Expert; a win advances that track up to stage 10.

- Add a backwards-compatible persistence model for per-game/per-difficulty campaign stages.
- Route the active stage and match result through `PasaCowrieGameHostView`, preserving the chosen difficulty and existing callbacks.
- Add tests for stage advancement, independent tracks, stage cap, and legacy/default progress.

### ✓ Step 7: Scale game challenge across ten stages
The active stage progressively increases strategic challenge across all five Indian game families while preserving their established rules and logical board layouts.

- Extend game/spec APIs with a validated stage parameter and stage-aware opponent or challenge behavior.
- Keep stage 1 equivalent to the current baseline and cap difficulty safely at stage 10.
- Add deterministic tests that verify increasing challenge inputs and valid starting states for every catalog entry.

### ✓ Step 8: Refine device-adaptive board sizing
All Indian game boards fit compact and regular device containers without stretching assets or changing logical coordinates.

- Derive rendered board, cell, node, and piece dimensions from available geometry with sensible minimums and maximums.
- Preserve square/aspect-locked boards and asset `scaledToFit` behavior; keep interactive targets usable.
- Validate phone/tablet layout calculations and package compilation.

### ✓ Step 9: Validate campaign and responsive layouts
The ten-stage campaign and adaptive board sizing pass package-level regression checks.

- Run `swift test --package-path workplace/modules/indian_games_platform` and the PasaCowrie iOS Simulator build.
- Inspect representative games across all five families at compact and regular sizes; verify stage advancement and terminal cap behavior.

### ✓ Step 10: Audit crossword visual language and Indian-game accessibility
Identify the relevant reusable visual patterns and current accessibility/layout gaps before making presentation changes.

- Inspect the crossword and word-hunt gameplay surfaces, palettes, textures, controls, and accessibility behavior.
- Audit Indian-game board families, asset colors, hit targets, Dynamic Type behavior, and light/dark contrast.
- Record the small set of changes that can be shared without changing game rules, logical board geometry, or actions.

### ✓ Step 11: Improve Indian-game board surfaces and visual consistency
Apply the audited surface, texture, and color improvements across Varga boards while preserving their identities.

- Reuse existing assets and design tokens where appropriate; generate new artwork only if existing assets cannot meet the design need.
- Ensure board and piece colors remain distinguishable in light/dark appearance and do not depend on color alone to convey state.
- Preserve gameplay behavior, theme choices, board aspect ratios, and tappable regions.

### ✓ Step 12: Refine accessibility and device-adaptive presentation
Make the shared and game-specific chrome usable across supported device sizes and accessibility settings.

- Provide usable hit targets, meaningful accessibility labels/values, and resilient layouts for larger text and compact screens.
- Keep boards legible and proportionate on phone and tablet without stretching assets or changing logical coordinates.
- Run package tests and an iOS Simulator build; inspect representative games in light/dark and compact/regular configurations where tooling permits.

### ✓ Step 13: Audit related game plans and modules
The related game plans and four requested packages have a documented, evidence-based gap assessment before implementation.

- Inspect the canonical `.nb/plan` documents for Progressive Maze, Tactile Puzzle, Indian Card Games, and Boardless Tabletop; update applicable plan requirements and validation steps to reflect the requested checks.
- Audit controls, input hit areas, accessibility descriptions, Dynamic Type behavior, board sizing, appearance-aware surfaces, and existing asset suitability in each package.
- Record the verified baseline gaps: Maze arrow/cell labels, Tactile touch targets and puzzle-piece descriptions, Chakra button sizing/card semantics, and Boardless pit/cell semantics. Preserve game rules and avoid generating artwork when existing assets and code styling can meet the need.

### ✓ Step 14: Improve Progressive Maze and Tactile Puzzle presentation
Verified accessibility, input, and adaptive-layout gaps in these two packages are corrected without changing their game rules.

- Make affected board cells and game controls reachable with usable touch targets and meaningful accessibility information.
- Adapt board and grid dimensions to available compact/regular space without distorting assets or logical coordinates.
- Retain legible surface and piece contrast in light/dark and increased-contrast appearances.

### ✓ Step 15: Improve Indian Card Games and Boardless presentation
Verified accessibility, input, and adaptive-layout gaps in the card and tabletop packages are corrected without changing their game rules or networking contracts.

- Make affected controls and interactive card/tabletop elements reachable with usable touch targets and meaningful accessibility information.
- Adapt layouts to available compact/regular space and larger text; preserve card/board aspect ratios.
- Retain legible surface and piece contrast in light/dark and increased-contrast appearances.

### ✓ Step 16: Validate cross-package enhancements and asset needs
All four requested packages pass proportionate package and app-target validation, and artwork needs are explicitly resolved.

- Run package tests and applicable iOS Simulator builds for the four packages; resolve regressions caused by the changes.
- Verify responsive/accessibility decisions using available static checks and simulator inspection where tooling permits.
- Regenerate only necessary artwork; if Comfy Cloud is unavailable, reuse or adjust existing assets and report the limitation rather than claiming generation.

### ✓ Step 17: Refresh Chaturanga appearance-aware piece assets
The Chaturanga board uses a consistent six-piece visual set with matched player/opponent forms and readable light/dark appearance variants.

- Replace the inconsistent Gold/Sapphire illustrations already used by the board with six coherent piece silhouettes and two colorways whose shapes match exactly.
- Provide high-contrast color treatments for light and dark appearances and integrate the assets into the interactive Chaturanga board without changing rules or touch behavior.
- Run Indian-games tests and rebuild the iOS Simulator app; validate asset catalog metadata and diff cleanliness.

### ✓ Step 18: Regenerate Chaturanga coin-style assets with Comfy Cloud
Chaturanga uses polished, top-down coin-style piece artwork generated with Comfy Cloud, with identical piece forms across player colors and readable light/dark variants.

- Generate six distinct piece motifs as high-resolution coin-style artwork with transparent backgrounds, preserving a consistent top-down perspective.
- Derive Gold/Sapphire and light/dark variants from each generated master so the player/opponent silhouettes remain exactly matched.
- Keep existing asset names and game behavior; validate image/asset metadata, package tests, simulator build, and diff cleanliness.

### ✓ Step 19: Extend coin-style artwork across remaining PasaCowrie pieces
Suitable non-Chaturanga game pieces follow the polished coin-art standard without erasing game-specific identity or converting functional board objects into tokens.

- Audit in-game piece usage and existing art; retain coin-style pieces that already satisfy the standard and identify only verified gaps.
- Preserve animal identity, player color distinctions, light/dark legibility, and game behavior; keep cowries, seeds, ladders, snakes, boards, and catalog art semantically intact.
- Reuse existing source artwork or generate only necessary pieces; require explicit authorization before any new paid Comfy Cloud jobs.
- Validate asset catalog appearance metadata, package tests, simulator build, and diff cleanliness.

### ✓ Step 20: Add named variants and a four-arm race board
PasaCowrie includes distinct playable Chaupar Team, Siru Kattam, and Panch Kone Solitaire entries; Pachisi and the existing simplified Chaupar show a responsive four-arm 3-by-8 board meeting at a central ghar/charkoni without changing their current rules.

- Add separate catalog IDs, rules, guides, and regression coverage for the user-selected variants; retain the existing entries and their state transitions.
- Render the 3-by-8 arms, central Charkoni, track cells, and pawn positions for Pachisi and existing Chaupar; use the same board geometry for Chaupar Team.
- Validate Panch Kone’s selected starting configuration by solver-backed tests; do not claim unsupported historical certainty for reconstructed rules.
- Reuse vector geometry and existing piece art; do not submit paid Comfy Cloud jobs unless existing materials cannot satisfy a demonstrated need.
- Run Indian-games tests and an iOS Simulator build; validate catalog uniqueness, rule coverage, and diff cleanliness.

### ✓ Step 21: Make named-variant AI difficulty-aware
Siru Kattam and Chaupar Team use the selected difficulty and campaign stage to provide progressively stronger, legal AI turns; multiplayer games retain their existing seat assignments and solo games remain solo.

- Pass the active difficulty and campaign stage from `PasaCowrieGameHostView` into the named variant views.
- Improve the Siru Kattam and Chaupar Team decision policies with bounded, rule-valid strategic selection; do not alter turn order, placement, movement, capture, or victory rules.
- Add deterministic tests for legal replies and tier-specific tactical choices; run Indian-games tests and rebuild the PasaCowrie simulator app.

### ✓ Step 22: Unify Charkoni pawn artwork and board theming
Charkoni-family games use a coordinated, seat-distinct pawn set and an ornamented, adaptive board that remains readable and playable across themes and appearances.

- Replace borrowed pawn imagery on Pachisi, Chaupar, and Chaupar Team with a consistent four-seat token family; preserve piece identity, accessible names, and contrast.
- Decorate the four-arm 3-by-8 board and central ghar using the existing board themes, without obscuring cells, marks, or tap targets.
- Use Comfy Cloud for the requested pawn artwork; validate asset metadata, Indian-games tests, simulator build, and diff cleanliness.

### ✓ Step 23: Add catalog icons for named PasaCowrie variants
Chaupar Team, Siru Kattam, and Panch Kone Solitaire display distinct matching icons in the game list.

- Generate three list icons consistent with existing PasaCowrie catalog artwork and each variant’s board/pieces.
- Add the icons to the app asset catalog and map each game entry to its matching image without changing game behavior.
- Validate asset metadata and catalog references, run Indian-games tests, and build the PasaCowrie Simulator app.

### ✓ Step 24: Reproduce and fix tap and touch failures in every game app
All game apps respond to real taps, verified by automated simulator interaction rather than inspection alone.

- Drive each app with real touch events on the iOS Simulator and record controls that do not respond.
- Fix root causes in shared chrome and game views without changing game rules.
- Re-run the same interaction checks to confirm the fixes.

### ✓ Step 25: Balance widget sizing and distribution
Gameplay screens in every game app distribute header, status, board, and actions proportionately on iPhone and iPad.

- Capture screenshots, correct oversized, stretched, or cramped widgets, and re-capture.

### ✓ Step 26: Unify app artwork with Comfy Cloud
App artwork follows one coherent look and feel, generated with Comfy Cloud where existing assets are inconsistent.

- Inventory all app assets, identify inconsistent families, and confirm generation scope before paid jobs.
- Generate, integrate, and validate assets with provenance, then build all apps.

### ✓ Step 27: Relocate RoomBoard board-size controls
RoomBoard players adjust board size from the game-specific Rules & Coach “Board Appearance” section instead of the active Play controls, with theme and size arranged in two columns for all catalog games.

- Remove the percentage-size picker from the Play control grid while preserving the current zoom state and pinch-to-zoom interaction.
- Add accessible theme and percentage-size controls side by side in Rules & Coach; retain the existing board-specific scaling behavior for all games.
- Run the Boardless package tests, build RoomBoard for iOS Simulator, and check the diff for formatting errors.

### ✓ Step 28: Normalize PasaCowrie piece sizing
PasaCowrie games use consistent, visually balanced piece sizes where board geometry permits, with intentionally smaller pieces only when required to preserve playable board layout.

- Audit in-game piece rendering in Siru Kattam, Kaooa, and comparable graph, grid, race, and Charkoni board families to identify inconsistent size constants or scaling formulas.
- Apply shared size guidance or board-relative sizing without changing piece identity, board coordinates, legal interactions, or accessibility targets.
- Run Indian-games package tests, build PasaCowrie for iOS Simulator, and review the diff for accidental gameplay or asset changes.

### ✓ Step 29: Define shared LexiconForge challenge profiles and scoring
A deterministic stage/difficulty profile and normalized cognitive-feature signature provide a common, testable target band without imposing shared game mechanics.

- Add `LexiconChallengeCalibration.swift` in `Sources/LexiconKit` with a stage/difficulty target profile covering each catalog entry’s configured stage range (currently defaulting to 10), normalized dimensions for reasoning/dependency depth, branching/search, constraint density, memory/sequence load, and scaffolding, plus a bounded per-game calibration registry.
- Define safe score/range and tolerance behavior for stages and difficulties; preserve deterministic seed handling and avoid runtime player telemetry.
- Add focused tests for profile ordering, normalization, clamping, and deterministic signatures.

### ✓ Step 30: Calibrate crossword and advanced crossword generators
All 15 crossword-style grid games—including the five cognitive variants—use stage-aware settings that target the shared band while preserving their puzzle rules.

- Adapt `CrosswordGridEngine.swift` and `CognitiveCrosswordEngine.swift` to consume the shared profile and expose realized feature signatures.
- Tune grid dimensions, crossing density, clue ambiguity, prefilled cells, dependency depth, rebus/meta/bridge/link constraints through game-specific adapters rather than common numeric knobs.
- Route stage and difficulty consistently through `CrosswordViews.swift` and `CognitiveCrosswordViews.swift`; add seeded generator, monotonicity, and puzzle-validity regressions.

### ✓ Step 31: Calibrate Word Hunt and Family Workshop games; verify catalog parity
Every LexiconForge catalog entry has a stage-responsive generator and passes the cross-game challenge-band checks.

- Adapt `WordHuntEngine.swift` and `FamilyWorkshopEngine.swift` so all 10 Word Hunt and all five Family Workshop games consume stage/difficulty profiles, including makers that currently ignore difficulty.
- Update `WordHuntViews.swift` and `FamilyWorkshopViews.swift` to route selected stage, difficulty, topic, and deterministic seed through the adjusted maker contracts without changing gameplay actions.
- Expand `LexiconTests.swift` into a table-driven audit of all 30 games across stages and difficulty levels; check same-stage band tolerance, rising within-game challenge, deterministic output, and solvability/legal content.
- Run `swift test --package-path workplace/modules/crossword_and_word_hunt_platform` and build LexiconForge for iOS Simulator; preserve existing interaction/accessibility behavior.

### ✓ Step 32: Resolve spatial plan scope, dependencies, and mathematical invariants
Establish the user-approved full prerequisite closure and an evidence-backed puzzle catalog boundary before adding gameplay.

- Extract the strict target checklist and the five predecessor checklists; resolve the implementation order. The target module does not yet exist; comparable legal/accessibility patterns exist in Udokus, and the repository has no Android Gradle module.
- Confirm the 29 pentacubes total 145 cells, so the 5×5×5 frame is impossible. A published 3×7×7 arrangement requires two additional monominoes; treat any 29-only 145-cell frame as unconfirmed until the exact geometry and a solver certificate are available.
- Record the user's iOS target scope and explicit full predecessor closure; keep physical fabrication and non-iOS target-app features outside the spatial app, and gate all puzzle content on exact geometry and validation.

### ✓ Step 33: Implement Siri and App Intents foundation predecessor
The unfinished iOS Siri foundation plan is implemented and tested before the spatial-puzzle target.

- Complete the `master_siri_ai_app_intents_foundation` checklist, extending existing `SiriFoundationKit` components without breaking their current consumers.
- Implement only supported, privacy-governed platform APIs; no unsupported access to personal Messages, Mail, calendar, camera, or model services.
- Add unit tests for App Intents/entity routing, idempotency, privacy redaction, cancellation, permissions, and any supported persistence or entitlement contract.

### ✓ Step 34: Implement Android assistant foundation predecessor
The unfinished Android app-actions foundation is implemented and tested before the spatial-puzzle target.

- Complete the `master_android_assistant_app_actions_foundation` checklist, creating a maintainable Android/Compose module and validated Gradle configuration where the environment supports it.
- Implement documented App Actions/Functions, share/OCR, local persistence, and billing adapters only when dependencies and platform contracts are verifiable; do not fabricate account-side credentials or claim untested integrations.
- Add available unit/UI tests and document any environment-blocked platform checks with concrete evidence.

### ✓ Step 35: Implement cross-platform voice UI foundation predecessor
The shared voice-first design foundation is implemented and tested before the spatial-puzzle target.

- Complete the `master_cross_platform_voice_ui_design_system` checklist and provide synchronized semantic tokens and reusable adaptive/accessibility components for supported SwiftUI and Compose clients.
- Verify light/dark/high-contrast semantics, contrast targets, Dynamic Type/layout behavior, touch targets, and voice feedback choreography on platforms available in the workspace.
- Keep platform-specific code and token generation deterministic; clearly mark any unsupported CarPlay/Android Auto or screenshot-parity deliverables.

### ✓ Step 36: Implement privacy, compliance, and disclaimer foundation predecessor
The unfinished digital-compliance master is implemented with capability-accurate notices and privacy-by-default requirements.

- Complete `master_digital_compliance_privacy_disclaimers_standard`; reconcile platform-specific disclosures with actual app storage, analytics, permissions, purchases, and user-shared content.
- Remove unsupported certification, legal-compliance, uniqueness, telemetry, and privacy guarantees; preserve accessibility information without claiming formal conformance.
- Add cross-app copy tests and update any required canonical contract/checklist artifacts before proceeding.

### ✓ Step 37: Implement shared visual design foundation predecessor
The unfinished app look-and-feel master is implemented with reusable, accessible visual tokens and documented asset standards.

- Complete `master_neutron_binary_look_and_feel_standard`; define semantic surfaces, color contrast, typography, spacing, touch targets, theme behavior, and asset provenance.
- Integrate reusable SwiftUI/Compose tokens/components where supported and document verified platform limitations.
- Validate light/dark, increased contrast, Dynamic Type, and compact/regular behavior without generating artwork unless a demonstrated gap requires it.

### ✓ Step 38: Implement validated spatial puzzle models and solver foundations
The iOS kit represents only mathematically valid piece sets, orientations, boards, and placements, with deterministic solver-backed validation.

- Add the spatial-puzzle Swift package and model discrete 2D/3D pieces, board masks, legal orientations, placements, and exact volume/area invariants.
- Implement bounded, cancellation-aware exact-cover/search validation and tests for known fixtures, invalid geometry, and deterministic solution/hint behavior.
- Keep continuous dissections, fabrication exporters, web/CLI, Android, and external AI integrations out of the iOS implementation unless their interfaces can be honestly supported.

### ✓ Step 39: Add responsive, accessible iOS gameplay and campaign
The iOS app presents playable, validated spatial puzzles with touch and non-drag alternatives across supported device sizes.

- Add the curated playable catalog and progressive campaign only for configurations with validated starts and solvability evidence.
- Provide select/move/rotate/flip/undo/hint controls, coordinate-based alternatives to dragging, VoiceOver values, usable hit areas, reduced-motion behavior, and orientation-safe board sizing.
- Reuse established app-level materials, themes, controls, list/detail patterns, and dynamic-type behavior; create new assets only for demonstrated gaps.

### ✓ Step 40: Integrate privacy, disclaimers, visual assets, and app configuration
The spatial app’s legal copy and branding accurately describe its actual offline and data behavior.

- Follow the canonical privacy/disclaimer plan and existing game-app legal notice patterns; document only verified storage, analytics, network, purchase, and AI behavior.
- Add appearance-aware Privacy & Disclaimers and Rules/Coach information, app metadata/configuration, and any required asset provenance; do not claim generation that did not occur.
- Keep the chosen iOS product identity/configuration consistent with repository conventions and preserve secrets and unrelated app data.

### ✓ Step 41: Validate spatial gameplay, app builds, and plan completion
The implemented iOS scope passes solver/gameplay tests, package and simulator builds, and project integrity checks.

- Test exact-cover correctness, malformed-state safety, move/undo, hints, progression, persistence, accessibility-facing state, and catalog integrity.
- Run package tests and an iOS Simulator build; inspect representative compact/regular and light/dark screens when tooling permits.
- Update the target checklist with evidence, run strict completion for only the deliverables actually in scope, and report any canonical-plan requirements blocked by unresolved math or platform scope.

### ✓ Step 42: Align Spatial Form look and feel with LexiconForge
Spatial Form uses LexiconForge's restrained editorial card surfaces, flat controls, and responsive gameplay hierarchy while retaining spatial puzzle identity and accessibility.

- Correct the spatial canonical plan so it specifies LexiconForge-style surfaces and controls rather than Dokus striped-card chrome and extruded glass buttons.
- Align Spatial Form’s semantic surfaces, sapphire/gold accents, and status-text colors to LexiconForge; preserve Spatial Form’s category artwork, Marble/Sandalwood/Jade board choices, piece palette, rules, and 48-point controls.
- Verify compact/regular layouts, Light/Dark and increased-contrast modes, package tests, and the Spatial Form iOS Simulator build; leave solver and gameplay rules unchanged.

### ✓ Step 43: Refine Spatial Form typography and board scale
Spatial Form gameplay typography and board dimensions use a compact LexiconForge-like visual scale while preserving responsive geometry and accessible interaction.

- Use LexiconForge-aligned dynamic text styles for spatial gameplay titles and supporting status text without reducing readability at larger Dynamic Type sizes.
- Reduce oversized board and canvas caps on compact and regular devices; preserve square/aspect-locked boards and proportionate grids.
- Keep interactive board cells and controls usable, leave puzzle rules and solver behavior unchanged, and validate package tests plus a simulator build.

### ✓ Step 44: Further compact Spatial Form gameplay scale
Spatial Form’s boards, titles, and 3D previews fit a restrained gameplay hierarchy on compact and regular devices without cell-driven overflow.

- Bound packing boards by both available width and height, accounting for row/column counts instead of allowing cell minimums to expand tall boards.
- Reduce compact/regular board and 3D viewport caps and use LexiconForge-scale dynamic title typography across specialized puzzle screens.
- Preserve aspect ratios, existing move behavior, accessible hit targets, and larger Dynamic Type; run spatial package tests and a Simulator build.

### ✓ Step 45: Close Spatial Form gameplay accessibility and parity gaps
Spatial Form closes the gameplay, progression, adaptive-layout, and accessibility gaps found in the comparative UI/UX audit.

- Provide a reliable non-cell placement/navigation path for dense packing boards, visibly represent locked campaign stages, and offer a next-stage action after wins with progress isolated by difficulty.
- Use board-plus-controls layouts on regular-width MacMahon and dissection screens; compact the gameplay status hierarchy and add contextual rules help.
- Remove residual striped-card and raised-glass controls in favor of appearance-aware, flat LexiconForge-style surfaces while preserving board textures and usable hit areas.
- Expose dissection piece identity/coordinates and meaningful movement labels, clarify area units, allow descriptive text to wrap at larger Dynamic Type, and honor Reduce Motion.
- Add focused model/UI behavior tests; run spatial package tests and the iOS Simulator build and inspect compact/regular, appearance, and accessibility configurations where tooling permits.

### ✓ Step 46: Close audited UI/UX gaps across Ganjifa, LexiconForge, PasaCowrie, and Udokus
The concrete findings from the cross-app UI/UX review are resolved without changing game rules or weakening production entitlement checks.

- Remove QA entitlement overrides from Release UI and ensure debug tier simulation cannot override StoreKit entitlements in production.
- Give dense Udokus cells meaningful row/column/value semantics and provide an accessible non-cell selection path for number entry.
- Derive PasaCowrie catalog totals from the catalog; distinguish discovery from the complete searchable Play catalog and provide useful favorite/recent access in PasaCowrie and Ganjifa.
- Show StoreKit-localized product prices and billing terms with a separate purchase action for each available plan; preserve restore and fail-closed behavior.
- Improve compact action layout, large-text card captions, and PasaCowrie Charkoni board position summaries; run affected package tests and app builds.

### ✓ Step 47: Unify PasaCowrie gameplay status and campaign header
Every PasaCowrie game presents difficulty/stage, elapsed time and counters, game-specific stats, and current status together in one compact shared HUD.

- Move the host-owned difficulty and campaign-stage controls into the shared in-game HUD without changing campaign progression or game-reset behavior.
- Combine each game's timer/counters, game-specific stats, and live/win/loss message into one appearance-aware panel; keep legal actions in their existing action area.
- Preserve accessibility labels, dynamic stats, enabled/disabled actions, responsive compact/regular layouts, and existing rules; run Indian-games tests and an iOS Simulator build.

### ✓ Step 48: Compact PasaCowrie difficulty selection
PasaCowrie’s campaign selector matches Udokus’ compact menu treatment and the shared gameplay panel no longer repeats the navigation title.

- Present the selected difficulty in a capsule menu with a sliders icon, using PasaCowrie’s own appearance-aware design tokens.
- Keep difficulty, campaign stage, timer, and mistake count in a compact control row; preserve game-specific details, status, and accessibility information.
- Run Indian-games package tests and build PasaCowrie for iOS Simulator.

### ✓ Step 49: Expand Pachisi board within its surface
Pachisi’s Charkoni board uses more of its themed board surface without the redundant outer grid border.

- Remove the extra perimeter stroke from Pachisi’s playable grid and retain its cell markings, center ghar, and safe-square indicators.
- Expand the square board to the available themed surface with modest, consistent padding; preserve geometry, pieces, and interactions.
- Run Indian-games package tests and build PasaCowrie for iOS Simulator.

### ✓ Step 50: Make the PasaCowrie main list succinct
PasaCowrie’s main game list presents titles and supporting details compactly without awkward wrapping.

- Adjust the main-list row hierarchy, text limits, and available width so game names and concise supporting copy remain readable on iPhone and iPad.
- Preserve catalog artwork, navigation, accessibility labels, and Dynamic Type behavior.
- Run Indian-games package tests and build PasaCowrie for iOS Simulator.