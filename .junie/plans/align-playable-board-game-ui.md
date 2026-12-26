---
sessionId: session-261226-001522-ngml
---

# Requirements

### Overview & Goals
Unify the visual presentation of Varga’s playable board games so players see consistent game headers, score/status panels, action controls, spacing, and board framing across all catalog entries.

### Scope
- **In scope:** The five game families routed by `VargaGameHostView`: `GraphWarBoardView`, `ChaturangaBoardView`, `CowrieRaceBoardView`, `MancalaCarromBoardView`, and `AshtapadaSpiralBoardView`; standardize their surrounding gameplay chrome using the established Varga look.
- **Preserve:** Game-specific board geometry, pieces, move affordances, theme selection (`Marble`, `Sandalwood`, `Jade`), rules, and state transitions.
- **Out of scope:** Changes to other app packages, game mechanics, catalog, persistence, or networking.

### Acceptance Criteria
- Every playable board game uses a consistent hierarchy for title/timer, score or turn context, board surface, actions, and status/outcome feedback.
- Shared controls and panels reuse Varga’s existing visual language, including `VargaPrimaryButtonStyle`, `VargaSecondaryButtonStyle`, and themed board treatment.
- Existing per-game actions, enabled/disabled states, dynamic stats, accessibility labels, and light/dark theme behavior remain intact.

# Technical Design

### Current Implementation
`VargaGameHostView` in `IndianGameViews.swift` dispatches catalog entries to five independent SwiftUI board views. These views already use `LiveSolveTimerCard`, but their surrounding layouts diverge: `GraphWarBoardView` presents plain-text counters, `ChaturangaBoardView` and `MancalaCarromBoardView` use `varga3DBoard()` panels, and `CowrieRaceBoardView` uses a material panel; reset and status controls also differ in placement. `DesignTokens.swift` already owns `VargaDesignTokens`, glass button styles, `Varga3DBoardModifier`, the board theme, and `LiveSolveTimerCard`. Neighboring puzzle gameplay provides a useful compact-control-bar precedent in `ios_puzzle_platform/Sources/PuzzlePlatformUI/PlayableGameViews.swift`.

### Proposed Changes
Add focused reusable gameplay-chrome components in `IndianGamesUI/VargaGameChrome.swift`, styled exclusively through the existing Varga tokens and modifiers. Update `VargaGameHostView` and the five board views in `IndianGameViews.swift` to compose a common vertical hierarchy and consistent stat/action/status panels; retain each view’s domain-specific content and board drawing. The shared component should accept content (such as score, turn, or roll details) rather than encode game rules.

```mermaid
graph TD
    Host[VargaGameHostView] --> Family[Five board view families]
    Family --> Chrome[VargaGameChrome]
    Chrome --> Tokens[VargaDesignTokens and existing styles]
    Family --> Board[Game-specific board rendering and controls]
```

### Risks
Avoid over-generalizing unlike game controls into one API; keep shared chrome presentation-only and let each board view determine its own legal actions and state.

# Testing

### Validation Approach
- Run `swift test --package-path workplace/modules/indian_games_platform` to ensure the UI target and existing game behavior still compile and pass.
- Build and visually inspect representative games from all five families in light and dark appearances and at compact and regular device sizes.
- Check that themed board surfaces, score/status legibility, control availability, and VoiceOver labels remain correct after the layout changes.

### Test Changes
Existing `IndianGamesTests` primarily cover kit behavior; add focused view/component coverage only where it can validate stable behavior without coupling tests to fragile layout implementation details.

# Delivery Steps

### * Step 1: Introduce shared Varga gameplay chrome
The Varga game host and reusable presentation components provide a consistent gameplay frame and styling baseline.

- Add `IndianGamesUI/VargaGameChrome.swift` with reusable title/timer, stat-panel, action-row, and status-panel presentation primitives.
- Use existing `VargaDesignTokens`, `LiveSolveTimerCard`, button styles, and themed-board modifiers rather than creating a parallel palette or style system.
- Update `VargaGameHostView` in `IndianGameViews.swift` to place the shared `New` action consistently without changing how it resets the selected game.

###   Step 2: Align graph and grid board families
Graph War, Chaturanga, and spiral-race games use the shared chrome while retaining their distinct boards and legal controls.

- Migrate `GraphWarBoardView`, `ChaturangaBoardView`, and `AshtapadaSpiralBoardView` in `IndianGameViews.swift` to the common timer, context/stat, action, and status hierarchy.
- Preserve board drawing, game-specific score and reserve details, hints, reset behavior, disabled states, and theme-sensitive rendering.
- Build the Indian games package and correct any compile or interaction regressions introduced by the shared composition.

###   Step 3: Align race and mancala board families
Cowrie race and Mancala/Carrom games match the same gameplay presentation and pass package-level validation.

- Migrate `CowrieRaceBoardView` and `MancalaCarromBoardView` in `IndianGameViews.swift` to the shared panel, action, and status treatments.
- Preserve roll/sowing/shooting controls, per-game statistics, asynchronous turn behavior, and win/loss feedback.
- Run `swift test --package-path workplace/modules/indian_games_platform` and visually check one representative game per family in light/dark mode and compact/regular layouts.