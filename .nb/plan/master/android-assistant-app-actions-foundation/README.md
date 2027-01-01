# Android Assistant & Compose Shared Foundation (`master_android_assistant_app_actions_foundation`)

> **Layer**: `master` (Layer 0 Root)  
> **Contract**: [`.nb/context/contracts/android_assistant_kit_contract.yaml`](../../../.nb/context/contracts/android_assistant_kit_contract.yaml)  
> **iOS Counterpart**: [`master_siri_ai_app_intents_foundation`](../siri-ai-app-intents-foundation/README.md)

## Overview
AGP 9.4 built-in Kotlin 2.2.10 / Jetpack Compose Material 3 foundation with Android Shortcuts, AndroidX AppFunctions 1.0, user-shared on-device ML Kit OCR, Room + SQLCipher local storage, and a Google Play Billing 9 client boundary. It does not provide direct Messages/Mail, health/location, Google Tasks, Android Auto, remote-sync, or server purchase-verification integrations. AppFunctions require a supported Android 16+ device and authorized system caller; production billing requires a trusted verifier and configured Play Console products.

## Downstream L1 Plans Enabled
- [`logic_puzzle_deduction_platform`](../../logic_puzzle_deduction_platform/detailed.md)

## Files
- [`MANIFEST.yaml`](./MANIFEST.yaml)
- [`concise.md`](./concise.md)
- [`detailed.md`](./detailed.md)
