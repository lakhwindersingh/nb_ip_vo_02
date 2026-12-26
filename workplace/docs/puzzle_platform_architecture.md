# Logic Puzzle Deduction Platform — Architecture

## Quad-Space Layout

```mermaid
flowchart LR
  Core["workplace/modules/ios_puzzle_platform/"] --> Kit["PuzzlePlatformKit"]
  Core --> UI["PuzzlePlatformUI"]
  Core --> Siri["SiriFoundationKit"]
  Kit --> Validators["NumberGridValidators\nVisualLoopValidators\nSudokuVariantValidators"]
  Kit --> AI["TutorialCoach\nVoiceDialogRouter\nOCRGridIngestion"]
  Kit --> Habits["PortalsAndRoutine"]
  Core --> Tests["ios_puzzle_platform/Tests/PuzzlePlatformTests"]
```

## Foundation Dependencies (Layer 0)
- `master_siri_ai_app_intents_foundation`: iOS `AppIntent` / `AppEntity`, Vision OCR, EventKit/Reminders, StoreKit 2.
- `master_android_assistant_app_actions_foundation`: Android `androidx.appfunctions`, ML Kit OCR v2, Room + SQLCipher, Play Billing v7.
- `master_cross_platform_voice_ui_design_system`: SwiftUI & Compose Material 3 tokens, `48pt/48dp` tap targets, WCAG AA/AAA modes.

## Platform targets
- The puzzle package currently requires iOS 18 / macOS 15; the other game packages target iOS 17 / macOS 14. This is an intentional package-level minimum until the puzzle APIs are back-deployed.
