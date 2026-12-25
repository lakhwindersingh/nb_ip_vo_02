# Dokus Privacy Policy (Neutron Binary)

**Effective Date:** December 25, 2026  
**Application:** Dokus  
**Publisher:** Neutron Binary  

## 1. Privacy-First, On-Device Architecture
Dokus is engineered around local, on-device processing. Your puzzle boards, solve timers, daily streaks, and voice/camera inputs remain on your device by default.

## 2. Data We Do Not Collect
- **No Voice Transcript Exfiltration**: Siri App Intents (`SiriFoundationKit`) and Android Gemini App Functions (`androidx.appfunctions`) process intent parameters locally without sending raw audio or transcripts to third-party analytics servers.
- **No Cloud OCR Uploads**: Camera and screenshot puzzle scans (Apple Vision OCR / ML Kit Text Recognition v2) run 100% on-device.
- **No Behavioral Ad Tracking**: Dokus contains zero third-party advertising SDKs or cross-app tracking identifiers (IDFA/GAID).

## 3. On-Device PII Redaction (`PrivacyRedactor`)
Before any OCR caption or diagnostic note is stored locally, `PrivacyRedactor` automatically strips email addresses and phone numbers on-device (`[REDACTED_EMAIL]`, `[REDACTED_PHONE]`).

## 4. Optional Permissions (TCC / Runtime Preflight)
Dokus requests system permissions only when you explicitly invoke a feature:
- **Camera / Photos**: Only for scanning physical tabletop or printed puzzles.
- **Calendar / Reminders (EventKit / Google Calendar)**: Only when you schedule a 5-minute daily logic break.
- **Siri / Assistant**: Only for hands-free puzzle discovery, rule lookup, and no-guessing hints.

## 5. Local Storage & Subscriptions
- **Local Persistence**: Game state, pencilmarks, and daily 3-play free-tier quotas are stored locally (`SwiftData` / `Room + SQLCipher`).
- **Purchases**: Pro tier entitlements are handled natively by **Apple StoreKit 2** or **Google Play Billing v7**; Neutron Binary never receives or stores your payment card details.

## 6. App Store Privacy Nutrition Label Summary
- **Data Not Collected** / **Data Not Linked to You** for core offline puzzle play and OCR scanning.
