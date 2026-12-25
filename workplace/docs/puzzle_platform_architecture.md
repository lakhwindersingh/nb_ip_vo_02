# Logic Puzzle Deduction Platform — Architecture

## Quad-Space Layout

```mermaid
flowchart LR
  Config["workplace/config/\n(Schemas, Rules, Intents, Tokens)"] --> Core["workplace/modules/puzzle_platform/"]
  Core --> Validators["validators/\n(number_grids, visual_loops, sudoku_variants)"]
  Core --> AI["AI & Voice\n(tutorial_coach, voice_dialog, ocr_ingestion)"]
  Core --> Habits["Portals & Routines\n(portals, routine_tracker)"]
  Core --> Tests["workplace/tests/test_puzzle_platform.py"]
```

## Foundation Dependencies (Layer 0)
- `master_siri_ai_app_intents_foundation`: iOS `AppIntent` / `AppEntity`, Vision OCR, EventKit/Reminders, StoreKit 2.
- `master_android_assistant_app_actions_foundation`: Android `androidx.appfunctions`, ML Kit OCR v2, Room + SQLCipher, Play Billing v7.
- `master_cross_platform_voice_ui_design_system`: SwiftUI & Compose Material 3 tokens, `48pt/48dp` tap targets, WCAG AA/AAA modes.
